# 《方寸》报告素材

> 工程路径：`/Users/yushu/DevEcoStudioProjects/SpaceWorkshop`  
> 生成时间：2026-12-02  
> 本文所有方法名、文件路径、行号、测试名与 commit 哈希均可在工程中直接核对。

## 1. 项目简介（面向谁、解决什么问题、主要操作流程）

《方寸》是一款面向学生、宿管、社团干事与小型展位摊主的 HarmonyOS 二维空间布局编辑器。它的目标不是做专业 3D 建模，而是把"这间房怎么摆"做得足够轻：4 人间的床和书桌会不会打架、社团活动室的椅子会不会挡住入口——这些问题的共同点是**需要反复试错，且成本应接近为零**。纸笔草图改一次要重画，3D 软件学习成本又高；《方寸》把试错成本压缩成一次拖动、一次撤销。

应用提供两种按真实比例绘制的空间底图：`DORM_4` 四人间宿舍（含门、窗、固定衣柜区、阳台门）与 `CLUB_ROOM` 社团活动室（含舞台区、入口、储物区、窗），逻辑尺寸统一为 360×640。物件库提供床、书桌、衣柜、台灯、绿植、地毯、置物架、椅子 8 种物件，每种都有默认尺寸、分类颜色、形状和是否可旋转的规则。用户从底部物件库点选物件后，物件出现在画布中心偏下并自动选中；单指拖动实时跟随，双指捏合在 0.5×–2.0× 之间缩放，属性面板按 15° 步进旋转；所有操作都受边界钳制与可选 10 格网格吸附约束。图层面板按 z 序列出当前方案全部物件，支持上移、下移、置顶、置底与可见性切换；命令栈最多保留 30 步，覆盖添加、删除、移动、缩放、旋转、图层调整与可见性，顶部实时显示可撤销/可重做步数。

方案维度上，应用最多保存 3 份方案（A/B/C），支持新建时选择底图、重命名、复制、删除与切换；每份方案有几何块拼成的缩略图、物件数与更新时间。整个工作区（方案列表、每份方案的物件、当前方案 id、设置项）通过 `@kit.ArkData` 的 Preferences 存成单键 JSON；冷启动时 `EntryAbility` 先 `await AppContext.ensure(this.context)` 再 `loadContent`，损坏或字段缺失的数据由 `WorkspaceCodec.decodeWorkspace` 整体回落示例工作区。主要操作流程可以概括为：**首页选方案 → 进编辑器 → 选底图/放物件 → 拖动缩放旋转 → 调图层 → 撤销重做 → 保存 → 方案切换/复制 → 重启恢复**。

## 2. 需求完成情况

| 需求 | 状态 | 用户怎么操作 | 出现什么结果 |
| --- | --- | --- | --- |
| 2.1 两种空间底图 | 已完成 | 首页当前方案卡进入编辑器；方案管理新建时选择底图 | 四人间宿舍 / 社团活动室按 360×640 几何绘制，含门窗、固定区/舞台、入口 |
| 2.2 8 种物件 | 已完成 | 编辑器底部"物件库"点选 | 床、书桌、衣柜、台灯、绿植、地毯、置物架、椅子；各有默认尺寸、颜色、分类、是否可旋转 |
| 2.3 添加 | 已完成 | 点物件库条目 | 出现在画布中心偏下，自动选中，Toast 提示 |
| 2.3 选中 | 已完成 | 点击画布物件 | 2vp 橙色边框 + 四角 8×8 控制点，底部切到属性面板 |
| 2.3 移动 | 已完成 | 单指拖动 | 视觉实时跟随；松手吸附/钳制后提交一次命令 |
| 2.3 缩放 | 已完成 | 双指捏合 | 保持宽高比，限制 0.5×–2.0×，并重新钳制边界 |
| 2.3 旋转 | 已完成 | 属性面板 −15° / +15° | 按 15° 步进旋转；地毯拒绝并提示 |
| 2.3 删除 | 已完成 | 属性面板"删除" | `AlertDialog` 二次确认后删除，可撤销 |
| 2.3 边界约束 | 已完成 | 拖到画布外 | 以旋转后包围盒钳制在可用区，不露边 |
| 2.3 网格吸附 | 已完成 | 设置页/工具条开关 | 开启时坐标吸附到 10 格；关闭时自由移动 |
| 2.4 图层 | 已完成 | 编辑器"图层"进入图层面板 | 按 z 序列出全部物件，支持上移/下移/置顶/置底、可见性、点击选中联动 |
| 2.5 撤销/重做 30 步 | 已完成 | 顶部 ↺ / ↻ 或快捷键 | 覆盖添加/删除/移动/缩放/旋转/图层/可见性；顶部显示可撤销/可重做步数 |
| 2.6 3 份方案 | 已完成 | 首页"管理"或底部"方案" | 卡片式 3 份方案；新建、重命名、复制、删除、切换；超 3 份提示原因码 |
| 2.7 Preferences 持久化 | 已完成 | 顶栏"保存"或任意编辑动作后自动保存 | 整个工作区写入单键 JSON；重启恢复；损坏回落示例 |
| 2.8 设置 | 已完成 | 设置页 | 网格吸附、显示网格、默认底图、清空数据（二次确认） |
| 3. 六个独立页面 | 已完成 | 首页/编辑器/图层/方案/设置/关于 | 6 个 `@Entry`，均可直接 `-url pages/Xxx` 打开 |
| 5. 至少 6 条单测 | 已完成（18 条） | 运行 `test.sh` | `Tests run: 18, Failure: 0, Error: 0, Pass: 18, Ignore: 0` |
| 6–8 张真实截图 | 已完成（6 张） | 运行 `snap.sh` | `screenshots/01-home.jpg` 至 `06-about.jpg`，均 1080×2340 |
| 真实 Git 仓库 ≥6 次提交 | 已完成（10 次代码/测试/配置/样式提交 + 文档/截图提交） | `git log --oneline` | 见第 11 节 |

