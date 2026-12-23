import { ObjectCategory, ObjectKind, categoryName } from '../model/Types';

/**
 * 物件库条目（紧凑版）：分类色块 + 名称，四列两行铺满抽屉。
 */
@Component
export struct ObjectChip {
  @Prop kind: ObjectKind = ObjectKind.BED;
  @Prop name: string = '';
  @Prop color: string = '#A9714B';
  @Prop category: ObjectCategory = ObjectCategory.FURNITURE;
  @Prop selected: boolean = false;
  onPick: (kind: ObjectKind) => void = () => {};

  build() {
    Row({ space: 5 }) {
      Stack() {
        Text(this.name.substring(0, 1))
          .fontSize(9)
          .fontWeight(FontWeight.Bold)
          .fontColor('#FFFFFF')
      }
      .width(19)
      .height(19)
      .borderRadius(6)
      .backgroundColor(this.color)

      Column({ space: 0 }) {
        Text(this.name)
          .fontSize(10)
          .fontWeight(FontWeight.Medium)
          .fontColor('#2B2A28')
          .maxLines(1)
        Text(categoryName(this.category))
          .fontSize(8)
          .fontColor('#A79E93')
          .maxLines(1)
      }
      .alignItems(HorizontalAlign.Start)
      .layoutWeight(1)
    }
    .width('100%')
    .height(44)
    .padding({ left: 6, right: 3 })
    .backgroundColor(this.selected ? '#F8EAE2' : '#FAF7F1')
    .borderRadius(11)
    .border({ width: 1, color: this.selected ? '#C4653A' : '#F0E9DF' })
    .onClick(() => {
      this.onPick(this.kind);
    })
  }
}
