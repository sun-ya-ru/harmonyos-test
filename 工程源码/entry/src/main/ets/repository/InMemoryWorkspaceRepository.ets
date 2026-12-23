import { Workspace } from '../model/Workspace';
import { IWorkspaceRepository } from './IWorkspaceRepository';
import { decodeWorkspace, encodeWorkspace } from './WorkspaceCodec';

/**
 * 内存仓储：单测与 Previewer 降级路径使用。
 * 与 Preferences 实现保持完全相同的接口语义。
 */
export class InMemoryWorkspaceRepository implements IWorkspaceRepository {
  private stored: string;
  private failLoad: boolean;

  constructor() {
    this.stored = '';
    this.failLoad = false;
  }

  /** 测试异常分支：让下一次 load 直接失败。 */
  simulateLoadFailure(): void {
    this.failLoad = true;
  }

  async load(): Promise<Workspace | null> {
    if (this.failLoad) {
      this.failLoad = false;
      throw new Error('simulated storage failure');
    }
    if (this.stored.length === 0) {
      return null;
    }
    return decodeWorkspace(this.stored);
  }

  async save(workspace: Workspace): Promise<void> {
    this.stored = encodeWorkspace(workspace);
  }

  async clear(): Promise<void> {
    this.stored = '';
  }
}
