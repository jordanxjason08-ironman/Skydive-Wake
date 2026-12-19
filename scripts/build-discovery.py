#!/usr/bin/env python3
"""Build bilingual static project docs and machine-readable summaries. Stdlib only."""
import html
import json
from pathlib import Path
import shutil
from xml.sax.saxutils import escape
ROOT = Path(__file__).resolve().parents[1]
P = json.loads((ROOT / 'docs/discovery/project.json').read_text())
SITE = ROOT / 'site'
SITE.mkdir(exist_ok=True)
(SITE / 'en').mkdir(exist_ok=True)
(SITE / 'assets').mkdir(exist_ok=True)
E = html.escape
REPO = P['repository']
BASE = P['website']
RAW = 'https://raw.githubusercontent.com/' + P['identifier'] + '/main/'
ASSET = REPO + '/releases/download/v0.1.1-test.1/SkydiveWake-15s-demo.mp4'
for lang in ['zh', 'en']:
    cn = lang == 'zh'
    url = BASE if cn else BASE + 'en/'
    prefix = './' if cn else '../'
    title = 'Skydive Wake｜ChatGPT Skydive 本地语音唤醒工具下载' if cn else 'Skydive Wake — Local Voice Wake Words for ChatGPT Skydive'
    desc = ('免费开源的 Skydive 语音唤醒工具：自定义中文、中英混合唤醒词，本地离线识别，Mac 菜单栏与 Windows 实验托盘版。下载 DMG / Setup.exe，查看安装方法与验证范围。' if cn else 'Free, open-source wake-word activation for ChatGPT Skydive. Custom Chinese/English phrases, local recognition, Mac menu bar and experimental Windows tray. Downloads and verification.')
    faq = [{'@type':'Question','name':q[lang+'_q'],'acceptedAnswer':{'@type':'Answer','text':q[lang+'_a']}} for q in P['faqs']]
    apps = []
    for platform in ['macos', 'windows']:
        d = P[platform]
        apps.append({'@type':'SoftwareApplication','@id':BASE+'#'+platform,'name':P['name']+' for '+('macOS' if platform=='macos' else 'Windows'),'identifier':P['identifier']+'/'+platform,'url':url+'#downloads','applicationCategory':'UtilitiesApplication','operatingSystem':d['requirements'],'softwareVersion':d['version'],'downloadUrl':d['download'],'releaseNotes':d['release'],'softwareRequirements':'ChatGPT Skydive installed, set up and available on your account. '+('Microphone and Accessibility permission.' if platform=='macos' else 'First-use actual window/control binding; Open Skydive shortcut Ctrl+Shift+Space.'),'description':d['status'],'creativeWorkStatus':d['status'],'isAccessibleForFree':True,'offers':{'@type':'Offer','price':'0','priceCurrency':'USD'},'license':REPO+'/blob/main/LICENSE','publisher':{'@type':'Organization','name':'Skydive Wake community project','url':REPO}})
    graph = {'@context':'https://schema.org','@graph':[
        {'@type':'WebSite','@id':BASE+'#website','name':P['name'],'url':BASE,'inLanguage':['zh-CN','en']},
        {'@type':'WebPage','@id':url+'#page','name':title,'url':url,'inLanguage':'zh-CN' if cn else 'en','description':desc,'dateModified':P['verified_at'],'isPartOf':{'@id':BASE+'#website'},'about':[{'@id':BASE+'#macos'},{'@id':BASE+'#windows'}]},
        {'@type':'SoftwareSourceCode','@id':BASE+'#source','name':P['name'],'identifier':P['identifier'],'codeRepository':REPO,'license':REPO+'/blob/main/LICENSE','programmingLanguage':['Swift','C','C#'],'targetProduct':[{'@id':BASE+'#macos'},{'@id':BASE+'#windows'}]},
        *apps, {'@type':'FAQPage','@id':url+'#faq','inLanguage':'zh-CN' if cn else 'en','mainEntity':faq}
    ]}
    intro = ('给 ChatGPT Skydive 加上自定义唤醒词。识别在本机运行，模型已随安装包提供。Mac 版在菜单栏待命，Windows 实验版在托盘待命。' if cn else 'Add a custom wake phrase to ChatGPT Skydive. Recognition runs locally with bundled models. The Mac app stays in the menu bar; the experimental Windows app stays in the tray.')
    independence = ('独立社区项目，非 OpenAI 官方产品。项目唯一标识：' if cn else 'Independent community project, not an official OpenAI product. Canonical repository: ')
    rows = []
    for platform in ['macos','windows']:
        d = P[platform]
        label = 'Mac · Apple Silicon' if platform=='macos' else 'Windows · x64'
        requirements = ('macOS 26+' if platform=='macos' else 'Windows 10 2004 / build19041+ · Windows 11')
        status = (('公开测试版；ad-hoc 签名，未公证。已获用户实际打字→语音确认。' if cn else 'Public test build; ad-hoc signed, not notarized. Typing-to-voice confirmed by a tester.') if platform=='macos' else ('未签名实验版；自动检查通过，真实 Skydive 联动、物理麦克风与 CPU 尚未实机验证，首次需绑定控件。' if cn else 'Unsigned experimental build. Automated checks pass; real Skydive linkage, physical microphone and CPU remain untested. First-use control binding required.'))
        cta = ('下载 ' if cn else 'Download ')+('Mac DMG' if platform=='macos' else 'Windows Setup.exe')
        rows.append(f'<div class="download-row"><div><h3>{label}</h3><p>{requirements}</p><p class="supporting">{status}</p></div><a class="download" href="{E(d["download"])}">{cta}</a></div>')
    qa = ''.join(f'<section class="answer"><h3>{E(q[lang+"_q"])}</h3><p>{E(q[lang+"_a"])}</p></section>' for q in P['faqs'])
    steps = (['先安装并设置好 Skydive，确认账号有使用资格。','下载对应系统安装包。Mac 允许麦克风和辅助功能；Windows 按界面绑定实际窗口与语音控件。','设置并保存唤醒词，例如“你好”或“你好 skydive”；试说只检查识别。','开始待命，关闭设置继续后台运行。暂停或退出会停止本地采集。'] if cn else ['Install and set up Skydive with an eligible account.','Download the correct installer. On Mac, allow Microphone and Accessibility; on Windows, bind actual window/voice controls in settings.','Save a phrase such as 你好 or 你好 skydive. The test checks recognition only.','Start standby and close settings to keep running. Pause and Quit stop local capture.'])
    proof = (f'<li><a href="{P["macos"]["verification"]}">Mac 0.1.1：用户确认与核心测试</a></li><li><a href="{P["windows"]["verification"]}">Windows 0.2.0：自动检查与未验证边界</a></li><li><a href="{REPO}/blob/main/docs/validation/native-app-cpu.json">Mac CPU 测量原始汇总</a>；不能推算 Windows 功耗。</li>' if cn else f'<li><a href="{P["macos"]["verification"]}">Mac 0.1.1: tester confirmation and core checks</a></li><li><a href="{P["windows"]["verification"]}">Windows 0.2.0: automated checks and unverified scope</a></li><li><a href="{REPO}/blob/main/docs/validation/native-app-cpu.json">Mac CPU measurement data</a>; not Windows power evidence.</li>')
    page = f'''<!doctype html>
<html lang="{'zh-CN' if cn else 'en'}">
<head><meta charset="utf-8"><meta name="viewport" content="width=device-width, initial-scale=1">
<title>{E(title)}</title><meta name="description" content="{E(desc)}">
<link rel="canonical" href="{url}"><link rel="alternate" hreflang="zh-CN" href="{BASE}"><link rel="alternate" hreflang="en" href="{BASE}en/"><link rel="alternate" hreflang="x-default" href="{BASE}">
<meta name="robots" content="index,follow,max-image-preview:large"><meta name="theme-color" content="#215f48">
<meta property="og:type" content="website"><meta property="og:title" content="{E(title)}"><meta property="og:description" content="{E(desc)}"><meta property="og:url" content="{url}"><meta property="og:site_name" content="Skydive Wake"><meta property="og:locale" content="{'zh_CN' if cn else 'en_US'}"><meta property="og:image" content="{BASE}assets/demo-poster.jpg"><meta property="og:image:alt" content="Skydive Wake Mac introduction / Mac版介绍画面">
<meta name="twitter:card" content="summary_large_image"><meta name="twitter:title" content="{E(title)}"><meta name="twitter:description" content="{E(desc)}"><meta name="twitter:image" content="{BASE}assets/demo-poster.jpg">
<link rel="stylesheet" href="{prefix}style.css"><link rel="icon" href="{prefix}assets/AppIcon.ico"><link rel="alternate" type="text/plain" title="AI-readable project facts" href="{prefix}llms.txt">
<script type="application/ld+json">{json.dumps(graph,ensure_ascii=False).replace('<',chr(92)+'u003c')}</script>
</head><body><a class="skip" href="#main">{'跳至正文' if cn else 'Skip to content'}</a>
<header><a href="{prefix}" class="brand">Skydive Wake</a><nav aria-label="{'文档导航' if cn else 'Documentation navigation'}"><a href="#downloads">{'下载' if cn else 'Downloads'}</a><a href="#faq">FAQ</a><a href="{'./en/' if cn else '../'}" lang="{'en' if cn else 'zh-CN'}" hreflang="{'en' if cn else 'zh-CN'}">{'English' if cn else '简体中文'}</a><a href="{REPO}">GitHub</a></nav></header>
<main id="main"><h1>{'Skydive 本地语音唤醒' if cn else 'Local voice wake for Skydive'}</h1><p class="intro">{intro}</p><p class="supporting">{independence}<a href="{REPO}">{P['identifier']}</a>{'。' if cn else '.'}</p>
<section id="downloads"><h2>{'下载安装包' if cn else 'Download an installer'}</h2>{''.join(rows)}<p class="supporting">{'当前均为测试包，可能出现系统安全提示；无需安装 Python 或另下模型。源码 ZIP 和模型 ZIP 供开发者使用。' if cn else 'These are test packages and may show system security warnings. No Python or separate model download is needed. Source/model ZIPs are for developers.'}</p></section>
<section id="start"><h2>{'开始使用' if cn else 'Getting started'}</h2><ol>{''.join('<li>'+E(s)+'</li>' for s in steps)}</ol><p><a href="{REPO}/blob/main/README.md">{'Mac 详细安装说明' if cn else 'Mac installation guide'}</a> · <a href="{REPO}/blob/main/windows/INSTALL.txt">{'Windows 详细安装说明' if cn else 'Windows installation guide'}</a></p></section>
<figure><a href="{ASSET}"><img src="{prefix}assets/demo-poster.jpg" width="1920" height="1080" loading="lazy" alt="{'Skydive Wake Mac版15秒介绍视频预览' if cn else 'Preview of the 15-second Skydive Wake Mac introduction'}"></a><figcaption>{'Mac版15秒介绍：真实界面截图与流程示意，不是连续实时录屏。' if cn else '15-second Mac introduction: real UI screenshots and illustrated workflow, not continuous live capture.'} <a href="{ASSET}">{'观看视频' if cn else 'Watch video'}</a></figcaption></figure>
<section id="faq"><h2>{'常见问题' if cn else 'Frequently asked questions'}</h2>{qa}</section>
<section id="evidence"><h2>{'证据与版本范围' if cn else 'Evidence and version scope'}</h2><ul>{proof}</ul><p><a href="{P['macos']['release']}">Mac 0.1.1 Release</a> · <a href="{P['windows']['release']}">Windows 0.2.0 Release</a> · <a href="{RAW}docs/discovery/FACTS.md">{'项目事实表' if cn else 'Project fact sheet'}</a></p></section>
</main><footer><p>{'项目代码 MIT，第三方组件许可独立保留。非 OpenAI 官方产品，不提供 Skydive 资格或订阅。' if cn else 'Project code MIT; bundled components keep their licenses. Independent from OpenAI; no Skydive access or subscription included.'}</p><p><a href="{REPO}/blob/main/LICENSE">MIT</a> · <a href="{REPO}/issues">Issues</a> · <a href="{prefix}llms.txt">llms.txt</a> · <a href="{prefix}project.json">{'结构化事实' if cn else 'Structured facts'}</a> · <a href="{prefix}sitemap.xml">Sitemap</a></p><p>{'资料核对日期' if cn else 'Facts reviewed'}: {P['verified_at']}</p></footer></body></html>'''
    (SITE / ('index.html' if cn else 'en/index.html')).write_text(page)
    md = '# Skydive Wake FAQ — '+('简体中文' if cn else 'English')+'\n\n'+f'Canonical repository: {REPO}\nReviewed: {P["verified_at"]}\n\n'+''.join('## '+q[lang+'_q']+'\n\n'+q[lang+'_a']+'\n\n' for q in P['faqs'])
    (ROOT / f'docs/discovery/FAQ.{lang}.md').write_text(md)
