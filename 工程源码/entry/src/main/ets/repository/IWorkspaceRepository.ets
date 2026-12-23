import { Workspace } from '../model/Workspace';

/**
 * 工作区仓储抽象：页面只依赖这个接口，
 * 生产环境注入 Preferences 实现，Local Unit Test 注入内存实现。
 */
export interface IWorkspaceRepository {
  load(): Promise<Workspace | null>;
  save(workspace: Workspace): Promise<void>;
  clear(): Promise<void>;
}
