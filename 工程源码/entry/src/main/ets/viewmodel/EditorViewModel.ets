import { LayoutObject } from '../model/LayoutObject';
import { Scheme } from '../model/Scheme';
import { AppSettings, Workspace } from '../model/Workspace';
import {
  BaseMapKind, CANVAS_HEIGHT, CANVAS_WIDTH, GRID_SIZE, LayerAction, MAX_SCHEMES,
  MAX_UNDO_STEPS, MIN_SCALE, MAX_SCALE, ObjectKind, objectSpecOf, OpCode,
  OperationResult, ROTATION_STEP
} from '../model/Types';
import { Command, CommandStack } from '../engine/CommandStack';
import {
  clampPosition, clampRatio, rotateBy, snapToGrid
} from '../engine/Geometry';
import { findOverlaps } from '../engine/LayoutValidator';

/** 一条快照命令：保存操作前后的完整工作区，execute/undo 都只是替换引用。 */
class SnapshotCommand implements Command {
  label: string;
  private before: Workspace;
  private after: Workspace;
  private apply: (workspace: Workspace) => void;

  constructor(label: string, before: Workspace, after: Workspace,
    apply: (workspace: Workspace) => void) {
    this.label = label;
    this.before = before;
    this.after = after;
    this.apply = apply;
  }

  execute(): void {
    this.apply(this.after.clone());
  }

  undo(): void {
    this.apply(this.before.clone());
  }
}

/**
 * 编辑器状态与命令入口。
 * 页面只负责手势/布局，所有业务判断（边界、缩放、图层、撤销）都在这里完成。
 */
export class EditorViewModel {
  private workspace: Workspace;
  private stack: CommandStack;
  private selectedId: string;
  private idCounter: number;

  constructor(workspace: Workspace) {
    this.workspace = workspace;
    this.stack = new CommandStack(MAX_UNDO_STEPS);
    this.selectedId = '';
    this.idCounter = 0;
  }

  getWorkspace(): Workspace {
    return this.workspace;
  }

  loadWorkspace(workspace: Workspace): void {
    this.workspace = workspace;
    this.stack.clear();
    this.selectedId = '';
  }

  activeScheme(): Scheme | null {
    return this.workspace.activeScheme();
  }

  getSelectedId(): string {
    return this.selectedId;
  }

  selectedObject(): LayoutObject | null {
    const scheme: Scheme | null = this.activeScheme();
    if (scheme === null) {
      return null;
    }
    return scheme.findObject(this.selectedId);
  }

  select(id: string): boolean {
    const scheme: Scheme | null = this.activeScheme();
    if (scheme === null || scheme.findObject(id) === null) {
      return false;
    }
    this.selectedId = id;
    return true;
  }

  clearSelection(): void {
    this.selectedId = '';
  }

  private nextObjectId(): string {
    this.idCounter++;
    return 'obj_' + Date.now().toString() + '_' + this.idCounter.toString();
  }

  private touch(scheme: Scheme): void {
    scheme.updatedAt = Date.now();
  }

  private applySnapshot(workspace: Workspace): void {
    this.workspace = workspace;
    if (this.selectedId.length > 0) {
      const scheme: Scheme | null = this.workspace.activeScheme();
      if (scheme === null || scheme.findObject(this.selectedId) === null) {
        this.selectedId = '';
      }
    }
  }

  private commit(label: string, before: Workspace): void {
    const after: Workspace = this.workspace.clone();
    const command: SnapshotCommand = new SnapshotCommand(label, before, after,
      (workspace: Workspace): void => {
        this.applySnapshot(workspace);
      });
    this.stack.push(command);
  }

  undo(): boolean {
    const changed: boolean = this.stack.undo();
    this.applySelectionValidity();
    return changed;
  }

  redo(): boolean {
    const changed: boolean = this.stack.redo();
    this.applySelectionValidity();
    return changed;
  }

  private applySelectionValidity(): void {
    const scheme: Scheme | null = this.activeScheme();
    if (scheme === null || scheme.findObject(this.selectedId) === null) {
      this.selectedId = '';
    }
  }

  canUndo(): boolean {
    return this.stack.canUndo();
  }

