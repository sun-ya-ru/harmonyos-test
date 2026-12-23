import { describe, it, expect } from '@ohos/hypium';
import {
  clamp, clampPosition, normalizeRotation, rotatedExtent, sizeForScale, snapToGrid
} from '../main/ets/engine/Geometry';

export default function geometryTest() {
  describe('Geometry', () => {
    it('clampPosition_clamps_all_four_edges', 0, () => {
      const topLeft = clampPosition(-50, -60, 40, 40, 0, 360, 640);
      expect(topLeft.x).assertEqual(0);
      expect(topLeft.y).assertEqual(0);

      const bottomRight = clampPosition(400, 700, 40, 40, 0, 360, 640);
      expect(bottomRight.x).assertEqual(320);
      expect(bottomRight.y).assertEqual(600);
    });

    it('clampPosition_handles_rotated_bounding_box', 0, () => {
      const pos = clampPosition(-20, -20, 140, 80, 45, 360, 640);
      expect(pos.x >= 0).assertTrue();
      expect(pos.y >= 0).assertTrue();
      const extent = rotatedExtent(140, 80, 45);
      expect(Math.round(extent.width)).assertEqual(156);
      expect(Math.round(extent.height)).assertEqual(156);
    });

    it('sizeForScale_clamps_below_minimum', 0, () => {
      const size = sizeForScale(140, 80, 0.1, 0.5, 2.0);
      expect(size.width).assertEqual(70);
      expect(size.height).assertEqual(40);
    });

    it('snapToGrid_and_rotation_normalization', 0, () => {
      expect(snapToGrid(103, true, 10)).assertEqual(100);
      expect(snapToGrid(107, true, 10)).assertEqual(110);
      expect(snapToGrid(107, false, 10)).assertEqual(107);
      expect(normalizeRotation(-15)).assertEqual(345);
      expect(normalizeRotation(375)).assertEqual(15);
      expect(clamp(9, 0, 5)).assertEqual(5);
    });
  });
}
