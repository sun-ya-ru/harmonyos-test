import router from '@ohos.router';
import { promptAction } from '@kit.ArkUI';
import { common } from '@kit.AbilityKit';
import { AppContext } from '../viewmodel/AppContext';
import { EditorViewModel } from '../viewmodel/EditorViewModel';
import { Workspace } from '../model/Workspace';
import { Scheme } from '../model/Scheme';
import { LayoutObject } from '../model/LayoutObject';
import { BaseMapKind, LayerAction, baseMapName } from '../model/Types';
import { createDemoWorkspace } from '../repository/DemoSeed';
import { TopBar } from '../components/TopBar';
import { SchemeThumb } from '../components/SchemeThumb';
import { LayerRow } from '../components/LayerRow';

/**
 * 图层管理页：顶层在上，整行点选与画布选中双向联动。
 */
@Entry
@Component
struct LayersPage {
  @State ready: boolean = true;
  @State workspace: Workspace = AppContext.getInstance().getWorkspace().clone();
  @State scheme: Scheme = new Scheme('', '', BaseMapKind.DORM_4, [], 0, 0);
  @State selectedId: string = '';
  private vm: EditorViewModel = AppContext.getInstance().getEditor();

  aboutToAppear(): void {
    this.vm = AppContext.getInstance().getEditor();
    this.sync();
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
      this.sync();
    }
  }

  onPageShow(): void {
    if (this.ready) {
      this.sync();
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
    this.sync();
    this.autoSelectTop();
  }

  private sync(): void {
    this.workspace = this.vm.getWorkspace().clone();
    const active: Scheme | null = this.workspace.activeScheme();
    if (active !== null) {
      this.scheme = active;
    }
    this.selectedId = this.vm.getSelectedId();
  }

  private layeredObjects(): LayoutObject[] {
    const ordered: LayoutObject[] = this.scheme.orderedObjects();
    ordered.reverse();
    return ordered;
  }

  private orderLabel(index: number): string {
    const value: number = index + 1;
    return value < 10 ? '0' + value.toString() : value.toString();
  }

  private async persist(): Promise<void> {
    await AppContext.getInstance().persist();
  }

  private selectObject(id: string): void {
    this.vm.select(id);
    this.sync();
    promptAction.showToast({ message: '已选中图层，返回编辑器即可看到橙色选中框', duration: 1500 });
  }

  private moveObject(id: string, action: LayerAction): void {
    if (this.vm.moveLayer(id, action)) {
      this.sync();
      this.persist();
    } else {
      promptAction.showToast({ message: '已经到图层边界', duration: 1000 });
    }
  }

  private toggleVisible(id: string): void {
    this.vm.toggleVisibility(id);
    this.sync();
    this.persist();
  }

  build() {
    if (!this.ready) {
      Column() {
        Text('正在读取图层…')
          .fontSize(12)
          .fontColor('#8C857B')
      }
      .width('100%')
      .height('100%')
      .justifyContent(FlexAlign.Center)
      .backgroundColor('#F7F4EF')
    } else {
      Column() {
        TopBar({
          title: '图层管理',
          subtitle: '当前方案 · ' + this.scheme.objects.length.toString() + ' 件物件（顶层在上）',
          showBack: true,
          onBack: () => {
            router.back({ url: 'pages/EditorPage' });
          }
        })

        // 方案速览
        Row({ space: 12 }) {
          SchemeThumb({
            scheme: this.scheme,
            thumbWidth: 76,
            thumbHeight: 134,
            highlightId: this.selectedId
          })
          Column({ space: 5 }) {
            Text('当前画布')
              .fontSize(9)
              .fontColor('#C4653A')
              .letterSpacing(1)
            Text(this.scheme.name)
              .fontSize(17)
              .fontWeight(FontWeight.Bold)
              .fontColor('#2B2A28')
              .maxLines(1)
              .textOverflow({ overflow: TextOverflow.Ellipsis })
            Text(baseMapName(this.scheme.baseMap) + ' · 360 × 640 逻辑格')
              .fontSize(10)
              .fontColor('#6F675D')
            Blank()
            Row({ space: 6 }) {
              Text(this.scheme.objects.length.toString())
                .fontSize(18)
                .fontWeight(FontWeight.Bold)
                .fontColor('#2B2A28')
              Text('件物件 / ' + this.scheme.visibleCount().toString() + ' 件可见')
                .fontSize(9)
                .fontColor('#8C857B')
            }
            Text(this.selectedId.length > 0 ? '当前选中：' +
              (this.scheme.findObject(this.selectedId) !== null ?
                this.scheme.findObject(this.selectedId)!.name : '无') : '点选任意图层可同步选中')
              .fontSize(9)
              .fontColor('#C4653A')
              .maxLines(1)
          }
          .alignItems(HorizontalAlign.Start)
          .layoutWeight(1)
          .height(134)
        }
        .width('100%')
        .padding({ left: 16, right: 16, top: 6, bottom: 10 })
        .backgroundColor('#F7F4EF')

        Row() {
          Text('图层顺序')
            .fontSize(15)
            .fontWeight(FontWeight.Bold)
            .fontColor('#2B2A28')
          Text('  从上到下')
            .fontSize(9)
            .fontColor('#A79E93')
          Blank()
          Text('可见性 ◉ / ○')
            .fontSize(9)
            .fontColor('#A79E93')
        }
        .width('100%')
        .padding({ left: 16, right: 16 })
        .margin({ bottom: 8 })

        Scroll() {
          Column({ space: 8 }) {
            ForEach(this.layeredObjects(), (object: LayoutObject, index: number) => {
              LayerRow({
                orderLabel: this.orderLabel(index),
                name: object.name,
                color: object.color,
                category: object.category(),
                visible: object.visible,
                selected: object.id === this.selectedId,
                isTop: index === 0,
                isBottom: index === this.scheme.objects.length - 1,
                onSelect: () => {
                  this.selectObject(object.id);
                },
                onToggleVisible: () => {
                  this.toggleVisible(object.id);
                },
                onMoveUp: () => {
                  this.moveObject(object.id, LayerAction.UP);
                },
                onMoveDown: () => {
                  this.moveObject(object.id, LayerAction.DOWN);
                },
                onMoveTop: () => {
                  this.moveObject(object.id, LayerAction.TOP);
                },
                onMoveBottom: () => {
                  this.moveObject(object.id, LayerAction.BOTTOM);
                }
              })
            }, (object: LayoutObject) => object.id + '_' + object.zIndex.toString() + '_' +
              object.visible.toString() + '_' + (object.id === this.selectedId ? '1' : '0'))
          }
          .width('100%')
          .padding({ left: 16, right: 16, bottom: 12 })
        }
        .layoutWeight(1)
        .scrollBar(BarState.Off)

        Row({ space: 10 }) {
          Text('图层操作会立即写入当前方案')
            .fontSize(9)
            .fontColor('#A79E93')
            .layoutWeight(1)
          Button('完成', { type: ButtonType.Normal })
            .fontSize(13)
            .fontWeight(FontWeight.Medium)
            .fontColor('#FFFFFF')
            .height(44)
            .width(104)
            .backgroundColor('#2B2A28')
            .borderRadius(13)
            .onClick(() => {
              this.persist();
              router.back({ url: 'pages/EditorPage' });
            })
        }
        .width('100%')
        .height(64)
        .padding({ left: 16, right: 16 })
        .backgroundColor('#FFFDF9')
        .border({ width: { top: 1 }, color: '#ECE4D8' })
      }
      .width('100%')
      .height('100%')
      .padding({ top: 8 })
      .backgroundColor('#F7F4EF')
    }
  }
}
