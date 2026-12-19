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

## Codex - Windows implementation (2026-12-19, Beijing time; build pending)

- User approved Windows implementation/direct GitHub test release without a user trial, and separately approved dependency downloads on the Windows build runner. Added WPF tray settings, WASAPI capture/resampling/bounded queue, same C speech bridge, state policy, timeout-controlled persistent UIA helper and actual-control binding. No Windows private API or process name is assumed.
- Added core regression runner, synthetic mixed-language native replay, cross-process fixture UI Automation, WPF render, installer install/replay/uninstall checks and a manual-only Windows workflow. Native2.0.3 archive digests pinned; existing model digests reused. Inno Setup per-user unsigned installer bundles runtime/model and retains settings on uninstall.
- B visual direction preserved. New Windows binding flow is explicitly experimental. Actual Skydive linkage, microphone hardware and CPU remain unverified. CI build/check status is pending, not passed. No Mac tool installation, personal recordings or changes to installed Mac app.
- NAudio official license retrieved and upstream starred; sherpa upstream starred. Build staging ZIP contains only already-distributed models and an original system-synthesized phrase, no experiments/private data. Draft Windows release is being prepared; source push is required to execute the authorized manual Windows workflow.

- First Windows run50464990559 compiled the native bridge and passed15 core checks. WPF compilation failed because desktop implicit usings omit System.IO; added an explicit global import and removed redundant UIAutomation references already supplied by WPF. Batched permission-denied/stop cleanup, lock-vs-sleep state preservation, native VAD replay and existing wave icon packaging before the next build. No failed package was published.

- Second Windows run50465244936 passed WPF compilation, VAD-enabled native replay (hello Skydive, wake_count1, ORT1.28.2), fixture typing-to-voice/active/unknown checks and real WPF rendering. Installer failed because the hosted Inno image omits ChineseSimplified.isl. Removed only that language entry: existing English installer plus bilingual installation instructions and Chinese App UI; no extra language pack download. Added native CRT dependency inspection and default multimedia microphone change reconciliation before the final package run.

- Added Windows-native settings interaction acceptance: actual WPF input/button automation checks invalid phrase recovery, successful persistence, close-to-tray, single-instance reopening and clean quit without accessing microphone hardware. This uses an isolated temporary settings store and removes it afterward. Next package run includes these checks; real Skydive remains explicitly unverified.

- Run50465698135 passed all checks, including real WPF save validation/persistence, close-to-tray, single-instance reopening, quit and installer round trip. Final review found missing/moved target executables and inaccessible matching windows could otherwise appear inactive; added unknown-state protection and a missing-application fixture assertion, requiring one final run.
- Kept a licensed developer model/synthetic input archive so source builds remain reproducible, updating only its pinned digest; model hashes are unchanged. Added manual-workflow draft guards before download/upload to refuse overwriting published releases. No local Mac installs or user recordings.

- Added an explicit minimized-typing fixture: a recognized typing composer that is offscreen remains wakeable and is reopened before voice invocation, while active/unknown states stay protected. This closes the minimized-window path before publication and requires a package rebuild; no UI direction, model or Mac code changes.

- Run50466288944 passed the full package and missing-application check. The added minimized-typing test in50466553489 then failed: UIA offscreen properties alone did not establish native minimization. Added Win32 IsIconic/IsWindowVisible alongside UIA, prioritizing confirmed hidden typing before a visible-control result. This is a bounded behavioral fix, not a blind shortcut toggle. Added .NET runtime-pack license/third-party notice collection to the installer. Final revalidation pending.

## Codex - 2026-12-19 16:51 Beijing time (Windows release checks complete)

- Final run50466858859 passed on source fa80bb92efb3217e46f7c266727a692eb0500cec:15 core checks, VAD-enabled native mixed-language replay (SKYDIVE, one match, ORT1.28.2), fixture typing/active/unknown/missing/minimized cases, real WPF input/save/close/background/single-instance/quit, native CRT dependency inspection, settings rendering, installer/installed replay/uninstaller. .NET notices are included.
- Final artifacts downloaded from the draft and checked against every GitHub digest; model input archive includes licenses, with unchanged original model hashes. Both README files have separate Setup.exe and DMG links and were checked through the GitHub Markdown renderer. The app source/build scripts remain identical to the successful CI source; only release docs/metadata are changing.
- Publishing the unsigned Windows prerelease directly under user authorization. First use needs actual-control binding. Real Skydive linkage, microphone hardware/device/sleep behavior and Windows CPU/power remain unverified; no user trial or Mac installation/permission changes. Public anonymous download results follow in the closing record.

## Codex - 2026-12-19 16:51-16:55 Beijing time (Windows published)

