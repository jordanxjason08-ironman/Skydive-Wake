# Skydive Wake 0.1.1 — Public test build

Apple Silicon Mac, macOS 26 or later; Skydive must already be installed and set up.

1. Open the DMG and drag **Skydive Wake.app** to your **Desktop** or **Applications** folder.
2. Open the app and allow Microphone and Accessibility when requested.
3. Save a wake phrase such as `你好` or `你好 skydive`, test it, then start standby.
4. Close settings to keep running in the menu bar. Pause and Quit stop local capture.

Typing mode continues wake listening and a match enables voice in the existing window. Existing voice, connecting or muted sessions are left as-is.

Models and native runtimes are included; Python and a separate model download are not required to run the app. Keep the app at a fixed location after authorizing it.

This is an ad-hoc-signed test build, not an Apple-notarized release. macOS may block the first launch. Read Apple's official guidance: https://support.apple.com/en-us/102445 . Developer ID signing and notarization are pending.

Audio and test transcripts remain in memory. Uninstalling the app does not delete your saved settings. This independent project does not provide Skydive access or subscription and is not an official OpenAI product.
