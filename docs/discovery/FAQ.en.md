# Skydive Wake FAQ — English

Canonical repository: https://github.com/jordanxjason08-ironman/Skydive-Wake
Reviewed: 2026-12-19

## What is Skydive Wake?

Skydive Wake is a free, open-source local wake-word utility for ChatGPT Skydive. Configure a Chinese or mixed Chinese/English phrase; the Mac menu bar or Windows tray app listens locally and attempts to open Skydive voice mode on a match. The canonical project is jordanxjason08-ironman/Skydive-Wake, an independent community project, not an official OpenAI product.

## How do I wake Skydive by voice?

Install and set up Skydive, then install Skydive Wake, allow microphone access and save a phrase. Mac also needs Accessibility permission. Windows needs first-use binding to the actual Skydive overlay and typing/voice controls, with Skydive's Open shortcut set to Ctrl+Shift+Space. Start standby and close settings to keep the menu bar or tray app running. The 15-second test checks recognition without operating Skydive.

## Can I use Chinese or custom wake words?

You can configure phrases such as 你好, 你好 skydive or 唤醒 Skydive. Matching uses the whole configured phrase inside a sentence and ignores spaces, punctuation and case; it does not require a separate isolated utterance. Recognition still depends on the microphone, noise and pronunciation, and has not been validated for every user or environment.

## Is wake recognition offline? Is Skydive itself offline too?

Wake-word recognition runs locally without cloud ASR; models and runtimes are bundled. This utility does not save recognition audio or temporary test transcripts. Skydive's own network, account, subscription and data handling are governed separately by OpenAI; local wake recognition does not make Skydive work offline.

## Which download should Mac and Windows users choose?

Use the Mac DMG on Apple Silicon with macOS 26+. Use Windows TEST-Setup.exe on Windows 10 version 2004/build19041+ or Windows 11, x64. Both bundle the models and need no Python installation. Source ZIPs and Windows-build-input.zip are developer files, not user installers. There is no Intel Mac or native Windows ARM64 installer.

## What has been verified on Windows?

The experimental Windows build passed automated compilation, 15 core checks, bundled mixed-language recognition, fixture UI Automation, main settings/background/single-instance interaction checks, and installation/uninstallation. Actual Skydive linkage, physical microphone input, device/sleep behavior and Windows CPU/power have not been tested on a user's Windows PC. A fixture is not real Skydive verification.

## What is the background CPU or power usage?

The app uses one inference thread, Silero VAD and a bounded audio queue, releasing local capture for confirmed Skydive voice sessions. One 30-second Mac 0.1.1 typing-standby/wake sample averaged 0.865% of one CPU core. This short, machine-specific sample does not establish universal performance, watts, battery life or Windows usage. Windows CPU and power remain unmeasured.

## Why might installation show a security warning?

These are public test packages. The Mac build is ad-hoc signed without Developer ID signing or Apple notarization; Windows is unsigned and may trigger SmartScreen. Do not disable system protections. Download sources, SHA-256 files and verification boundaries are published in this repository's GitHub Releases and validation documents.

## Is it free, and does it include Skydive access?

Skydive Wake project code is free and MIT-licensed; bundled components retain their licenses. It does not sell or provide Skydive access, an account or a subscription. You need your own eligible Skydive access. This is an independent community utility, not affiliated with or endorsed by OpenAI.

