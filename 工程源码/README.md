# 方寸 FangCun

> 主题二 · 空间造物局 —— 可拖拽的二维空间布局编辑器  
> HarmonyOS · ArkTS · ArkUI · Stage 模型 · 本地优先

《方寸》把宿舍、社团活动室、小型展位的布置收敛成"在二维底图上摆物件、随时反悔、多方案对比"。用户选择空间底图，从物件库把床、书桌、衣柜、台灯、绿植、地毯、置物架、椅子放进画布，单指拖动、双指缩放、按 15° 旋转，配合图层顺序、30 步撤销重做，把方案存成 A/B/C 三份；关闭应用再打开，方案与设置原样恢复。

## 一、功能一览

| 模块 | 能力 |
| --- | --- |
| 空间底图 | `DORM_4` 四人间宿舍（门、窗、固定衣柜、阳台门）、`CLUB_ROOM` 社团活动室（舞台、入口、储物、窗），几何绘制，逻辑尺寸 360 × 640 |
| 物件库 | 8 种物件：床 / 书桌 / 衣柜 / 台灯 / 绿植 / 地毯 / 置物架 / 椅子；含默认尺寸、分类、颜色、形状、是否可旋转 |
| 编辑操作 | 点选添加、点击选中（橙色边框 + 四角控制点）、`PanGesture` 拖动、`PinchGesture` 0.5×–2.0× 缩放、属性面板 ±15° 旋转、二次确认删除 |
| 边界与网格 | 旋转后包围盒参与边界钳制；10 格网格吸附开关；网格显示开关 |
| 图层 | 当前方案全部物件按 z 序排列（顶层在上），上移 / 下移 / 置顶 / 置底、可见性切换、点击图层同步选中 |
| 撤销重做 | 命令栈最多 30 步，覆盖添加、删除、移动、缩放、旋转、图层调整与可见性；顶部实时显示可撤销 / 可重做步数 |
| 方案管理 | 3 份方案上限；新建（选底图）、重命名、复制、删除；卡片含几何缩略图、物件数、更新时间 |
| 持久化 | `@kit.ArkData` Preferences 单键 JSON 存整个工作区；JSON 损坏 / 版本不符 / 字段缺失时回落示例工作区；冷启动先恢复再加载首页 |
| 设置 | 网格吸附、显示网格、默认底图、清空所有数据（二次确认） |
| 关于 | 版本、技术栈、四步操作说明、手势与键盘快捷键 |

## 二、页面

| 文件 | 页面 | 入口 |
| --- | --- | --- |
| `pages/Index.ets` | 首页 / 方案库 | 应用启动页 |
| `pages/EditorPage.ets` | 编辑器 | 首页当前方案卡 / 方案卡 |
| `pages/LayersPage.ets` | 图层管理 | 编辑器顶部"图层" |
| `pages/SchemesPage.ets` | 方案管理 | 首页"管理" / 底部"方案" |
| `pages/SettingsPage.ets` | 设置 | 首页右上"设置" / 底部"设置" |
| `pages/AboutPage.ets` | 关于 | 首页右上"关于" / 底部"关于" |

六个页面都是独立 `@Entry`，可直接用 Previewer `-url pages/Xxx` 打开。

## 三、目录结构

```
entry/src/main/ets/
├── model/
│   ├── Types.ets            # 枚举、常量、物件规格、格式化
│   ├── BaseMaps.ets         # 两种底图与门窗/固定区定义
│   ├── LayoutObject.ets     # @Observed 物件实体
│   ├── Scheme.ets           # 方案实体与 z 序整理
│   └── Workspace.ets        # 工作区聚合根 + AppSettings
├── engine/
│   ├── Geometry.ets         # 纯函数：钳制、吸附、旋转包围盒、缩放
│   ├── CommandStack.ets     # 纯逻辑：30 步命令栈
│   └── LayoutValidator.ets  # 纯函数：越界、尺寸、重叠检测
├── repository/
│   ├── IWorkspaceRepository.ets
│   ├── PreferencesWorkspaceRepository.ets
│   ├── InMemoryWorkspaceRepository.ets
│   ├── WorkspaceCodec.ets   # 手写 DTO 编解码与损坏回落
│   └── DemoSeed.ets         # 3 份示例方案
├── viewmodel/
│   ├── EditorViewModel.ets  # 全部编辑命令与撤销重做
│   └── AppContext.ets       # 单例装配、冷启动恢复、超时降级
├── components/
│   ├── CanvasBoard.ets      # 底图、物件、手势、选中框
│   ├── ObjectChip.ets       # 物件库条目
│   ├── LayerRow.ets         # 图层行
│   ├── SchemeThumb.ets      # 几何缩略图
│   └── TopBar.ets           # 通用顶栏
└── pages/                   # 六个独立 @Entry 页面
entry/src/test/              # List.test.ets + 3 个测试文件，18 条用例
```

## 四、构建与测试

```bash
# 构建
/Users/yushu/大作业/_harmony_tools/build.sh /Users/yushu/DevEcoStudioProjects/SpaceWorkshop

# 本地单元测试（Previewer 内真实执行）
/Users/yushu/大作业/_harmony_tools/test.sh /Users/yushu/DevEcoStudioProjects/SpaceWorkshop
```

最近一次结果：

- 构建：`BUILD SUCCESSFUL`
- 单测：`Tests run: 18, Failure: 0, Error: 0, Pass: 18, Ignore: 0`

## 五、截图

| 文件 | 说明 |
| --- | --- |
| `screenshots/01-home.jpg` | 首页：品牌区、当前方案大卡、3 份方案列表、底部导航 |
| `screenshots/02-editor.jpg` | 编辑器：底图网格、8 件物件、选中控制点、8 种物件库 |
| `screenshots/03-layers.jpg` | 图层管理：方案速览、当前选中、图层行与排序按钮 |
| `screenshots/04-schemes.jpg` | 方案管理：3 张方案卡、进入/重命名/复制/删除 |
| `screenshots/05-settings.jpg` | 设置：网格开关、默认底图、Preferences 存储统计、清空数据 |
| `screenshots/06-about.jpg` | 关于：版本、技术栈、四步操作说明 |

全部为 1080 × 2340 离屏渲染真实截图，未使用图片素材。

## 六、设计要点

- **纯逻辑可测**：`model/` 与 `engine/` 不 import 任何 `@kit.*`，本地单测直接引用。
- **快照命令**：每次编辑保存操作前/后的完整 `Workspace` 快照，撤销重做只替换引用，30 步上限由 `CommandStack` 统一裁剪。
- **旋转后包围盒**：边界钳制先用 `rotatedExtent` 计算旋转后的轴对齐包围盒，避免 45° 物件露边。
- **损坏回落**：`WorkspaceCodec` 对版本、方案数、物件字段逐项白名单校验，任一异常都返回示例工作区，不抛异常。
- **冷启动**：`EntryAbility` 在 `loadContent` 前 `await AppContext.ensure`，真机不会先闪默认态；Previewer 无 Ability 上下文时由 1.5s 超时降级到内存仓储。