## 3. 整体架构（分层、模块、数据流；一次典型操作的完整链路）

工程按六层单向依赖组织：

```
pages  →  components  →  viewmodel  →  repository  →  engine  →  model
```

- **pages**：6 个 `@Entry` 页面，只负责布局、路由、Toast/AlertDialog 与把用户回调转给 ViewModel。
- **components**：`CanvasBoard`、`ObjectChip`、`LayerRow`、`SchemeThumb`、`TopBar`；画布的手势预览放在组件内部，避免手势期间整页重建。
- **viewmodel**：`EditorViewModel` 是唯一的编辑状态入口；`AppContext` 负责单例装配、启动恢复、持久化调度。
- **repository**：`IWorkspaceRepository` 抽象 + Preferences / InMemory 两个实现 + `WorkspaceCodec` 编解码 + `DemoSeed` 示例数据。
- **engine**：纯函数/纯数据结构，包含几何钳制、命令栈、布局校验。
- **model**：枚举、物件规格、底图、`LayoutObject`、`Scheme`、`Workspace`。

**一次"拖动床"的完整链路**：

1. `CanvasBoard.ets` 中 `CanvasObjectView` 的 `PanGesture.onActionUpdate` 把 `event.offsetX/offsetY` 写进组件 `@State dragX/dragY`，画面实时跟随，不进全局状态。
2. `onActionEnd` 把位移除以 `boardScale` 换回逻辑坐标，调用页面传入的 `onMoveCommit(objectId, targetX, targetY)`（`CanvasBoard.ets:137-152`）。
3. `EditorPage.handleMove`（`EditorPage.ets:126`）调用 `EditorViewModel.moveObject`。
4. `EditorViewModel.moveObject`（`EditorViewModel.ets:193`）先克隆 `before`，再 `snapToGrid`、`clampPosition`，比较坐标是否变化；变化才修改物件、更新 `updatedAt`、调用 `commit`。
5. `commit`（`EditorViewModel.ets:114`）生成 `SnapshotCommand(before, after)`，交给 `CommandStack.push`；`push` 执行命令、压栈、超过 30 步丢弃最早记录、清空重做栈（`CommandStack.ets:23`）。
6. `EditorPage.syncFromVm` 把 `vm.getWorkspace().clone()` 赋给 `@State workspace`，ArkUI 重建 `CanvasBoard`。
7. `persist(false)` 异步调用 `AppContext.persist()` → `PreferencesWorkspaceRepository.save()` → `encodeWorkspace()` → `store.put + flush`。
8. 顶部"可撤销 N 步 / 可重做 M 步"随 `undoCount/redoCount` 更新。

## 4. 模块划分表

| 模块 | 职责 | 输入 | 输出 | 负责人 |
| --- | --- | --- | --- | --- |
| `model/Types.ets` | 枚举、常量、8 种物件规格、格式化 | 物件 kind | ObjectSpec / 常量 | 本人 |
| `model/BaseMaps.ets` | 两种底图与 Zone 定义 | BaseMapKind | BaseMapDef | 本人 |
| `model/LayoutObject.ets` | 物件实体、克隆、scaleFactor | 构造函数参数 | LayoutObject | 本人 |
| `model/Scheme.ets` | 方案实体、z 序、查找 | objects | Scheme | 本人 |
| `model/Workspace.ets` | 聚合根、设置、当前方案 | schemes | Workspace | 本人 |
| `engine/Geometry.ets` | 钳制、吸附、旋转包围盒、缩放 | 坐标/尺寸/角度 | Vec2 / Size2 / Rect | 本人 |
| `engine/CommandStack.ets` | 30 步撤销重做栈 | Command | 栈计数/执行结果 | 本人 |
| `engine/LayoutValidator.ets` | 越界、尺寸、重叠检测 | LayoutObject[] | ValidationIssue[] | 本人 |
| `repository/WorkspaceCodec.ets` | JSON 编解码、白名单校验 | string / Workspace | Workspace / string | 本人 |
| `repository/PreferencesWorkspaceRepository.ets` | Preferences 读写 | Workspace / context | Promise | 本人 |
| `repository/InMemoryWorkspaceRepository.ets` | 测试/降级仓储 | Workspace | Promise | 本人 |
| `repository/DemoSeed.ets` | 3 份示例方案 | 无 | Workspace | 本人 |
| `viewmodel/EditorViewModel.ets` | 编辑命令、选中、撤销重做、方案 CRUD | 用户操作 | Workspace 快照 | 本人 |
| `viewmodel/AppContext.ets` | 单例、启动恢复、超时降级、持久化 | UIAbilityContext | Workspace / EditorViewModel | 本人 |
| `components/CanvasBoard.ets` | 底图、网格、物件、Pan/Pinch、选中框 | Scheme / 回调 | UI | 本人 |
| `pages/*.ets` | 6 个页面编排、路由、提示 | 用户操作 | UI | 本人 |
| `entry/src/test/*.test.ets` | 18 条纯逻辑单测 | 纯逻辑模块 | 测试结果 | 本人 |

## 5. 本人职责

