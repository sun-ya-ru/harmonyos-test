import { LayoutObject } from '../model/LayoutObject';
import { Scheme } from '../model/Scheme';
import { BaseMapDef, ZoneDef, ZoneKind, baseMapOf } from '../model/BaseMaps';
import { BaseMapKind, CANVAS_HEIGHT, CANVAS_WIDTH } from '../model/Types';

const MAP_SCALE: number = 0.8;

function zoneFill(kind: ZoneKind): string {
  if (kind === ZoneKind.STAGE) {
    return '#E7EEF1';
  }
  if (kind === ZoneKind.DOOR || kind === ZoneKind.WINDOW) {
    return '#F3E7DB';
  }
  return '#EFE9DF';
}

function zoneLine(kind: ZoneKind): string {
  if (kind === ZoneKind.STAGE) {
    return '#9BB2BD';
  }
  if (kind === ZoneKind.DOOR || kind === ZoneKind.WINDOW) {
    return '#C4926B';
  }
  return '#CFC4B5';
}

/**
 * 画布上的单个物件。手势在组件内部做“预览”，松手才提交给 ViewModel，
 * 因此拖动时视觉实时跟随，而撤销栈一次手势只记一步。
 */
@Component
struct CanvasObjectView {
  @Prop objectId: string = '';
  @Prop name: string = '';
  @Prop color: string = '#A9714B';
  @Prop shape: number = 1;
  @Prop x: number = 0;
  @Prop y: number = 0;
  @Prop objectWidth: number = 40;
  @Prop objectHeight: number = 40;
  @Prop rotation: number = 0;
  @Prop selected: boolean = false;
  @Prop boardScale: number = MAP_SCALE;
  onSelect: (id: string) => void = () => {};
  onMoveCommit: (id: string, x: number, y: number) => void = () => {};
  onScaleCommit: (id: string, width: number) => void = () => {};

  @State dragX: number = 0;
  @State dragY: number = 0;
  @State pinchFactor: number = 1;
  @State pinchBaseWidth: number = 0;

  private visualWidth(): number {
    return this.objectWidth * this.boardScale * this.pinchFactor;
  }

  private visualHeight(): number {
    return this.objectHeight * this.boardScale * this.pinchFactor;
  }

  private hitWidth(): number {
    const value: number = this.visualWidth();
    return value < 44 ? 44 : value;
  }

  private hitHeight(): number {
    const value: number = this.visualHeight();
    return value < 44 ? 44 : value;
  }

  private radius(): number {
    if (this.shape === 2) {
      return 999;
    }
    if (this.shape === 0) {
      return 3;
    }
    return 9;
  }

  private label(): string {
    const width: number = this.visualWidth();
    if (width < 34) {
      return this.name.substring(0, 1);
    }
    if (width < 52) {
      return this.name.substring(0, 2);
    }
    return this.name;
  }

  build() {
    Stack() {
      Stack({ alignContent: Alignment.TopStart }) {
        Text(this.label())
          .fontSize(this.visualWidth() < 40 ? 8 : 10)
          .fontWeight(FontWeight.Medium)
          .fontColor('#FFFFFF')
          .maxLines(2)
          .textAlign(TextAlign.Center)
          .width('100%')
          .height('100%')
          .padding(3)

        if (this.selected) {
          Row().width(8).height(8).backgroundColor('#FFFFFF')
            .border({ width: 2, color: '#C4653A' }).borderRadius(4)
            .position({ x: -4, y: -4 })
          Row().width(8).height(8).backgroundColor('#FFFFFF')
            .border({ width: 2, color: '#C4653A' }).borderRadius(4)
            .position({ x: this.visualWidth() - 4, y: -4 })
          Row().width(8).height(8).backgroundColor('#FFFFFF')
            .border({ width: 2, color: '#C4653A' }).borderRadius(4)
            .position({ x: -4, y: this.visualHeight() - 4 })
          Row().width(8).height(8).backgroundColor('#FFFFFF')
            .border({ width: 2, color: '#C4653A' }).borderRadius(4)
            .position({ x: this.visualWidth() - 4, y: this.visualHeight() - 4 })
        }
      }
      .width(this.visualWidth())
      .height(this.visualHeight())
      .backgroundColor(this.color)
      .borderRadius(this.radius())
      .border({ width: this.selected ? 2 : 0, color: '#C4653A' })
      .rotate({ angle: this.rotation })
      .shadow({ radius: 5, color: '#1A000000', offsetY: 2 })
    }
    .width(this.hitWidth())
    .height(this.hitHeight())
    .position({
      x: this.x * this.boardScale + this.dragX - (this.hitWidth() - this.visualWidth()) / 2,
      y: this.y * this.boardScale + this.dragY - (this.hitHeight() - this.visualHeight()) / 2
    })
    .gesture(
      GestureGroup(GestureMode.Parallel,
        PanGesture({ fingers: 1, distance: 1 })
          .onActionStart(() => {
            this.dragX = 0;
            this.dragY = 0;
          })
          .onActionUpdate((event: GestureEvent) => {
            this.dragX = event.offsetX;
            this.dragY = event.offsetY;
          })
          .onActionEnd(() => {
            const targetX: number = this.x + this.dragX / this.boardScale;
            const targetY: number = this.y + this.dragY / this.boardScale;
            this.dragX = 0;
            this.dragY = 0;
            this.onMoveCommit(this.objectId, targetX, targetY);
          })
          .onActionCancel(() => {
            this.dragX = 0;
            this.dragY = 0;
          }),
        PinchGesture({ fingers: 2 })
          .onActionStart(() => {
            this.pinchBaseWidth = this.objectWidth;
            this.pinchFactor = 1;
          })
          .onActionUpdate((event: GestureEvent) => {
            if (event.scale > 0) {
              this.pinchFactor = event.scale;
            }
          })
          .onActionEnd(() => {
            const targetWidth: number = this.pinchBaseWidth * this.pinchFactor;
            this.pinchFactor = 1;
            this.onScaleCommit(this.objectId, targetWidth);
          })
          .onActionCancel(() => {
            this.pinchFactor = 1;
          })
      )
    )
    .onClick(() => {
      this.onSelect(this.objectId);
    })
  }
}

