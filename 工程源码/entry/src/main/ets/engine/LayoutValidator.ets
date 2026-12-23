import { Scheme } from '../model/Scheme';
import { LayoutObject } from '../model/LayoutObject';
import { CANVAS_HEIGHT, CANVAS_WIDTH, ObjectKind, Rect } from '../model/Types';
import { rectsOverlap, rotatedBounds } from './Geometry';

export enum IssueCode {
  OUT_OF_BOUNDS = 0,
  DUPLICATE_ID = 1,
  INVALID_SIZE = 2,
  OVERLAP = 3
}

export interface ValidationIssue {
  objectId: string;
  code: IssueCode;
  message: string;
}

export interface OverlapPair {
  firstId: string;
  secondId: string;
  overlapArea: number;
}

export function objectBounds(object: LayoutObject): Rect {
  return rotatedBounds(object.x, object.y, object.width, object.height, object.rotation);
}

/** 判断物件（含旋转包围盒）是否完全落在画布内，留 0.01 的浮点容差。 */
export function isInsideCanvas(object: LayoutObject, canvasWidth: number, canvasHeight: number): boolean {
  const bounds: Rect = objectBounds(object);
  return bounds.x >= -0.01 && bounds.y >= -0.01 &&
    bounds.x + bounds.width <= canvasWidth + 0.01 &&
    bounds.y + bounds.height <= canvasHeight + 0.01;
}

export function isValidSize(width: number, height: number): boolean {
  return width >= 8 && height >= 8 && width <= CANVAS_WIDTH && height <= CANVAS_HEIGHT;
}

/**
 * 找出可见物件之间的重叠。地毯、台灯等装饰物不参与告警，
 * 因为实际布置中椅子压在地毯上属于正常情况。
 */
export function findOverlaps(objects: LayoutObject[]): OverlapPair[] {
  const result: OverlapPair[] = [];
  const usable: LayoutObject[] = [];
  for (let i = 0; i < objects.length; i++) {
    const item: LayoutObject = objects[i];
    if (item.visible && item.kind !== ObjectKind.RUG && item.kind !== ObjectKind.LAMP) {
      usable.push(item);
    }
  }
  for (let i = 0; i < usable.length; i++) {
    for (let j = i + 1; j < usable.length; j++) {
      const first: Rect = objectBounds(usable[i]);
      const second: Rect = objectBounds(usable[j]);
      if (rectsOverlap(first, second, 2)) {
        const width: number = Math.min(first.x + first.width, second.x + second.width) - Math.max(first.x, second.x);
        const height: number = Math.min(first.y + first.height, second.y + second.height) - Math.max(first.y, second.y);
        result.push({
          firstId: usable[i].id,
          secondId: usable[j].id,
          overlapArea: Math.max(0, width) * Math.max(0, height)
        });
      }
    }
  }
  return result;
}

export function overlapCountFor(objects: LayoutObject[], objectId: string): number {
  const pairs: OverlapPair[] = findOverlaps(objects);
  let count: number = 0;
  for (let i = 0; i < pairs.length; i++) {
    if (pairs[i].firstId === objectId || pairs[i].secondId === objectId) {
      count++;
    }
  }
  return count;
}

/** 方案级体检：边界、尺寸、重复 id、重叠，供图层面板与报告使用。 */
export function validateScheme(scheme: Scheme): ValidationIssue[] {
  const issues: ValidationIssue[] = [];
  const seen: string[] = [];
  for (let i = 0; i < scheme.objects.length; i++) {
    const object: LayoutObject = scheme.objects[i];
    if (seen.indexOf(object.id) >= 0) {
      issues.push({ objectId: object.id, code: IssueCode.DUPLICATE_ID, message: '物件 id 重复' });
    } else {
      seen.push(object.id);
    }
    if (!isValidSize(object.width, object.height)) {
      issues.push({ objectId: object.id, code: IssueCode.INVALID_SIZE, message: '尺寸超出合法范围' });
    }
    if (!isInsideCanvas(object, CANVAS_WIDTH, CANVAS_HEIGHT)) {
      issues.push({ objectId: object.id, code: IssueCode.OUT_OF_BOUNDS, message: '物件超出画布边界' });
    }
  }
  const pairs: OverlapPair[] = findOverlaps(scheme.objects);
  for (let i = 0; i < pairs.length; i++) {
    issues.push({
      objectId: pairs[i].firstId,
      code: IssueCode.OVERLAP,
      message: '与另一件物件重叠约 ' + Math.round(pairs[i].overlapArea).toString() + ' 格'
    });
  }
  return issues;
}