本项目为个人独立完成，职责覆盖从需求到交付的全过程：

- **架构与工程**：设计六层结构与纯逻辑边界；初始化 Stage 工程、路由表 `entry/src/main/resources/base/profile/main_pages.json`、应用名"方寸"与品牌色。
- **领域模型**：编写 `model/Types.ets`、`BaseMaps.ets`、`LayoutObject.ets`、`Scheme.ets`、`Workspace.ets`，确定 8 种物件规格、两种底图 Zone、`zIndex` 数组顺序语义。
- **纯逻辑引擎**：实现 `engine/Geometry.ets` 的 `clampPosition` 旋转包围盒钳制、`engine/CommandStack.ets` 的 30 步栈、`engine/LayoutValidator.ets` 的重叠检测。
- **仓储与恢复**：实现 `WorkspaceCodec` 手写 DTO 编解码、`PreferencesWorkspaceRepository`、`InMemoryWorkspaceRepository`、`DemoSeed` 3 份示例方案；在 `AppContext` 中加入 1.5s 超时降级与 `EntryAbility` 启动前恢复。
- **编辑器逻辑**：实现 `EditorViewModel` 全部命令：`addObject`、`moveObject`、`resizeObject`、`rotateObjectBy`、`deleteObject`、`moveLayer`、`toggleVisibility`、`createScheme`、`duplicateScheme`、`deleteScheme` 等。
- **UI/交互**：实现 `CanvasBoard` 的 PanGesture + PinchGesture、选中框、四角控制点；实现 6 个页面与首页/方案卡/图层行/物件库/顶栏组件。
- **测试**：编写 18 条 Local Unit Test，覆盖正常、边界、异常。
- **交付**：6 张 1080×2340 离屏截图、README、需求说明书、架构说明、本报告素材、9 次代码、测试与配置 Git 提交。

关键设计决定：

1. **快照命令而非字段 diff**：撤销重做直接替换整个 `Workspace`，避免手写每种命令的逆操作。
2. **旋转包围盒钳制**：`clampPosition` 用 `rotatedExtent` 计算旋转后的 AABB，45° 长条也不露边。
3. **单键 JSON 持久化**：一次 `put + flush` 写整个工作区，避免多键半更新。
4. **Ability 先恢复再加载 UI**：`EntryAbility` 中 `ensure` 完成后再 `loadContent`，真机不闪默认态。
5. **Previewer 降级**：`loadWithTimeout` 1.5s 超时后使用内存仓储，保证离屏截图与单测环境可运行。

## 6. 功能设计（一条核心业务的完整流程：输入→处理→判断→结果，含边界）

以"从物件库添加一张床"为例：

- **输入**：用户在 `EditorPage` 底部物件库点击"床"（`ObjectChip` 的 `onPick(ObjectKind.BED)`）。
- **进入命令**：`EditorPage.addObject(kind)` 调用 `EditorViewModel.addObject(kind)`（`EditorViewModel.ets:170`）。
- **前置判断**：`activeScheme()` 为 null 时直接返回 false，不产生命令。
- **构造物件**：从 `objectSpecOf(ObjectKind.BED)` 取默认尺寸 140×80、颜色 `#6F8A78`、名称"床"。
- **初始位置**：`rawX=(360-140)/2=110`，`rawY=640*0.62-40=356.8`，落在画布中心偏下。
- **网格吸附**：若 `settings.gridSnap` 为 true，`snapToGrid` 把 x/y 取整到 10 的倍数；否则保留原值。
- **边界判断**：`clampPosition` 先算旋转包围盒（初始 0°，即 140×80），把中心点限制在 `[70, 290] × [40, 600]`，得到左上角。
- **写入方案**：物件 `zIndex = scheme.nextZIndex()`，push 进 `objects`，`updatedAt=Date.now()`，`selectedId=object.id`。
- **提交命令**：`commit('添加 床', before)` 克隆 after，压入 `CommandStack`；超过 30 步时丢弃最早一步。
- **结果**：页面刷新，床出现在画布中心偏下并带橙色选中框；底部切到属性面板；顶部"可撤销 1 步"。
- **边界分支**：如果当前方案不存在 → 返回 false，不崩溃；如果添加后第 31 步 → 最早一步被丢弃；如果之后撤销 → 床消失，重做 → 床以同一 id/坐标/尺寸恢复。

## 7. 数据模型表

| 类名 | 关键字段与类型 | 业务含义 | 存储读取方式 |
| --- | --- | --- | --- |
| `LayoutObject` | `id:string`、`kind:ObjectKind`、`name:string`、`x/y:number`、`width/height:number`、`rotation:number`、`visible:boolean`、`zIndex:number`、`color:string` | 画布上的一个物件实例 | 经 `WorkspaceCodec.encodeObject` 写入 `ObjectDto`；`decodeObject` 校验后重建 |
| `Scheme` | `id:string`、`name:string`、`baseMap:BaseMapKind`、`objects:LayoutObject[]`、`createdAt:number`、`updatedAt:number` | 一份布局方案 | `encodeScheme` / `decodeScheme`；`objects` 数组顺序即 z 序 |
| `Workspace` | `schemes:Scheme[]`、`activeSchemeId:string`、`settings:AppSettings` | 工作区聚合根，一次持久化单位 | 顶层 `WorkspaceDto`； Preferences key `fangcun_workspace_v2` |
| `AppSettings` | `gridSnap:boolean`、`showGrid:boolean`、`defaultBaseMap:BaseMapKind` | 编辑偏好 | `SettingsDto`；非法时 `decodeSettings` 返回默认 |
| `BaseMapDef` | `kind`、`name`、`subtitle`、`width/height`、`accent`、`tip`、`zones:ZoneDef[]` | 底图几何描述 | 不持久化，由 `baseMapOf(kind)` 常量提供 |
| `ZoneDef` | `x/y/width/height:number`、`label:string`、`kind:ZoneKind` | 门/窗/固定区/舞台 | 不持久化 |
| `ValidationIssue` | `objectId:string`、`code:IssueCode`、`message:string` | 布局体检结果 | 运行时生成 |
| `OperationResult` | `ok:boolean`、`code:OpCode`、`message:string` | 方案操作结果与原因码 | 运行时返回 |

