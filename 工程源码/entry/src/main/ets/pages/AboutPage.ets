import router from '@ohos.router';
import { TopBar } from '../components/TopBar';

/**
 * 关于页：版本、技术栈、操作说明与快捷键。
 * 内容与真实实现一一对应，不写未实现的能力。
 */
@Entry
@Component
struct AboutPage {
  @Builder
  infoRow(label: string, value: string) {
    Row() {
      Text(label)
        .fontSize(10)
        .fontColor('#8C857B')
        .width(74)
      Text(value)
        .fontSize(10)
        .fontColor('#2B2A28')
        .layoutWeight(1)
    }
    .width('100%')
    .height(30)
  }

  @Builder
  stepItem(index: string, title: string, detail: string) {
    Row({ space: 10 }) {
      Text(index)
        .fontSize(10)
        .fontWeight(FontWeight.Bold)
        .fontColor('#FFFFFF')
        .width(24)
        .height(24)
        .textAlign(TextAlign.Center)
        .backgroundColor('#C4653A')
        .borderRadius(8)
      Column({ space: 2 }) {
        Text(title)
          .fontSize(12)
          .fontWeight(FontWeight.Medium)
          .fontColor('#2B2A28')
        Text(detail)
          .fontSize(9)
          .fontColor('#8C857B')
      }
      .alignItems(HorizontalAlign.Start)
      .layoutWeight(1)
    }
    .width('100%')
    .padding({ top: 6, bottom: 6 })
  }

  @Builder
  shortcutRow(key: string, action: string) {
    Row() {
      Text(key)
        .fontSize(10)
        .fontWeight(FontWeight.Medium)
        .fontColor('#5E574F')
        .padding({ left: 8, right: 8, top: 4, bottom: 4 })
        .backgroundColor('#F3EEE5')
        .borderRadius(6)
        .border({ width: 1, color: '#E5DACE' })
      Blank()
      Text(action)
        .fontSize(10)
        .fontColor('#6F675D')
    }
    .width('100%')
    .height(34)
  }

