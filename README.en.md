# Skydive Wake — Local Voice Wake for ChatGPT Skydive

[简体中文](README.md) | **English** | [Documentation and downloads](https://jordanxjason08-ironman.github.io/Skydive-Wake/en/)

A free, open-source local wake-word utility for ChatGPT Skydive. Customize Chinese or mixed Chinese/English phrases and match them inside a sentence. The Mac menu bar app and experimental Windows tray app bundle the model/runtime: no Python setup or cloud-ASR API key. Wake recognition runs locally; Skydive's own account and network requirements are separate.

## Windows test build

**[Download Windows x64 Setup.exe](https://github.com/jordanxjason08-ironman/Skydive-Wake/releases/download/v0.2.0-windows-test.1/SkydiveWake-0.2.0-Windows-x64-TEST-Setup.exe)**

Windows10 version2004/build19041+ or Windows11, x64. The installer bundles.NET, native recognition and the same Chinese/English models; no Python or separate model installation is needed. The installer UI is English, installation instructions are bilingual and the settings UI is Chinese.

**Unsigned experimental build; SmartScreen may warn.** First bind the actual Skydive overlay and its typing/voice controls, following[Windows installation instructions](windows/INSTALL.txt). The Open Skydive shortcut must be`Ctrl+Shift+Space`. Closing settings keeps the tray app running. Confirmed voice sessions release local capture; unknown states trigger no automation.

Automated build, synthetic native recognition, fixture automation, settings/tray lifecycle and install/uninstall evidence is recorded in[Windows validation](docs/validation/windows-release-0.2.0.md). **Actual Skydive linkage, physical microphone input and Windows CPU/power have not been tested on a user's Windows PC.** Mac measurements do not establish Windows performance. The existing Mac release is unchanged.

## Download the Mac app

**[Download the DMG installer — Apple Silicon, macOS 26+ · about 139 MiB](https://github.com/jordanxjason08-ironman/Skydive-Wake/releases/download/v0.1.1-test.1/SkydiveWake-0.1.1-macOS-AppleSilicon-TEST.dmg)**

**Public test build:** this release is ad-hoc signed and has **not** been notarized by Apple. macOS may block the first launch. See [Apple's app safety guidance](https://support.apple.com/en-us/102445). Developer ID signing and notarization remain necessary for standard trusted distribution. Microphone and Accessibility authorization is required on first use.

| File | Purpose |
|---|---|
| **`SkydiveWake-0.1.1-macOS-AppleSilicon-TEST.dmg`** | **The app installer. Download this to use Skydive Wake.** |
| `SkydiveWake-15s-demo.mp4` | 15-second introduction and illustrated usage demo |
| `SHA256SUMS.txt` | Download integrity checks |
| `SkydiveWake-0.1.1-source.zip` / GitHub Source code | Source for developers |

[All release files](https://github.com/jordanxjason08-ironman/Skydive-Wake/releases/tag/v0.1.1-test.1)

## Watch the 15-second demo

[![Skydive Wake — 15-second demo](media/demo-preview.gif)](https://github.com/jordanxjason08-ironman/Skydive-Wake/releases/download/v0.1.1-test.1/SkydiveWake-15s-demo.mp4)

[Watch or download the MP4 with Mandarin narration](https://github.com/jordanxjason08-ironman/Skydive-Wake/releases/download/v0.1.1-test.1/SkydiveWake-15s-demo.mp4). Chinese and English on-screen text. Uses real app screenshots and illustrated workflow steps; it is not a continuous live screen recording.

## Mac installation and first use

1. Download and double-click the **DMG**.
2. Drag **Skydive Wake.app** to your **Desktop** or **Applications** folder. Keep it in a fixed location after authorizing it.
3. Open the app. Allow Microphone and Accessibility when requested. Accessibility is used to inspect Skydive's state and enable its voice control.
4. Choose a wake phrase, such as `你好`, `你好 skydive`, or `唤醒 Skydive`, and save. **Test wake** checks recognition for 15 seconds without opening Skydive.
5. Click **Start standby**. Close the settings window; the app remains in the menu bar. Use its menu to pause, resume, or quit.

You must already have Skydive installed and have completed its first-run setup. This app does not provide Skydive access or a subscription.

## How waking works

- **Skydive is closed:** saying the configured phrase opens it and attempts to enter voice listening.
- **The “Control computer” typing bar is visible:** local listening continues; a match enables voice in that existing window.
- **A voice, connecting, or muted session is already active:** it is left as-is and local microphone capture is released.
- **You return to typing or close the session:** local wake listening resumes.

The phrase can occur inside a longer sentence; it does not need silence on both sides. Closing settings keeps standby running. Pause and Quit stop local microphone capture. Recognition audio and test transcripts stay in memory and are not saved by this app.

## Performance and scope

The bundled recognizer uses one inference thread and Silero VAD to avoid full recognition during quiet sections. On an Apple M5 Pro test Mac, a 30-second typing-standby/wake-validation period averaged **0.865% of one CPU core**. This is a short sample, not a promise for every room, microphone, or Mac, and does not measure watts or battery life. [Detailed measurements](docs/validation/native-app-cpu.json).

The 0.1.1 typing-to-voice behavior was confirmed by the tester. Ten core tests pass. [Verification scope](docs/validation/typing-voice-0.1.1.md).

The Mac binary supports **Apple Silicon Macs running macOS 26 or later**, with no Intel Mac build. Windows uses the separate installer above; see[Windows architecture and scope](docs/architecture/windows-plan.md).

## Skydive wake-word FAQ

### Can I use custom Chinese wake words?

Yes. Save a phrase such as `你好`, `你好 skydive` or `唤醒 Skydive`. The complete phrase may occur within a sentence; an isolated utterance is not required. Recognition still depends on your microphone and acoustic conditions.

### Does wake recognition work offline?

This utility runs wake recognition locally without cloud ASR and does not save recognition audio or temporary test transcripts. Skydive's own network, eligibility, subscription and data handling are governed separately by OpenAI; Skydive access is not included.

### Does closing the window stop background listening?

After starting standby, closing this utility's settings keeps it in the Mac menu bar or Windows system tray. Pause and Quit stop capture. Windows first-use setup also requires binding actual Skydive controls.

[Full English FAQ](docs/discovery/FAQ.en.md) · [Chinese FAQ](docs/discovery/FAQ.zh.md) · [Canonical facts, versions and evidence](docs/discovery/FACTS.md) · [Optional machine-readable index: llms.txt](llms.txt)

Canonical repository identity: `jordanxjason08-ironman/Skydive-Wake`. Mac is a public test build; Windows is experimental. Use the linked release/validation records for requirements, signing and actual test scope.

## Build from source

Use Swift 6/Xcode Command Line Tools and Python 3 for build-time digest verification. Obtain the exact existing model/runtime/VAD files listed in the [dependency manifest](docs/architecture/dependencies.json); the build script verifies them and does not download dependencies automatically.

```sh
export MODEL_DIR=/path/to/x-asr-model
export RUNTIME_DIR=/path/to/sherpa-onnx-runtime
export VAD_MODEL=/path/to/silero_vad.onnx
scripts/build-app.sh
swift test
scripts/package-dmg.sh
```

For a notarized release, configure a Developer ID Application signing identity and a `notarytool` Keychain profile, then follow [the release instructions](docs/release/RELEASE-CHECKLIST.md). Keep signing secrets out of the repository.

## License

Project source: [MIT](LICENSE). Bundled models and runtimes retain their own [third-party licenses](Resources/Licenses/THIRD-PARTY.md). No private recordings or calibration data are distributed.

Independent community project; not an official OpenAI product and not affiliated with or endorsed by OpenAI.
