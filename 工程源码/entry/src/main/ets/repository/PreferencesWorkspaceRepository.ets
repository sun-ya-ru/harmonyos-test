import { preferences } from '@kit.ArkData';
import { common } from '@kit.AbilityKit';
import { Workspace } from '../model/Workspace';
import { WORKSPACE_STORAGE_KEY } from '../model/Types';
import { IWorkspaceRepository } from './IWorkspaceRepository';
import { decodeWorkspace, encodeWorkspace } from './WorkspaceCodec';

const STORE_NAME: string = 'fangcun_store_v2';

/**
 * Preferences 仓储。整个工作区序列化为一个 JSON 字符串写入，
 * 读取时统一走 WorkspaceCodec 做白名单校验与损坏回落。
 */
export class PreferencesWorkspaceRepository implements IWorkspaceRepository {
  private context: common.UIAbilityContext;

  constructor(context: common.UIAbilityContext) {
    this.context = context;
  }

  async load(): Promise<Workspace | null> {
    try {
      const store: preferences.Preferences = await preferences.getPreferences(this.context, STORE_NAME);
      const raw: preferences.ValueType = await store.get(WORKSPACE_STORAGE_KEY, '');
      if (typeof raw !== 'string' || raw.length === 0) {
        return null;
      }
      return decodeWorkspace(raw);
    } catch (error) {
      return null;
    }
  }

  async save(workspace: Workspace): Promise<void> {
    const store: preferences.Preferences = await preferences.getPreferences(this.context, STORE_NAME);
    await store.put(WORKSPACE_STORAGE_KEY, encodeWorkspace(workspace));
    await store.flush();
  }

  async clear(): Promise<void> {
    try {
      const store: preferences.Preferences = await preferences.getPreferences(this.context, STORE_NAME);
      await store.delete(WORKSPACE_STORAGE_KEY);
      await store.flush();
    } catch (error) {
      // 清除失败不阻断页面，下一次 save 会覆盖旧值。
    }
  }
}
