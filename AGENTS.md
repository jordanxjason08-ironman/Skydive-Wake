# Skydive Wake — contributor notes

- Native SwiftUI/AppKit menu bar app, Apple Silicon, macOS26+. Project code MIT; model/runtime licenses are separate.
- `Sources/WakeCore` owns configuration, normalization, matching, decoder hotwords and session policy. `Sources/CSpeech` wraps sherpa-onnx/Silero. `Sources/SkydiveWake` owns native audio, state and UI.
- Build using `MODEL_DIR`, `RUNTIME_DIR`, `VAD_MODEL` and `scripts/build-app.sh`; then `swift test` and `scripts/package-dmg.sh`. Exact versions and digests are in `docs/architecture/dependencies.json`; no automatic dependency downloads.
- `com.openai.sky.dive` is the target. Inactive: listen and open on match. Typing composer: keep listening and enable voice on match without reopening. Existing voice/connecting/muted or unconfirmed session: leave it as-is. Use only observed Speak/Unmute controls with bounded waits.
- English decoder hotwords are independently uppercased (`SKYDIVE`); matching still requires the configured full phrase. Do not replace misrecognized transcript strings to fake a match or change weights without evidence.
- Closing settings keeps standby running. Pause/Quit stop capture. Audio and test transcripts stay in memory; never commit private recordings, personal calibration data or credentials.
- Follow the compact360pt UI and root DESIGN.md. No visual redesign is required for ordinary fixes.
- Releases currently use an explicitly marked ad-hoc **test** DMG, not Apple-notarized software. Developer ID signing and notarization are required before advertising standard trusted distribution. Do not disable system security protections.
- Keep README.md and README.en.md aligned. Primary user downloads: Mac DMG and Windows Setup.exe; source/model input archives are for developers. Video provenance and editable sources are in `media/video-src`.
- Record meaningful changes and checks in both `docs/logs/development-log.md` and `handoff-log.md`; keep each below500 lines and archive both before either overflows. Logs contain public technical facts only.
- Windows uses only a manual workflow_dispatch build with draft-release guards; ordinary pushes never trigger it. Run appropriate checks before publishing and keep published assets immutable.

Windows extension authorized: WPF/NotifyIcon, same native speech bridge/model. Manual Windows workflow only. First-release binding uses actual selected window/controls; unknown states do not trigger. CI fixture success does not establish actual Skydive/microphone/CPU compatibility. Keep release labelled experimental with explicit evidence.

Windows test v0.2.0-windows-test.1 is published. CI50466858859 and full anonymous download checks passed; see docs/validation/windows-release-0.2.0.md. Actual Skydive/hardware/CPU remain unverified. Keep published assets immutable; use a new draft/version for changes. Licensed developer model input remains available.

Search discovery: maintain docs/discovery/project.json, regenerate with scripts/build-discovery.py, check with scripts/check-discovery.py. Site is plain static docs in site/, dedicated codex/github-pages branch; publish only that directory with scripts/publish-discovery.py. Keep FAQ/schema/README statuses and installer URLs consistent. Do not invent ratings, indexing/rank or official OpenAI affiliation. A project-path robots.txt does not govern the host root.

Search docs are live at https://jordanxjason08-ironman.github.io/Skydive-Wake/ (English /en/), source codex/github-pages root, HTTPS enforced. SEO/GEO evidence and maintenance are in docs/discovery;9 live resources and live1440/390 navigation passed. About description/20 Topics/homepage updated. External search/AI indexing or ranking is not confirmed. Keep app/release assets unchanged for docs-only work.

IndexNow: public project-scoped ownership proof is in docs/discovery/indexnow.json and generated as one site text file; it is not an account secret. Submission receipt202 means validation pending, NOT indexed. scripts/submit-discovery-indexnow.py skips unchanged accepted content. Final Pages run50470269252/source70fd1672 succeeded. Keep external indexing/rank unclaimed until actually verified.
