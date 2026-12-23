import router from '@ohos.router';
import { promptAction } from '@kit.ArkUI';
import { common } from '@kit.AbilityKit';
import { AppContext } from '../viewmodel/AppContext';
import { EditorViewModel } from '../viewmodel/EditorViewModel';
import { Workspace } from '../model/Workspace';
import { Scheme } from '../model/Scheme';
import { BaseMapKind, MAX_SCHEMES, OperationResult, baseMapName, formatDateTime } from '../model/Types';
import { createDemoWorkspace } from '../repository/DemoSeed';
import { TopBar } from '../components/TopBar';
import { SchemeThumb } from '../components/SchemeThumb';

/**
 * 方案管理页：三份方案卡片，支持切换/新建/重命名/复制/删除。
 * 新建与重命名使用页内浮层，避免依赖系统弹窗的内容能力。
 */
@Entry
@Component
struct SchemesPage {
  @State ready: boolean = true;
  @State workspace: Workspace = AppContext.getInstance().getWorkspace().clone();
  @State modalMode: number = 0;
  @State draftName: string = '';
  @State draftMap: BaseMapKind = BaseMapKind.DORM_4;
  @State editingId: string = '';
  private vm: EditorViewModel = AppContext.getInstance().getEditor();

  aboutToAppear(): void {
    this.vm = AppContext.getInstance().getEditor();
    this.sync();
    this.refreshFromStorage();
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
  }

  private sync(): void {
    this.workspace = this.vm.getWorkspace().clone();
  }

  private async persist(): Promise<void> {
    await AppContext.getInstance().persist();
  }

  private openScheme(id: string): void {
    this.vm.switchScheme(id);
    this.sync();
    this.persist();
    router.pushUrl({ url: 'pages/EditorPage' });
  }

  private switchScheme(id: string): void {
    if (this.vm.switchScheme(id)) {
      this.sync();
      this.persist();
      promptAction.showToast({ message: '已切换当前方案', duration: 1200 });
    }
  }

  private openRename(scheme: Scheme): void {
    this.editingId = scheme.id;
    this.draftName = scheme.name;
    this.modalMode = 1;
  }

  private openNew(): void {
    if (this.workspace.schemes.length >= MAX_SCHEMES) {
      promptAction.showToast({ message: '已达 3 份上限，请先删除一份方案', duration: 1600 });
      return;
    }
    this.draftName = '方案 ' + (this.workspace.schemes.length + 1).toString();
    this.draftMap = this.workspace.settings.defaultBaseMap;
    this.modalMode = 2;
  }

  private submitModal(): void {
    if (this.modalMode === 1) {
      const result: OperationResult = this.vm.renameScheme(this.editingId, this.draftName);
      if (!result.ok) {
        promptAction.showToast({ message: result.message, duration: 1500 });
        return;
      }
      this.modalMode = 0;
      this.sync();
      this.persist();
      promptAction.showToast({ message: result.message, duration: 1400 });
    } else if (this.modalMode === 2) {
      const result: OperationResult = this.vm.createScheme(this.draftMap, this.draftName);
      if (!result.ok) {
        promptAction.showToast({ message: result.message, duration: 1500 });
        return;
      }
      this.modalMode = 0;
      this.sync();
      this.persist();
      promptAction.showToast({ message: result.message, duration: 1400 });
    }
  }

  private duplicateScheme(scheme: Scheme): void {
    const result: OperationResult = this.vm.duplicateScheme(scheme.id);
    if (!result.ok) {
      promptAction.showToast({ message: result.message, duration: 1600 });
      return;
    }
    this.sync();
    this.persist();
    promptAction.showToast({ message: result.message, duration: 1400 });
  }

  private confirmDelete(scheme: Scheme): void {
    AlertDialog.show({
      title: '删除方案',
      message: '确定删除「' + scheme.name + '」及其全部物件？',
      primaryButton: {
        value: '取消',
        action: () => {
        }
      },
      secondaryButton: {
        value: '删除',
        fontColor: '#B94A3E',
        action: () => {
          const result: OperationResult = this.vm.deleteScheme(scheme.id);
          this.sync();
          this.persist();
          promptAction.showToast({ message: result.message, duration: 1400 });
        }
      }
    });
  }

