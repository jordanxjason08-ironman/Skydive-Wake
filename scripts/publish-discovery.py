#!/usr/bin/env python3
"""Publish site/ only to an isolated GitHub Pages branch, using the selected gh account."""
import base64
import json
import os
from pathlib import Path
import subprocess
ROOT=Path(__file__).resolve().parents[1]
P=json.loads((ROOT/'docs/discovery/project.json').read_text())
REPO=P['identifier'];BRANCH='codex/github-pages'
def api(path,method='GET',body=None,optional=False):
    args=['gh','api','--method',method,path]
    if body is not None:args+=['--input','-']
    result=subprocess.run(args,input=None if body is None else json.dumps(body).encode(),capture_output=True,timeout=45)
    if result.returncode:
        if optional and b'404' in result.stderr:return None
        raise RuntimeError(result.stderr.decode()[:400])
    return json.loads(result.stdout) if result.stdout.strip() else None
who=api('user');assert who['login']=='jordanxjason08-ironman','Use the user-approved GitHub account'
old=api(f'repos/{REPO}/git/ref/heads/{BRANCH}',optional=True)
identity={'name':who['login'],'email':str(who['id'])+'+'+who['login']+'@users.noreply.github.com'}
entries=[]
for file in sorted((ROOT/'site').rglob('*')):
    if not file.is_file():continue
    assert not file.is_symlink()
    relative=str(file.relative_to(ROOT/'site'));assert '.git' not in file.relative_to(ROOT/'site').parts
    entry={'path':relative,'mode':'100644','type':'blob'}
    if file.suffix in ['.ico','.jpg']:
        blob=api(f'repos/{REPO}/git/blobs','POST',{'encoding':'base64','content':base64.b64encode(file.read_bytes()).decode()});entry['sha']=blob['sha']
    else:entry['content']=file.read_text()
    entries.append(entry)
tree=api(f'repos/{REPO}/git/trees','POST',{'tree':entries})
if old:
    prior=api(f'repos/{REPO}/git/commits/'+old['object']['sha'])
    if prior['tree']['sha']==tree['sha']:
        print('Pages content unchanged; no new commit or deployment requested.');raise SystemExit(0)
commit=api(f'repos/{REPO}/git/commits','POST',{'message':'Publish bilingual Skydive Wake project documentation','tree':tree['sha'],'parents':[old['object']['sha']] if old else [],'author':identity,'committer':identity})
if old:api(f'repos/{REPO}/git/refs/heads/{BRANCH}','PATCH',{'sha':commit['sha'],'force':False})
else:api(f'repos/{REPO}/git/refs','POST',{'ref':'refs/heads/'+BRANCH,'sha':commit['sha']})
site=api(f'repos/{REPO}/pages',optional=True)
source={'branch':BRANCH,'path':'/'}
if site is None:site=api(f'repos/{REPO}/pages','POST',{'build_type':'legacy','source':source})
elif site.get('source')!=source:
    raise RuntimeError('Existing Pages source differs; preserved it for review rather than overwriting another source')
print(json.dumps({'branch':BRANCH,'commit':commit['sha'],'files':len(entries),'site':site.get('html_url',P['website']),'status':site.get('status')}))
