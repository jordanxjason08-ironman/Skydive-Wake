---
name: Skydive Wake
description: 已确认 B 版紧凑菜单栏面板的原生 macOS 视觉规范
colors:
  accent: "#215f48"
  ink: "#18322b"
  muted: "#54695e"
  background: "#f3f5f2"
  line: "#d3dcd4"
typography:
  title:
    fontFamily: "system-ui"
    fontSize: "16pt"
    fontWeight: 600
  status:
    fontFamily: "system-ui"
    fontSize: "14pt"
    fontWeight: 600
  body:
    fontFamily: "system-ui"
    fontSize: "13pt"
    fontWeight: 400
  label:
    fontFamily: "system-ui"
    fontSize: "13pt"
    fontWeight: 500
  caption:
    fontFamily: "system-ui"
    fontSize: "12pt"
    fontWeight: 400
  input:
    fontFamily: "system-ui"
    fontSize: "16pt"
    fontWeight: 400
spacing:
  status-copy: "4pt"
  field-label: "6pt"
  actions: "8pt"
  feedback: "12pt"
  fields: "16pt"
  header: "18pt"
  panel: "20pt"
components:
  panel:
    backgroundColor: "{colors.background}"
    textColor: "{colors.ink}"
    typography: "{typography.body}"
    padding: "{spacing.panel}"
    width: "360pt"
  status-title:
    textColor: "{colors.ink}"
    typography: "{typography.status}"
  field-label:
    textColor: "{colors.ink}"
    typography: "{typography.label}"
  field-input:
    typography: "{typography.input}"
  supporting-copy:
    textColor: "{colors.muted}"
    typography: "{typography.caption}"
---

# Design System: Skydive Wake

## Overview

采用用户已确认的 B 版紧凑菜单栏方向：浅色背景、深绿主操作、系统字体和原生控件。界面以状态、表单和反馈为中心，保持清楚、紧凑；不另造视觉隐喻或品牌世界。

本文从 `Sources/SkydiveWake/PanelView.swift`、`AppDelegate.swift` 提取实际实现，以 `docs/design/style-guide.md` 和 `docs/design/surface-brief.md` 的已确认合同为约束，并核对 `.impeccable/review/native-main.png`、`native-permission.png` 与 `native-settings.png` 三种原生状态截图。`docs/design/previews/compact.html` 是已选方向的探索性预览，不能将其中的网页控件和桌面布景直接当作原生规范。`PRODUCT.md` 的原生平台和状态可见原则继续适用；视觉方向以已确认的 B 版合同为准。

**Key Characteristics:**

- 浅色底与深绿操作色，状态同时使用文字说明。
- 固定宽度的原生菜单栏工具面板，控件和字体遵循 macOS。
- 设置、试说和暂停集中呈现，反馈按需要展开。
- 隐藏时不做持续动画或 UI 轮询。

## Colors

配色继承现有浅绿灰背景和深绿强调。前置令牌是规范值；原生系统颜色随 macOS 的状态及外观解析，不从截图取样固定。

### Primary

- **深绿操作色（accent）**：`WakeStyle.accent` 用作主按钮的 `.tint`、普通状态点及命中反馈。原生按钮的最终填充、前景和非激活外观由系统合成，不将 tint 等同于固定的按钮背景。

### Neutral

- **深绿墨色（ink）**：面板默认文字、标题、字段标签。
- **绿灰说明色（muted）**：状态说明、字段帮助、保存反馈、版本与后台行为提示。
- **浅绿灰底（background）**：滚动容器与内容背景。
- **绿灰分隔色（line）**：统一界面规范与 `WakeStyle` 中已有的线色；当前 `Divider` 仍使用系统颜色，尚未显式应用此令牌。
- 错误状态点采用 `Color.red`，暂停点采用 `Color.secondary`；原生输入背景、边框、分隔线、链接、按钮前景和焦点使用系统语义颜色，不额外编造固定色值。

