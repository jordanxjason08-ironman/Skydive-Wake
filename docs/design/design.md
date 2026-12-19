# Skydive Wake · 技术设计稿

状态：用户已选 B 紧凑菜单面板，原生 SwiftUI/AppKit、进程内识别和状态监督、本地安装包已实现；用户于2026-12-19反馈测试已全部通过。以 PRD 为行为依据，保留 experiments/ 作为不发布的历史验证；代理执行的检查另见验证记录，公开签名公证仍待完成。

## 架构与边界

- SwiftUI/AppKit 宿主：菜单栏、唯一设置窗口、状态模型、单实例与退出。LSUIElement 隐藏 Dock 的常驻助手；关闭设置不退出。
- 配置：Codable 版本化结构，用户 Application Support 内原子替换；字段包含 phrase、启动行为、设备选择。保存验证通过后切换匹配与识别热词，失败保留旧配置。
- AudioCapture：AVAudioEngine/AVAudioConverter，单声道 16kHz 流式块，输入回调仅缓冲、不阻塞推理；检测设备变化和睡眠事件。
- ActivityGate：既有 Silero VAD 判断人声、2.4s 词首环形缓存、1.2s 尾部静音留量；门控参数需正样本验证，不在无证据时宣称达到省电目标。
- NativeRecognizer：既有 sherpa-onnx C API + ONNX Runtime，单序列后台队列/单推理线程；资源来自 bundle 相对路径，不依赖 Python 或个人候选目录。
- WakeMatcher：文本规范化、句内词检测、增量去重/段间衔接；词来自已保存配置。
- SkydiveController：NSWorkspace/AX 本进程检查活动会话，不再为每次检查创建 Swift 子进程；有限时间、单个启动任务、再次确认、只操作已观察的 Speak/Unmute。未知状态明确报告。
- Lifecycle：Skydive语音活动时停止本地麦克风和推理，仅低频状态监督；无会话或明确打字模式时继续监听。命中后先释放本地麦克风，打字模式直接启用现有语音按钮，无会话才调用NSWorkspace打开。退出/暂停取消待执行动作，状态持有版本防旧异步回调误重启。

状态：暂停、检查权限、安静监听、有声识别、命中交接、应用连接、Skydive 使用中、试说、需要处理。权限/配置/生命周期在主状态机串行决定，音频和模型工作不得阻塞 UI。

## 权限与数据

只使用麦克风和完成 Skydive 控件操作所需的辅助功能权限。没有服务端、租户或用户账户；不监听公开 HTTP 端口。权限未授予说明具体缺项，打开系统对应设置，不代替用户授权。音频/文字短时内存缓冲，默认不写盘；诊断仅保存必要非语音状态。第三方 Skydive 对输入的处理由其决定。

## 打包与恢复

Mac arm64、最低 macOS26，SwiftPM 构建可执行文件后生成 .app。Frameworks 装 sherpa C API 与 ONNX Runtime，设置 @rpath，相对 Resources 装模型与许可证。不下载依赖、不复制个人音频；现有文件来自只读外部路径，通过摘要清单核对。发布脚本的下载能力若后续需要应显式开关并记录来源。

先签嵌套 dylib 再签 App，公开包使用 Developer ID + Hardened Runtime，然后公证/staple 并生成 DMG/校验值。无 Developer ID 时只出明确标记的本地测试产物。保留上一版 DMG，配置格式前向兼容，升级失败仍能回退应用和保留原配置。

## UI 选择与设计系统

界面采用已选B紧凑菜单面板，保留原生表单和绿色状态。

用户已选 B；统一颜色、系统字体、间距与原生组件规范见根 DESIGN.md 和 style-guide.md。窗口宽360pt、20pt内距，按内容调整高度，超过可用屏幕高度时滚动；普通设置关闭只隐藏，继续后台。

唤醒词与解码热词分离：独立大写英文热词保持既有 SKYDIVE 校准，完整用户短语用于句内匹配，详见 ../architecture/asr-parity.md。
