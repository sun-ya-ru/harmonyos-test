import router from '@ohos.router';
import { promptAction } from '@kit.ArkUI';
import { common } from '@kit.AbilityKit';
import { AppContext } from '../viewmodel/AppContext';
import { EditorViewModel } from '../viewmodel/EditorViewModel';
import { Workspace } from '../model/Workspace';
import { Scheme } from '../model/Scheme';
import { LayoutObject } from '../model/LayoutObject';
import {
  BaseMapKind, LayerAction, MAX_UNDO_STEPS, ObjectKind, categoryColor, categoryName,
  baseMapName, objectSpecOf
} from '../model/Types';
import { createDemoWorkspace } from '../repository/DemoSeed';
import { TopBar } from '../components/TopBar';
import { CanvasBoard } from '../components/CanvasBoard';
import { ObjectChip } from '../components/ObjectChip';

/**
 * 编辑器页：画布 + 顶部工具条 + 底部物件库/属性面板。
 * 所有编辑动作都走 EditorViewModel，页面只做同步刷新与提示。
 */
@Entry
@Component
struct EditorPage {
  @State ready: boolean = true;
  @State workspace: Workspace = AppContext.getInstance().getWorkspace().clone();
  @State scheme: Scheme = new Scheme('', '', BaseMapKind.DORM_4, [], 0, 0);
  @State selectedId: string = '';
  @State undoCount: number = 0;
  @State redoCount: number = 0;
  @State panelTab: number = 0;
  @State saving: boolean = false;
  private vm: EditorViewModel = AppContext.getInstance().getEditor();
  private kinds: ObjectKind[] = [
    ObjectKind.BED, ObjectKind.DESK, ObjectKind.WARDROBE, ObjectKind.LAMP,
    ObjectKind.PLANT, ObjectKind.RUG, ObjectKind.SHELF, ObjectKind.CHAIR
  ];

  aboutToAppear(): void {
    this.vm = AppContext.getInstance().getEditor();
    this.syncFromVm();
    this.autoSelectTop();
    this.refreshFromStorage();
  }

  private autoSelectTop(): void {
    if (this.vm.getSelectedId().length > 0) {
      return;
    }
    const active: Scheme | null = this.vm.activeScheme();
    if (active !== null && active.objects.length > 0) {
      const ordered: LayoutObject[] = active.orderedObjects();
      this.vm.select(ordered[ordered.length - 1].id);
      this.syncFromVm();
    }
  }

  onPageShow(): void {
    if (this.ready) {
      this.syncFromVm();
    }
  }

  private async refreshFromStorage(): Promise<void> {
    try {
      const context = getContext(this) as common.UIAbilityContext;
      await AppContext.getInstance().ensure(context);
      this.vm = AppContext.getInstance().getEditor();
    } catch (error) {
      this.vm = new EditorViewModel(createDemoWorkspace());
    }
    this.syncFromVm();
    this.autoSelectTop();
  }

  private syncFromVm(): void {
    this.workspace = this.vm.getWorkspace().clone();
    const active: Scheme | null = this.workspace.activeScheme();
    if (active !== null) {
      this.scheme = active;
    }
    this.selectedId = this.vm.getSelectedId();
    this.undoCount = this.vm.undoCount();
    this.redoCount = this.vm.redoCount();
  }

  private currentObject(): LayoutObject | null {
    return this.scheme.findObject(this.selectedId);
  }

  private async persist(showToast: boolean): Promise<void> {
    this.saving = true;
    const ok: boolean = await AppContext.getInstance().persist();
    this.saving = false;
    if (showToast) {
      promptAction.showToast({
        message: ok ? '已保存到本机 Preferences' : '保存失败：当前为内存模式',
        duration: 1800
      });
    }
  }

  private handleSelect(id: string): void {
    if (id.length === 0) {
      this.vm.clearSelection();
      this.panelTab = 0;
    } else {
      this.vm.select(id);
      this.panelTab = 1;
    }
    this.syncFromVm();
  }

  private addObject(kind: ObjectKind): void {
    if (this.vm.addObject(kind)) {
      this.syncFromVm();
      this.panelTab = 1;
      promptAction.showToast({
        message: '已添加「' + objectSpecOf(kind).name + '」，可拖动/双指缩放',
        duration: 1500
      });
      this.persist(false);
    }
  }