**The Status Text Rule.** 颜色不能单独表示收听、暂停、错误或命中；必须伴随真实状态文字。

## Typography

使用 SwiftUI `.system` 字体及系统中文回退。前置 `system-ui` 是跨工具的系统字体标识，实际 App 使用 macOS 字体解析，不加载网页字体。所有尺寸均为 macOS 逻辑点；截图为 Retina 像素，不能直接按截图像素放大字号。

- **Title**：应用名称，系统半粗体。
- **Status**：状态标题，系统半粗体，与说明文字形成两级层次。
- **Body**：正文与试说转写，系统常规体。
- **Label**：字段标签，系统中等字重。
- **Caption**：状态说明、帮助、反馈与底部提示，系统常规体。
- **Input**：唤醒词输入，保留较大的编辑字号。

具体数值见前置令牌。按钮、Picker、Toggle 保留各自原生字体与 control size 的解析，不强行统一所有内部字号。行高和字距由系统管理，代码未指定固定行高或跟踪值。

## Layout

实际内容宽度固定（360pt），四周内距采用 `spacing.panel`，表单按单列纵向排列。顶部是名称与设置按钮，接状态点、状态标题和多行说明；权限恢复入口按需出现在字段上方。唤醒词输入与“保存”同排，其后是帮助文字、麦克风 Picker、保存反馈、试说和暂停操作。高级设置按需展开，底部用分隔线、后台说明与设置/退出入口收尾。

标题区与状态区各留 `spacing.header` 的底部距离；字段标签与控件间距采用 `spacing.field-label`，字段组间采用 `spacing.fields`。双操作之间采用 `spacing.actions`，次操作最小宽（86pt），主操作扩展占据剩余空间。状态点与说明间距（10pt），状态点直径（7pt），向下偏移（5pt）。

`NSPanel` 的初始内容尺寸为（360 × 520pt），最小内容高度（200pt）。内容增长时动态测量高度，上限为屏幕可用高度减（90pt），并保留（200pt）下限；超出时通过 `ScrollView` 滚动。内容通过 `.fixedSize(horizontal:false,vertical:true)` 保持垂直固有尺寸，再用 `onGeometryChange` 测量；AppDelegate 的 `preferredHeight` 保留最近测得的高度，`NSHostingView.sizingOptions=[]` 关闭 hosting 自动尺寸调整，不再由模型更新时的固有尺寸覆盖；调整高度保持窗口顶部位置，避免反馈和高级设置展开后移出屏幕。

窗口靠近菜单栏入口定位，纵向间隔（6pt），右侧屏幕余量（8pt）；缺少菜单栏定位信息时居中。它是 macOS 桌面工具，没有网页断点或手机布局。原型中的 350px 宽、网页桌面背景、箭头和左右分栏说明不进入原生布局。

## Elevation & Depth

使用原生带标题、可关闭的 utility `NSPanel`，窗口层级 `.floating`，失去焦点后不自动隐藏；标题栏、外框和窗口阴影由 AppKit 管理。内容不添加自定义卡片阴影、模糊或材质层。通过留白、系统分隔线和原生控件边界组织信息。

截图中的灰色按钮外观反映原生窗口状态，不能据此建立新的灰色主操作规范。没有自定义 hover 动画、位移或持续动效。网页原型的阴影数值不适用于原生窗口。

## Shapes

TextField 使用 `.roundedBorder`，主按钮使用 `.borderedProminent`，常规按钮、Picker、Toggle 和链接保留原生外形。代码未规定自定义控件圆角，因此前置令牌不创建 rounded 尺度。状态标记为实心圆；其余图标使用 SF Symbols。保留系统圆角、焦点环和命中区域，不复制网页预览的卡片圆角、输入框描边或弹出箭头。

## Components

### 状态与菜单栏入口