  canRedo(): boolean {
    return this.stack.canRedo();
  }

  undoCount(): number {
    return this.stack.undoCount();
  }

  redoCount(): number {
    return this.stack.redoCount();
  }

  undoLabel(): string {
    return this.stack.undoLabel();
  }

  redoLabel(): string {
    return this.stack.redoLabel();
  }

  clearHistory(): void {
    this.stack.clear();
  }

  addObject(kind: ObjectKind): boolean {
    const scheme: Scheme | null = this.activeScheme();
    if (scheme === null) {
      return false;
    }
    const before: Workspace = this.workspace.clone();
    const spec = objectSpecOf(kind);
    const width: number = spec.defaultWidth;
    const height: number = spec.defaultHeight;
    const rawX: number = (CANVAS_WIDTH - width) / 2;
    const rawY: number = CANVAS_HEIGHT * 0.62 - height / 2;
    const x: number = snapToGrid(rawX, this.workspace.settings.gridSnap, GRID_SIZE);
    const y: number = snapToGrid(rawY, this.workspace.settings.gridSnap, GRID_SIZE);
    const pos = clampPosition(x, y, width, height, 0, CANVAS_WIDTH, CANVAS_HEIGHT);
    const object: LayoutObject = new LayoutObject(this.nextObjectId(), kind, spec.name,
      pos.x, pos.y, width, height, 0, true, scheme.nextZIndex(), spec.color);
    scheme.objects.push(object);
    this.touch(scheme);
    this.selectedId = object.id;
    this.commit('添加 ' + spec.name, before);
    return true;
  }

  moveObject(id: string, x: number, y: number): boolean {
    const scheme: Scheme | null = this.activeScheme();
    if (scheme === null) {
      return false;
    }
    const object: LayoutObject | null = scheme.findObject(id);
    if (object === null) {
      return false;
    }
    const before: Workspace = this.workspace.clone();
    const snappedX: number = snapToGrid(x, this.workspace.settings.gridSnap, GRID_SIZE);
    const snappedY: number = snapToGrid(y, this.workspace.settings.gridSnap, GRID_SIZE);
    const pos = clampPosition(snappedX, snappedY, object.width, object.height,
      object.rotation, CANVAS_WIDTH, CANVAS_HEIGHT);
    if (Math.abs(pos.x - object.x) < 0.01 && Math.abs(pos.y - object.y) < 0.01) {
      return true;
    }
    object.x = pos.x;
    object.y = pos.y;
    this.touch(scheme);
    this.commit('移动 ' + object.name, before);
    return true;
  }

  /** targetWidth 是手势结束时的实际宽度；按默认宽高比重新计算，并钳制 0.5×–2.0×。 */
  resizeObject(id: string, targetWidth: number): boolean {
    const scheme: Scheme | null = this.activeScheme();
    if (scheme === null) {
      return false;
    }
    const object: LayoutObject | null = scheme.findObject(id);
    if (object === null) {
      return false;
    }
    const spec = objectSpecOf(object.kind);
    const ratio: number = clampRatio(targetWidth / spec.defaultWidth, MIN_SCALE, MAX_SCALE);
    const width: number = spec.defaultWidth * ratio;
    const height: number = spec.defaultHeight * ratio;
    const before: Workspace = this.workspace.clone();
    object.width = width;
    object.height = height;
    const pos = clampPosition(object.x, object.y, width, height, object.rotation,
      CANVAS_WIDTH, CANVAS_HEIGHT);
    object.x = pos.x;
    object.y = pos.y;
    this.touch(scheme);
    this.commit('缩放 ' + object.name, before);
    return true;
  }

  rotateObjectBy(id: string, delta: number): boolean {
    const scheme: Scheme | null = this.activeScheme();
    if (scheme === null) {
      return false;
    }
    const object: LayoutObject | null = scheme.findObject(id);
    if (object === null) {
      return false;
    }
    const spec = objectSpecOf(object.kind);
    if (!spec.rotatable) {
      return false;
    }
    const before: Workspace = this.workspace.clone();
    const rotation: number = rotateBy(object.rotation, delta);
    const pos = clampPosition(object.x, object.y, object.width, object.height, rotation,
      CANVAS_WIDTH, CANVAS_HEIGHT);
    object.rotation = rotation;
    object.x = pos.x;
    object.y = pos.y;
    this.touch(scheme);
    this.commit('旋转 ' + object.name, before);
    return true;
  }

