# Windows 常驻方案

2026-12-19：用户现已授权开发与直接发布。源码已开始实现，构建和实机验证状态分别记录在windows/README.md及发布验证证据。此前“本轮仅方案”的范围已由当前指令替代。

## 可用性约束

2026-12-19 重新核对：OpenAI 已于12月18日宣布 Skydive 上线 Windows；原先仅支持 Mac 的前提已失效。官方文档列出 Windows 10 2004/build19041+（含 Windows 11），实际入口仍取决于账号资格和逐步开放。本项目Windows源码和测试包构建已实现；自动检查与发布结果见docs/validation/windows-release-0.2.0.md。真实Skydive联动/物理麦克风/CPU尚未实机验证，不将官方支持等同于本工具的实机验收。来源：[发布更新](https://openai.com/index/meet-skydive/)、[Windows使用说明](https://help.openai.com/en/articles/20001745-using-skydive-on-mac-and-windows)、[系统要求](https://learn.chatgpt.com/docs/features/skydive)。

## 建议形式

采用 .NET/WPF 设置窗口 + Windows Forms NotifyIcon 托盘入口，识别核心仍用 sherpa-onnx C API 和同一模型。关闭设置时 Hide 而不结束事件循环；托盘提供打开设置、暂停/继续、退出。登录后启动由用户开启。NotifyIcon 及双击打开窗口是标准系统能力：[Microsoft NotifyIcon](https://learn.microsoft.com/en-us/dotnet/api/system.windows.forms.notifyicon)。

运行在当前登录用户会话中；麦克风采集使用 WASAPI，后台只保留必要缓冲与识别任务，无声时门控，模型单线程，睡眠恢复重新打开设备。配置存 LocalAppData、原子保存，不写音频。UI 自动化层与识别层分开，通过 LauncherAdapter 对目标进程/窗口/语音状态执行幂等检查。

首选用户会话托盘程序，避免将麦克风和桌面操作放进 LocalSystem 服务。Windows 服务与用户桌面隔离，不能直接进行交互；必要时也必须独立用户会话助手：[Microsoft Interactive Services](https://learn.microsoft.com/en-us/windows/win32/services/interactive-services)。

## 分发和后续接入

构建需要.NET SDK、Windows原生sherpa/ONNX运行库、WASAPI封装与Windows构建机；当前 Mac 中的 dylib 无法直接变成 Windows DLL。需要新下载时先列清名称、官方来源和校验，等用户确认。可以发布自包含 x64 安装器或 MSIX，证书与实际 Windows 验证独立安排。

Windows入口现已公开，但 LauncherAdapter 仍须在 Windows 实机核对后实现，不猜测进程名、协议或私有 API。官方文档给出的默认打开快捷键是 Ctrl+Shift+Space，可由用户修改；不能将它当成无条件的语音切换键。建议以 Windows UI Automation 检查实际打字/语音状态：无会话才打开，打字状态命中后启用麦克风，已有语音/连接/静音保持现状，未知状态保护。可在隔离测试中先接普通测试窗口验证托盘/识别，再对实际 Skydive 启动入口、控件与权限做端到端验收；测试窗口演示不代表联动已通过。

建议首版提供自包含的 `SkydiveWake-Setup-x64.exe`，把模型、Windows DLL和.NET运行时一并打包，普通用户无需自行安装开发环境；此名称是计划，不是已存在的下载文件。Mac的SwiftUI/AppKit界面、辅助功能实现和dylib不能直接复用。Windows继续采用单线程/VAD门控、事件监督与低频兜底；CPU和功耗需要Windows实机分别测量，不引用Mac数值作为保证。