  @Builder
  schemeCard(scheme: Scheme, active: boolean) {
    Column({ space: 8 }) {
      Row({ space: 10 }) {
        SchemeThumb({ scheme: scheme, thumbWidth: 82, thumbHeight: 112 })
        Column({ space: 4 }) {
          Row({ space: 6 }) {
            Text(scheme.name)
              .fontSize(16)
              .fontWeight(FontWeight.Bold)
              .fontColor('#2B2A28')
              .maxLines(1)
              .textOverflow({ overflow: TextOverflow.Ellipsis })
            if (active) {
              Text('当前')
                .fontSize(8)
                .fontColor('#FFFFFF')
                .padding({ left: 6, right: 6, top: 2, bottom: 2 })
                .backgroundColor('#C4653A')
                .borderRadius(5)
            }
          }
          Text(baseMapName(scheme.baseMap))
            .fontSize(10)
            .fontColor('#6F675D')
          Text(scheme.objects.length.toString() + ' 件物件 · ' +
            scheme.visibleCount().toString() + ' 件可见')
            .fontSize(9)
            .fontColor('#A79E93')
          Text('更新 ' + formatDateTime(scheme.updatedAt))
            .fontSize(9)
            .fontColor('#A79E93')
        }
        .alignItems(HorizontalAlign.Start)
        .layoutWeight(1)
        .height(112)

        Text('进入')
          .fontSize(10)
          .fontWeight(FontWeight.Medium)
          .fontColor('#C4653A')
          .width(54)
          .height(44)
          .textAlign(TextAlign.Center)
          .backgroundColor('#F8E9DF')
          .borderRadius(10)
          .onClick(() => {
            this.openScheme(scheme.id);
          })
      }

      Row({ space: 5 }) {
        Text(active ? '已在编辑' : '设为当前')
          .fontSize(9)
          .fontColor(active ? '#A79E93' : '#5E574F')
          .width(66)
          .height(44)
          .textAlign(TextAlign.Center)
          .backgroundColor('#F7F2EA')
          .borderRadius(8)
          .onClick(() => {
            if (!active) {
              this.switchScheme(scheme.id);
            }
          })
        Blank()
        Text('重命名')
          .fontSize(9)
          .fontColor('#5E574F')
          .width(54)
          .height(44)
          .textAlign(TextAlign.Center)
          .backgroundColor('#F7F2EA')
          .borderRadius(8)
          .onClick(() => {
            this.openRename(scheme);
          })
        Text('复制')
          .fontSize(9)
          .fontColor(this.workspace.schemes.length >= MAX_SCHEMES ? '#C4BBB0' : '#5E574F')
          .width(48)
          .height(44)
          .textAlign(TextAlign.Center)
          .backgroundColor('#F7F2EA')
          .borderRadius(8)
          .enabled(this.workspace.schemes.length < MAX_SCHEMES)
          .onClick(() => {
            this.duplicateScheme(scheme);
          })
        Text('删除')
          .fontSize(9)
          .fontColor(this.workspace.schemes.length <= 1 ? '#C4BBB0' : '#B94A3E')
          .width(48)
          .height(44)
          .textAlign(TextAlign.Center)
          .backgroundColor('#FBEDEA')
          .borderRadius(8)
          .enabled(this.workspace.schemes.length > 1)
          .onClick(() => {
            this.confirmDelete(scheme);
          })
      }
      .width('100%')
    }
    .width('100%')
    .padding(12)
    .backgroundColor('#FFFFFF')
    .borderRadius(18)
    .border({ width: active ? 1.5 : 1, color: active ? '#E0A98F' : '#EFE7DC' })
    .shadow({ radius: 9, color: '#0D000000', offsetY: 3 })
  }

  @Builder
  modalPanel() {
    Column({ space: 12 }) {
      Row() {
        Text(this.modalMode === 1 ? '重命名方案' : '新建方案')
          .fontSize(18)
          .fontWeight(FontWeight.Bold)
          .fontColor('#2B2A28')
        Blank()
        Text('×')
          .fontSize(22)
          .fontColor('#8C857B')
          .width(44)
          .height(44)
          .textAlign(TextAlign.Center)
          .onClick(() => {
            this.modalMode = 0;
          })
      }
      .width('100%')

      TextInput({ placeholder: '方案名称（最多 16 字）', text: this.draftName })
        .fontSize(13)
        .fontColor('#2B2A28')
        .placeholderColor('#B0A79B')
        .height(46)
        .backgroundColor('#F7F2EA')
        .borderRadius(12)
        .padding({ left: 12, right: 12 })
        .maxLength(16)
        .onChange((value: string) => {
          this.draftName = value;
        })

      if (this.modalMode === 2) {
        Column({ space: 6 }) {
          Text('选择空间底图')
            .fontSize(10)
            .fontColor('#8C857B')
            .width('100%')
          Row({ space: 8 }) {
            Column({ space: 3 }) {
              Text('四人间宿舍')
                .fontSize(12)
                .fontWeight(FontWeight.Medium)
                .fontColor(this.draftMap === BaseMapKind.DORM_4 ? '#FFFFFF' : '#2B2A28')
              Text('门窗 / 固定柜')
                .fontSize(8)
                .fontColor(this.draftMap === BaseMapKind.DORM_4 ? '#F3D8C8' : '#A79E93')
            }
            .layoutWeight(1)
            .height(56)
            .justifyContent(FlexAlign.Center)
            .backgroundColor(this.draftMap === BaseMapKind.DORM_4 ? '#C4653A' : '#F7F2EA')
            .borderRadius(11)
            .onClick(() => {
              this.draftMap = BaseMapKind.DORM_4;
            })
            Column({ space: 3 }) {
              Text('社团活动室')
                .fontSize(12)
                .fontWeight(FontWeight.Medium)
                .fontColor(this.draftMap === BaseMapKind.CLUB_ROOM ? '#FFFFFF' : '#2B2A28')
              Text('舞台 / 入口')
                .fontSize(8)
                .fontColor(this.draftMap === BaseMapKind.CLUB_ROOM ? '#D7E3E9' : '#A79E93')
            }
            .layoutWeight(1)
            .height(56)
            .justifyContent(FlexAlign.Center)
            .backgroundColor(this.draftMap === BaseMapKind.CLUB_ROOM ? '#5F7D8C' : '#F7F2EA')
            .borderRadius(11)
            .onClick(() => {
              this.draftMap = BaseMapKind.CLUB_ROOM;
            })
          }
          .width('100%')
        }
        .width('100%')
      }

      Row({ space: 8 }) {
        Button('取消', { type: ButtonType.Normal })
          .fontSize(12)
          .fontColor('#5E574F')
          .height(44)
          .layoutWeight(1)
          .backgroundColor('#F3EEE5')
          .borderRadius(12)
          .onClick(() => {
            this.modalMode = 0;
          })
        Button(this.modalMode === 1 ? '保存名称' : '创建方案', { type: ButtonType.Normal })
          .fontSize(12)
          .fontWeight(FontWeight.Medium)
          .fontColor('#FFFFFF')
          .height(44)
          .layoutWeight(2)
          .backgroundColor('#C4653A')
          .borderRadius(12)
          .onClick(() => {
            this.submitModal();
          })
      }
      .width('100%')
    }
    .width('88%')
    .padding(18)
    .backgroundColor('#FFFFFF')
    .borderRadius(22)
    .shadow({ radius: 24, color: '#26000000', offsetY: 10 })
  }