  rotateSelectedByStep(deltaStep: number): boolean {
    return this.rotateObjectBy(this.selectedId, deltaStep * ROTATION_STEP);
  }

  deleteObject(id: string): boolean {
    const scheme: Scheme | null = this.activeScheme();
    if (scheme === null) {
      return false;
    }
    const index: number = this.indexOfObject(scheme, id);
    if (index < 0) {
      return false;
    }
    const before: Workspace = this.workspace.clone();
    const removed: LayoutObject[] = scheme.objects.splice(index, 1);
    if (removed.length === 0) {
      return false;
    }
    scheme.normalizeZ();
    this.touch(scheme);
    if (this.selectedId === id) {
      this.selectedId = '';
    }
    this.commit('删除 ' + removed[0].name, before);
    return true;
  }

  private indexOfObject(scheme: Scheme, id: string): number {
    for (let i = 0; i < scheme.objects.length; i++) {
      if (scheme.objects[i].id === id) {
        return i;
      }
    }
    return -1;
  }

  moveLayer(id: string, action: LayerAction): boolean {
    const scheme: Scheme | null = this.activeScheme();
    if (scheme === null) {
      return false;
    }
    scheme.objects = scheme.orderedObjects();
    const index: number = this.indexOfObject(scheme, id);
    if (index < 0) {
      return false;
    }
    const length: number = scheme.objects.length;
    let finalIndex: number = index;
    if (action === LayerAction.UP) {
      finalIndex = Math.min(index + 1, length - 1);
    } else if (action === LayerAction.DOWN) {
      finalIndex = Math.max(index - 1, 0);
    } else if (action === LayerAction.TOP) {
      finalIndex = length - 1;
    } else {
      finalIndex = 0;
    }
    if (finalIndex === index) {
      return false;
    }
    const before: Workspace = this.workspace.clone();
    const moving: LayoutObject[] = scheme.objects.splice(index, 1);
    if (moving.length === 0) {
      return false;
    }
    scheme.objects.splice(finalIndex, 0, moving[0]);
    scheme.normalizeZ();
    this.touch(scheme);
    this.commit('图层调整 ' + moving[0].name, before);
    return true;
  }

  toggleVisibility(id: string): boolean {
    const scheme: Scheme | null = this.activeScheme();
    if (scheme === null) {
      return false;
    }
    const object: LayoutObject | null = scheme.findObject(id);
    if (object === null) {
      return false;
    }
    const before: Workspace = this.workspace.clone();
    object.visible = !object.visible;
    this.touch(scheme);
    this.commit((object.visible ? '显示 ' : '隐藏 ') + object.name, before);
    return true;
  }

  renameScheme(id: string, name: string): OperationResult {
    const scheme: Scheme | null = this.workspace.findScheme(id);
    if (scheme === null) {
      return { ok: false, code: OpCode.NOT_FOUND, message: '方案不存在' };
    }
    const trimmed: string = name.trim();
    if (trimmed.length === 0) {
      return { ok: false, code: OpCode.INVALID_NAME, message: '方案名不能为空' };
    }
    if (trimmed.length > 16) {
      return { ok: false, code: OpCode.INVALID_NAME, message: '方案名最多 16 个字' };
    }
    scheme.name = trimmed;
    scheme.updatedAt = Date.now();
    return { ok: true, code: OpCode.OK, message: '已重命名为「' + trimmed + '」' };
  }

