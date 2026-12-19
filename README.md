# Skydive Wake — ChatGPT Skydive 语音唤醒

**简体中文** | [English](README.en.md) | [项目说明与下载](https://jordanxjason08-ironman.github.io/Skydive-Wake/)

用自定义中文或中英混合唤醒词，让 ChatGPT Skydive 进入语音。Skydive Wake 是免费开源的本地语音唤醒工具：Mac 菜单栏版与 Windows 实验托盘版，唤醒词可出现在整句话中。识别在本机运行，安装包包含模型和运行库，无需 Python 或云端 ASR API 密钥。Skydive 自身的账号与联网要求独立。

## 下载 Windows 测试版

**[点击下载 Windows x64 安装包 — Setup.exe](https://github.com/jordanxjason08-ironman/Skydive-Wake/releases/download/v0.2.0-windows-test.1/SkydiveWake-0.2.0-Windows-x64-TEST-Setup.exe)**

支持Windows10 2004/build19041+及Windows11、x64。安装包包含.NET运行时、模型和识别库，无需Python或另装模型。安装向导使用英文，附中英双语说明，App设置界面为中文。

这是**未签名的实验测试版**，可能出现SmartScreen提示。首次需按[Windows安装说明](windows/INSTALL.txt)绑定实际Skydive浮层、开始语音按钮和语音会话专属控件；打开Skydive的快捷键需为`Ctrl+Shift+Space`。关闭设置继续托盘待命，已有确认的语音会话会释放本地识别器，未知状态不操作。

自动构建、包内中英识别、测试窗口控件操作、设置/托盘生命周期和安装卸载检查的实际结果见[Windows验证记录](docs/validation/windows-release-0.2.0.md)。**真实Skydive联动、物理麦克风与Windows CPU/功耗尚未实机验证**，不套用Mac数据。Mac版与原有安装包保持独立。

## 下载 Mac 安装包

**[点击下载 DMG 安装包 — Apple Silicon、macOS 26+，约139 MiB](https://github.com/jordanxjason08-ironman/Skydive-Wake/releases/download/v0.1.1-test.1/SkydiveWake-0.1.1-macOS-AppleSilicon-TEST.dmg)**

**当前为公开测试版：使用 ad-hoc 签名，尚未经过 Apple 公证。** 首次打开可能被 macOS 拦截，参阅 [Apple 官方安全说明](https://support.apple.com/zh-cn/102445)。满足常规可信分发仍需 Developer ID 签名和公证；首次使用也需要允许麦克风和辅助功能。

| 文件 | 用途 |
|---|---|
| **`SkydiveWake-0.1.1-macOS-AppleSilicon-TEST.dmg`** | **普通用户下载这个：App 安装包** |
| `SkydiveWake-15s-demo.mp4` | 15秒项目介绍与使用示意 |
| `SHA256SUMS.txt` | 下载文件完整性校验 |
| `SkydiveWake-0.1.1-source.zip` / GitHub Source code | 供开发者阅读和构建的源码 |

[查看完整 Release 和全部文件](https://github.com/jordanxjason08-ironman/Skydive-Wake/releases/tag/v0.1.1-test.1)

## 15秒演示

以下视频展示Mac版；Windows设置界面见Windows Release中的截图。

[![Skydive Wake 15秒演示](media/demo-preview.gif)](https://github.com/jordanxjason08-ironman/Skydive-Wake/releases/download/v0.1.1-test.1/SkydiveWake-15s-demo.mp4)

[播放或下载有声 MP4](https://github.com/jordanxjason08-ironman/Skydive-Wake/releases/download/v0.1.1-test.1/SkydiveWake-15s-demo.mp4)。包含中文旁白、中英画面文字；采用真实界面截图和操作流程示意，并非连续实时录屏。

## Mac 安装与开始使用

1. 下载并双击打开 **DMG**。
2. 把里面的 **Skydive Wake.app** 拖到 **桌面** 或 **应用程序文件夹**。授权后建议固定存放位置。
3. 双击 App，按提示允许麦克风和辅助功能。辅助功能用于检查 Skydive 状态和开启语音控件。
4. 设置唤醒词并保存，例如 `你好`、`你好 skydive` 或 `唤醒 Skydive`。点击“测试唤醒”可试说15秒，只反馈识别结果。
5. 点击“开始待命”，关闭设置窗口即可继续在菜单栏运行；右键菜单可暂停、继续和退出。

使用前需要已安装 Skydive 并完成其首次设置。本工具不提供 Skydive 使用资格或订阅。

## 唤醒行为

- **Skydive 未开启**：听到配置词后打开，并尝试进入语音收听。
- **已显示“Control computer”打字栏**：继续本地监听，命中后在现有窗口开启语音。
- **已有语音、连接或静音会话**：保持现状，释放本地麦克风。
- **回到打字模式或关闭会话**：恢复本地听词待命。

关键词可出现在较长语句中，无需单独成句或特意停顿。关闭设置不退出；暂停、退出会停止本地麦克风。识别音频和试说文字只在内存中处理，本工具不保存录音或对话。

## 性能与支持范围

识别使用单推理线程，并通过 Silero VAD 在安静时减少完整识别。在 Apple M5 Pro 测试机上，0.1.1的30秒打字待命/切换验证期间平均 CPU 为 **0.865%（单核100%口径）**。这是短时实测，不代表所有环境、麦克风与Mac，也不等于瓦数或续航。[详细数据](docs/validation/native-app-cpu.json)。

用户已实际确认0.1.1可从打字状态唤醒语音，10项核心测试通过。[验证范围](docs/validation/typing-voice-0.1.1.md)。

Mac安装包支持 **Apple Silicon、macOS 26或更新版本**，不提供Intel Mac版本。Windows使用上方独立安装包，详见[Windows架构与范围](docs/architecture/windows-plan.md)。

## Skydive 语音唤醒常见问题

### 能把唤醒词改成“你好”吗？

可以。保存“你好”“你好 skydive”或“唤醒 Skydive”等完整短语，支持中文和中英混合。程序在句中匹配，不要求独立成句；实际识别受麦克风和噪声影响。

### 本地唤醒识别离线吗？

本工具的唤醒识别离线运行，不调用云端 ASR，也不保存识别音频或临时试说文字。Skydive 自身的联网、使用资格、订阅和数据处理由 OpenAI 决定，本工具不提供这些资格。

### 关闭窗口后还能语音唤醒吗？

开始待命后关闭的是本工具的设置窗口，Mac 菜单栏或 Windows 托盘继续常驻。暂停和退出才停止采集。Windows 首次还需按安装说明绑定实际 Skydive 控件。

[完整中文问答](docs/discovery/FAQ.zh.md) · [English FAQ](docs/discovery/FAQ.en.md) · [项目事实、版本与验证证据](docs/discovery/FACTS.md) · [机器可读资料索引 llms.txt](llms.txt)

本项目唯一仓库标识为 `jordanxjason08-ironman/Skydive-Wake`。Mac 为公开测试版，Windows 为实验测试版；系统要求、签名和实际验证边界以上方下载说明及链接证据为准。

## 从源码构建

开发者需要 Swift 6/Xcode Command Line Tools，以及用于构建摘要校验的 Python 3。先准备[依赖清单](docs/architecture/dependencies.json)中的确切模型、运行库和VAD文件；构建脚本只校验和复用，不自动下载。

```sh
export MODEL_DIR=/path/to/x-asr-model
export RUNTIME_DIR=/path/to/sherpa-onnx-runtime
export VAD_MODEL=/path/to/silero_vad.onnx
scripts/build-app.sh
swift test
scripts/package-dmg.sh
```

正式公证发行需要配置 Developer ID Application 签名身份和 `notarytool` Keychain profile，见[发布说明](docs/release/RELEASE-CHECKLIST.md)。签名凭据不放仓库。

## 许可证

自有源码采用 [MIT](LICENSE)；模型和运行库保留各自[第三方许可证](Resources/Licenses/THIRD-PARTY.md)。不分发私人录音或个人校准数据。

独立社区项目，非 OpenAI 官方产品，与 OpenAI 无隶属或背书关系。