## 8. 接口表

| 方法签名 | 入参 | 返回值 | 异常与边界处理 |
| --- | --- | --- | --- |
| `IWorkspaceRepository.load(): Promise<Workspace \| null>` | 无 | 工作区或 null | Preferences 异常返回 null；损坏由 Codec 回落 |
| `IWorkspaceRepository.save(workspace: Workspace): Promise<void>` | 工作区 | 无 | 写入失败抛异常，由 `persist()` 捕获返回 false |
| `IWorkspaceRepository.clear(): Promise<void>` | 无 | 无 | 删除 key 并 flush；失败不阻断页面 |
| `EditorViewModel.addObject(kind: ObjectKind): boolean` | 物件类型 | 是否成功 | 无当前方案返回 false |
| `EditorViewModel.moveObject(id: string, x: number, y: number): boolean` | 物件 id、目标坐标 | 是否成功 | id 不存在 false；吸附+钳制；坐标相同不产生命令 |
| `EditorViewModel.resizeObject(id: string, targetWidth: number): boolean` | 目标宽度 | 是否成功 | 比例钳制 0.5–2.0；保持宽高比 |
| `EditorViewModel.rotateObjectBy(id: string, delta: number): boolean` | 角度增量 | 是否成功 | 地毯返回 false；按 15° 步进由页面传入 |
| `EditorViewModel.deleteObject(id: string): boolean` | 物件 id | 是否成功 | id 不存在 false；删除后 normalizeZ |
| `EditorViewModel.moveLayer(id: string, action: LayerAction): boolean` | 图层动作 | 是否成功 | 到边界返回 false |
| `EditorViewModel.createScheme(baseMap: BaseMapKind, name: string): OperationResult` | 底图、名称 | 结果码 | 超 3 份 `LIMIT_REACHED`；空名 `INVALID_NAME` |
| `EditorViewModel.duplicateScheme(id: string): OperationResult` | 方案 id | 结果码 | 超限/不存在给原因码 |
| `EditorViewModel.deleteScheme(id: string): OperationResult` | 方案 id | 结果码 | 最后一份 `LAST_SCHEME` |
| `Geometry.clampPosition(x,y,w,h,rotation,cw,ch): Vec2` | 坐标/尺寸/角度/画布 | 钳制后坐标 | 旋转包围盒；物件大于画布时居中 |
| `Geometry.snapToGrid(value: number, enabled: boolean, grid: number): number` | 原值、开关、格宽 | 吸附后值 | 关闭或 grid≤0 原样返回 |
| `CommandStack.push(command: Command): void` | 命令 | 无 | 超 30 步丢弃最早；清空 redo |
| `WorkspaceCodec.decodeWorkspace(raw: string): Workspace` | JSON 字符串 | 工作区 | 任何异常返回示例工作区 |
| `AppContext.ensure(context: common.UIAbilityContext): Promise<void>` | Ability 上下文 | 无 | Preferences 超时/失败降级内存 |

## 9. 核心代码

### 9.1 旋转包围盒边界钳制

文件：`entry/src/main/ets/engine/Geometry.ets`，方法：`clampPosition`（第 64–85 行）。

```ts
export function clampPosition(x: number, y: number, width: number, height: number,
  rotation: number, canvasWidth: number, canvasHeight: number): Vec2 {
  const extent: Size2 = rotatedExtent(width, height, rotation);
  const halfWidth: number = width / 2;
  const halfHeight: number = height / 2;
  const centerX: number = x + halfWidth;
  const centerY: number = y + halfHeight;

  let finalCenterX: number;
  let finalCenterY: number;
  if (extent.width >= canvasWidth) {
    finalCenterX = canvasWidth / 2;
  } else {
    finalCenterX = clamp(centerX, extent.width / 2, canvasWidth - extent.width / 2);
  }
  if (extent.height >= canvasHeight) {
    finalCenterY = canvasHeight / 2;
  } else {
    finalCenterY = clamp(centerY, extent.height / 2, canvasHeight - extent.height / 2);
  }
  return { x: finalCenterX - halfWidth, y: finalCenterY - halfHeight };
}
```

解决的问题：普通边界判断只考虑 `x/y/width/height`，物件旋转 45° 后包围盒会变大，仍可能露边。这段代码先用 `rotatedExtent` 求旋转后 AABB 的宽高，再以**中心点**为基准做钳制；如果物件本身比画布还大，则直接居中，避免 `min > max` 导致异常。

### 9.2 快照命令与 30 步栈

文件：`entry/src/main/ets/viewmodel/EditorViewModel.ets`，方法：`commit`（第 114–121 行）。

```ts
private commit(label: string, before: Workspace): void {
  const after: Workspace = this.workspace.clone();
  const command: SnapshotCommand = new SnapshotCommand(label, before, after,
    (workspace: Workspace): void => {
      this.applySnapshot(workspace);
    });
  this.stack.push(command);
}
```

