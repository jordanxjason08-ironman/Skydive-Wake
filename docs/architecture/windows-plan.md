# Windows 常驻方案

2026-12-19 方案，未实现、未在 Windows 实机验证。用户本轮确认 Windows 仅做方案。

## 可用性约束

OpenAI 当前说明 Skydive 仅在 Mac 桌面 App 提供，Windows 升级计划不会获得该能力。因此可设计托盘唤醒工具，但当前不能交付“Windows 上已验证唤醒 Skydive”的承诺。来源：[Using Skydive on your Mac](https://help.openai.com/en/articles/20001745-using-skydive-on-your-mac)。

## 建议形式

采用 .NET/WPF 设置窗口 + Windows Forms NotifyIcon 托盘入口，识别核心仍用 sherpa-onnx C API 和同一模型。关闭设置时 Hide 而不结束事件循环；托盘提供打开设置、暂停/继续、退出。登录后启动由用户开启。NotifyIcon 及双击打开窗口是标准系统能力：[Microsoft NotifyIcon](https://learn.microsoft.com/en-us/dotnet/api/system.windows.forms.notifyicon)。

运行在当前登录用户会话中；麦克风采集使用 WASAPI，后台只保留必要缓冲与识别任务，无声时门控，模型单线程，睡眠恢复重新打开设备。配置存 LocalAppData、原子保存，不写音频。UI 自动化层与识别层分开，通过 LauncherAdapter 对目标进程/窗口/语音状态执行幂等检查。

首选用户会话托盘程序，避免将麦克风和桌面操作放进 LocalSystem 服务。Windows 服务与用户桌面隔离，不能直接进行交互；必要时也必须独立用户会话助手：[Microsoft Interactive Services](https://learn.microsoft.com/en-us/windows/win32/services/interactive-services)。

## 分发和后续接入

Windows 本地需要 .NET SDK、Windows 原生 sherpa/ONNX 运行库、WASAPI 封装与 Windows 测试机；当前 Mac 中的 dylib 无法直接变成 Windows DLL。需要新下载时先列清名称、官方来源和校验，等用户确认。可以发布自包含 x64 安装器或 MSIX，证书与实际 Windows 验证独立安排。

在 Skydive Windows 入口公开前，LauncherAdapter 保留未支持状态，不猜测进程名、协议或私有 API；可在隔离测试中接普通测试窗口验证托盘/识别，不把该演示称为 Skydive 联动。后续根据官方 Windows 版本验证实际启动入口、已开启判定、语音控件和权限，再做端到端验收。
