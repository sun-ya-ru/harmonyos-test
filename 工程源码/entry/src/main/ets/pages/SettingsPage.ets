import router from '@ohos.router';
import { promptAction } from '@kit.ArkUI';
import { common } from '@kit.AbilityKit';
import { AppContext } from '../viewmodel/AppContext';
import { EditorViewModel } from '../viewmodel/EditorViewModel';
import { Workspace } from '../model/Workspace';
import { BaseMapKind, baseMapName } from '../model/Types';
import { createDemoWorkspace } from '../repository/DemoSeed';
import { TopBar } from '../components/TopBar';

/**
 * 设置页：网格开关、默认底图、本地数据清理。
 * 每次变更立即写 Preferences，并在底部显示当前存储模式。
 */
@Entry
@Component
struct SettingsPage {
  @State ready: boolean = true;
  @State workspace: Workspace = AppContext.getInstance().getWorkspace().clone();
  @State memoryMode: boolean = false;
  private vm: EditorViewModel = AppContext.getInstance().getEditor();

  aboutToAppear(): void {
    this.vm = AppContext.getInstance().getEditor();
    this.sync();
    this.refreshFromStorage();
  }

  private async refreshFromStorage(): Promise<void> {
    try {
      const context = getContext(this) as common.UIAbilityContext;
      await AppContext.getInstance().ensure(context);
      this.vm = AppContext.getInstance().getEditor();
      this.memoryMode = AppContext.getInstance().isMemoryMode();
    } catch (error) {
      this.vm = new EditorViewModel(createDemoWorkspace());
      this.memoryMode = true;
    }
    this.sync();
  }

  private sync(): void {
    this.workspace = this.vm.getWorkspace().clone();
  }

  private async persist(): Promise<void> {
    await AppContext.getInstance().persist();
  }

  private toggleSnap(value: boolean): void {
    this.vm.setGridSnap(value);
    this.sync();
    this.persist();
    promptAction.showToast({ message: value ? '网格吸附已开启（10 格）' : '网格吸附已关闭', duration: 1300 });
  }

  private toggleGrid(value: boolean): void {
    this.vm.setShowGrid(value);
    this.sync();
    this.persist();
  }

  private chooseBaseMap(kind: BaseMapKind): void {
    this.vm.setDefaultBaseMap(kind);
    this.sync();
    this.persist();
    promptAction.showToast({ message: '默认底图：' + baseMapName(kind), duration: 1300 });
  }

  private confirmClear(): void {
    AlertDialog.show({
      title: '清空所有数据',
      message: '将删除 Preferences 中的全部方案、物件与设置，并恢复示例工作区。此操作不可撤销。',
      primaryButton: {
        value: '取消',
        action: () => {
        }
      },
      secondaryButton: {
        value: '确认清空',
        fontColor: '#B94A3E',
        action: () => {
          this.clearAll();
        }
      }
    });
  }

  private async clearAll(): Promise<void> {
    try {
      await AppContext.getInstance().clearAndReset();
      this.vm = AppContext.getInstance().getEditor();
      this.sync();
      this.memoryMode = AppContext.getInstance().isMemoryMode();
      promptAction.showToast({ message: '本地数据已清空，示例工作区已恢复', duration: 1800 });
    } catch (error) {
      promptAction.showToast({ message: '清空失败，请稍后再试', duration: 1600 });
    }
  }

  @Builder
  settingRow(title: string, subtitle: string, isOn: boolean, onChange: (value: boolean) => void) {
    Row({ space: 10 }) {
      Column({ space: 3 }) {
        Text(title)
          .fontSize(13)
          .fontWeight(FontWeight.Medium)
          .fontColor('#2B2A28')
        Text(subtitle)
          .fontSize(9)
          .fontColor('#8C857B')
      }
      .alignItems(HorizontalAlign.Start)
      .layoutWeight(1)
      Toggle({ type: ToggleType.Switch, isOn: isOn })
        .width(48)
        .height(30)
        .selectedColor('#C4653A')
        .switchPointColor('#FFFFFF')
        .onChange((value: boolean) => {
          onChange(value);
        })
    }
    .width('100%')
    .height(60)
    .padding({ left: 13, right: 13 })
    .backgroundColor('#FFFFFF')
    .borderRadius(14)
    .border({ width: 1, color: '#EFE7DC' })
  }

