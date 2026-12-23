import { BaseMapKind, CANVAS_HEIGHT, CANVAS_WIDTH } from './Types';

export enum ZoneKind {
  DOOR = 0,
  WINDOW = 1,
  FIXED = 2,
  STAGE = 3
}

export interface ZoneDef {
  x: number;
  y: number;
  width: number;
  height: number;
  label: string;
  kind: ZoneKind;
}

export interface BaseMapDef {
  kind: BaseMapKind;
  name: string;
  subtitle: string;
  width: number;
  height: number;
  accent: string;
  tip: string;
  zones: ZoneDef[];
}

export function baseMapOf(kind: BaseMapKind): BaseMapDef {
  if (kind === BaseMapKind.CLUB_ROOM) {
    return {
      kind: BaseMapKind.CLUB_ROOM,
      name: '社团活动室',
      subtitle: 'CLUB ROOM · 舞台与入口清晰',
      width: CANVAS_WIDTH,
      height: CANVAS_HEIGHT,
      accent: '#5F7D8C',
      tip: '舞台区为固定区域，请沿两侧布置桌椅',
      zones: [
        { x: 20, y: 20, width: 320, height: 110, label: '舞台区', kind: ZoneKind.STAGE },
        { x: 258, y: 630, width: 90, height: 10, label: '入口', kind: ZoneKind.DOOR },
        { x: 10, y: 200, width: 55, height: 120, label: '储物', kind: ZoneKind.FIXED },
        { x: 0, y: 380, width: 10, height: 110, label: '窗', kind: ZoneKind.WINDOW }
      ]
    };
  }
  return {
    kind: BaseMapKind.DORM_4,
    name: '四人间宿舍',
    subtitle: 'DORM 4 · 上下铺 / 书桌 / 阳台',
    width: CANVAS_WIDTH,
    height: CANVAS_HEIGHT,
    accent: '#A9714B',
    tip: '门窗与固定柜已标出，请预留 60 cm 通道',
    zones: [
      { x: 0, y: 500, width: 20, height: 90, label: '门', kind: ZoneKind.DOOR },
      { x: 120, y: 0, width: 140, height: 10, label: '窗', kind: ZoneKind.WINDOW },
      { x: 280, y: 200, width: 70, height: 140, label: '固定衣柜', kind: ZoneKind.FIXED },
      { x: 250, y: 610, width: 110, height: 20, label: '阳台门', kind: ZoneKind.DOOR }
    ]
  };
}