  build() {
    if (!this.ready) {
      Column() {
        Text('正在读取方案…')
          .fontSize(12)
          .fontColor('#8C857B')
      }
      .width('100%')
      .height('100%')
      .justifyContent(FlexAlign.Center)
      .backgroundColor('#F7F4EF')
    } else {
      Stack({ alignContent: Alignment.Center }) {
        Column() {
          TopBar({
            title: '方案管理',
            subtitle: this.workspace.schemes.length.toString() + ' / ' +
              MAX_SCHEMES.toString() + ' 份方案 · 本地保存',
            showBack: true,
            onBack: () => {
              router.back({ url: 'pages/Index' });
            }
          })

          Scroll() {
            Column({ space: 10 }) {
              Row() {
                Text('三份方案，三种生活')
                  .fontSize(17)
                  .fontWeight(FontWeight.Bold)
                  .fontColor('#2B2A28')
                Blank()
                Text('每份独立保存底图与物件')
                  .fontSize(9)
                  .fontColor('#A79E93')
              }
              .width('100%')
              .margin({ top: 4, bottom: 2 })

              ForEach(this.workspace.schemes, (scheme: Scheme) => {
                this.schemeCard(scheme, scheme.id === this.workspace.activeSchemeId)
              }, (scheme: Scheme) => scheme.id + '_' + scheme.updatedAt.toString())

              if (this.workspace.schemes.length < MAX_SCHEMES) {
                Row({ space: 8 }) {
                  Text('＋')
                    .fontSize(17)
                    .fontColor('#C4653A')
                  Text('新建一份空白方案')
                    .fontSize(12)
                    .fontColor('#C4653A')
                }
                .width('100%')
                .height(50)
                .justifyContent(FlexAlign.Center)
                .border({ width: 1, color: '#E3C9BA', style: BorderStyle.Dashed })
                .borderRadius(14)
                .onClick(() => {
                  this.openNew();
                })
              }
              Row().height(70)
            }
            .width('100%')
            .padding({ left: 16, right: 16 })
          }
          .layoutWeight(1)
          .scrollBar(BarState.Off)

          Row({ space: 10 }) {
            Text('三份方案可随时切换，数据每次操作后自动保存')
              .fontSize(8)
              .fontColor('#B0A79B')
              .layoutWeight(1)
            Button('新建方案', { type: ButtonType.Normal })
              .fontSize(12)
              .fontWeight(FontWeight.Medium)
              .fontColor('#FFFFFF')
              .height(44)
              .width(112)
              .backgroundColor(this.workspace.schemes.length >= MAX_SCHEMES ? '#D8CFC4' : '#C4653A')
              .borderRadius(13)
              .enabled(this.workspace.schemes.length < MAX_SCHEMES)
              .onClick(() => {
                this.openNew();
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

        if (this.modalMode !== 0) {
          Column() {
            this.modalPanel()
          }
          .width('100%')
          .height('100%')
          .justifyContent(FlexAlign.Center)
          .backgroundColor('#66000000')
          .onClick(() => {
            this.modalMode = 0;
          })
        }
      }
      .width('100%')
      .height('100%')
    }
  }
}
