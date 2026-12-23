import { LayoutObject } from '../model/LayoutObject';
import { Scheme } from '../model/Scheme';
import { AppSettings, Workspace } from '../model/Workspace';
import {
  BaseMapKind, MAX_SCHEMES, ObjectKind, objectSpecOf
} from '../model/Types';
import { clampPosition } from '../engine/Geometry';

/**
 * 示例工作区：三个真实可编辑的方案。
 * 只在仓储为空或数据损坏时写入，页面不直接硬编码这些内容。
 */
function seedObject(id: string, kind: ObjectKind, x: number, y: number, scale: number,
  rotation: number, zIndex: number): LayoutObject {
  const spec = objectSpecOf(kind);
  const width: number = spec.defaultWidth * scale;
  const height: number = spec.defaultHeight * scale;
  const pos = clampPosition(x, y, width, height, rotation, 360, 640);
  return new LayoutObject(id, kind, spec.name, pos.x, pos.y, width, height, rotation,
    true, zIndex, spec.color);
}

export function createDemoWorkspace(): Workspace {
  const now: number = Date.now();

  const dormObjects: LayoutObject[] = [
    seedObject('d1_rug', ObjectKind.RUG, 20, 300, 1, 0, 0),
    seedObject('d1_bed_a', ObjectKind.BED, 20, 40, 1, 0, 1),
    seedObject('d1_bed_b', ObjectKind.BED, 190, 40, 1, 0, 2),
    seedObject('d1_shelf', ObjectKind.SHELF, 252, 380, 1, 0, 3),
    seedObject('d1_desk_a', ObjectKind.DESK, 20, 470, 1, 0, 4),
    seedObject('d1_desk_b', ObjectKind.DESK, 150, 470, 1, 0, 5),
    seedObject('d1_lamp', ObjectKind.LAMP, 62, 150, 1, 0, 6),
    seedObject('d1_plant', ObjectKind.PLANT, 300, 560, 1, 0, 7)
  ];
  const schemeA: Scheme = new Scheme('scheme_demo_a', '晨光 · 四人寝', BaseMapKind.DORM_4,
    dormObjects, now - 86400000 * 4, now - 3600000 * 2);

  const clubObjects: LayoutObject[] = [
    seedObject('c1_rug', ObjectKind.RUG, 45, 290, 1, 0, 0),
    seedObject('c1_shelf', ObjectKind.SHELF, 30, 175, 1, 0, 1),
    seedObject('c1_chair_a', ObjectKind.CHAIR, 75, 330, 1, 0, 2),
    seedObject('c1_chair_b', ObjectKind.CHAIR, 125, 330, 1, 0, 3),
    seedObject('c1_chair_c', ObjectKind.CHAIR, 175, 330, 1, 0, 4),
    seedObject('c1_chair_d', ObjectKind.CHAIR, 225, 330, 1, 0, 5),
    seedObject('c1_desk', ObjectKind.DESK, 120, 470, 1, 0, 6),
    seedObject('c1_lamp', ObjectKind.LAMP, 45, 520, 1, 0, 7),
    seedObject('c1_plant', ObjectKind.PLANT, 302, 520, 1, 0, 8)
  ];
  const schemeB: Scheme = new Scheme('scheme_demo_b', '拾光 · 社团排练角', BaseMapKind.CLUB_ROOM,
    clubObjects, now - 86400000 * 2, now - 3600000 * 9);

  const altObjects: LayoutObject[] = [
    seedObject('d2_rug', ObjectKind.RUG, 150, 360, 0.9, 0, 0),
    seedObject('d2_bed_a', ObjectKind.BED, 200, 60, 1, 90, 1),
    seedObject('d2_bed_b', ObjectKind.BED, 20, 60, 1, 0, 2),
    seedObject('d2_desk_a', ObjectKind.DESK, 250, 250, 1, 0, 3),
    seedObject('d2_desk_b', ObjectKind.DESK, 20, 300, 1, 0, 4),
    seedObject('d2_wardrobe', ObjectKind.WARDROBE, 20, 450, 1, 0, 5),
    seedObject('d2_shelf', ObjectKind.SHELF, 250, 460, 1, 0, 6),
    seedObject('d2_lamp', ObjectKind.LAMP, 210, 160, 1, 0, 7),
    seedObject('d2_plant', ObjectKind.PLANT, 310, 570, 1, 0, 8)
  ];
  const schemeC: Scheme = new Scheme('scheme_demo_c', '纸飞机 · 改', BaseMapKind.DORM_4,
    altObjects, now - 86400000 * 6, now - 86400000);

  const schemes: Scheme[] = [schemeA, schemeB, schemeC];
  const settings: AppSettings = new AppSettings(true, true, BaseMapKind.DORM_4);
  if (schemes.length > MAX_SCHEMES) {
    schemes.length = MAX_SCHEMES;
  }
  return new Workspace(schemes, schemeA.id, settings);
}