  @Builder
  mapOption(kind: BaseMapKind, title: string, subtitle: string, active: boolean) {
    Column({ space: 6 }) {
      Stack({ alignContent: Alignment.TopStart }) {
        Column()
          .width('100%')
          .height('100%')
          .backgroundColor(kind === BaseMapKind.DORM_4 ? '#F4EDE2' : '#EAF0F2')
          .borderRadius(8)
        if (kind === BaseMapKind.DORM_4) {
          Row().width(22).height(8).backgroundColor('#C4926B').borderRadius(2)
            .position({ x: 52, y: 0 })
          Row().width(8).height(18).backgroundColor('#C4926B').borderRadius(2)
            .position({ x: 0, y: 44 })
          Row().width(30).height(14).backgroundColor('#D8CCBC').borderRadius(2)
            .position({ x: 58, y: 6 })
        } else {
          Row().width(76).height(14).backgroundColor('#9BB2BD').borderRadius(2)
            .position({ x: 12, y: 4 })
          Row().width(12).height(5).backgroundColor('#C4926B').borderRadius(2)
            .position({ x: 56, y: 73 })
        }
      }
      .width(100)
      .height(82)
      .border({ width: active ? 2 : 1, color: active ? '#C4653A' : '#E3D9CC' })
      .borderRadius(9)

      Text(title)
        .fontSize(11)
        .fontWeight(FontWeight.Medium)
        .fontColor(active ? '#C4653A' : '#2B2A28')
      Text(subtitle)
        .fontSize(8)
        .fontColor('#8C857B')
    }
    .layoutWeight(1)
    .height(136)
    .justifyContent(FlexAlign.Center)
    .backgroundColor(active ? '#FBF1EA' : '#FFFFFF')
    .borderRadius(15)
    .border({ width: 1, color: active ? '#EBC0AB' : '#EFE7DC' })
    .onClick(() => {
      this.chooseBaseMap(kind);
    })
  }