- Published Public prerelease v0.2.0-windows-test.1 with five labelled assets. Setup.exe187227848 bytes, SHA256 83636885153fc03061efb5a5b0712a0d61bb0c0ecc35a5e7625ba4e67afcf44f. Tag b3792d7089a36bfb38a1707cd5c939882f13a808 contains reviewed docs and the unchanged successful CI app source.
- All five assets downloaded anonymously in full and matched SHA; both README public copies matched. Evidence: docs/validation/windows-public-downloads-0.2.0.json and windows-native-0.2.0.json. Temporary download directories were removed. Manual workflow observes isDraft=false and refuses future overwrite. All build jobs are complete.
- README files distinguish Mac DMG and Windows Setup.exe; licensed developer ZIP is clearly NOT installer. WPF screenshot provenance recorded. Repository About covers both platforms. Installed Mac app/configuration/permissions and private experiments/research were untouched.
- First Windows setup needs actual-control binding. Real Skydive linkage, microphone hardware/device/sleep and Windows CPU/power remain unverified. Unsigned installer may trigger SmartScreen; no security settings were weakened. This is an experimental test release.
- Only clean github-main export history was pushed. Private branch is committed locally. Manual workflow retries addressed actual failures or new acceptance coverage; ordinary pushes do not trigger CI.

## Codex - 2026-12-19 17:14 Beijing time (search discovery, deploy pending)

- User requested GitHub SEO/GEO. Preserve repository name/releases, factual platform/signing limits and private history isolation. Added descriptive bilingual README titles/intro/FAQ and canonical repo identity, with a reviewed single-source project fact record, generated FAQ/FACTS/llms index and a lightweight bilingual static documentation site. No app or installer changes, new software downloads, paid tools, fabricated reviews or third-party outreach.
- Site carries separate Mac/Windows SoftwareApplication entities, visible FAQ matching JSON-LD, canonical/hreflang, OG/Twitter metadata and a sitemap. Optional llms.txt is not claimed as an AI ranking mechanism. Project-path robots.txt intentionally omitted; origin robots returns404, and origin policy is not controlled by a project subpath.
- Static checks passed, including factual/FAQ/schema parity and public-file scan. Existing Chrome/CDP tested both languages at1440 and390 pixels, actual language click, FAQ anchor and keyboard skip link; no overflow. Native headless CLI clamps narrow windows to500, so explicit CDP emulation established the actual390-pixel viewport before signoff. Two representative renders inspected. No framework/browser install or user browser-profile changes.
- Publish only site/ to isolated codex/github-pages via an idempotent API script, with one expected GitHub Pages deployment. Source/metadata update is authorized immediately. External search indexing/rank and Search Console ownership/submission remain unclaimed.

## Codex - 2026-12-19 17:15-17:20 Beijing time (SEO/GEO deployed)

- Published the bilingual documentation on dedicated orphan-origin codex/github-pages commit51e86e81f76f9e727c8dd1a11f6bb817506e362e. Only11 static site files are on that branch; no private history. Pages run50469637971 succeeded, HTTPS enforced, source/root verified, origin robots404 observed and no X-Robots-Tag noindex. No ineffective project-path robots file was created.
- Updated bilingual About description and20 relevant Topics while preserving existing topics. Homepage now points to the live verified site. Both README files have purpose/search phrasing, installer links, direct FAQ and canonical evidence/AI-readable cross-links. Added factual language classification attributes for docs and the existing vendor header.
- Nine live resources match local bytes. Chrome/CDP passed both languages at1440/390, actual language switch, FAQ anchor and keyboard skip. JSON-LD matches visible answers; per-platform status/signing limits and direct downloads are preserved. Primary facts, screenshot review and deployment/browser/metadata evidence are in docs/discovery.
- Exact-project GitHub search finds the repo. External Google/Bing/AI indexing/rank is not confirmed; no Search Console/Bing ownership or submission, fake ratings/backlinks, outreach or paid service is claimed. Optional llms.txt is not a special ranking requirement.
- App code, installers, release assets, models, Mac permissions/settings, experiments and existing untracked research remain unchanged. No new software was downloaded/installed. One Pages deployment only; ordinary source pushes do not run the Windows workflow. Record final public sync and preserve original/private branch only locally.

### IndexNow scope and final notification - 2026-12-19 17:23 Beijing time

- Official IndexNow option2 permits a verification file at the project path, without control of the host-root robots policy or search-portal credentials. Published one public proof file on codex/github-pages commit70fd167299e8175f7dfddc56c54e81d781be6aa1, leaving all document/image/download bytes unchanged. This required a second short Pages deployment, not an app/Windows run.
- The live proof file matched before notifying https://api.indexnow.org/indexnow about the Chinese/English pages. HTTP202 received: validation pending, indexing/ranking NOT confirmed, no Google submission claimed. The proof is public by protocol, not an account secret. Receipt and a content-fingerprint duplicate guard are retained; future identical submissions are skipped.
- Final source/profile/metadata checks and source sync follow; do not turn notification receipt into an indexing claim. App/release/privacy boundaries remain unchanged.

### Final search-discovery checks - 2026-12-19 17:26 Beijing time

- Both Pages deployments succeeded (50469637971 and50470269252); final source70fd167299e8175f7dfddc56c54e81d781be6aa1. Re-running the publisher with unchanged content skipped a new commit/deployment; re-running IndexNow submission with the same fingerprint skipped a duplicate request. Final receipts remain202/pending verification, not indexed.
- Relevant source/metadata/files validated and final public sync prepared; only technical docs, metadata and classification changed. App sources and release assets stayed immutable. Dedicated test Chrome profiles and local preview server are being closed; audit/QA evidence is retained. Private history and untracked research remain outside publication.