  private handleMove(id: string, x: number, y: number): void {
    if (this.vm.moveObject(id, x, y)) {
      this.syncFromVm();
      this.persist(false);
    }
  }

  private handleScale(id: string, width: number): void {
    if (this.vm.resizeObject(id, width)) {
      this.syncFromVm();
      promptAction.showToast({ message: '缩放已限制在 0.5×–2.0×', duration: 1200 });
      this.persist(false);
    }
  }

  private undo(): void {
    if (!this.vm.canUndo()) {
      promptAction.showToast({ message: '没有可撤销的操作', duration: 1200 });
      return;
    }
    const label: string = this.vm.undoLabel();
    this.vm.undo();
    this.syncFromVm();
    promptAction.showToast({ message: '已撤销：' + label, duration: 1400 });
    this.persist(false);
  }

  private redo(): void {
    if (!this.vm.canRedo()) {
      promptAction.showToast({ message: '没有可重做的操作', duration: 1200 });
      return;
    }
    const label: string = this.vm.redoLabel();
    this.vm.redo();
    this.syncFromVm();
    promptAction.showToast({ message: '已重做：' + label, duration: 1400 });
    this.persist(false);
  }

  private rotateSelected(delta: number): void {
    const object: LayoutObject | null = this.currentObject();
    if (object === null) {
      return;
    }
    if (this.vm.rotateObjectBy(object.id, delta)) {
      this.syncFromVm();
      this.persist(false);
    } else {
      promptAction.showToast({ message: '地毯不支持旋转', duration: 1200 });
    }
  }

  private moveSelectedLayer(action: LayerAction): void {
    const object: LayoutObject | null = this.currentObject();
    if (object === null) {
      return;
    }
    if (this.vm.moveLayer(object.id, action)) {
      this.syncFromVm();
      this.persist(false);
    } else {
      promptAction.showToast({ message: '已经到图层边界', duration: 1200 });
    }
  }

  private confirmDelete(): void {
    const object: LayoutObject | null = this.currentObject();
    if (object === null) {
      return;
    }
    AlertDialog.show({
      title: '删除物件',
      message: '确定删除「' + object.name + '」？此操作可以撤销。',
      primaryButton: {
        value: '取消',
        action: () => {
        }
      },
      secondaryButton: {
        value: '删除',
        fontColor: '#B94A3E',
        action: () => {
          this.vm.deleteObject(object.id);
          this.syncFromVm();
          this.panelTab = 0;
          this.persist(false);
        }
      }
    });
  }

  private checkOverlaps(): void {
    const count: number = this.vm.overlapCount();
    promptAction.showToast({
      message: count === 0 ? '布局体检通过：没有家具重叠' : '发现 ' + count.toString() + ' 处家具重叠，请调整',
      duration: 1800
    });
  }

  private toggleGrid(): void {
    this.vm.setShowGrid(!this.workspace.settings.showGrid);
    this.syncFromVm();
    promptAction.showToast({
      message: this.workspace.settings.showGrid ? '网格已显示' : '网格已隐藏',
      duration: 1200
    });
    this.persist(false);
  }

  @Builder
  toolButton(symbol: string, label: string, enabled: boolean, active: boolean, action: () => void) {
    Column({ space: 2 }) {
      Text(symbol)
        .fontSize(16)
        .fontColor(enabled ? (active ? '#C4653A' : '#2B2A28') : '#C4BBB0')
      Text(label)
        .fontSize(9)
        .fontColor(enabled ? (active ? '#C4653A' : '#6F675D') : '#C4BBB0')
        .maxLines(1)
    }
    .layoutWeight(1)
    .height(52)
    .justifyContent(FlexAlign.Center)
    .backgroundColor(active ? '#F8E7DD' : '#FFFFFF')
    .borderRadius(11)
    .enabled(enabled)
    .onClick(() => {
      action();
    })
  }

  @Builder
  panelTabButton(label: string, index: number) {
    Column({ space: 4 }) {
      Text(label)
        .fontSize(12)
        .fontWeight(this.panelTab === index ? FontWeight.Bold : FontWeight.Medium)
        .fontColor(this.panelTab === index ? '#2B2A28' : '#A79E93')
      Row()
        .width(this.panelTab === index ? 22 : 0)
        .height(2)
        .borderRadius(1)
        .backgroundColor('#C4653A')
    }
    .height(34)
    .padding({ left: 4, right: 4 })
    .justifyContent(FlexAlign.Center)
    .onClick(() => {
      this.panelTab = index;
    })
  }

