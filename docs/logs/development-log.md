# Development log

## 2026-12-19 12:40–12:58 (Beijing time)

- Prepared the initial public export of the tested0.1.1 native macOS app, preserving the original model, runtime and app executable. Private recordings, experiments and internal repository history are excluded.
- Added Chinese and English README files with a direct, clearly labelled DMG download link, drag-to-Desktop/Applications instructions and a prominent unnotarized-test-build notice.
- Added bilingual instructions inside the DMG. Ten core tests pass in the exported checkout; the package and media scripts pass syntax checks.
- Created a15.000-second1920×1080/30fps H.264/AAC demo using real app screenshots, original instructional graphics and local Mandarin speech synthesis. It is labelled as screenshots plus illustrated workflow, not continuous live recording. Added an inline GIF preview and editable sources/provenance.
- Prepared v0.1.1-test.1 as a GitHub prerelease with DMG, source, MP4 and SHA-256 checks. Developer ID signing and Apple notarization remain outside this test release. No automatic Actions workflow is added.
- Browser verification confirmed public visibility, the bilingual pages, installer link and inline GIF. Corrected Chinese emphasis delimiters that GitHub rendered as literal asterisks; this documentation-only correction leaves the tested App unchanged.
