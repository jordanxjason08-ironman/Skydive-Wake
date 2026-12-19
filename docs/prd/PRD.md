# Skydive Wake · PRD

版本：0.1，2026-12-19。功能、免费 MIT 开源与首版技术范围已确认；用户已选 B 紧凑菜单面板。原生 App 与本地 ad-hoc DMG 已实现，Mac公开测试版已发布，签名公证未完成；Windows扩展的检查与发布记录见相应证据，实现与验收分开记录。

## 用户、问题与价值

用户已在 Apple Silicon Mac 上安装并设置好 Skydive，希望说话后直接进入语音，不再手动打开。配置应简单，平时无需保留窗口；同时尽可能降低后台 CPU 和功耗。

## 已确认流程

安装 App → 首次打开设置 → 完成所需麦克风/辅助功能授权 → 设置唤醒词 → 保存并试说 → 开始待命 → 关闭设置仍常驻菜单栏。已有语音会话时不操作；未开启时听到词则打开并进入语音。0.1.1补充：已显示“Control computer”打字栏时继续监听，命中后在现有窗口开启语音，不重复启动应用。回到打字模式或关闭会话后恢复本地监听。菜单可打开设置、暂停/继续、退出。

词可为“你好”或“唤醒 Skydive”，默认使用后者。匹配句中的完整词，不要求独立成句或前后安静；忽略空格、标点和大小写，但不擅自扩展到谐音。用户保存后实际识别与匹配配置必须同时更新。

## 首版功能

- 菜单栏状态与设置入口，关闭窗口不退出，退出停止采集。
- 自定义词校验与持久化；空值/仅标点/过长给出字段原因，保存失败保留编辑内容和原配置。
- 跟随默认麦克风，或选择指定输入设备；设备变化/拔出可恢复并给出明确提示。
- 独立试说模式，显示识别文字和是否命中，不打开 Skydive；结束后按原先待命状态恢复。
- 真实 Skydive 状态检测、打开、进入语音与确认；重复触发幂等，已有语音会话不切换，打字模式命中时启用现有语音按钮，超时不盲重试。
- 用户主动开启登录后启动；显示系统实际状态，不伪造开启成功。
- 断网保持本地唤醒能力，识别不使用网络；Skydive 自身联网/账号能力由其负责。

## 功耗要求

尽可能低是核心优先级，不能以漏掉轻声或词首作为省电代价。分别测量未采集监督、安静待命、有语音、识别命中/交接、暂停五种状态。记录平均/峰值 CPU、持续时间、模型线程、内存和状态；CPU 以单逻辑核 100% 为口径。第三方 Skydive 与网页/调试工具开销单列，不混入本工具数据。

优先方案：原生单进程减少 Python/子进程轮询，窗口关闭不刷新界面，状态事件与低频兜底，安静时轻量音频门控、保留词首缓存，只在有声段运行识别，单推理线程与合适 QoS。门控必须验证轻声/句中词首，不将合成数字静音结果当作真实房间省电或瓦数。若需高功耗模式解决特定麦克风识别，应说明影响并让用户选择。

验收目标暂定安静待命平均 CPU <1%（单核口径，本机测量目标，不是已达指标）；若未达到先报告实测瓶颈。实际功率/续航需同场景测量，不能由 CPU 换算。不得为省电自动关闭用户既有 Skydive 会话。

## 范围外

Windows范围已由下方扩展替代；Intel Mac、手机、跨电脑远程唤醒、账户/支付、云端 ASR、自动发送任务、修改 Skydive 内部代码、个人训练录音随包分发均不在首版。不是 OpenAI 官方产品，不包含 Skydive 资格或订阅。

## 分发与商业模式

已确认免费、MIT 开源，不设置付费方、订阅或按次计费。当前不设收入；主要成本为 Developer ID/签名发布、兼容性维护和支持。用户自行承担 Skydive 自身服务费用。开源代码与打包模型/运行库各遵守自己的许可证，MIT 不覆盖第三方权利。

GitHub仓库为jordanxjason08-ironman/Skydive-Wake，提供DMG、校验值、源码、第三方声明、版本记录及15秒演示；README有中英文两版并突出DMG下载入口。用户已确认先公开发布明确标注的测试版。当前只有开发证书，正式可信发行仍需Developer ID、Hardened Runtime与公证；测试版不承诺免安全提示直接打开。

## 验收

- 设置“你好”，保存后重启仍保留，实际说出句内词能反馈/唤醒；旧词不再作为配置词触发。
- 新打开 Skydive 进入 Listening；已有语音会话重复说不操作；打字窗口命中后切换语音，回到打字或关闭后自动恢复待命。
- 关闭设置后继续、暂停和退出停麦、重复打开只运行一个实例。
- 麦克风拒绝、辅助功能拒绝、无 Skydive、设备变化、权限撤回、启动超时分别给出原因和恢复操作。
- 离线本地识别、睡眠唤醒、配置读写失败、反复开始/停止不泄漏输入流或重复启动。
- 原生目标桌面尺寸检查，不将网页可访问等同于 App 完成；安装包挂载、复制、独立目录运行、依赖检查、版本/签名核对及回退流程。

## 待决策/外部条件

B版UI、MIT、技术路线和公开仓库已确认；尚缺正式签名和公证身份。性能以分状态实测为准。

## Windows extension - confirmed 2026-12-19

User authorized a Windows x64 tray app and direct test publication, plus build-runner dependency downloads. Preserve B and existing local phrase/hotword/VAD policy. Use WPF/NotifyIcon, WASAPI, the existing C bridge, bounded memory queue and a persistent timeout-controlled UIA helper. First use binds actual window/title/executable and typing/voice controls; no private process names or protocol assumptions. Unknown/inaccessible/missing targets trigger no automation. Publish an unsigned self-contained per-user Setup.exe after core/native/fixture/settings lifecycle/install round-trip checks. Actual Skydive linkage, microphone hardware and CPU remain unverified. Mac app, permissions and user settings remain unchanged.
