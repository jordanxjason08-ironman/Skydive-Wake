# Search and AI discovery maintenance

The canonical identity is jordanxjason08-ironman/Skydive-Wake. Preserve repository/release URLs; do not rename the repository for keyword stuffing. The project is independent from OpenAI. No reviews, ratings, recommendations, backlinks or performance claims may be invented.

## Scope and content source

- GitHub About: clear Chinese/English purpose and platform scope; relevant Topics only (GitHub supports up to20).
- README: descriptive titles, clear installer links, natural question/answer sections, evidence and cross-links. The standalone utility's local recognition must not imply offline Skydive or provided subscription access.
- `docs/discovery/project.json`: reviewed source facts. `scripts/build-discovery.py` generates bilingual FAQ, FACTS.md, llms.txt and static site HTML/JSON-LD/sitemap; keep them aligned after version/status updates.
- `site/`: lightweight static documentation, not a new app or a visual redesign. Chinese root and English /en/, self-canonicals and reciprocal hreflang, source-visible text/links, Open Graph/Twitter preview from existing project media. Separate SoftwareApplication entities retain each platform's real test/signing boundaries. FAQ schema exactly matches visible answers. No aggregateRating/review is fabricated; no rich-result eligibility or search ranking is promised.
- No runtime JavaScript, analytics, cookies, new fonts/frameworks or dependency downloads. Existing project typography/colors. Installer binaries and app source remain unchanged.

## Publishing

Publish only `site/` content on the dedicated `codex/github-pages` branch, configured as the root GitHub Pages source. Never publish the original private history or arbitrary repository folders. `.nojekyll` avoids theme/build dependencies. A Pages deployment run is expected; Windows remains workflow_dispatch-only. Verify site, language links, asset/download links and metadata after deployment, then point repository About homepage at the live documentation URL.

A project Pages site is at `/Skydive-Wake/`. Its own `/Skydive-Wake/robots.txt` would NOT control crawlers at the host root. Do not pretend otherwise or overwrite another site's origin robots.txt. Inspect `https://jordanxjason08-ironman.github.io/robots.txt`; HTML robots metadata is controlled here. Publish a project sitemap and link it visibly. `llms.txt` is an optional discovery aid, not an officially required SEO mechanism or a promise that AI engines consume it.

No Search Console/Bing ownership, indexing submission, recommendation or rank is claimed without actual evidence. No paid service or third-party announcement is authorized by this task. Technical deployment success is different from being indexed or ranking first.

## Official references checked

- [GitHub Topics](https://docs.github.com/en/repositories/managing-your-repositorys-settings-and-features/customizing-your-repository/classifying-your-repository-with-topics)
- [GitHub Pages publishing sources](https://docs.github.com/en/pages/getting-started-with-github-pages/configuring-a-publishing-source-for-your-github-pages-site)
- [Google AI search guidance](https://developers.google.com/search/docs/fundamentals/ai-optimization-guide): useful, reliable, crawlable content and normal SEO foundations, not special GEO hacks.
- [OpenAI crawlers](https://developers.openai.com/api/docs/bots): OAI-SearchBot is for search; GPTBot is a separate training preference. This work does not alter the user's training-crawler policy.

## Live rollout verified 2026-12-19

Site: https://jordanxjason08-ironman.github.io/Skydive-Wake/ and /en/. Pages commit51e86e81f76f9e727c8dd1a11f6bb817506e362e; deployment run50469637971 succeeded in about30 seconds. Nine public resources match local source byte-for-byte; both live languages passed desktop1440/mobile390 layout and actual navigation/keyboard checks. Description and20 relevant Topics are live, with the verified site as repository homepage. Exact-project GitHub repository search finds the project. Google/Bing/AI indexing, ranking and Search Console submission have NOT been established. See audit-after.json, deployment-checks.json and browser-checks-live.json.

The static site is marked as documentation in .gitattributes, and the existing vendor C header as vendored, to keep repository language classification about the app rather than documentation/vendor bulk. No app binaries, source behavior, signed artifacts or published release assets were changed.

To recheck: run build-discovery.py and check-discovery.py. Browser QA uses an already installed Chrome with a dedicated temporary profile and remote-debugging-port=0 at build/discovery/chrome-cdp; Node's built-in WebSocket supplies CDP, without npm installs. check-discovery-browser.mjs defaults to a local server mapping /Skydive-Wake/ to site/, or set DISCOVERY_BASE_URL to the deployed project URL. Close only the test-owned browser after checks.

## IndexNow notification

Official protocol reference: https://www.indexnow.org/documentation (option2 supports a verification file scoped to a project subdirectory). A second small Pages deployment adds only a public ownership-verification text file; the HTML/CSS/downloads are unchanged. The value is publicly fetched by design, not an account credential or a secret. Source configuration is indexnow.json. No search-portal login or private key is stored.

At2026-12-19 09:23UTC, IndexNow received the two owned documentation URLs with HTTP202 (ownership validation pending). This means receipt of a notification, NOT crawl/index/ranking confirmation and NOT Google submission. See indexnow-submission.json. The submit script verifies the deployed file, restricts URLs to this project, makes one bounded request and skips unchanged accepted content to avoid duplicate notifications. No bulk SEO spam or third-party messages were sent.

Local maintenance: run `python3 -m http.server 64721 --bind 127.0.0.1 --directory site`, start an installed Chrome with `--headless=new --remote-debugging-port=0 --user-data-dir=<project>/build/discovery/chrome-cdp` in a separate terminal, then run `DISCOVERY_BASE_URL=http://127.0.0.1:64721/ node scripts/check-discovery-browser.mjs` using Node22+ (built-in WebSocket). No npm/browser install is required.