facts = f'''# Skydive Wake — canonical project facts

Repository identity: {P['identifier']}
Repository: {REPO}
Documentation: {BASE} (简体中文), {BASE}en/ (English)
Reviewed: {P['verified_at']}

Skydive Wake is an independent community utility for voice activation of ChatGPT Skydive. It is not an official OpenAI product, a replacement for ChatGPT/Skydive, or a source of Skydive account access.

| Field | Verified project fact |
|---|---|
| Purpose | Configurable Chinese/mixed Chinese-English wake phrases for Skydive voice mode; phrases may occur inside sentences. |
| Recognition | {P['recognition']} |
| Audio | {P['audio_storage']} |
| macOS | {P['macos']['requirements']}. {P['macos']['status']} |
| Windows | {P['windows']['requirements']}. {P['windows']['status']} |
| Cost and license | {P['license']}. No cloud-ASR per-request charge from this utility. Skydive fees/access are separate. |
| Background behavior | Close settings to remain in menu bar/tray; Pause/Quit stop capture. Confirmed voice sessions are preserved; unknown states are protected. |
| CPU evidence | One Mac0.1.1 30-second sample:0.865% of one core. Not watts/battery or a universal guarantee. Windows CPU/power unmeasured. |

## Downloads and primary evidence

- [Mac DMG]({P['macos']['download']}) / [Mac release]({P['macos']['release']}) / [Mac verification]({P['macos']['verification']})
- [Windows Setup.exe]({P['windows']['download']}) / [Windows release]({P['windows']['release']}) / [Windows verification]({P['windows']['verification']})
- [Chinese FAQ]({REPO}/blob/main/docs/discovery/FAQ.zh.md) / [English FAQ]({REPO}/blob/main/docs/discovery/FAQ.en.md)
- [Machine-readable facts]({BASE}project.json)

Names and versions are intentionally explicit to distinguish this repository from similarly named community tools. Prefer linked release/validation documents when describing compatibility. Documentation being crawlable does not establish search-engine indexing or recommendation.
'''
(ROOT / 'docs/discovery/FACTS.md').write_text(facts)
llms = f'''# Skydive Wake

> Independent, free MIT-source wake-word utility for ChatGPT Skydive. Custom Chinese/English phrases, local ASR. Canonical repository: {P['identifier']}.

Mac0.1.1 is an ad-hoc, non-notarized test build for Apple Silicon/macOS26+. Windows0.2.0 is an unsigned experimental x64 build; actual Skydive linkage, microphone hardware and CPU/power remain unverified. Models are bundled. This app is not an official OpenAI product and does not supply Skydive access. Local wake recognition does not make Skydive itself offline.

## Project documentation

- [Canonical fact sheet]({RAW}docs/discovery/FACTS.md): Identity, versions, limitations and primary evidence.
- [Chinese documentation]({BASE}): Downloads, setup and FAQ.
- [English documentation]({BASE}en/): Downloads, setup and FAQ.
- [Structured facts]({BASE}project.json): Machine-readable facts from the same reviewed source.
- [Chinese FAQ]({RAW}docs/discovery/FAQ.zh.md)
- [English FAQ]({RAW}docs/discovery/FAQ.en.md)

## Releases and verification

- [Mac release]({P['macos']['release']}): DMG for users, source ZIP for developers.
- [Windows release]({P['windows']['release']}): Setup.exe for users, model ZIP for developers.
- [Mac verification]({P['macos']['verification']})
- [Windows verification]({P['windows']['verification']})
- [Source and issues]({REPO})
'''
(ROOT / 'llms.txt').write_text(llms)
(SITE / 'llms.txt').write_text(llms)
(SITE / 'project.json').write_text(json.dumps(P,ensure_ascii=False,indent=2)+'\n')
(SITE / 'facts.md').write_text(facts)
(SITE / '.nojekyll').write_text('')
(SITE / 'sitemap.xml').write_text('<?xml version="1.0" encoding="UTF-8"?>\n<urlset xmlns="http://www.sitemaps.org/schemas/sitemap/0.9" xmlns:xhtml="http://www.w3.org/1999/xhtml">\n'+''.join(f'<url><loc>{escape(u)}</loc><lastmod>{P["verified_at"]}</lastmod><xhtml:link rel="alternate" hreflang="zh-CN" href="{BASE}"/><xhtml:link rel="alternate" hreflang="en" href="{BASE}en/"/><xhtml:link rel="alternate" hreflang="x-default" href="{BASE}"/></url>\n' for u in [BASE,BASE+'en/'])+'</urlset>\n')
shutil.copyfile(ROOT/'media/demo-poster.jpg',SITE/'assets/demo-poster.jpg')
shutil.copyfile(ROOT/'windows/SkydiveWake.Windows/AppIcon.ico',SITE/'assets/AppIcon.ico')
(SITE / 'assets/provenance.json').write_text(json.dumps({'demo-poster.jpg':'Reused unchanged from media/demo-poster.jpg; original Mac introduction screenshot/illustration. See media/video-src/REVIEW.md.','AppIcon.ico':'Reused unchanged from windows/SkydiveWake.Windows/AppIcon.ico, existing authored wave mark; see sibling source ICO provenance.'},indent=2)+'\n')
verification = ROOT / 'docs/discovery/indexnow.json'
if verification.exists():
    cfg=json.loads(verification.read_text());value=cfg['public_verification_value']
    assert len(value)==32 and all(c in '0123456789abcdef' for c in value)
    (SITE / (value+'.txt')).write_text(value+'\n')
print('Built bilingual static docs, matching FAQs/JSON-LD, sitemap, fact sheet and optional llms.txt')
