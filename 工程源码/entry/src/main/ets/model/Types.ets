/**
 * 方寸 · 领域类型与常量
 * 该文件不依赖任何系统 Kit，可被 Local Unit Test 直接引用。
 */

export enum ObjectKind {
  BED = 0,
  DESK = 1,
  WARDROBE = 2,
  LAMP = 3,
  PLANT = 4,
  RUG = 5,
  SHELF = 6,
  CHAIR = 7
}

export enum ObjectCategory {
  FURNITURE = 0,
  DECOR = 1,
  APPLIANCE = 2
}

export enum ObjectShape {
  RECT = 0,
  ROUNDED = 1,
  CIRCLE = 2
}

export enum BaseMapKind {
  DORM_4 = 0,
  CLUB_ROOM = 1
}

export enum LayerAction {
  UP = 0,
  DOWN = 1,
  TOP = 2,
  BOTTOM = 3
}

export enum OpCode {
  OK = 0,
  LIMIT_REACHED = 1,
  NOT_FOUND = 2,
  INVALID_NAME = 3,
  LAST_SCHEME = 4,
  INVALID_STATE = 5
}

export interface Vec2 {
  x: number;
  y: number;
}

export interface Size2 {
  width: number;
  height: number;
}

export interface Rect {
  x: number;
  y: number;
  width: number;
  height: number;
}

export interface ObjectSpec {
  kind: ObjectKind;
  name: string;
  category: ObjectCategory;
  defaultWidth: number;
  defaultHeight: number;
  color: string;
  shape: ObjectShape;
  rotatable: boolean;
  hint: string;
}

export interface OperationResult {
  ok: boolean;
  code: OpCode;
  message: string;
}

/** 逻辑画布尺寸，与屏幕像素无关。 */
export const CANVAS_WIDTH: number = 360;
export const CANVAS_HEIGHT: number = 640;
export const GRID_SIZE: number = 10;
export const MIN_SCALE: number = 0.5;
export const MAX_SCALE: number = 2.0;
export const ROTATION_STEP: number = 15;
export const MAX_UNDO_STEPS: number = 30;
export const MAX_SCHEMES: number = 3;
export const WORKSPACE_STORAGE_KEY: string = 'fangcun_workspace_v2';
export const WORKSPACE_VERSION: number = 1;

export function objectSpecOf(kind: ObjectKind): ObjectSpec {
  switch (kind) {
    case ObjectKind.BED:
      return { kind: ObjectKind.BED, name: '床', category: ObjectCategory.FURNITURE,
        defaultWidth: 140, defaultHeight: 80, color: '#6F8A78', shape: ObjectShape.ROUNDED,
        rotatable: true, hint: '1.4 × 0.8 m' };
    case ObjectKind.DESK:
      return { kind: ObjectKind.DESK, name: '书桌', category: ObjectCategory.FURNITURE,
        defaultWidth: 100, defaultHeight: 50, color: '#A9714B', shape: ObjectShape.ROUNDED,
        rotatable: true, hint: '1.0 × 0.5 m' };
    case ObjectKind.WARDROBE:
      return { kind: ObjectKind.WARDROBE, name: '衣柜', category: ObjectCategory.FURNITURE,
        defaultWidth: 80, defaultHeight: 40, color: '#7B6E62', shape: ObjectShape.RECT,
        rotatable: true, hint: '0.8 × 0.4 m' };
    case ObjectKind.LAMP:
      return { kind: ObjectKind.LAMP, name: '台灯', category: ObjectCategory.APPLIANCE,
        defaultWidth: 32, defaultHeight: 32, color: '#C08A2E', shape: ObjectShape.CIRCLE,
        rotatable: true, hint: '0.3 × 0.3 m' };
    case ObjectKind.PLANT:
      return { kind: ObjectKind.PLANT, name: '绿植', category: ObjectCategory.DECOR,
        defaultWidth: 40, defaultHeight: 40, color: '#5F8D6B', shape: ObjectShape.CIRCLE,
        rotatable: true, hint: '0.4 × 0.4 m' };
    case ObjectKind.RUG:
      return { kind: ObjectKind.RUG, name: '地毯', category: ObjectCategory.DECOR,
        defaultWidth: 190, defaultHeight: 130, color: '#B08C6B', shape: ObjectShape.ROUNDED,
        rotatable: false, hint: '1.9 × 1.3 m · 不可旋转' };
    case ObjectKind.SHELF:
      return { kind: ObjectKind.SHELF, name: '置物架', category: ObjectCategory.FURNITURE,
        defaultWidth: 70, defaultHeight: 30, color: '#8A6A4F', shape: ObjectShape.RECT,
        rotatable: true, hint: '0.7 × 0.3 m' };
    default:
      return { kind: ObjectKind.CHAIR, name: '椅子', category: ObjectCategory.FURNITURE,
        defaultWidth: 38, defaultHeight: 38, color: '#607A8A', shape: ObjectShape.CIRCLE,
        rotatable: true, hint: '0.4 × 0.4 m' };
  }
}

export function objectKindName(kind: ObjectKind): string {
  return objectSpecOf(kind).name;
}

export function categoryName(category: ObjectCategory): string {
  switch (category) {
    case ObjectCategory.FURNITURE:
      return '家具';
    case ObjectCategory.DECOR:
      return '装饰';
    default:
      return '电器';
  }
}

export function categoryColor(category: ObjectCategory): string {
  switch (category) {
    case ObjectCategory.FURNITURE:
      return '#A9714B';
    case ObjectCategory.DECOR:
      return '#5F8D6B';
    default:
      return '#C08A2E';
  }
}

export function baseMapName(kind: BaseMapKind): string {
  return kind === BaseMapKind.DORM_4 ? '四人间宿舍' : '社团活动室';
}

export function isObjectKind(value: number): boolean {
  return value === 0 || value === 1 || value === 2 || value === 3 ||
    value === 4 || value === 5 || value === 6 || value === 7;
}

export function isBaseMapKind(value: number): boolean {
  return value === BaseMapKind.DORM_4 || value === BaseMapKind.CLUB_ROOM;
}

export function isCategory(value: number): boolean {
  return value === 0 || value === 1 || value === 2;
}

function twoDigits(value: number): string {
  return value < 10 ? '0' + value.toString() : value.toString();
}

export function formatDateTime(timestamp: number): string {
  const d: Date = new Date(timestamp);
  const month: string = twoDigits(d.getMonth() + 1);
  const day: string = twoDigits(d.getDate());
  const hour: string = twoDigits(d.getHours());
  const minute: string = twoDigits(d.getMinutes());
  return month + '/' + day + ' ' + hour + ':' + minute;
}

export function formatFullDate(timestamp: number): string {
  const d: Date = new Date(timestamp);
  return d.getFullYear().toString() + '年' + twoDigits(d.getMonth() + 1) + '月' +
    twoDigits(d.getDate()) + '日 ' + twoDigits(d.getHours()) + ':' + twoDigits(d.getMinutes());
}
