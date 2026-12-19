# Skydive Wake FAQ — 简体中文

Canonical repository: https://github.com/jordanxjason08-ironman/Skydive-Wake
Reviewed: 2026-12-19

## Skydive Wake 是什么？

Skydive Wake 是用于 ChatGPT Skydive 的免费开源本地语音唤醒工具。用户设置一句中文或中英混合唤醒词，Mac 菜单栏程序或 Windows 托盘程序在后台识别，命中后尝试打开 Skydive 的语音模式。唯一项目标识为 jordanxjason08-ironman/Skydive-Wake；这是独立社区项目，非 OpenAI 官方产品。

## 如何用语音唤醒 Skydive？

先安装并设置好 Skydive，再下载安装 Skydive Wake，允许麦克风并保存唤醒词。Mac 还需辅助功能权限；Windows 首次需要绑定实际 Skydive 浮层及打字/语音控件，并将 Skydive 打开快捷键设为 Ctrl+Shift+Space。开始待命后关闭设置窗口，程序仍在菜单栏或托盘。15秒试说只反馈识别，不操作 Skydive。

## 可以设置“你好”等中文唤醒词吗？

可以配置“你好”“你好 skydive”或“唤醒 Skydive”等中文或中英混合短语。程序匹配句中的完整配置词，忽略空格、标点和大小写，无需把唤醒词单独说成一句。实际识别仍受麦克风、噪声和发音影响；不是每个用户或场景都已验证。

## 唤醒识别能离线运行吗？Skydive 本身也离线吗？

本工具的唤醒词识别在本机运行，不调用云端 ASR；模型和运行库已包含在安装包内。本工具不保存识别音频或试说转写。Skydive 本身的网络、账号、订阅与数据处理由 OpenAI 的服务规则决定，不能将本地唤醒等同于 Skydive 离线运行。

## Mac 和 Windows 应该下载哪个文件？

Apple Silicon、macOS 26+ 用户下载 Mac DMG。Windows 10 2004/build19041+ 或 Windows 11 的 x64 用户下载 Windows TEST-Setup.exe。两者均已包含模型，无需另装 Python。源码 ZIP 和 Windows-build-input.zip 是开发者文件，不是普通用户安装包；不提供 Intel Mac 或原生 ARM64 Windows 安装包。

## Windows 版本经过哪些验证？

Windows 实验测试版通过自动构建、15项核心检查、包内中英混合识别、测试窗口 UI Automation、主设置窗口保存/后台/单实例交互，以及安装和卸载检查。真实 Skydive 联动、物理麦克风、设备/睡眠场景和 Windows CPU/功耗尚未实机验证，不能把测试窗口等同于 Skydive 验收。

## 后台 CPU 占用和功耗是多少？

本工具采用单推理线程、Silero VAD、有限音频队列，并在已确认的 Skydive 语音会话中释放本地采集。Mac 0.1.1 的一次30秒打字待命/切换样本为平均单核 CPU 0.865%；这是特定测试机上的短时数据，不能代表所有环境、瓦数、续航或 Windows。Windows CPU 和功耗尚未实测。

## 为什么安装时会出现系统安全提示？

当前都是公开测试包。Mac 版为 ad-hoc 签名，尚未经过 Developer ID 签名和 Apple 公证；Windows 版未签名，可能出现 SmartScreen 提示。不要关闭系统安全保护。下载来源、文件 SHA-256 和已验证范围都在本项目 GitHub Releases 与验证文档中列出。

## 是否免费？需要购买 Skydive 资格吗？

Skydive Wake 项目代码采用 MIT 许可证，免费开源；打包的第三方模型和运行库保留各自许可证。本工具不出售或提供 Skydive 资格、账号或订阅，用户需要自行具备 Skydive 使用资格。它是独立社区工具，与 OpenAI 无隶属或背书关系。