解决的问题：移动、缩放、旋转、图层、可见性、添加、删除都可能有不同的"逆操作"，逐一手写容易漏。这里统一保存操作前后的完整 `Workspace` 克隆，`SnapshotCommand.execute/undo` 只替换引用；`CommandStack.push` 负责执行、压栈、超过 30 条 `shift()` 丢弃最早记录、清空 redo 栈。`CommandStack.ets:23-30` 的 `while (undoStack.length > limit) shift()` 是 30 步上限的唯一实现点。

### 9.3 损坏 JSON 的安全回落

文件：`entry/src/main/ets/repository/WorkspaceCodec.ets`，方法：`decodeWorkspace`（第 181–221 行）。

```ts
export function decodeWorkspace(raw: string): Workspace {
  if (typeof raw !== 'string' || raw.length === 0) {
    return createDemoWorkspace();
  }
  try {
    const dto: WorkspaceDto = JSON.parse(raw) as WorkspaceDto;
    if (dto === null || dto === undefined) {
      return createDemoWorkspace();
    }
    if (dto.version !== WORKSPACE_VERSION) {
      return createDemoWorkspace();
    }
    if (!Array.isArray(dto.schemes) || dto.schemes.length === 0 ||
      dto.schemes.length > MAX_SCHEMES) {
      return createDemoWorkspace();
    }
    const schemes: Scheme[] = [];
    for (let i = 0; i < dto.schemes.length; i++) {
      const scheme: Scheme | null = decodeScheme(dto.schemes[i]);
      if (scheme === null) {
        return createDemoWorkspace();
      }
      schemes.push(scheme);
    }
    let activeId: string = typeof dto.activeSchemeId === 'string' ? dto.activeSchemeId : '';
    let activeFound: boolean = false;
    for (let i = 0; i < schemes.length; i++) {
      if (schemes[i].id === activeId) {
        activeFound = true;
        break;
      }
    }
    if (!activeFound) {
      activeId = schemes[0].id;
    }
    const settings: AppSettings = decodeSettings(dto.settings);
    return new Workspace(schemes, activeId, settings);
  } catch (error) {
    return createDemoWorkspace();
  }
}
```

解决的问题：Preferences 中可能存在旧版本、手改坏、字段缺失或方案数超限的数据。入口先检查原始字符串，`JSON.parse` 外层 try/catch 兜底；内部逐项检查版本、方案数、每个物件字段，任一不合法直接返回示例工作区。这个函数在 `PreferencesWorkspaceRepository.load`（第 21–31 行）中被调用，保证页面拿到的一定是可渲染的 `Workspace`。

## 10. 技术应用

| 能力 | 用法 | 为什么这样选 | 限制/处理 |
| --- | --- | --- | --- |
| ArkTS 严格类型 | interface/class/enum，无 `any`、无动态索引、无 `Object.assign` | 编译期发现字段错误，便于报告核对 | 对象字面量必须显式接口；DTO 手写字段 |
| ArkUI 声明式 UI | `@Entry @Component struct`、`@Builder`、`ForEach`、`Stack/Row/Column` | 页面即状态函数，截图与真机一致 | 深层对象变更不自动刷新 → 用整体替换 |
| 状态管理 V1 | `@State` / `@Prop` / `@Observed` | V1 在 API 26 稳定，语法直接 | 嵌套数组需 `clone()` 后整体赋值 |
| 手势 | `PanGesture` + `PinchGesture` + `GestureGroup(Parallel)` | 原生手势，无需第三方库 | 手势中只做本地预览，松手提交一次命令 |
| Preferences | `@kit.ArkData` 的 `getPreferences` / `put` / `flush` | 系统能力，零依赖，适合小工作区 | 单条 JSON 不宜过大；Previewer 无 Ability 上下文时超时降级 |
| 路由 | `@ohos.router` 的 `pushUrl/back` | 6 个独立 `@Entry` 页面可直接打开 | Previewer 直接打开时无返回栈 → 使用 `back({url})` |
| 本地单测 | `@ohos/hypium`，`entry/src/test/List.test.ets` | 纯逻辑层零系统依赖，可在 Previewer 真实执行 | 测试文件不能 import 页面或 `@kit.*` |
| 离屏截图 | DevEco Previewer + WebSocket 抓帧 | 不打开 GUI，不抢桌面 | 只取首帧附近画面，页面需首帧有内容 → 启动前恢复数据 |

## 11. Git 提交记录（真实 `git log`）

