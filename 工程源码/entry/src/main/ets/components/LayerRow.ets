import { ObjectCategory, categoryName } from '../model/Types';

/**
 * 图层行：序号、分类色点、名称、可见性，以及四个排序动作。
 * 整行可点选，动作按钮宽 44vp，满足触控目标要求。
 */
@Component
export struct LayerRow {
  @Prop orderLabel: string = '01';
  @Prop name: string = '';
  @Prop color: string = '#A9714B';
  @Prop category: ObjectCategory = ObjectCategory.FURNITURE;
  @Prop visible: boolean = true;
  @Prop selected: boolean = false;
  @Prop isTop: boolean = false;
  @Prop isBottom: boolean = false;
  onSelect: () => void = () => {};
  onToggleVisible: () => void = () => {};
  onMoveUp: () => void = () => {};
  onMoveDown: () => void = () => {};
  onMoveTop: () => void = () => {};
  onMoveBottom: () => void = () => {};

  @Builder
  actionButton(label: string, enabled: boolean, action: () => void) {
    Text(label)
      .fontSize(11)
      .fontColor(enabled ? '#5E574F' : '#C8C0B6')
      .fontWeight(FontWeight.Medium)
      .width(52)
      .height(44)
      .textAlign(TextAlign.Center)
      .backgroundColor(enabled ? '#F4EFE7' : '#F8F5EF')
      .borderRadius(9)
      .enabled(enabled)
      .onClick(() => {
        action();
      })
  }

  build() {
    Column({ space: 7 }) {
      Row({ space: 9 }) {
        Text(this.orderLabel)
          .fontSize(10)
          .fontColor('#A79E93')
          .fontWeight(FontWeight.Medium)
          .width(20)
        Circle({ width: 9, height: 9 })
          .fill(this.color)
        Column({ space: 2 }) {
          Text(this.name)
            .fontSize(14)
            .fontWeight(this.selected ? FontWeight.Bold : FontWeight.Medium)
            .fontColor('#2B2A28')
            .maxLines(1)
            .textOverflow({ overflow: TextOverflow.Ellipsis })
          Text(categoryName(this.category) + (this.visible ? ' · 显示中' : ' · 已隐藏'))
            .fontSize(9)
            .fontColor('#8C857B')
        }
        .alignItems(HorizontalAlign.Start)
        .layoutWeight(1)
        Text(this.visible ? '◉' : '○')
          .fontSize(19)
          .fontColor(this.visible ? '#C4653A' : '#B8AFA3')
          .width(44)
          .height(44)
          .textAlign(TextAlign.Center)
          .onClick(() => {
            this.onToggleVisible();
          })
      }
      .width('100%')
      .height(44)

      Row({ space: 6 }) {
        this.actionButton('上移', !this.isTop, this.onMoveUp)
        this.actionButton('下移', !this.isBottom, this.onMoveDown)
        this.actionButton('置顶', !this.isTop, this.onMoveTop)
        this.actionButton('置底', !this.isBottom, this.onMoveBottom)
        Blank()
        Text('图层 ' + this.orderLabel)
          .fontSize(9)
          .fontColor('#B0A79B')
      }
      .width('100%')
    }
    .width('100%')
    .padding({ left: 12, right: 12, top: 9, bottom: 9 })
    .backgroundColor(this.selected ? '#FBF0E9' : '#FFFFFF')
    .borderRadius(15)
    .border({ width: 1, color: this.selected ? '#E8B69F' : '#EEE7DD' })
    .onClick(() => {
      this.onSelect();
    })
  }
}
