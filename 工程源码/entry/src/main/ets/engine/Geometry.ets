import { Rect, Size2, Vec2 } from '../model/Types';

/**
 * 纯几何函数集合：所有画布边界、缩放、网格吸附都在这里完成，
 * 页面与 ViewModel 不重复实现一份，保证单测覆盖的就是线上逻辑。
 */

export function clamp(value: number, min: number, max: number): number {
  if (value < min) {
    return min;
  }
  if (value > max) {
    return max;
  }
  return value;
}

/** 网格吸附：只改变左上角坐标，调用方随后仍需做边界钳制。 */
export function snapToGrid(value: number, enabled: boolean, grid: number): number {
  if (!enabled || grid <= 0) {
    return value;
  }
  return Math.round(value / grid) * grid;
}

export function normalizeRotation(degree: number): number {
  let value: number = degree % 360;
  if (value < 0) {
    value += 360;
  }
  return Math.round(value * 10) / 10;
}

/** 按 15° 步进旋转，返回 0–360 之间的角度。 */
export function rotateBy(current: number, delta: number): number {
  return normalizeRotation(current + delta);
}

/** 旋转后的轴对齐包围盒宽高。 */
export function rotatedExtent(width: number, height: number, rotation: number): Size2 {
  const rad: number = rotation * Math.PI / 180;
  const cosValue: number = Math.abs(Math.cos(rad));
  const sinValue: number = Math.abs(Math.sin(rad));
  const extentWidth: number = width * cosValue + height * sinValue;
  const extentHeight: number = width * sinValue + height * cosValue;
  return { width: extentWidth, height: extentHeight };
}

/** 旋转后的包围盒（左上角坐标）。 */
export function rotatedBounds(x: number, y: number, width: number, height: number, rotation: number): Rect {
  const extent: Size2 = rotatedExtent(width, height, rotation);
  return {
    x: x + width / 2 - extent.width / 2,
    y: y + height / 2 - extent.height / 2,
    width: extent.width,
    height: extent.height
  };
}

/**
 * 把物件左上角钳制在底图可用区内。
 * 判断依据是旋转后的包围盒，因此旋转 45° 的长条也不会露出边界。
 */
export function clampPosition(x: number, y: number, width: number, height: number,
  rotation: number, canvasWidth: number, canvasHeight: number): Vec2 {
  const extent: Size2 = rotatedExtent(width, height, rotation);
  const halfWidth: number = width / 2;
  const halfHeight: number = height / 2;
  const centerX: number = x + halfWidth;
  const centerY: number = y + halfHeight;

  let finalCenterX: number;
  let finalCenterY: number;
  if (extent.width >= canvasWidth) {
    finalCenterX = canvasWidth / 2;
  } else {
    finalCenterX = clamp(centerX, extent.width / 2, canvasWidth - extent.width / 2);
  }
  if (extent.height >= canvasHeight) {
    finalCenterY = canvasHeight / 2;
  } else {
    finalCenterY = clamp(centerY, extent.height / 2, canvasHeight - extent.height / 2);
  }
  return { x: finalCenterX - halfWidth, y: finalCenterY - halfHeight };
}

export function clampRatio(ratio: number, minRatio: number, maxRatio: number): number {
  return clamp(ratio, minRatio, maxRatio);
}

/** 依据默认尺寸与缩放倍数得到实际尺寸，倍数已被钳制在 0.5–2.0。 */
export function sizeForScale(defaultWidth: number, defaultHeight: number, ratio: number,
  minRatio: number, maxRatio: number): Size2 {
  const safeRatio: number = clampRatio(ratio, minRatio, maxRatio);
  return { width: defaultWidth * safeRatio, height: defaultHeight * safeRatio };
}

export function rectsOverlap(first: Rect, second: Rect, margin: number): boolean {
  const left: number = Math.max(first.x, second.x) + margin;
  const right: number = Math.min(first.x + first.width, second.x + second.width) - margin;
  const top: number = Math.max(first.y, second.y) + margin;
  const bottom: number = Math.min(first.y + first.height, second.y + second.height) - margin;
  return left < right && top < bottom;
}

export function pointInsideRect(px: number, py: number, rect: Rect): boolean {
  return px >= rect.x && px <= rect.x + rect.width && py >= rect.y && py <= rect.y + rect.height;
}