  @Builder
  objectLibrary() {
    Grid() {
      ForEach(this.kinds, (kind: ObjectKind) => {
        GridItem() {
          ObjectChip({
            kind: kind,
            name: objectSpecOf(kind).name,
            color: objectSpecOf(kind).color,
            category: objectSpecOf(kind).category,
            onPick: (picked: ObjectKind) => {
              this.addObject(picked);
            }
          })
        }
      }, (kind: ObjectKind) => kind.toString())
    }
    .columnsTemplate('1fr 1fr 1fr 1fr')
    .columnsGap(6)
    .rowsGap(6)
    .height(94)
    .padding({ left: 16, right: 16 })
  }

  @Builder
  statBox(label: string, value: string) {
    Column({ space: 2 }) {
      Text(label)
        .fontSize(9)
        .fontColor('#A79E93')
      Text(value)
        .fontSize(11)
        .fontWeight(FontWeight.Medium)
        .fontColor('#2B2A28')
        .maxLines(1)
    }
    .alignItems(HorizontalAlign.Start)
    .padding({ left: 8, right: 8, top: 5, bottom: 5 })
    .backgroundColor('#F8F4EE')
    .borderRadius(8)
  }

  @Builder
  propertyPanel() {
    if (this.currentObject() === null) {
      Column({ space: 6 }) {
        Text('尚未选中物件')
          .fontSize(13)
          .fontWeight(FontWeight.Medium)
          .fontColor('#5E574F')
        Text('点一下画布上的物件，这里会出现尺寸、旋转与图层操作')
          .fontSize(10)
          .fontColor('#A79E93')
          .textAlign(TextAlign.Center)
      }
      .width('100%')
      .height(104)
      .justifyContent(FlexAlign.Center)
      .onClick(() => {
        this.panelTab = 0;
      })
    } else {
      Column({ space: 7 }) {
        Row({ space: 6 }) {
          Circle({ width: 8, height: 8 }).fill(this.currentObject()!.color)
          Text(this.currentObject()!.name)
            .fontSize(14)
            .fontWeight(FontWeight.Bold)
            .fontColor('#2B2A28')
          Text(categoryName(this.currentObject()!.category()))
            .fontSize(9)
            .fontColor(categoryColor(this.currentObject()!.category()))
            .padding({ left: 5, right: 5, top: 2, bottom: 2 })
            .backgroundColor('#F5EEE6')
            .borderRadius(5)
          Blank()
          Text('上移')
            .fontSize(9)
            .fontColor('#5E574F')
            .width(44)
            .height(44)
            .textAlign(TextAlign.Center)
            .backgroundColor('#F8F4EE')
            .borderRadius(7)
            .onClick(() => {
              this.moveSelectedLayer(LayerAction.UP);
            })
          Text('下移')
            .fontSize(9)
            .fontColor('#5E574F')
            .width(44)
            .height(44)
            .textAlign(TextAlign.Center)
            .backgroundColor('#F8F4EE')
            .borderRadius(7)
            .onClick(() => {
              this.moveSelectedLayer(LayerAction.DOWN);
            })
          Text('删除')
            .fontSize(9)
            .fontWeight(FontWeight.Medium)
            .fontColor('#B94A3E')
            .width(48)
            .height(44)
            .textAlign(TextAlign.Center)
            .backgroundColor('#FBEDEA')
            .borderRadius(7)
            .onClick(() => {
              this.confirmDelete();
            })
        }
        .width('100%')
        .height(44)

        Row({ space: 6 }) {
          this.statBox('位置', Math.round(this.currentObject()!.x).toString() + ', ' +
            Math.round(this.currentObject()!.y).toString())
          this.statBox('尺寸', Math.round(this.currentObject()!.width).toString() + ' × ' +
            Math.round(this.currentObject()!.height).toString())
          this.statBox('旋转', Math.round(this.currentObject()!.rotation).toString() + '°')
          Blank()
          Text('−15°')
            .fontSize(10)
            .fontColor('#5E574F')
            .width(50)
            .height(44)
            .textAlign(TextAlign.Center)
            .backgroundColor('#F8F4EE')
            .borderRadius(9)
            .onClick(() => {
              this.rotateSelected(-15);
            })
          Text('+15°')
            .fontSize(10)
            .fontWeight(FontWeight.Medium)
            .fontColor('#FFFFFF')
            .width(50)
            .height(44)
            .textAlign(TextAlign.Center)
            .backgroundColor('#C4653A')
            .borderRadius(9)
            .onClick(() => {
              this.rotateSelected(15);
            })
        }
        .width('100%')
      }
      .width('100%')
      .padding({ left: 16, right: 16, top: 3 })
    }
  }

