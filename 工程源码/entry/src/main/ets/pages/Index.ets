import router from '@ohos.router';
import { common } from '@kit.AbilityKit';
import { AppContext } from '../viewmodel/AppContext';
import { Workspace } from '../model/Workspace';
import { Scheme } from '../model/Scheme';
import { BaseMapKind, MAX_SCHEMES, baseMapName, formatDateTime } from '../model/Types';
import { createDemoWorkspace } from '../repository/DemoSeed';
import { SchemeThumb } from '../components/SchemeThumb';

/**
 * 首页 / 方案库
 * 冷启动先等 AppContext.ensure 完成再渲染业务内容，避免先闪一份默认数据。
 */
@Entry
@Component
struct Index {
  @State ready: boolean = true;
  @State workspace: Workspace = AppContext.getInstance().getWorkspace().clone();

  aboutToAppear(): void {
    this.workspace = AppContext.getInstance().getWorkspace().clone();
    this.refreshFromStorage();
  }

  private async refreshFromStorage(): Promise<void> {
    try {
      const context = getContext(this) as common.UIAbilityContext;
      await AppContext.getInstance().ensure(context);
      this.workspace = AppContext.getInstance().getWorkspace().clone();
    } catch (error) {
      this.workspace = createDemoWorkspace();
    }
  }

  private currentScheme(): Scheme | null {
    return this.workspace.activeScheme();
  }

  private async openScheme(id: string): Promise<void> {
    const app = AppContext.getInstance();
    app.getEditor().switchScheme(id);
    this.workspace = app.getWorkspace().clone();
    await app.persist();
    router.pushUrl({ url: 'pages/EditorPage' });
  }

  @Builder
  navItem(label: string, target: string, active: boolean) {
    Column({ space: 4 }) {
      Row()
        .width(active ? 18 : 5)
        .height(4)
        .borderRadius(2)
        .backgroundColor(active ? '#C4653A' : '#D8CFC4')
      Text(label)
        .fontSize(11)
        .fontWeight(active ? FontWeight.Bold : FontWeight.Normal)
        .fontColor(active ? '#C4653A' : '#8C857B')
    }
    .width(84)
    .height(56)
    .justifyContent(FlexAlign.Center)
    .onClick(() => {
      if (target.length > 0) {
        router.pushUrl({ url: target });
      }
    })
  }

  @Builder
  schemeRow(scheme: Scheme, active: boolean) {
    Row({ space: 10 }) {
      SchemeThumb({ scheme: scheme, thumbWidth: 58, thumbHeight: 68 })
      Column({ space: 4 }) {
        Row({ space: 6 }) {
          Text(scheme.name)
            .fontSize(15)
            .fontWeight(FontWeight.Bold)
            .fontColor('#2B2A28')
            .maxLines(1)
            .textOverflow({ overflow: TextOverflow.Ellipsis })
          if (active) {
            Text('当前')
              .fontSize(9)
              .fontColor('#C4653A')
              .padding({ left: 6, right: 6, top: 2, bottom: 2 })
              .backgroundColor('#F8E7DD')
              .borderRadius(6)
          }
        }
        Text(baseMapName(scheme.baseMap) + ' · ' + scheme.objects.length.toString() + ' 件物件')
          .fontSize(11)
          .fontColor('#6F675D')
        Text('更新于 ' + formatDateTime(scheme.updatedAt))
          .fontSize(9)
          .fontColor('#A79E93')
      }
      .alignItems(HorizontalAlign.Start)
      .layoutWeight(1)

      Text('→')
        .fontSize(18)
        .fontColor('#C4653A')
        .width(34)
        .height(34)
        .textAlign(TextAlign.Center)
        .backgroundColor('#F7EFE7')
        .borderRadius(17)
    }
    .width('100%')
    .height(86)
    .padding({ left: 9, right: 12, top: 8, bottom: 8 })
    .backgroundColor('#FFFFFF')
    .borderRadius(18)
    .shadow({ radius: 8, color: '#0D000000', offsetY: 3 })
    .onClick(() => {
      this.openScheme(scheme.id);
    })
  }