状态块使用圆点、半粗体标题及可换行说明。实际标题为“已暂停”“正在准备”“正在待命”“Skydive 使用中”“正在打开 Skydive”“测试中”或“听到了”“需要处理”。辅助功能与麦克风权限问题提供相应的系统设置按钮；错误必须有具体文字和下一步处理建议。

菜单栏采用 `mic.slash`（暂停）、`exclamationmark.circle`（错误）或 `waveform`（其他状态），tooltip 与辅助功能描述包含状态。左键切换面板显示，右键显示原生状态菜单。此处没有网页导航条或筛选 chip。

### 唤醒词与麦克风

唤醒词为原生 TextField，回车或“保存”提交；字段有可访问名称。帮助文案紧随输入行，验证结果出现在操作区前方并允许多行，反馈不是浮动 toast。麦克风使用原生 Picker，默认项为“系统默认麦克风”，已选择的设备断开时显示“已断开的麦克风”。具体错误由实际模型提供，不把示例当作真实结果。

### 操作按钮

主操作为带 SF Symbol 的“测试唤醒”，测试时改为“结束测试”和停止图标；使用 `.borderedProminent` 与深绿 tint。次操作根据运行状态显示“暂停”或“开始待命”，保留系统按钮样式。两者采用 `.large` control size，正在准备或打开时禁用。统一规范要求按钮高度至少（32pt），当前依赖原生 intrinsic size，不把它记录为固定实现高度。焦点、hover、按下、禁用和非激活状态由 macOS 处理。

### 试说反馈

仅在测试中或已有转写时显示，空内容提示“等待你说话…”。转写允许选择，最多显示三行；命中后在下方添加 `checkmark.circle.fill` 与“唤醒词已命中”。命中同时有符号与文字。试说只验证唤醒词，不启动 Skydive。

### 高级设置与底部

顶部滑杆图标与底部“设置…”切换同一个展开区域。登录后启动采用小号系统 switch；说明及版本使用 caption。底部链接遵循系统 `.link` 样式，不手工套深绿按钮。关闭窗口保持后台运行；暂停及退出停止采集，Command+Q 与退出菜单一致。界面不得将隐藏窗口显示为已暂停。

`.impeccable/design.json` 中的 HTML/CSS 仅供设计面板展示形态与状态语义；它不实现 SwiftUI/AppKit，也不替代系统控件、系统无障碍或原生运行验证。预览按一个 CSS 像素对应一个逻辑点排版，仅为展示近似关系，不改写前置 pt 令牌。sidecar 的八阶 OKLCH 色带由现有色值合成，供色板展示，不是 App 使用的新增色阶。

## Do's and Don'ts

### Do:

- **Do** 沿用 B 版已确认的浅色底、深绿强调和原生系统字体。
- **Do** 在固定宽度内允许说明换行，并通过动态高度与滚动容纳反馈。
- **Do** 用真实文字说明状态、权限与命中结果，保留明确的暂停和退出入口。
- **Do** 让系统管理控件圆角、焦点、禁用及非激活外观。

### Don't:

- **Don't** 将网页原型的卡片阴影、箭头、桌面布景或 350px 宽当作原生实现。
- **Don't** 新增品牌隐喻、字体、第二套配色或装饰性持续动画。
- **Don't** 从 Retina 截图直接复制像素尺寸，或把系统状态色冻结为自定义颜色。
- **Don't** 用示例状态冒充真实监听，或把关闭设置窗口等同于暂停采集。

## Windows native adaptation

The authorized Windows extension preserves B's palette and compact single-column form using WPF/Segoe UI, native focus, a scrollable resizable window and tray controls. Its440-DIP window translates the menu-bar panel into Windows conventions. A first-use actual-control binding section is required because Windows Skydive controls have not been observed on a user machine. Runtime status and experimental boundaries stay explicit. Surface and actual-render review: docs/design/windows/surface-brief.md and review.md. The existing icon is reused with ICO provenance. No mobile/browser layout is shipped.
