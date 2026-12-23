import { describe, it, expect } from '@ohos/hypium';
import { EditorViewModel } from '../main/ets/viewmodel/EditorViewModel';
import { createDemoWorkspace } from '../main/ets/repository/DemoSeed';
import { Command, CommandStack } from '../main/ets/engine/CommandStack';
import { LayerAction, ObjectKind, OpCode } from '../main/ets/model/Types';

class CounterCommand implements Command {
  label: string;
  private counter: number[];
  constructor(counter: number[], label: string) {
    this.counter = counter;
    this.label = label;
  }
  execute(): void {
    this.counter[0] = this.counter[0] + 1;
  }
  undo(): void {
    this.counter[0] = this.counter[0] - 1;
  }
}

export default function editorTest() {
  describe('EditorViewModel', () => {
    it('addObject_increases_count_and_selects_new_object', 0, () => {
      const vm = new EditorViewModel(createDemoWorkspace());
      const scheme = vm.activeScheme();
      const before = scheme !== null ? scheme.objects.length : 0;
      expect(vm.addObject(ObjectKind.LAMP)).assertTrue();
      expect(vm.activeScheme()!.objects.length).assertEqual(before + 1);
      expect(vm.selectedObject() !== null).assertTrue();
      expect(vm.selectedObject()!.kind).assertEqual(ObjectKind.LAMP);
    });

    it('move_then_undo_restores_coordinates', 0, () => {
      const vm = new EditorViewModel(createDemoWorkspace());
      const originalX = vm.activeScheme()!.findObject('d1_bed_a')!.x;
      const originalY = vm.activeScheme()!.findObject('d1_bed_a')!.y;
      expect(vm.moveObject('d1_bed_a', 100, 200)).assertTrue();
      const moved = vm.activeScheme()!.findObject('d1_bed_a')!;
      expect(moved.x).assertEqual(100);
      expect(moved.y).assertEqual(200);
      expect(vm.undo()).assertTrue();
      const restored = vm.activeScheme()!.findObject('d1_bed_a')!;
      expect(restored.x).assertEqual(originalX);
      expect(restored.y).assertEqual(originalY);
    });

    it('undo_redo_restores_full_state', 0, () => {
      const vm = new EditorViewModel(createDemoWorkspace());
      const initialCount = vm.activeScheme()!.objects.length;
      vm.addObject(ObjectKind.CHAIR);
      vm.addObject(ObjectKind.PLANT);
      expect(vm.activeScheme()!.objects.length).assertEqual(initialCount + 2);
      expect(vm.undo()).assertTrue();
      expect(vm.activeScheme()!.objects.length).assertEqual(initialCount + 1);
      expect(vm.redo()).assertTrue();
      expect(vm.activeScheme()!.objects.length).assertEqual(initialCount + 2);
      expect(vm.redoCount()).assertEqual(0);
    });

    it('resize_below_minimum_is_clamped_to_half_scale', 0, () => {
      const vm = new EditorViewModel(createDemoWorkspace());
      expect(vm.resizeObject('d1_bed_a', 5)).assertTrue();
      const bed = vm.activeScheme()!.findObject('d1_bed_a')!;
      expect(Math.round(bed.width)).assertEqual(70);
      expect(Math.round(bed.height)).assertEqual(40);
    });

    it('command_stack_keeps_only_thirty_steps', 0, () => {
      const counter: number[] = [0];
      const stack = new CommandStack(30);
      for (let i = 0; i < 35; i++) {
        stack.push(new CounterCommand(counter, 'step' + i.toString()));
      }
      expect(stack.undoCount()).assertEqual(30);
      expect(counter[0]).assertEqual(35);
      while (stack.undo()) {
        // 逐步回退，验证最早 5 条确实被丢弃
      }
      expect(counter[0]).assertEqual(5);
    });

    it('delete_missing_object_returns_false', 0, () => {
      const vm = new EditorViewModel(createDemoWorkspace());
      expect(vm.deleteObject('not_exists_id')).assertFalse();
      expect(vm.undoCount()).assertEqual(0);
    });

    it('scheme_limit_rejects_creation_with_reason_code', 0, () => {
      const vm = new EditorViewModel(createDemoWorkspace());
      const result = vm.createScheme(0, '第四份方案');
      expect(result.ok).assertFalse();
      expect(result.code).assertEqual(OpCode.LIMIT_REACHED);
      expect(vm.getWorkspace().schemes.length).assertEqual(3);
    });

    it('rug_cannot_rotate_but_bed_can', 0, () => {
      const vm = new EditorViewModel(createDemoWorkspace());
      expect(vm.rotateObjectBy('d1_rug', 15)).assertFalse();
      expect(vm.rotateObjectBy('d1_bed_a', 15)).assertTrue();
      expect(vm.activeScheme()!.findObject('d1_bed_a')!.rotation).assertEqual(15);
    });

    it('layer_top_and_undo_restore_order', 0, () => {
      const vm = new EditorViewModel(createDemoWorkspace());
      const scheme = vm.activeScheme()!;
      expect(vm.moveLayer('d1_rug', LayerAction.TOP)).assertTrue();
      const ordered = scheme.orderedObjects();
      expect(ordered[ordered.length - 1].id).assertEqual('d1_rug');
      expect(vm.undo()).assertTrue();
      expect(vm.activeScheme()!.orderedObjects()[0].id).assertEqual('d1_rug');
    });

    it('grid_snap_rounds_move_to_ten_units', 0, () => {
      const vm = new EditorViewModel(createDemoWorkspace());
      vm.setGridSnap(true);
      expect(vm.moveObject('d1_bed_a', 103, 207)).assertTrue();
      const bed = vm.activeScheme()!.findObject('d1_bed_a')!;
      expect(bed.x).assertEqual(100);
      expect(bed.y).assertEqual(210);
    });
  });
}