  build() {
    if (!this.ready) {
      Column({ space: 10 }) {
        Text('方寸')
          .fontSize(26)
          .fontWeight(FontWeight.Bold)
          .fontColor('#2B2A28')
        Text('正在恢复画布…')
          .fontSize(11)
          .fontColor('#8C857B')
      }
      .width('100%')
      .height('100%')
      .justifyContent(FlexAlign.Center)
      .backgroundColor('#F7F4EF')
    } else {
      Column() {
        TopBar({
          title: this.scheme.name,
          subtitle: baseMapName(this.scheme.baseMap) + ' · 可撤销 ' + this.undoCount.toString() +
            ' 步 / 可重做 ' + this.redoCount.toString() + ' 步',
          showBack: true,
          actionText: this.saving ? '保存中' : '保存',
          onBack: () => {
            router.back({ url: 'pages/Index' });
          },
          onAction: () => {
            this.persist(true);
          }
        })

        Row({ space: 4 }) {
          this.toolButton('↺', '撤销 ' + this.undoCount.toString(), this.undoCount > 0, false, () => {
            this.undo();
          })
          this.toolButton('↻', '重做 ' + this.redoCount.toString(), this.redoCount > 0, false, () => {
            this.redo();
          })
          this.toolButton('▦', '网格 ' + (this.workspace.settings.showGrid ? '开' : '关'), true,
            this.workspace.settings.showGrid, () => {
              this.toggleGrid();
            })
          this.toolButton('▤', '图层', true, false, () => {
            router.pushUrl({ url: 'pages/LayersPage' });
          })
          this.toolButton('◎', '体检', true, false, () => {
            this.checkOverlaps();
          })
        }
        .width('100%')
        .height(58)
        .padding({ left: 16, right: 16 })
        .zIndex(2)

        CanvasBoard({
          scheme: this.scheme,
          selectedId: this.selectedId,
          showGrid: this.workspace.settings.showGrid,
          onSelect: (id: string) => {
            this.handleSelect(id);
          },
          onMoveCommit: (id: string, x: number, y: number) => {
            this.handleMove(id, x, y);
          },
          onScaleCommit: (id: string, width: number) => {
            this.handleScale(id, width);
          }
        })
          .layoutWeight(1)
          .clip(true)

        Column() {
          Row() {
            this.panelTabButton('物件库', 0)
            this.panelTabButton('属性', 1)
            Blank()
            Text('拖动移动 · 双指缩放 · 最多 ' + MAX_UNDO_STEPS.toString() + ' 步撤销')
              .fontSize(8)
              .fontColor('#B0A79B')
          }
          .width('100%')
          .height(34)
          .padding({ left: 16, right: 16 })

          if (this.panelTab === 0) {
            this.objectLibrary()
          } else {
            this.propertyPanel()
          }
        }
        .width('100%')
        .height(146)
        .backgroundColor('#FFFFFF')
        .borderRadius({ topLeft: 20, topRight: 20 })
        .shadow({ radius: 16, color: '#14000000', offsetY: -4 })
      }
      .width('100%')
      .height('100%')
      .padding({ top: 8 })
      .backgroundColor('#F7F4EF')
      .focusable(true)
      .defaultFocus(true)
      .onKeyEvent((event: KeyEvent) => {
        if (event.type !== KeyType.Down) {
          return;
        }
        if (event.keyCode === 2042 && event.metaKey !== 0) {
          event.stopPropagation();
          if ((event.metaKey & 2) !== 0) {
            this.redo();
          } else {
            this.undo();
          }
        } else if (event.keyCode === 2041 && event.metaKey !== 0) {
          event.stopPropagation();
          this.redo();
        } else if ((event.keyCode === 2055 || event.keyCode === 2071) && event.metaKey === 0) {
          event.stopPropagation();
          this.confirmDelete();
        }
      })
    }
  }
}