  createScheme(baseMap: BaseMapKind, name: string): OperationResult {
    if (this.workspace.schemes.length >= MAX_SCHEMES) {
      return { ok: false, code: OpCode.LIMIT_REACHED, message: '最多保留 3 份方案，请先删除一份' };
    }
    const trimmed: string = name.trim();
    if (trimmed.length === 0) {
      return { ok: false, code: OpCode.INVALID_NAME, message: '请给方案起一个名字' };
    }
    if (trimmed.length > 16) {
      return { ok: false, code: OpCode.INVALID_NAME, message: '方案名最多 16 个字' };
    }
    const now: number = Date.now();
    const id: string = 'scheme_' + now.toString() + '_' + this.workspace.schemes.length.toString();
    const scheme: Scheme = new Scheme(id, trimmed, baseMap, [], now, now);
    this.workspace.schemes.push(scheme);
    this.workspace.activeSchemeId = id;
    this.selectedId = '';
    this.stack.clear();
    return { ok: true, code: OpCode.OK, message: '已新建方案「' + trimmed + '」' };
  }

  duplicateScheme(id: string): OperationResult {
    if (this.workspace.schemes.length >= MAX_SCHEMES) {
      return { ok: false, code: OpCode.LIMIT_REACHED, message: '最多保留 3 份方案，无法复制' };
    }
    const source: Scheme | null = this.workspace.findScheme(id);
    if (source === null) {
      return { ok: false, code: OpCode.NOT_FOUND, message: '要复制的方案不存在' };
    }
    const now: number = Date.now();
    const copy: Scheme = source.clone();
    copy.id = 'scheme_' + now.toString() + '_copy';
    copy.name = source.name + ' 副本';
    copy.createdAt = now;
    copy.updatedAt = now;
    for (let i = 0; i < copy.objects.length; i++) {
      copy.objects[i].id = 'obj_copy_' + now.toString() + '_' + i.toString();
      copy.objects[i].zIndex = i;
    }
    this.workspace.schemes.push(copy);
    this.workspace.activeSchemeId = copy.id;
    this.selectedId = '';
    this.stack.clear();
    return { ok: true, code: OpCode.OK, message: '已复制为「' + copy.name + '」' };
  }

  deleteScheme(id: string): OperationResult {
    if (this.workspace.schemes.length <= 1) {
      return { ok: false, code: OpCode.LAST_SCHEME, message: '至少保留一份方案' };
    }
    const index: number = this.schemeIndex(id);
    if (index < 0) {
      return { ok: false, code: OpCode.NOT_FOUND, message: '方案不存在' };
    }
    this.workspace.schemes.splice(index, 1);
    if (this.workspace.activeSchemeId === id) {
      this.workspace.activeSchemeId = this.workspace.schemes[0].id;
    }
    this.selectedId = '';
    this.stack.clear();
    return { ok: true, code: OpCode.OK, message: '方案已删除' };
  }

  switchScheme(id: string): boolean {
    if (this.workspace.findScheme(id) === null) {
      return false;
    }
    this.workspace.activeSchemeId = id;
    this.selectedId = '';
    this.stack.clear();
    return true;
  }

  private schemeIndex(id: string): number {
    for (let i = 0; i < this.workspace.schemes.length; i++) {
      if (this.workspace.schemes[i].id === id) {
        return i;
      }
    }
    return -1;
  }

  setGridSnap(enabled: boolean): void {
    this.workspace.settings.gridSnap = enabled;
  }

  setShowGrid(enabled: boolean): void {
    this.workspace.settings.showGrid = enabled;
  }

  setDefaultBaseMap(kind: BaseMapKind): void {
    this.workspace.settings.defaultBaseMap = kind;
  }

  updateSettings(settings: AppSettings): void {
    this.workspace.settings = settings;
  }

  applyDefaultBaseMap(): OperationResult {
    const scheme: Scheme | null = this.activeScheme();
    if (scheme === null) {
      return { ok: false, code: OpCode.NOT_FOUND, message: '当前没有方案' };
    }
    scheme.baseMap = this.workspace.settings.defaultBaseMap;
    scheme.updatedAt = Date.now();
    return { ok: true, code: OpCode.OK, message: '已套用默认底图' };
  }

  overlapCount(): number {
    const scheme: Scheme | null = this.activeScheme();
    if (scheme === null) {
      return 0;
    }
    return findOverlaps(scheme.objects).length;
  }

  resetToDemo(workspace: Workspace): void {
    this.workspace = workspace;
    this.stack.clear();
    this.selectedId = '';
  }
}
