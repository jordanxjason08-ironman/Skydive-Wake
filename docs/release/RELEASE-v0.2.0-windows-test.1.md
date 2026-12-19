# Skydive Wake 0.2.0 · Windows x64 public test / Windows公开测试版

**Windows用户下载 / Windows download: `SkydiveWake-0.2.0-Windows-x64-TEST-Setup.exe`**

Windows 10 2004/build19041+ or Windows11, x64. Per-user installer bundles the model, native recognition runtime and.NET10. No Python or separate model download required. Mac users should continue using the existing0.1.1 DMG release; this release does not replace the Mac app.

Windows10 2004及以上/Windows11、x64。安装包包含模型、运行库和.NET，无需Python或另装模型。Mac用户继续使用现有0.1.1 DMG。

**Unsigned experimental build. SmartScreen may warn. Actual Skydive/microphone hardware/CPU have NOT been tested on a user's Windows PC.** Automated fixture UI Automation is distinct from actual Skydive. This is not a claim that real end-to-end voice wake has passed. Keep Windows protections enabled.

**未签名实验测试版，可能出现SmartScreen提示。真实Skydive联动、物理麦克风与CPU尚未实机验证。** 测试窗口的自动检查不等于真实Skydive端到端验收，不关闭系统保护。

## First use / 首次使用

1. Install/set up ChatGPT Skydive with an eligible account. Confirm its Open Skydive shortcut is Ctrl+Shift+Space.
2. Set/save a wake phrase, select a microphone and use the15-second recognition-only test.
3. Complete the read-only binding flow in settings: select the actual Skydive overlay window in typing mode and its voice-start button; manually enter voice mode and capture a newly appearing session-only control. Save binding. No process names/private protocols are guessed.
4. Start standby. Close settings to keep the tray program running; Pause/Quit stop local capture. Existing confirmed voice sessions release the local recognizer. Unknown states are protected.

先完成Skydive首次设置；保存唤醒词和麦克风，可用15秒试说。然后在“首次连接Skydive”中读取打字和语音两种状态，绑定实际窗口和控件。开始待命后关闭设置继续托盘运行。暂停/退出停止采集，未知状态不盲目操作。

## Included / 文件

- `SkydiveWake-0.2.0-Windows-x64-TEST-Setup.exe` — installer / 安装文件
- `SHA256SUMS-Windows.txt` — integrity checks / 校验
- `Windows-validation.json` — automated evidence and unverified boundaries / 自动检查证据及边界
- `Windows-settings.png` — actual rendered WPF settings / 实际WPF界面
- `Windows-build-input.zip` — licensed models and synthetic test input for developers; NOT an installer / 开发者构建模型与合成测试输入，不是安装包

Source remains MIT, bundled components retain their licenses. Independent community project; not an official OpenAI product. Full first-use instructions are bundled in INSTALL.txt. Windows updates changing target titles/controls may require re-binding.
