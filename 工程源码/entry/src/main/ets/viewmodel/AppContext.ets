import { common } from '@kit.AbilityKit';
import { Workspace } from '../model/Workspace';
import { EditorViewModel } from './EditorViewModel';
import { createDemoWorkspace } from '../repository/DemoSeed';
import { IWorkspaceRepository } from '../repository/IWorkspaceRepository';
import { PreferencesWorkspaceRepository } from '../repository/PreferencesWorkspaceRepository';
import { InMemoryWorkspaceRepository } from '../repository/InMemoryWorkspaceRepository';

/**
 * Previewer 没有真实 Ability 上下文时，preferences 的 Promise 可能永不返回。
 * 这里给初始化加 1.5s 超时，超时即降级到内存仓储，保证页面始终能渲染。
 */
function loadWithTimeout(repository: IWorkspaceRepository, timeoutMs: number): Promise<Workspace | null> {
  return new Promise<Workspace | null>((resolve: (value: Workspace | null) => void,
    reject: (reason: Error) => void) => {
    let settled: boolean = false;
    const timer: number = setTimeout(() => {
      if (!settled) {
        settled = true;
        reject(new Error('preferences timeout'));
      }
    }, timeoutMs);
    repository.load().then((workspace: Workspace | null) => {
      if (!settled) {
        settled = true;
        clearTimeout(timer);
        resolve(workspace);
      }
    }).catch((error: Error) => {
      if (!settled) {
        settled = true;
        clearTimeout(timer);
        reject(error);
      }
    });
  });
}

/**
 * 应用级单例装配：
 * - 冷启动时先 load 再渲染（页面通过 ensure 等待）；
 * - Preferences 不可用时自动降级到内存仓储，保证 Previewer / 单测环境也能启动；
 * - 页面共享同一个 EditorViewModel，编辑页与图层面板的状态天然一致。
 */
export class AppContext {
  private static instance: AppContext | null = null;
  private repository: IWorkspaceRepository | null;
  private workspace: Workspace;
  private editor: EditorViewModel | null;
  private initialized: boolean;
  private memoryMode: boolean;

  private constructor() {
    this.repository = null;
    this.workspace = createDemoWorkspace();
    this.editor = null;
    this.initialized = false;
    this.memoryMode = false;
  }

  static getInstance(): AppContext {
    if (AppContext.instance === null) {
      AppContext.instance = new AppContext();
    }
    return AppContext.instance;
  }

  async ensure(context: common.UIAbilityContext): Promise<void> {
    if (this.initialized) {
      return;
    }
    try {
      const repository: PreferencesWorkspaceRepository = new PreferencesWorkspaceRepository(context);
      const loaded: Workspace | null = await loadWithTimeout(repository, 1500);
      if (loaded !== null && !loaded.isEmpty()) {
        this.workspace = loaded;
      } else {
        this.workspace = createDemoWorkspace();
        repository.save(this.workspace).catch(() => {
        });
      }
      this.repository = repository;
      this.memoryMode = false;
    } catch (error) {
      this.workspace = createDemoWorkspace();
      this.repository = new InMemoryWorkspaceRepository();
      this.memoryMode = true;
    }
    this.editor = null;
    this.initialized = true;
  }

  isReady(): boolean {
    return this.initialized;
  }

  isMemoryMode(): boolean {
    return this.memoryMode;
  }

  getWorkspace(): Workspace {
    if (this.editor !== null) {
      return this.editor.getWorkspace();
    }
    return this.workspace;
  }

  getEditor(): EditorViewModel {
    if (this.editor === null) {
      this.editor = new EditorViewModel(this.workspace);
    }
    return this.editor;
  }

  async persist(): Promise<boolean> {
    if (this.repository === null) {
      return false;
    }
    try {
      await this.repository.save(this.getWorkspace());
      return true;
    } catch (error) {
      return false;
    }
  }

  async clearAndReset(): Promise<void> {
    if (this.repository !== null) {
      try {
        await this.repository.clear();
      } catch (error) {
        // 清空失败也要让当前会话回到示例数据，避免页面停留在半清空状态。
      }
    }
    this.workspace = createDemoWorkspace();
    this.editor = null;
  }
}
