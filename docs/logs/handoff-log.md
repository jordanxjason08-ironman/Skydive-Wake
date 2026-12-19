# Handoff log

## Codex · 2026-12-19 12:40–12:58 (Beijing time)

- Public repository target: jordanxjason08-ironman/Skydive-Wake, main branch. This export starts with a clean history; private development history and personal data are not part of it.
- Current App0.1.1 supports Apple Silicon/macOS26+, including wake from an existing typing composer. Ten core tests pass and a tester confirmed typing-to-voice behavior.
- README.md is Chinese; README.en.md is English. Both prioritize the TEST.dmg installer, distinguish source archives, and explain first-use permissions and the lack of Apple notarization.
- Video source is in media/video-src; render.sh uses existing macOS Swift/AppKit, FFmpeg and the Tingting voice. media/demo-preview.gif is the silent preview; the release MP4 has Mandarin narration and bilingual visuals.
- Release tag: v0.1.1-test.1. Keep it marked prerelease/ad-hoc, never advertise it as a notarized trusted installer. Future release validation should cover downloaded assets and their checksums; signing credentials belong in Keychain, never Git.
- GitHub's actual README renderer was checked. A follow-up documentation-only commit fixes Chinese emphasis punctuation; the tag still identifies the original tested code snapshot, while main contains the rendered-copy correction. No App binary change or CI workflow was introduced.