| 短哈希 | 说明 | 涉及文件 |
| --- | --- | --- |
| `0022788` | chore: 初始化方寸 HarmonyOS Stage 工程与品牌资源 | `.gitignore`、`AppScope/`、`build-profile.json5`、`entry/build-profile.json5`、`entry/src/main/module.json5`、`entry/src/main/resources/` |
| `d62428a` | feat: 建立物件、方案、工作区领域模型与两种底图 | `entry/src/main/ets/model/Types.ets`、`BaseMaps.ets`、`LayoutObject.ets`、`Scheme.ets`、`Workspace.ets` |
| `066aec7` | feat: 实现几何钳制、命令栈与布局校验纯逻辑引擎 | `entry/src/main/ets/engine/Geometry.ets`、`CommandStack.ets`、`LayoutValidator.ets` |
| `0e17d4a` | feat: 实现 Preferences 仓储、JSON 编解码与示例工作区 | `entry/src/main/ets/repository/IWorkspaceRepository.ets`、`PreferencesWorkspaceRepository.ets`、`InMemoryWorkspaceRepository.ets`、`WorkspaceCodec.ets`、`DemoSeed.ets` |
| `98acad3` | feat: 实现编辑器 ViewModel 与应用级单例装配 | `entry/src/main/ets/viewmodel/EditorViewModel.ets`、`AppContext.ets`、`entry/src/main/ets/entryability/EntryAbility.ets` |
| `9a362ef` | feat: 实现画布手势、物件库、图层行与方案缩略图组件 | `entry/src/main/ets/components/CanvasBoard.ets`、`ObjectChip.ets`、`LayerRow.ets`、`SchemeThumb.ets`、`TopBar.ets` |
| `a728c98` | feat: 完成六个独立页面与路由导航 | `entry/src/main/ets/pages/Index.ets`、`EditorPage.ets`、`LayersPage.ets`、`SchemesPage.ets`、`SettingsPage.ets`、`AboutPage.ets` |
| `1eef7c6` | test: 覆盖正常、边界、异常场景的 18 条本地单元测试 | `entry/src/test/List.test.ets`、`Geometry.test.ets`、`Editor.test.ets`、`Persistence.test.ets` |
| `ae7407f` | chore: 补充 entry 模块依赖、Mock 配置与忽略文件 | `entry/oh-package.json5`、`entry/src/mock/mock-config.json5`、`entry/.gitignore` |
| `f164f19` | style: 统一主要触控目标为 44vp 并更新六张截图 | `entry/src/main/ets/components/TopBar.ets`、`LayerRow.ets`、`ObjectChip.ets`、`entry/src/main/ets/pages/EditorPage.ets`、`SchemesPage.ets`、`screenshots/` |

上表 10 条为代码、测试与工程配置提交；文档与截图另行提交。全部提交可在工程根目录执行 `git log --oneline` 核对，短哈希、说明与文件清单均来自真实仓库。

## 12. Mock 测试设计

测试入口：`entry/src/test/List.test.ets`，三个 suite 共 18 条用例；所有测试只 import `model` / `engine` / `repository` 纯逻辑，不 import 页面或 `@kit.*`。

| 用例名（真实） | 验证什么 | 为什么选这个输入 |
| --- | --- | --- |
| `addObject_increases_count_and_selects_new_object` | 添加物件后数量 +1、选中 id 正确 | 使用 `LAMP` 作为新物件，尺寸小、不依赖已有布局 |
| `move_then_undo_restores_coordinates` | 移动后坐标更新、撤销恢复 | 移动 `d1_bed_a` 到 (100,200)，数值明确可断言 |
| `undo_redo_restores_full_state` | 撤销/重做恢复完整状态、redo 栈清空 | 连续添加两个物件，验证多步状态 |
| `resize_below_minimum_is_clamped_to_half_scale` | 缩放到下限以下被钳制为 0.5× | 目标宽度 5，远小于最小 70 |
| `command_stack_keeps_only_thirty_steps` | 超过 30 步丢弃最早记录 | push 35 条 `CounterCommand`，断言 undoCount=30、最终计数=5 |
| `delete_missing_object_returns_false` | 删除不存在 id 返回 false 且不产生命令 | 传入 `not_exists_id`，覆盖异常分支 |
| `scheme_limit_rejects_creation_with_reason_code` | 第 4 份方案被拒绝并返回原因码 | 示例工作区已有 3 份，直接 create |
| `rug_cannot_rotate_but_bed_can` | 地毯不可旋转、床可旋转 | 地毯是规格中 `rotatable=false` 的唯一物件 |
| `layer_top_and_undo_restore_order` | 置顶后顺序正确、撤销恢复 | 地毯原本在最底层，置顶效果最明显 |
| `grid_snap_rounds_move_to_ten_units` | 开启吸附后坐标取整到 10 | 输入 103/207，预期 100/210 |
| `clampPosition_clamps_all_four_edges` | 左/右/上/下四个方向钳制 | 左右各一组极值 -50/400、-60/700 |
| `clampPosition_handles_rotated_bounding_box` | 45° 旋转后包围盒仍不越界 | 140×80 床转 45°，AABB 约 156×156 |
| `sizeForScale_clamps_below_minimum` | 缩放比例钳制 | 0.1 倍远低于 0.5 下限 |
| `snapToGrid_and_rotation_normalization` | 吸附、负角度归一化、clamp | 103/107、-15、375、9→5 |
| `round_trip_keeps_schemes_and_coordinates` | 编码→解码保留方案数、坐标、旋转 | 整份示例工作区往返 |
| `broken_json_falls_back_to_demo_without_throwing` | 坏 JSON 不抛异常、回落示例 | 字符串 `{this is not json` |
| `missing_required_field_falls_back_to_demo` | 必需字段缺失回落 | `schemes` 为字符串的 JSON |
| `in_memory_repository_saves_and_loads` | 内存仓储 save/load/clear | 先空 load，再 save，再 clear |

## 13. 测试记录表

