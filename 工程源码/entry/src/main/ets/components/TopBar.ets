/**
 * 通用顶栏：标题区 + 可选返回 + 可选右侧动作。
 * 所有页面共用，保证截图里标题区位置与字号一致。
 */
@Component
export struct TopBar {
  @Prop title: string = '';
  @Prop subtitle: string = '';
  @Prop showBack: boolean = true;
  @Prop actionText: string = '';
  @Prop actionEnabled: boolean = true;
  onBack: () => void = () => {};
  onAction: () => void = () => {};

  build() {
    Row() {
      if (this.showBack) {
        Text('‹')
          .fontSize(30)
          .fontColor('#2B2A28')
          .fontWeight(FontWeight.Medium)
          .width(44)
          .height(44)
          .textAlign(TextAlign.Center)
          .borderRadius(22)
          .backgroundColor('#FFFFFF')
          .onClick(() => {
            this.onBack();
          })
      }
      Column({ space: 2 }) {
        Text(this.title)
          .fontSize(20)
          .fontWeight(FontWeight.Bold)
          .fontColor('#2B2A28')
          .maxLines(1)
          .textOverflow({ overflow: TextOverflow.Ellipsis })
        if (this.subtitle.length > 0) {
          Text(this.subtitle)
            .fontSize(11)
            .fontColor('#8C857B')
            .maxLines(1)
            .textOverflow({ overflow: TextOverflow.Ellipsis })
        }
      }
      .alignItems(HorizontalAlign.Start)
      .layoutWeight(1)
      .margin({ left: this.showBack ? 10 : 0 })

      if (this.actionText.length > 0) {
        Button(this.actionText, { type: ButtonType.Normal })
          .fontSize(13)
          .fontWeight(FontWeight.Medium)
          .fontColor('#FFFFFF')
          .height(44)
          .constraintSize({ minWidth: 64 })
          .padding({ left: 14, right: 14 })
          .backgroundColor(this.actionEnabled ? '#C4653A' : '#D8CFC4')
          .borderRadius(12)
          .enabled(this.actionEnabled)
          .stateEffect(true)
          .onClick(() => {
            this.onAction();
          })
      }
    }
    .width('100%')
    .height(56)
    .padding({ left: 16, right: 16 })
  }
}