  build() {
    Column() {
      TopBar({
        title: '关于方寸',
        subtitle: '版本、技术栈与操作说明',
        showBack: true,
        onBack: () => {
          router.back({ url: 'pages/Index' });
        }
      })

      Scroll() {
        Column({ space: 12 }) {
          // 品牌
          Column({ space: 8 }) {
            Stack() {
              Text('方')
                .fontSize(34)
                .fontWeight(FontWeight.Bold)
                .fontColor('#FFFFFF')
            }
            .width(72)
            .height(72)
            .borderRadius(22)
            .backgroundColor('#C4653A')
            .shadow({ radius: 18, color: '#33C4653A', offsetY: 8 })
            Text('方寸')
              .fontSize(28)
              .fontWeight(FontWeight.Bold)
              .fontColor('#2B2A28')
            Text('FANG CUN · 可拖拽的二维空间布局编辑器')
              .fontSize(10)
              .fontColor('#8C857B')
            Text('把宿舍、活动室、展位收进一方画布，随时反悔，多方案对比。')
              .fontSize(11)
              .fontColor('#5E574F')
              .textAlign(TextAlign.Center)
              .lineHeight(18)
              .padding({ left: 20, right: 20 })
          }
          .width('100%')
          .padding({ top: 10, bottom: 8 })

          // 技术栈
          Column({ space: 2 }) {
            Row() {
              Text('技术信息')
                .fontSize(13)
                .fontWeight(FontWeight.Bold)
                .fontColor('#2B2A28')
              Blank()
              Text('v1.0.0')
                .fontSize(9)
                .fontColor('#C4653A')
                .padding({ left: 7, right: 7, top: 2, bottom: 2 })
                .backgroundColor('#F8E9DF')
                .borderRadius(5)
            }
            .width('100%')
            .margin({ bottom: 4 })
            this.infoRow('运行环境', 'HarmonyOS API 26 · Stage 模型')
            this.infoRow('开发语言', 'ArkTS · ArkUI 声明式开发')
            this.infoRow('状态管理', 'V1（@State / @Prop / @Observed）')
            this.infoRow('数据存储', '@kit.ArkData Preferences')
            this.infoRow('工程结构', 'model / engine / repository / viewmodel / components / pages')
            this.infoRow('质量保障', 'Local Unit Test · 18 条真实用例')
          }
          .width('100%')
          .padding(13)
          .backgroundColor('#FFFFFF')
          .borderRadius(16)
          .border({ width: 1, color: '#EFE7DC' })

          // 操作说明
          Column() {
            Text('四步完成一次布置')
              .fontSize(13)
              .fontWeight(FontWeight.Bold)
              .fontColor('#2B2A28')
              .width('100%')
              .margin({ bottom: 4 })
            this.stepItem('01', '选一份方案与底图', '首页点进当前方案，或在方案管理新建并选择宿舍 / 活动室。')
            this.stepItem('02', '从物件库添加', '底部物件库有床、书桌、衣柜、台灯、绿植、地毯、置物架、椅子。')
            this.stepItem('03', '拖动、缩放、旋转', '单指拖动跟随；双指捏合在 0.5×–2.0× 之间缩放；属性面板 ±15° 旋转。')
            this.stepItem('04', '图层、撤销、保存', '图层面板调整层级；最多撤销 30 步；保存后写入 Preferences。')
          }
          .width('100%')
          .padding(13)
          .backgroundColor('#FFFFFF')
          .borderRadius(16)
          .border({ width: 1, color: '#EFE7DC' })

          // 手势与快捷键
          Column({ space: 2 }) {
            Text('手势与快捷键')
              .fontSize(13)
              .fontWeight(FontWeight.Bold)
              .fontColor('#2B2A28')
              .width('100%')
              .margin({ bottom: 4 })
            this.shortcutRow('单指拖动', '移动选中物件，实时跟随，松手后写入撤销栈')
            this.shortcutRow('双指捏合', '按默认尺寸比例缩放，限制 0.5×–2.0×')
            this.shortcutRow('−15° / +15°', '属性面板按 15° 步进旋转；地毯锁定旋转')
            this.shortcutRow('↺ / ↻', '撤销 / 重做，上限 30 步')
            this.shortcutRow('网格 开 / 关', '顶部工具条切换网格显示，设置页控制吸附')
            this.shortcutRow('保存', '顶栏保存按钮立即 flush 到 Preferences')
            this.shortcutRow('Ctrl / ⌘ + Z', '外接键盘撤销上一步，最多 30 步')
            this.shortcutRow('Ctrl / ⌘ + Shift + Z', '重做；也可用 Ctrl / ⌘ + Y')
            this.shortcutRow('Delete', '删除选中物件，仍需二次确认')
          }
          .width('100%')
          .padding(13)
          .backgroundColor('#FFFFFF')
          .borderRadius(16)
          .border({ width: 1, color: '#EFE7DC' })

          // 边界说明
          Row({ space: 8 }) {
            Row().width(3).height(38).backgroundColor('#C4653A').borderRadius(2)
            Column({ space: 3 }) {
              Text('设计边界')
                .fontSize(10)
                .fontWeight(FontWeight.Bold)
                .fontColor('#2B2A28')
              Text('物件以旋转后包围盒参与边界钳制；方案最多 3 份；删除物件与清空数据均需二次确认。')
                .fontSize(9)
                .fontColor('#8C857B')
                .lineHeight(14)
            }
            .alignItems(HorizontalAlign.Start)
            .layoutWeight(1)
          }
          .width('100%')
          .padding(11)
          .backgroundColor('#FBF3EC')
          .borderRadius(12)

          Text('方寸 · 2026 · 数据只留在本机')
            .fontSize(8)
            .fontColor('#B0A79B')
            .margin({ top: 4, bottom: 78 })
        }
        .width('100%')
        .padding({ left: 16, right: 16 })
      }
      .layoutWeight(1)
      .scrollBar(BarState.Off)

      Row() {
        Text('本地优先 · 不需要网络')
          .fontSize(9)
          .fontColor('#A79E93')
          .layoutWeight(1)
        Text('返回首页')
          .fontSize(11)
          .fontColor('#C4653A')
          .width(90)
          .height(44)
          .textAlign(TextAlign.Center)
          .onClick(() => {
            router.back({ url: 'pages/Index' });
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
