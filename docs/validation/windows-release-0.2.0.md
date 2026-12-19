# Windows 0.2.0 公开测试版验证

Windows10 2004/build19041+、Windows11，x64；安装包为自包含.NET10、WPF/NotifyIcon、WASAPI与sherpa-onnx2.0.3。测试在GitHub Windows2025构建机运行，不等同于用户Windows电脑或真实Skydive验收。

## 自动检查范围

- 15项核心检查：独立大写热词、句内/跨段匹配、增量去重、打字/活动/未知政策、具体字段错误、设置保存与损坏保护、重采样分块一致性、未绑定保护。
- 包内原生识别：相同模型、C桥接、单线程、Silero VAD；本地合成“你好 Skydive”匹配一次，decoder_hotwords=SKYDIVE，ONNX Runtime1.28.2。不开麦、不上传个人录音。
- 独立测试窗口：通过实际Windows UI Automation验证打字→语音、已有会话不重复操作、未知/程序缺失保护；另覆盖已确认打字窗口收起后继续可唤醒。具体最终结果以Windows-validation.json和CI为准。
- 主WPF界面：实际输入无效词、检查具体错误、保存有效词并核对文件、关闭设置保持进程、再次启动打开原实例、退出。使用临时设置目录，不修改开发者原配置。
- 实际WPF截图已审阅，沿用B配色和单列设置；见Windows-settings.png及docs/design/windows/review.md。
- 原生DLL依赖检查，确保不依赖机器预装的额外VC++运行库；拷贝模型后核对原始SHA。包含项目/NAudio/sherpa/ONNX/Silero及.NET运行时许可和声明。
- Inno Setup每用户安装、安装文件完整性、已安装程序离线识别回放、卸载。安装向导为英文，说明为中英双语，App设置为中文。

## 未验证的边界

- 真实Skydive应用的快捷键启动、实际语音控件绑定与完整联动。用户需首次绑定实际窗口和打字/语音控件，未知或不可访问状态不操作，应用更新后可能需重绑。
- 物理麦克风采集、实际设备变更、睡眠/锁屏、各Windows版本/硬件/语言环境。
- Windows CPU、内存、实际功率或续航；不能套用Mac已有数据。本版仅复用单线程、VAD门控、内存上限、已有会话释放采集和低频持久监督等策略。
- Windows签名/SmartScreen信誉。安装包未签名，可能提示；没有关闭系统保护。Mac0.1.1程序、权限和用户唤醒词保持不变。

## 发布和复现

最终CI：[run50466858859](https://github.com/jordanxjason08-ironman/Skydive-Wake/actions/runs/50466858859)全部通过，编译源码fa80bb92efb3217e46f7c266727a692eb0500cec；结构化结果见[windows-native-0.2.0.json](windows-native-0.2.0.json)。安装包、截图、证据和模型输入的GitHub digest已逐项核对本地文件。公开发布与匿名下载结果在收尾日志记录。用户已授权直接发布，不要求用户试用；这不扩大自动检查实际覆盖范围。手动workflow_dispatch在开始/上传前检查目标仍是草稿，拒绝覆盖已发布版本。

`Windows-build-input.zip`为开发者模型与本地合成测试输入，包含许可；不是安装包。其摘要由windows/build-input.sha256固定，模型自身摘要仍与Mac版完全一致。源代码和用户下载文件分开标注。后续构建应准备新版本草稿，保留当前测试版及Mac包供回退。

## Published result

Published 2026-12-19 16:51 Beijing time. Tag b3792d7089a36bfb38a1707cd5c939882f13a808; app source identical to successful CI fa80bb9. All five assets and both public README copies passed anonymous download checks: [evidence](windows-public-downloads-0.2.0.json). Setup187227848 bytes, SHA256 83636885153fc03061efb5a5b0712a0d61bb0c0ecc35a5e7625ba4e67afcf44f.
