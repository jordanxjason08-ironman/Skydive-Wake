#!/usr/bin/env python3
"""Check search metadata/content parity without fetching packages or touching app binaries."""
import json
from html.parser import HTMLParser
from pathlib import Path
import xml.etree.ElementTree as ET
ROOT=Path(__file__).resolve().parents[1]
P=json.loads((ROOT/'docs/discovery/project.json').read_text())
BASE=P['website']
class Page(HTMLParser):
    def __init__(self):super().__init__();self.meta={};self.links=[];self.hrefs=[];self.h1=0;self.text=[];self.jsonld=[];self.capture=False;self.buffer=''
    def handle_starttag(self,tag,attrs):
        a=dict(attrs)
        if tag=='meta':self.meta[a.get('name',a.get('property',''))]=a.get('content','')
        if tag=='link':self.links.append(a)
        if tag=='a':self.hrefs.append(a.get('href',''))
        if tag=='h1':self.h1+=1
        if tag=='script' and a.get('type')=='application/ld+json':self.capture=True;self.buffer=''
    def handle_endtag(self,tag):
        if tag=='script' and self.capture:self.jsonld.append(json.loads(self.buffer));self.capture=False
    def handle_data(self,data):
        if self.capture:self.buffer+=data
        else:self.text.append(data)
for lang,path in [('zh','index.html'),('en','en/index.html')]:
    page=Page();page.feed((ROOT/'site'/path).read_text());text=' '.join(page.text)
    assert page.h1==1
    expected=BASE if lang=='zh' else BASE+'en/'
    assert [x['href'] for x in page.links if x.get('rel')=='canonical']==[expected]
    alts={x.get('hreflang'):x['href'] for x in page.links if x.get('hreflang')}
    assert alts=={'zh-CN':BASE,'en':BASE+'en/','x-default':BASE}
    assert page.meta['robots'].startswith('index,follow') and 'noindex' not in page.meta['robots']
    assert len(page.meta['description'])>40 and page.meta['og:image'].startswith(BASE)
    assert page.meta['twitter:card']=='summary_large_image'
    assert all(P[x]['download'] in page.hrefs for x in ['macos','windows'])
    graph=page.jsonld[0]['@graph'];faq=next(g for g in graph if g['@type']=='FAQPage')
    assert len(faq['mainEntity'])==len(P['faqs'])
    for q,item in zip(P['faqs'],faq['mainEntity']):
        assert item['name']==q[lang+'_q'] and item['acceptedAnswer']['text']==q[lang+'_a']
        assert item['name'] in text and item['acceptedAnswer']['text'] in text
    apps=[g for g in graph if g['@type']=='SoftwareApplication'];assert len(apps)==2
    for app in apps:assert 'aggregateRating' not in app and app['downloadUrl'] in page.hrefs
    assert all(x['description'] for x in apps)
    print(path+': canonical, hreflang, metadata, visible FAQ/JSON-LD parity, separate platform downloads pass')
urls=ET.parse(ROOT/'site/sitemap.xml').getroot();ns={'s':'http://www.sitemaps.org/schemas/sitemap/0.9'}
assert {x.text for x in urls.findall('s:url/s:loc',ns)}=={BASE,BASE+'en/'}
assert json.loads((ROOT/'site/project.json').read_text())==P
assert (ROOT/'site/llms.txt').read_bytes()==(ROOT/'llms.txt').read_bytes()
assert not (ROOT/'site/robots.txt').exists(), 'A project-path robots.txt must not be misrepresented as origin policy'
for name in ['README.md','README.en.md']:
    s=(ROOT/name).read_text();assert all(P[p]['download'] in s for p in ['macos','windows']);assert 'docs/discovery/FACTS.md' in s
for f in (ROOT/'site').rglob('*'):
    assert not f.is_symlink()
    if f.is_file() and f.suffix not in ['.ico','.jpg']:
        s=f.read_text();assert '/Users/jasonwang' not in s and 'github_pat_' not in s and 'ghp_' not in s
print('Sitemap, factual source, llms, installer links, origin-robots handling and public-file scan pass')
