# Development log

## 2026-12-19 12:40–12:58 (Beijing time)

- Prepared the initial public export of the tested0.1.1 native macOS app, preserving the original model, runtime and app executable. Private recordings, experiments and internal repository history are excluded.
- Added Chinese and English README files with a direct, clearly labelled DMG download link, drag-to-Desktop/Applications instructions and a prominent unnotarized-test-build notice.
- Added bilingual instructions inside the DMG. Ten core tests pass in the exported checkout; the package and media scripts pass syntax checks.
- Created a15.000-second1920×1080/30fps H.264/AAC demo using real app screenshots, original instructional graphics and local Mandarin speech synthesis. It is labelled as screenshots plus illustrated workflow, not continuous live recording. Added an inline GIF preview and editable sources/provenance.
- Prepared v0.1.1-test.1 as a GitHub prerelease with DMG, source, MP4 and SHA-256 checks. Developer ID signing and Apple notarization remain outside this test release. No automatic Actions workflow is added.
- Browser verification confirmed public visibility, the bilingual pages, installer link and inline GIF. Corrected Chinese emphasis delimiters that GitHub rendered as literal asterisks; this documentation-only correction leaves the tested App unchanged.

## Codex - 2026-12-19 12:58-15:59 (Beijing time)

- Published v0.1.1-test.1 as a Public prerelease at 15:56 with all four labelled assets. GitHub sizes/digests match the verified DMG, MP4, source ZIP and checksum file.
- Downloaded ALL four assets anonymously in full; every SHA-256 matches. Both README files match their anonymous public copies. Evidence: docs/validation/public-release-0.1.1.json. Temporary downloaded copies were removed.
- DMG asset904989583:145281585 bytes, SHA256 0e4e2198d734f9a50a653e433b001c7b5c70e15d2b406e9ca7de86e79fd632fe. Upload retries encountered TLS timeouts and slow transfer. Command-scoped en0 selection with an official DNS-resolved uploads address succeeded; TLS verification remained enabled and global proxy/VPN/security settings were unchanged. Redundant upload attempts were stopped.
- Updated PRODUCT to distinguish published test distribution from pending Developer ID signing/notarization. Final documentation sync adds evidence, with no App or tagged code changes and no Actions workflow.
- Public github-main history remains separate from private original main. Original main is committed only locally; private experiments, recordings and existing untracked docs/research remain untouched.