  build() {
    if (!this.ready) {
      Column() {
        Text('正在读取设置…')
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
          title: '设置',
          subtitle: '编辑偏好与本地数据',
          showBack: true,
          onBack: () => {
            router.back({ url: 'pages/Index' });
          }
        })

        Scroll() {
          Column({ space: 10 }) {
            Text('画布偏好')
              .fontSize(15)
              .fontWeight(FontWeight.Bold)
              .fontColor('#2B2A28')
              .width('100%')
              .margin({ top: 2 })

            this.settingRow('网格吸附', '拖动时坐标自动对齐到 10 格网格',
              this.workspace.settings.gridSnap, (value: boolean) => {
                this.toggleSnap(value);
              })
            this.settingRow('显示网格', '画布上叠加 10 格浅色辅助线',
              this.workspace.settings.showGrid, (value: boolean) => {
                this.toggleGrid(value);
              })

            Text('默认底图')
              .fontSize(15)
              .fontWeight(FontWeight.Bold)
              .fontColor('#2B2A28')
              .width('100%')
              .margin({ top: 8 })
            Text('新建方案时预选的底图，也可在方案管理里单独选择')
              .fontSize(9)
              .fontColor('#8C857B')
              .width('100%')

            Row({ space: 10 }) {
              this.mapOption(BaseMapKind.DORM_4, '四人间宿舍', '门窗 / 固定衣柜',
                this.workspace.settings.defaultBaseMap === BaseMapKind.DORM_4)
              this.mapOption(BaseMapKind.CLUB_ROOM, '社团活动室', '舞台 / 入口',
                this.workspace.settings.defaultBaseMap === BaseMapKind.CLUB_ROOM)
            }
            .width('100%')

            Text('本地数据')
              .fontSize(15)
              .fontWeight(FontWeight.Bold)
              .fontColor('#2B2A28')
              .width('100%')
              .margin({ top: 8 })

            Column({ space: 8 }) {
              Row() {
                Column({ space: 3 }) {
                  Text('工作区存储')
                    .fontSize(12)
                    .fontWeight(FontWeight.Medium)
                    .fontColor('#2B2A28')
                  Text(this.memoryMode ? '内存模式（Preferences 不可用）' : 'HarmonyOS Preferences · 单条 JSON')
                    .fontSize(9)
                    .fontColor(this.memoryMode ? '#B94A3E' : '#8C857B')
                }
                .alignItems(HorizontalAlign.Start)
                .layoutWeight(1)
                Text(this.memoryMode ? '降级' : '已连接')
                  .fontSize(9)
                  .fontColor(this.memoryMode ? '#B94A3E' : '#5F8D6B')
                  .padding({ left: 7, right: 7, top: 3, bottom: 3 })
                  .backgroundColor(this.memoryMode ? '#FBEDEA' : '#EDF3EC')
                  .borderRadius(6)
              }
              .width('100%')

              Row({ space: 8 }) {
                Column({ space: 2 }) {
                  Text(this.workspace.schemes.length.toString())
                    .fontSize(20)
                    .fontWeight(FontWeight.Bold)
                    .fontColor('#2B2A28')
                  Text('方案')
                    .fontSize(8)
                    .fontColor('#8C857B')
                }
                .layoutWeight(1)
                .alignItems(HorizontalAlign.Start)
                Column({ space: 2 }) {
                  Text(this.workspace.totalObjects().toString())
                    .fontSize(20)
                    .fontWeight(FontWeight.Bold)
                    .fontColor('#2B2A28')
                  Text('物件')
                    .fontSize(8)
                    .fontColor('#8C857B')
                }
                .layoutWeight(1)
                .alignItems(HorizontalAlign.Start)
                Column({ space: 2 }) {
                  Text('1.0.0')
                    .fontSize(20)
                    .fontWeight(FontWeight.Bold)
                    .fontColor('#2B2A28')
                  Text('版本')
                    .fontSize(8)
                    .fontColor('#8C857B')
                }
                .layoutWeight(1)
                .alignItems(HorizontalAlign.Start)
              }
              .width('100%')
              .padding({ top: 4 })
            }
            .width('100%')
            .padding(13)
            .backgroundColor('#FFFFFF')
            .borderRadius(14)
            .border({ width: 1, color: '#EFE7DC' })

            Button('清空所有数据', { type: ButtonType.Normal })
              .fontSize(12)
              .fontWeight(FontWeight.Medium)
              .fontColor('#B94A3E')
              .width('100%')
              .height(46)
              .backgroundColor('#FBEDEA')
              .borderRadius(13)
              .onClick(() => {
                this.confirmClear();
              })
            Text('清空后会重新写入一份示例工作区，方便直接体验')
              .fontSize(8)
              .fontColor('#B0A79B')

            Row({ space: 5 }) {
              Text('方寸 1.0.0')
                .fontSize(9)
                .fontColor('#A79E93')
              Text('·')
                .fontSize(9)
                .fontColor('#C4BBB0')
              Text('HarmonyOS API 26 · Stage 模型')
                .fontSize(9)
                .fontColor('#A79E93')
            }
            .margin({ top: 6, bottom: 80 })
          }
          .width('100%')
          .padding({ left: 16, right: 16 })
        }
        .layoutWeight(1)
        .scrollBar(BarState.Off)

        Row() {
          Text('设置会自动保存')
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
}