  @Builder
  loadingView() {
    Column({ space: 14 }) {
      Stack() {
        Text('方')
          .fontSize(30)
          .fontWeight(FontWeight.Bold)
          .fontColor('#FFFFFF')
      }
      .width(64)
      .height(64)
      .borderRadius(20)
      .backgroundColor('#C4653A')
      .shadow({ radius: 16, color: '#33C4653A', offsetY: 8 })
      Text('方寸')
        .fontSize(28)
        .fontWeight(FontWeight.Bold)
        .fontColor('#2B2A28')
      Text('正在打开你的工作区…')
        .fontSize(12)
        .fontColor('#8C857B')
    }
    .width('100%')
    .height('100%')
    .justifyContent(FlexAlign.Center)
    .backgroundColor('#F7F4EF')
  }

  build() {
    if (!this.ready) {
      this.loadingView()
    } else {
      Stack({ alignContent: Alignment.Bottom }) {
        Column() {
          // 品牌区
          Row({ space: 10 }) {
            Stack() {
              Text('方')
                .fontSize(20)
                .fontWeight(FontWeight.Bold)
                .fontColor('#FFFFFF')
            }
            .width(42)
            .height(42)
            .borderRadius(13)
            .backgroundColor('#C4653A')
            .shadow({ radius: 8, color: '#26C4653A', offsetY: 4 })

            Column({ space: 1 }) {
              Text('方寸')
                .fontSize(25)
                .fontWeight(FontWeight.Bold)
                .fontColor('#2B2A28')
              Text('FANG CUN · SPACE ATELIER')
                .fontSize(8)
                .fontColor('#8C857B')
                .letterSpacing(1)
            }
            .alignItems(HorizontalAlign.Start)
            .layoutWeight(1)

            Text('设置')
              .fontSize(11)
              .fontColor('#5E574F')
              .width(46)
              .height(44)
              .textAlign(TextAlign.Center)
              .backgroundColor('#FFFFFF')
              .borderRadius(14)
              .onClick(() => {
                router.pushUrl({ url: 'pages/SettingsPage' });
              })
            Text('关于')
              .fontSize(11)
              .fontColor('#5E574F')
              .width(46)
              .height(44)
              .textAlign(TextAlign.Center)
              .backgroundColor('#FFFFFF')
              .borderRadius(14)
              .onClick(() => {
                router.pushUrl({ url: 'pages/AboutPage' });
              })
          }
          .width('100%')
          .height(58)
          .padding({ left: 16, right: 16 })
          .margin({ top: 8 })

          Scroll() {
            Column() {
              // 主张
              Column({ space: 4 }) {
                Row({ space: 8 }) {
                  Row().width(18).height(2).backgroundColor('#C4653A')
                  Text('主题二 · 空间造物局')
                    .fontSize(9)
                    .fontColor('#C4653A')
                    .letterSpacing(0.5)
                }
                Text('把一间房，摆进方寸之间')
                  .fontSize(23)
                  .fontWeight(FontWeight.Bold)
                  .fontColor('#2B2A28')
                Text('选底图 · 拖物件 · 存三份方案，随时反悔')
                  .fontSize(11)
                  .fontColor('#8C857B')
              }
              .width('100%')
              .alignItems(HorizontalAlign.Start)
              .padding({ left: 16, right: 16 })
              .margin({ top: 6, bottom: 12 })

              // 当前方案大卡
              if (this.currentScheme() !== null) {
                Stack() {
                  Circle({ width: 120, height: 120 })
                    .fill('#3A3732')
                    .position({ x: 245, y: -35 })
                  Row() {
                    Column({ space: 6 }) {
                      Text('当前方案')
                        .fontSize(9)
                        .fontColor('#D9A07F')
                        .letterSpacing(1)
                      Text(this.currentScheme()!.name)
                        .fontSize(20)
                        .fontWeight(FontWeight.Bold)
                        .fontColor('#FFFFFF')
                        .maxLines(1)
                        .textOverflow({ overflow: TextOverflow.Ellipsis })
                      Text(baseMapName(this.currentScheme()!.baseMap) + ' · ' +
                        this.currentScheme()!.objects.length.toString() + ' 件物件')
                        .fontSize(10)
                        .fontColor('#BDB5AA')
                      Blank()
                      Row({ space: 6 }) {
                        Text('继续布置')
                          .fontSize(11)
                          .fontWeight(FontWeight.Medium)
                          .fontColor('#2B2A28')
                        Text('→')
                          .fontSize(13)
                          .fontColor('#2B2A28')
                      }
                      .padding({ left: 12, right: 12, top: 8, bottom: 8 })
                      .backgroundColor('#F2E7DA')
                      .borderRadius(10)
                    }
                    .alignItems(HorizontalAlign.Start)
                    .layoutWeight(1)
                    .height('100%')

                    SchemeThumb({
                      scheme: this.currentScheme()!,
                      thumbWidth: 82,
                      thumbHeight: 126,
                      dark: true
                    })
                  }
                  .width('100%')
                  .height('100%')
                  .padding(15)
                }
                .width('91%')
                .height(156)
                .padding({ left: 16, right: 16 })
                .margin({ bottom: 12 })
                .backgroundColor('#2B2A28')
                .borderRadius(22)
                .clip(true)
                .onClick(() => {
                  router.pushUrl({ url: 'pages/EditorPage' });
                })
              }

              // 方案列表标题
              Row() {
                Text('全部方案')
                  .fontSize(17)
                  .fontWeight(FontWeight.Bold)
                  .fontColor('#2B2A28')
                Text('  ' + this.workspace.schemes.length.toString() + ' / ' +
                  MAX_SCHEMES.toString())
                  .fontSize(10)
                  .fontColor('#A79E93')
                Blank()
                Text('管理')
                  .fontSize(11)
                  .fontColor('#C4653A')
                  .width(52)
                  .height(36)
                  .textAlign(TextAlign.Center)
                  .onClick(() => {
                    router.pushUrl({ url: 'pages/SchemesPage' });
                  })
              }
              .width('100%')
              .padding({ left: 16, right: 16 })
              .margin({ bottom: 8 })

              Column({ space: 9 }) {
                ForEach(this.workspace.schemes, (scheme: Scheme) => {
                  this.schemeRow(scheme, scheme.id === this.workspace.activeSchemeId)
                }, (scheme: Scheme) => scheme.id + '_' + scheme.updatedAt.toString())
              }
              .width('100%')
              .padding({ left: 16, right: 16 })

              Row({ space: 6 }) {
                Text('＋')
                  .fontSize(16)
                  .fontColor('#C4653A')
                Text(this.workspace.schemes.length >= MAX_SCHEMES ? '已达 3 份上限 · 前往管理' : '新建方案')
                  .fontSize(12)
                  .fontColor('#C4653A')
              }
              .width('100%')
              .height(48)
              .justifyContent(FlexAlign.Center)
              .border({ width: 1, color: '#E3C9BA', style: BorderStyle.Dashed })
              .borderRadius(14)
              .margin({ left: 16, right: 16, top: 10, bottom: 8 })
              .onClick(() => {
                router.pushUrl({ url: 'pages/SchemesPage' });
              })

              Text('所有方案仅保存在本机 Preferences · 不上传')
                .fontSize(9)
                .fontColor('#B0A79B')
                .margin({ top: 2, bottom: 74 })
            }
            .width('100%')
          }
          .scrollBar(BarState.Off)
          .layoutWeight(1)
        }
        .width('100%')
        .height('100%')
        .backgroundColor('#F7F4EF')

        // 底部导航
        Row() {
          this.navItem('首页', '', true)
          this.navItem('方案', 'pages/SchemesPage', false)
          this.navItem('设置', 'pages/SettingsPage', false)
          this.navItem('关于', 'pages/AboutPage', false)
        }
        .width('100%')
        .height(64)
        .justifyContent(FlexAlign.SpaceAround)
        .backgroundColor('#FFFDF9')
        .border({ width: { top: 1 }, color: '#ECE4D8' })
      }
      .width('100%')
      .height('100%')
    }
  }
}
