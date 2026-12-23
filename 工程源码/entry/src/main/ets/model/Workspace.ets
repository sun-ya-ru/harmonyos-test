import { Scheme } from './Scheme';
import { BaseMapKind } from './Types';

export class AppSettings {
  gridSnap: boolean;
  showGrid: boolean;
  defaultBaseMap: BaseMapKind;

  constructor(gridSnap: boolean, showGrid: boolean, defaultBaseMap: BaseMapKind) {
    this.gridSnap = gridSnap;
    this.showGrid = showGrid;
    this.defaultBaseMap = defaultBaseMap;
  }

  clone(): AppSettings {
    return new AppSettings(this.gridSnap, this.showGrid, this.defaultBaseMap);
  }
}

/**
 * 工作区聚合根：方案列表 + 当前方案 + 设置。
 * 一次持久化写入的就是它。
 */
@Observed
export class Workspace {
  schemes: Scheme[];
  activeSchemeId: string;
  settings: AppSettings;

  constructor(schemes: Scheme[], activeSchemeId: string, settings: AppSettings) {
    this.schemes = schemes;
    this.activeSchemeId = activeSchemeId;
    this.settings = settings;
  }

  clone(): Workspace {
    const copied: Scheme[] = [];
    for (let i = 0; i < this.schemes.length; i++) {
      copied.push(this.schemes[i].clone());
    }
    return new Workspace(copied, this.activeSchemeId, this.settings.clone());
  }

  findScheme(id: string): Scheme | null {
    for (let i = 0; i < this.schemes.length; i++) {
      if (this.schemes[i].id === id) {
        return this.schemes[i];
      }
    }
    return null;
  }

  activeScheme(): Scheme | null {
    return this.findScheme(this.activeSchemeId);
  }

  isEmpty(): boolean {
    return this.schemes.length === 0;
  }

  totalObjects(): number {
    let count: number = 0;
    for (let i = 0; i < this.schemes.length; i++) {
      count += this.schemes[i].objects.length;
    }
    return count;
  }

  static empty(defaultBaseMap: BaseMapKind): Workspace {
    return new Workspace([], '', new AppSettings(true, true, defaultBaseMap));
  }
}