| 类别 | 输入 | 预期 | 实际结果 |
| --- | --- | --- | --- |
| 正常 | 调用 `addObject(ObjectKind.LAMP)` | 物件数 +1，选中 LAMP | Pass |
| 正常 | `moveObject('d1_bed_a', 100, 200)` | 坐标变 100/200 | Pass |
| 正常 | 连续 add 两个物件后 undo/redo | 数量 8→9→10→9→10 | Pass |
| 边界 | `resizeObject('d1_bed_a', 5)` | 宽 70、高 40（0.5×） | Pass |
| 边界 | push 35 条命令 | undoCount=30，回退后计数 5 | Pass |
| 边界 | 四方向钳制 `(-50,-60)` / `(400,700)` | (0,0) / (320,600) | Pass |
| 边界 | 140×80 物件旋转 45° 后钳制 | 包围盒约 156×156，坐标不为负 | Pass |
| 边界 | 开启吸附移动 (103,207) | 吸附为 (100,210) | Pass |
| 异常 | `deleteObject('not_exists_id')` | false，undoCount 0 | Pass |
| 异常 | 已有 3 份方案时 createScheme | `LIMIT_REACHED` | Pass |
| 异常 | `decodeWorkspace('{this is not json')` | 返回 3 份示例方案，不抛异常 | Pass |
| 异常 | `decodeWorkspace('{"version":1,"schemes":"oops"}')` | 返回示例方案，默认底图 DORM_4 | Pass |
| 正常 | 图层置顶 `d1_rug` | 顺序末位是 `d1_rug` | Pass |
| 正常 | 地毯旋转 | 返回 false；床旋转返回 true | Pass |
| 正常 | `encodeWorkspace` → `decodeWorkspace` | 方案数、坐标、旋转一致 | Pass |
| 正常 | 内存仓储 save/load/clear | 空→3 份→空 | Pass |

最终结果（`entry/.test/default/intermediates/test/coverage_data/test_result.txt`）：

```
Tests run: 18, Failure: 0, Error: 0, Pass: 18, Ignore: 0
```

## 14. 问题与修复

### 14.1 Previewer 截图一直停在"正在恢复画布"

- **现象**：`snap.sh pages/EditorPage` 生成 1080×2340 截图，但画面只有"方寸 / 正在恢复画布…"。
- **定位**：先加 `loadWithTimeout` 和临时日志，日志显示 `FC_EDITOR ensure done` 在 0.4s 就完成，`ready` 也已置 true；继续查 Previewer 日志 `lws_write` 只有一次，发生在加载态首帧附近。`snap.sh` 的 `grab.mjs` 参数顺序导致实际只取首帧后约 0.9s 的画面，而 Editor 首帧时页面还在 loading 分支。
- **尝试**：① 以为 Preferences 卡死，加 1.5s 超时；② 打日志确认 ensure 实际很快；③ 查 `grab.mjs` 参数，确认是"首帧后 900ms 截取"，不是等 14s。
- **解决**：把数据恢复前移到 `EntryAbility.onWindowStageCreate`：先 `await AppContext.ensure(this.context)`，成功后再 `windowStage.loadContent('pages/Index')`；页面 `aboutToAppear` 从 `AppContext.getInstance().getWorkspace()` 取同步快照，首帧直接渲染业务内容。Previewer 直接打开页面时 AppContext 构造阶段已有 `DemoSeed` 工作区，因此首帧也有内容。相关代码：`EntryAbility.ets:21-30`、`AppContext.ets:68-91`、`EditorPage.ets:39-44`。
- **结果**：`02-editor.jpg`、`03-layers.jpg` 等全部在三秒内生成首帧，且内容完整；最终 `BUILD SUCCESSFUL`。

### 14.2 图层置顶后顺序不变（单测发现）

- **现象**：`layer_top_and_undo_restore_order` 失败，`expect d1_plant equals d1_rug`。
- **定位**：`Scheme.normalizeZ()` 先 `orderedObjects()` 按旧 `zIndex` 排序再重编号。`moveLayer` 已经把 rug 移到数组末尾，但 `normalizeZ` 又按旧 z=0 把 rug 排回第一位，导致置顶无效。
- **解决**：`normalizeZ` 改为"数组顺序即 z 序"，只按当前数组下标重编号（`Scheme.ets` 的 `normalizeZ`）；`orderedObjects()` 仍用于需要排序的展示场景。
- **结果**：18 条单测全部通过，图层面板置顶/置底在真机与截图状态一致。

## 15. 运行效果

完整用户流程与截图对应：

1. **首页（01-home.jpg）**：打开应用，首屏显示"方寸"品牌、当前方案"晨光·四人寝"、3/3 份方案列表；当前方案卡右侧是几何缩略图，显示 8 件物件。
2. **进入编辑器（02-editor.jpg）**：点当前方案卡，进入编辑器；画布显示四人间底图、门窗、固定衣柜、8 件物件、选中绿植的橙色边框与四角控制点；底部物件库列出 8 种物件，顶部显示可撤销 0 步 / 可重做 0 步。
3. **图层管理（03-layers.jpg）**：点顶部"图层"，显示方案速览与当前选中"绿植"，图层 01 高亮，行内提供上移/下移/置顶/置底与可见性；底部"完成"返回编辑器。
4. **方案管理（04-schemes.jpg）**：首页点"管理"或底部"方案"，3 张方案卡（晨光·四人寝 / 拾光·社团排练角 / 纸飞机·改），显示底图、8/9 件物件、更新时间；每张卡有"进入/设为当前/重命名/复制/删除"。
5. **设置（05-settings.jpg）**：底部"设置"，网格吸附与显示网格为开启，默认底图为四人间宿舍，本地数据统计 3 份方案 / 26 件物件，底部有"清空所有数据"。
6. **关于（06-about.jpg）**：底部"关于"，展示版本 1.0.0、HarmonyOS API 26、技术栈、四步操作说明；继续下滑可看到手势与 Ctrl/⌘+Z、Ctrl/⌘+Shift+Z、Delete 快捷键。

截图均为 1080×2340 真实离屏渲染，拍摄前已构建最新 `modules.abc`。