/**
 * 画布：底图（墙面、门窗、固定区、网格）+ 按 zIndex 绘制的物件 + 选中框。
 * 采用绝对定位 + 统一缩放，保证逻辑坐标与截图分辨率解耦。
 */
@Component
export struct CanvasBoard {
  @Prop scheme: Scheme = new Scheme('', '', BaseMapKind.DORM_4, [], 0, 0);
  @Prop selectedId: string = '';
  @Prop showGrid: boolean = true;
  onSelect: (id: string) => void = () => {};
  onMoveCommit: (id: string, x: number, y: number) => void = () => {};
  onScaleCommit: (id: string, width: number) => void = () => {};

  @State gridVertical: number[] = [];
  @State gridHorizontal: number[] = [];

  aboutToAppear(): void {
    const vertical: number[] = [];
    for (let x = 10; x < CANVAS_WIDTH; x += 10) {
      vertical.push(x);
    }
    const horizontal: number[] = [];
    for (let y = 10; y < CANVAS_HEIGHT; y += 10) {
      horizontal.push(y);
    }
    this.gridVertical = vertical;
    this.gridHorizontal = horizontal;
  }

  @Builder
  zoneView(zone: ZoneDef) {
    Stack() {
      Text(zone.label)
        .fontSize(8)
        .fontColor('#8C857B')
        .maxLines(1)
    }
    .width(zone.width * MAP_SCALE)
    .height(zone.height * MAP_SCALE)
    .backgroundColor(zoneFill(zone.kind))
    .border({ width: 1, color: zoneLine(zone.kind), style: BorderStyle.Dashed })
    .borderRadius(2)
    .position({ x: zone.x * MAP_SCALE, y: zone.y * MAP_SCALE })
  }

  build() {
    Stack() {
      Stack({ alignContent: Alignment.TopStart }) {
        // 地面
        Column()
          .width(CANVAS_WIDTH * MAP_SCALE)
          .height(CANVAS_HEIGHT * MAP_SCALE)
          .backgroundColor('#FBF8F2')
          .onClick(() => {
            this.onSelect('');
          })

        // 网格
        if (this.showGrid) {
          ForEach(this.gridVertical, (value: number) => {
            Row()
              .width(1)
              .height(CANVAS_HEIGHT * MAP_SCALE)
              .backgroundColor('#ECE6DC')
              .position({ x: value * MAP_SCALE, y: 0 })
          }, (value: number) => 'v' + value.toString())
          ForEach(this.gridHorizontal, (value: number) => {
            Row()
              .width(CANVAS_WIDTH * MAP_SCALE)
              .height(1)
              .backgroundColor('#ECE6DC')
              .position({ x: 0, y: value * MAP_SCALE })
          }, (value: number) => 'h' + value.toString())
        }

        // 固定区域
        ForEach(baseMapOf(this.scheme.baseMap).zones, (zone: ZoneDef) => {
          this.zoneView(zone)
        }, (zone: ZoneDef) => zone.label)

        // 物件
        ForEach(this.scheme.orderedObjects(), (object: LayoutObject) => {
          if (object.visible) {
            CanvasObjectView({
              objectId: object.id,
              name: object.name,
              color: object.color,
              shape: object.shape() as number,
              x: object.x,
              y: object.y,
              objectWidth: object.width,
              objectHeight: object.height,
              rotation: object.rotation,
              selected: object.id === this.selectedId,
              boardScale: MAP_SCALE,
              onSelect: this.onSelect,
              onMoveCommit: this.onMoveCommit,
              onScaleCommit: this.onScaleCommit
            })
          }
        }, (object: LayoutObject) => object.id + '_' + object.x.toString() + '_' + object.y.toString() +
          '_' + object.width.toString() + '_' + object.height.toString() + '_' +
          object.rotation.toString() + '_' + object.visible.toString() + '_' + object.zIndex.toString())

        // 墙体
        Row()
          .width(CANVAS_WIDTH * MAP_SCALE)
          .height(CANVAS_HEIGHT * MAP_SCALE)
          .border({ width: 3, color: '#C9BEB0' })
      }
      .width(CANVAS_WIDTH * MAP_SCALE)
      .height(CANVAS_HEIGHT * MAP_SCALE)
      .clip(true)
      .borderRadius(6)
      .shadow({ radius: 14, color: '#18000000', offsetY: 6 })
    }
    .width('100%')
    .height('100%')
    .alignContent(Alignment.Center)
  }
}
