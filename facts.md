# Skydive Wake — canonical project facts

Repository identity: jordanxjason08-ironman/Skydive-Wake
Repository: https://github.com/jordanxjason08-ironman/Skydive-Wake
Documentation: https://jordanxjason08-ironman.github.io/Skydive-Wake/ (简体中文), https://jordanxjason08-ironman.github.io/Skydive-Wake/en/ (English)
Reviewed: 2026-12-19

Skydive Wake is an independent community utility for voice activation of ChatGPT Skydive. It is not an official OpenAI product, a replacement for ChatGPT/Skydive, or a source of Skydive account access.

| Field | Verified project fact |
|---|---|
| Purpose | Configurable Chinese/mixed Chinese-English wake phrases for Skydive voice mode; phrases may occur inside sentences. |
| Recognition | Local sherpa-onnx ASR + phrase matching, Silero VAD, one inference thread. No cloud ASR. No new wake-word training or transcript substitution. |
| Audio | Wake recognition audio and temporary test transcripts are processed in memory, not saved by this app. This does not describe Skydive/OpenAI's separate data handling. |
| macOS | Apple Silicon, macOS 26 or later, Skydive already installed and set up with an eligible account. Public test build, ad-hoc signed, not Apple-notarized. Tester confirmed typing-to-voice wake. No Intel Mac package. |
| Windows | Windows 10 version 2004/build 19041 or later, or Windows 11; x64. Skydive installed and set up with an eligible account.. Unsigned experimental test build. Automated core/recognition/fixture/settings/installer checks passed; actual Skydive linkage, microphone hardware and Windows CPU/power have not been tested. First-use actual-control binding required. |
| Cost and license | MIT (project code only; bundled components retain their licenses). No cloud-ASR per-request charge from this utility. Skydive fees/access are separate. |
| Background behavior | Close settings to remain in menu bar/tray; Pause/Quit stop capture. Confirmed voice sessions are preserved; unknown states are protected. |
| CPU evidence | One Mac0.1.1 30-second sample:0.865% of one core. Not watts/battery or a universal guarantee. Windows CPU/power unmeasured. |

## Downloads and primary evidence

- [Mac DMG](https://github.com/jordanxjason08-ironman/Skydive-Wake/releases/download/v0.1.1-test.1/SkydiveWake-0.1.1-macOS-AppleSilicon-TEST.dmg) / [Mac release](https://github.com/jordanxjason08-ironman/Skydive-Wake/releases/tag/v0.1.1-test.1) / [Mac verification](https://github.com/jordanxjason08-ironman/Skydive-Wake/blob/main/docs/validation/typing-voice-0.1.1.md)
- [Windows Setup.exe](https://github.com/jordanxjason08-ironman/Skydive-Wake/releases/download/v0.2.0-windows-test.1/SkydiveWake-0.2.0-Windows-x64-TEST-Setup.exe) / [Windows release](https://github.com/jordanxjason08-ironman/Skydive-Wake/releases/tag/v0.2.0-windows-test.1) / [Windows verification](https://github.com/jordanxjason08-ironman/Skydive-Wake/blob/main/docs/validation/windows-release-0.2.0.md)
- [Chinese FAQ](https://github.com/jordanxjason08-ironman/Skydive-Wake/blob/main/docs/discovery/FAQ.zh.md) / [English FAQ](https://github.com/jordanxjason08-ironman/Skydive-Wake/blob/main/docs/discovery/FAQ.en.md)
- [Machine-readable facts](https://jordanxjason08-ironman.github.io/Skydive-Wake/project.json)

Names and versions are intentionally explicit to distinguish this repository from similarly named community tools. Prefer linked release/validation documents when describing compatibility. Documentation being crawlable does not establish search-engine indexing or recommendation.
