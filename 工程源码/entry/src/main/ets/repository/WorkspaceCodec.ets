import { LayoutObject } from '../model/LayoutObject';
import { Scheme } from '../model/Scheme';
import { AppSettings, Workspace } from '../model/Workspace';
import {
  BaseMapKind, isBaseMapKind, isObjectKind, MAX_SCHEMES, ObjectKind,
  objectSpecOf, WORKSPACE_VERSION
} from '../model/Types';
import { createDemoWorkspace } from './DemoSeed';

/**
 * 持久化 DTO 与编解码。
 * 解析不信任任何外部输入：任一必需字段缺失/类型不符/超范围，都整体回落示例工作区，
 * 保证 Preferences 里出现脏数据时页面仍能启动。
 */

interface ObjectDto {
  id: string;
  kind: number;
  name: string;
  x: number;
  y: number;
  width: number;
  height: number;
  rotation: number;
  visible: boolean;
  zIndex: number;
  color: string;
}

interface SchemeDto {
  id: string;
  name: string;
  baseMap: number;
  objects: ObjectDto[];
  createdAt: number;
  updatedAt: number;
}

interface SettingsDto {
  gridSnap: boolean;
  showGrid: boolean;
  defaultBaseMap: number;
}

interface WorkspaceDto {
  version: number;
  schemes: SchemeDto[];
  activeSchemeId: string;
  settings: SettingsDto;
}

function encodeObject(object: LayoutObject): ObjectDto {
  return {
    id: object.id,
    kind: object.kind as number,
    name: object.name,
    x: object.x,
    y: object.y,
    width: object.width,
    height: object.height,
    rotation: object.rotation,
    visible: object.visible,
    zIndex: object.zIndex,
    color: object.color
  };
}

function encodeScheme(scheme: Scheme): SchemeDto {
  const objects: ObjectDto[] = [];
  for (let i = 0; i < scheme.objects.length; i++) {
    objects.push(encodeObject(scheme.objects[i]));
  }
  return {
    id: scheme.id,
    name: scheme.name,
    baseMap: scheme.baseMap as number,
    objects: objects,
    createdAt: scheme.createdAt,
    updatedAt: scheme.updatedAt
  };
}

export function encodeWorkspace(workspace: Workspace): string {
  const schemes: SchemeDto[] = [];
  for (let i = 0; i < workspace.schemes.length; i++) {
    schemes.push(encodeScheme(workspace.schemes[i]));
  }
  const settings: SettingsDto = {
    gridSnap: workspace.settings.gridSnap,
    showGrid: workspace.settings.showGrid,
    defaultBaseMap: workspace.settings.defaultBaseMap as number
  };
  const dto: WorkspaceDto = {
    version: WORKSPACE_VERSION,
    schemes: schemes,
    activeSchemeId: workspace.activeSchemeId,
    settings: settings
  };
  return JSON.stringify(dto);
}

function isFiniteNumber(value: number): boolean {
  return typeof value === 'number' && Number.isFinite(value);
}

function decodeObject(dto: ObjectDto): LayoutObject | null {
  if (dto === null || dto === undefined) {
    return null;
  }
  if (typeof dto.id !== 'string' || dto.id.length === 0) {
    return null;
  }
  if (!isFiniteNumber(dto.kind) || !isObjectKind(dto.kind)) {
    return null;
  }
  if (!isFiniteNumber(dto.x) || !isFiniteNumber(dto.y) ||
    !isFiniteNumber(dto.width) || !isFiniteNumber(dto.height) ||
    !isFiniteNumber(dto.rotation) || !isFiniteNumber(dto.zIndex)) {
    return null;
  }
  if (dto.width < 8 || dto.height < 8 || dto.width > 360 || dto.height > 640) {
    return null;
  }
  if (typeof dto.visible !== 'boolean') {
    return null;
  }
  const kind: ObjectKind = dto.kind as ObjectKind;
  const spec = objectSpecOf(kind);
  const name: string = typeof dto.name === 'string' && dto.name.length > 0 ? dto.name : spec.name;
  const color: string = typeof dto.color === 'string' && dto.color.length > 0 ? dto.color : spec.color;
  return new LayoutObject(dto.id, kind, name, dto.x, dto.y, dto.width, dto.height,
    dto.rotation, dto.visible, dto.zIndex, color);
}

function decodeScheme(dto: SchemeDto): Scheme | null {
  if (dto === null || dto === undefined) {
    return null;
  }
  if (typeof dto.id !== 'string' || dto.id.length === 0) {
    return null;
  }
  if (typeof dto.name !== 'string' || dto.name.length === 0) {
    return null;
  }
  if (!isFiniteNumber(dto.baseMap) || !isBaseMapKind(dto.baseMap)) {
    return null;
  }
  if (!isFiniteNumber(dto.createdAt) || !isFiniteNumber(dto.updatedAt)) {
    return null;
  }
  if (!Array.isArray(dto.objects)) {
    return null;
  }
  const objects: LayoutObject[] = [];
  for (let i = 0; i < dto.objects.length; i++) {
    const object: LayoutObject | null = decodeObject(dto.objects[i]);
    if (object === null) {
      return null;
    }
    objects.push(object);
  }
  return new Scheme(dto.id, dto.name, dto.baseMap as BaseMapKind, objects,
    dto.createdAt, dto.updatedAt);
}

function decodeSettings(dto: SettingsDto): AppSettings {
  const fallback: AppSettings = new AppSettings(true, true, BaseMapKind.DORM_4);
  if (dto === null || dto === undefined) {
    return fallback;
  }
  if (typeof dto.gridSnap !== 'boolean' || typeof dto.showGrid !== 'boolean' ||
    !isFiniteNumber(dto.defaultBaseMap) || !isBaseMapKind(dto.defaultBaseMap)) {
    return fallback;
  }
  return new AppSettings(dto.gridSnap, dto.showGrid, dto.defaultBaseMap as BaseMapKind);
}

/**
 * 解码失败、版本不符、方案为空或超过上限、当前方案 id 不存在时，都安全回落。
 */
export function decodeWorkspace(raw: string): Workspace {
  if (typeof raw !== 'string' || raw.length === 0) {
    return createDemoWorkspace();
  }
  try {
    const dto: WorkspaceDto = JSON.parse(raw) as WorkspaceDto;
    if (dto === null || dto === undefined) {
      return createDemoWorkspace();
    }
    if (dto.version !== WORKSPACE_VERSION) {
      return createDemoWorkspace();
    }
    if (!Array.isArray(dto.schemes) || dto.schemes.length === 0 ||
      dto.schemes.length > MAX_SCHEMES) {
      return createDemoWorkspace();
    }
    const schemes: Scheme[] = [];
    for (let i = 0; i < dto.schemes.length; i++) {
      const scheme: Scheme | null = decodeScheme(dto.schemes[i]);
      if (scheme === null) {
        return createDemoWorkspace();
      }
      schemes.push(scheme);
    }
    let activeId: string = typeof dto.activeSchemeId === 'string' ? dto.activeSchemeId : '';
    let activeFound: boolean = false;
    for (let i = 0; i < schemes.length; i++) {
      if (schemes[i].id === activeId) {
        activeFound = true;
        break;
      }
    }
    if (!activeFound) {
      activeId = schemes[0].id;
    }
    const settings: AppSettings = decodeSettings(dto.settings);
    return new Workspace(schemes, activeId, settings);
  } catch (error) {
    return createDemoWorkspace();
  }
}
