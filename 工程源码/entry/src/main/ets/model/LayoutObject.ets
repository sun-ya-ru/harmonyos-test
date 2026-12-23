import { ObjectCategory, ObjectKind, ObjectShape, objectSpecOf } from './Types';

/**
 * 画布上的一个物件实例。
 * 坐标使用逻辑格：左上角 (x, y)，宽度/高度为实际尺寸，rotation 为角度（顺时针）。
 */
@Observed
export class LayoutObject {
  id: string;
  kind: ObjectKind;
  name: string;
  x: number;
  y: number;
  width: number;
  height: number;
  rotation: number;
  visible: boolean;
  zIndex: number;
  color: string;

  constructor(id: string, kind: ObjectKind, name: string, x: number, y: number,
    width: number, height: number, rotation: number, visible: boolean,
    zIndex: number, color: string) {
    this.id = id;
    this.kind = kind;
    this.name = name;
    this.x = x;
    this.y = y;
    this.width = width;
    this.height = height;
    this.rotation = rotation;
    this.visible = visible;
    this.zIndex = zIndex;
    this.color = color;
  }

  clone(): LayoutObject {
    return new LayoutObject(this.id, this.kind, this.name, this.x, this.y, this.width,
      this.height, this.rotation, this.visible, this.zIndex, this.color);
  }

  category(): ObjectCategory {
    return objectSpecOf(this.kind).category;
  }

  shape(): ObjectShape {
    return objectSpecOf(this.kind).shape;
  }

  /** 当前尺寸相对默认尺寸的倍数，属性面板与缩放边界都用它。 */
  scaleFactor(): number {
    const spec = objectSpecOf(this.kind);
    if (spec.defaultWidth <= 0) {
      return 1;
    }
    return this.width / spec.defaultWidth;
  }
}