## 16. 数据恢复

- **恢复哪个数据**：整个工作区 `Workspace`，包含 3 份方案、每份方案的全部 `LayoutObject`、当前方案 id、`AppSettings`（网格吸附、网格显示、默认底图）。
- **怎么产生**：用户在编辑器拖动/缩放/旋转/删除/图层调整，或新建/重命名/复制/删除方案；每次操作后页面调用 `persist()`，触发 `PreferencesWorkspaceRepository.save`。
- **怎么存**：`WorkspaceCodec.encodeWorkspace` 把 `Workspace` 转成 `WorkspaceDto`（version、schemes、activeSchemeId、settings），`JSON.stringify` 后写入 store `fangcun_store_v2` 的 key `fangcun_workspace_v2`，随后 `store.flush()`。
- **重启后怎么恢复**：`EntryAbility.onWindowStageCreate` 先 `await AppContext.ensure(this.context)`；`loadWithTimeout` 读取 store，`decodeWorkspace` 校验后返回；`EntryAbility` 才 `loadContent('pages/Index')`。首页 `aboutToAppear` 直接取 AppContext 快照，因此不会先闪默认态。
- **损坏怎么办**：`decodeWorkspace` 对空串、坏 JSON、版本不符、schemes 非数组/为空/超过 3 份、任一物件字段非法都返回 `createDemoWorkspace()`；`PreferencesWorkspaceRepository.load` 捕捉读写异常返回 null，`AppContext` 再种子示例并尝试写入。页面始终有可渲染的工作区。
- **Previewer 降级**：`loadWithTimeout(repository, 1500)` 在 Previewer 无 Ability 上下文时 1.5s 后 reject，`AppContext` 切换到 `InMemoryWorkspaceRepository`；页面仍使用示例工作区，不会白屏。
- **真实入口**：`AppContext.ets:68-91`（ensure）、`AppContext.ets:115-124`（persist）、`PreferencesWorkspaceRepository.ets:21-31`（load）、`WorkspaceCodec.ets:181-221`（decode）。

## 17. 个人总结素材

### 17.1 新技术认识：Preferences 首选项

- **用途**：`@kit.ArkData` 的 Preferences 是 HarmonyOS 的轻量级键值存储，适合保存用户设置、少量配置和小型结构化数据。本项目用它把整个工作区序列化成一条 JSON，实现"关掉应用再打开，方案原样还在"。
- **适用版本**：`@ohos.data.preferences` 自 API 9 起提供，本项目使用 HarmonyOS API 26 / SDK 26.0.0.105；`getPreferences(context, name)` 返回 Promise，`put` 后必须 `flush` 才落盘。
- **局限**：它是键值型而非关系型，不适合大量数据、复杂查询或高频写入；官方建议轻量使用。项目中因此采用单键 JSON + 1–3 份方案的小工作区，没有用它存图片或日志。
- **官方文档出处**：HarmonyOS 开发者文档《通过用户首选项实现数据持久化》，https://developer.huawei.com/consumer/cn/doc/harmonyos-guides/data-persistence-by-preferences ；API 参考 `@ohos.data.preferences`，https://developer.huawei.com/consumer/cn/doc/harmonyos-references/js-apis-data-preferences 。

### 17.2 学习疑问：页面间共享编辑状态，用 AppStorage 还是单例 ViewModel？

- **疑问来源**：编辑器、图层面板是两个独立 `@Entry` 页面，返回编辑器时如何保证"图层里选中的物件"与画布选中框一致？
- **参考资料**：
  1. HarmonyOS 开发者文档《ArkTS 状态管理概述》，https://developer.huawei.com/consumer/cn/doc/harmonyos-guides/arkts-state-management-overview
  2. HarmonyOS 开发者文档《页面路由 router》，https://developer.huawei.com/consumer/cn/doc/harmonyos-guides/arkts-routing
  3. API 参考 `@ohos.router`（`pushUrl` / `back` / `getParams`），https://developer.huawei.com/consumer/cn/doc/harmonyos-references/js-apis-router
- **结论**：`AppStorage` 更适合跨页面的轻量 UI 状态（主题、登录态），把整个 `Workspace` 和命令栈放进去会带来序列化、生命周期和一致性问题。本项目采用**应用级单例 `AppContext` + 单个 `EditorViewModel`**：图层页和编辑器共享同一个 ViewModel，图层页 `vm.select(id)` 后写入 `selectedId`；编辑器 `onPageShow` 调 `syncFromVm()` 重新拉取快照。这样只有一个数据源，也避免两个页面各自维护一份数组。

### 17.3 持续学习计划

- **学习任务**：系统学习 ArkUI 手势组合与冲突处理（`PanGesture` / `PinchGesture` / `GestureGroup` / `GestureMode`），把手势从"能用"做到"稳定"。
- **查证途径**：HarmonyOS 开发者文档《手势事件》，https://developer.huawei.com/consumer/cn/doc/harmonyos-guides/arkts-gesture-events ；API 参考 `GestureEvent`、`PanGesture`、`PinchGesture`；在 DevEco Previewer 中新建一个最小手势 Demo 页面逐项验证。
- **验证办法**：在 `CanvasBoard` 中记录 `onActionStart/Update/End/Cancel` 的触发次序与 `event.offsetX/scale`，分别测试单指拖动、双指捏合、拖动中第二指落下、旋转后拖动四种场景；用 3 组坐标断言与 2 张截图对比，确认"一次手势只提交一条命令、不会误触选中、不会跳变"。
