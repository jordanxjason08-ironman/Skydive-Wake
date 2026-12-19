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
