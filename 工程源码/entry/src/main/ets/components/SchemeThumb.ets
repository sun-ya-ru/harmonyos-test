import { Scheme } from '../model/Scheme';
import { LayoutObject } from '../model/LayoutObject';
import { CANVAS_HEIGHT, CANVAS_WIDTH } from '../model/Types';

/**
 * 用几何块拼出的方案缩略图，不依赖任何图片资源。
 * 首页大卡、方案管理卡片共用。
 */
@Component
export struct SchemeThumb {
  @Prop scheme: Scheme;
  @Prop thumbWidth: number = 96;
  @Prop thumbHeight: number = 116;
  @Prop dark: boolean = false;
  @Prop highlightId: string = '';

  private mapScale(): number {
    const sx: number = this.thumbWidth / CANVAS_WIDTH;
    const sy: number = this.thumbHeight / CANVAS_HEIGHT;
    return sx < sy ? sx : sy;
  }

  build() {
    Stack() {
      Stack() {
        ForEach(this.scheme.orderedObjects(), (object: LayoutObject) => {
          if (object.visible) {
            Stack()
              .width(object.width * this.mapScale())
              .height(object.height * this.mapScale())
              .backgroundColor(object.color)
              .borderRadius(object.kind === 3 || object.kind === 4 || object.kind === 7 ? 20 : 3)
              .border({ width: object.id === this.highlightId ? 2 : 0, color: '#C4653A' })
              .position({
                x: object.x * this.mapScale(),
                y: object.y * this.mapScale()
              })
          }
        }, (object: LayoutObject) => object.id + '_' + object.x.toString() + '_' + object.y.toString() +
          '_' + object.width.toString() + '_' + object.rotation.toString())
      }
      .width(CANVAS_WIDTH * this.mapScale())
      .height(CANVAS_HEIGHT * this.mapScale())
      .backgroundColor(this.dark ? '#F7F2E9' : '#FBF7F0')
      .border({ width: 1, color: this.dark ? '#5A544C' : '#E6DDCF' })
      .clip(true)
    }
    .width(this.thumbWidth)
    .height(this.thumbHeight)
    .alignContent(Alignment.Center)
    .backgroundColor(this.dark ? '#3A3732' : '#F1EBE1')
    .borderRadius(12)
  }
}
