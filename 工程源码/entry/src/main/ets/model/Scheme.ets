import { LayoutObject } from './LayoutObject';
import { BaseMapKind } from './Types';

/**
 * 一份布局方案。objects 保存实例，zIndex 决定绘制顺序（值越大越靠上）。
 */
@Observed
export class Scheme {
  id: string;
  name: string;
  baseMap: BaseMapKind;
  objects: LayoutObject[];
  createdAt: number;
  updatedAt: number;

  constructor(id: string, name: string, baseMap: BaseMapKind, objects: LayoutObject[],
    createdAt: number, updatedAt: number) {
    this.id = id;
    this.name = name;
    this.baseMap = baseMap;
    this.objects = objects;
    this.createdAt = createdAt;
    this.updatedAt = updatedAt;
  }

  clone(): Scheme {
    const copied: LayoutObject[] = [];
    for (let i = 0; i < this.objects.length; i++) {
      copied.push(this.objects[i].clone());
    }
    return new Scheme(this.id, this.name, this.baseMap, copied, this.createdAt, this.updatedAt);
  }

  /** 按 zIndex 升序返回副本，不修改原数组。 */
  orderedObjects(): LayoutObject[] {
    const copy: LayoutObject[] = this.objects.slice();
    copy.sort((a: LayoutObject, b: LayoutObject): number => a.zIndex - b.zIndex);
    return copy;
  }

  findObject(id: string): LayoutObject | null {
    for (let i = 0; i < this.objects.length; i++) {
      if (this.objects[i].id === id) {
        return this.objects[i];
      }
    }
    return null;
  }

  nextZIndex(): number {
    let max: number = -1;
    for (let i = 0; i < this.objects.length; i++) {
      if (this.objects[i].zIndex > max) {
        max = this.objects[i].zIndex;
      }
    }
    return max + 1;
  }

  /** 数组顺序即 z 序；重排后按当前数组顺序重新编号，不能再按旧 zIndex 排序。 */
  normalizeZ(): void {
    for (let i = 0; i < this.objects.length; i++) {
      this.objects[i].zIndex = i;
    }
  }

  visibleCount(): number {
    let count: number = 0;
    for (let i = 0; i < this.objects.length; i++) {
      if (this.objects[i].visible) {
        count++;
      }
    }
    return count;
  }
}
