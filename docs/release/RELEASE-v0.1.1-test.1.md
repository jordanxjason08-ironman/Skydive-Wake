# Skydive Wake v0.1.1-test.1 · 公开测试版 / Public test build

## 下载 App / Download the app

**普通用户下载：`SkydiveWake-0.1.1-macOS-AppleSilicon-TEST.dmg`（约139 MiB）。**

**To use the app, download `SkydiveWake-0.1.1-macOS-AppleSilicon-TEST.dmg` (about 139 MiB).**

双击DMG，把 **Skydive Wake.app** 拖到桌面或“应用程序”文件夹，再打开并允许麦克风和辅助功能。模型和运行库都已包含，无需安装Python或另外下载模型。

Open the DMG, drag **Skydive Wake.app** to your Desktop or Applications folder, then open it and allow Microphone and Accessibility. Models and native runtimes are bundled; Python and a separate model download are not needed.

**此版尚未经过Developer ID签名和Apple公证，macOS可能阻止首次打开。 / This build is ad-hoc signed and not Apple-notarized; macOS may block its first launch.** [Apple官方说明 / Apple's guidance](https://support.apple.com/en-us/102445).

## 文件说明 / Files

| 文件 / File | 用途 / Purpose |
|---|---|
| **`SkydiveWake-0.1.1-macOS-AppleSilicon-TEST.dmg`** | **App安装包 / App installer** |
| `SkydiveWake-15s-demo.mp4` | 15秒演示，中文旁白和中英文字 / 15-second demo, Mandarin narration and bilingual text |
| `SkydiveWake-0.1.1-source.zip` | 开发者源码 / Developer source |
| `SHA256SUMS.txt` | 文件完整性校验 / File integrity checks |

## 支持范围 / Requirements

- Apple Silicon Mac，macOS 26或更新版本；已安装并完成Skydive首次设置。
- Apple Silicon Mac, macOS 26 or later; Skydive must already be installed and set up.
- 当前没有Intel/Windows安装包。 / No Intel or Windows installer is included.

## 行为与验证 / Behavior and checks

自定义唤醒词可出现在句中。打字栏显示时也会听词，命中后启用现有窗口语音；已有语音/连接/静音会话保持现状。关闭设置继续菜单栏待命；暂停/退出停止本地采集。音频和试说文字仅在内存处理。

The phrase can occur inside a sentence. Typing mode keeps wake listening and a match enables voice in that window; existing voice/connecting/muted sessions are preserved. Close settings to keep standby; Pause/Quit stop local capture. Audio and test transcripts stay in memory.

10项核心测试通过，打字到语音由用户实测确认。DMG签名完整性、资源摘要和独立包内识别回放已检查。当前是测试版，不代表所有硬件和房间条件均已覆盖。

Ten core tests pass; a tester confirmed typing-to-voice wake. The DMG's signature integrity, resources and bundled recognition replay were checked. This remains a test release, not validation across every Mac or acoustic environment.

视频采用真实界面截图和操作示意，并非连续实时录屏。 / The video uses real UI screenshots and illustrated workflow steps, not a continuous live screen recording.

独立社区项目，非OpenAI官方产品。源码MIT，模型和运行库保留各自许可证。 / Independent community project, not an official OpenAI product. Source is MIT; bundled components retain their own licenses.
