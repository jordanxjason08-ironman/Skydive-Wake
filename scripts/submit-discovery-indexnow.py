#!/usr/bin/env python3
"""Notify IndexNow about two owned public documentation URLs, once per explicit invocation.
The on-site verification value is a PUBLIC ownership proof, not an account/API credential.
"""
from pathlib import Path
import datetime
import hashlib
import json
import subprocess
import tempfile
from urllib.parse import urlsplit
ROOT=Path(__file__).resolve().parents[1]
project=json.loads((ROOT/'docs/discovery/project.json').read_text())
cfg=json.loads((ROOT/'docs/discovery/indexnow.json').read_text())
base=project['website'];value=cfg['public_verification_value'];location=base+value+'.txt'
assert cfg['scope']==base and len(value)==32 and all(c in '0123456789abcdef' for c in value)
urls=[base,base+'en/'];assert all(u.startswith(base) for u in urls)
fingerprint=hashlib.sha256((ROOT/'site/index.html').read_bytes()+(ROOT/'site/en/index.html').read_bytes()+value.encode()).hexdigest()
prior=ROOT/'docs/discovery/indexnow-submission.json'
if prior.exists():
    old=json.loads(prior.read_text())
    if old.get('request_received') and old.get('content_fingerprint')==fingerprint:
        print('Unchanged documentation already submitted successfully; no duplicate notification sent.');raise SystemExit(0)
request={'host':urlsplit(base).netloc,'key':value,'keyLocation':location,'urlList':urls}
verify=subprocess.run(['curl','-fsS','--connect-timeout','15','--max-time','30',location],capture_output=True,timeout=35)
assert verify.returncode==0 and verify.stdout.decode().strip()==value,'Public ownership proof must be deployed and reachable before submission'
with tempfile.TemporaryDirectory(prefix='skydive-indexnow-') as tmp:
 response=Path(tmp)/'response.txt'
 proc=subprocess.run(['curl','-sS','--connect-timeout','15','--max-time','40','-X','POST','-H','Content-Type: application/json; charset=utf-8','--data-binary','@-','-o',str(response),'-w','%{http_code}',cfg['endpoint']],input=json.dumps(request).encode(),capture_output=True,timeout=45)
 assert proc.returncode==0,proc.stderr.decode()[:200]
 status=int(proc.stdout);result={'endpoint':cfg['endpoint'],'content_fingerprint':fingerprint,'submitted_at':datetime.datetime.now(datetime.timezone.utc).isoformat(),'http_status':status,'urls':urls,'public_verification_file_reachable':True,'ownership_key_is_public_not_secret':True,'request_received':status in [200,202],'verification_pending':status==202,'indexing_confirmed':False,'google_submission_claimed':False}
 (ROOT/'build/discovery/indexnow-submission.json').write_text(json.dumps(result,indent=2)+'\n')
 print(json.dumps(result));assert status in [200,202], 'Search notification not accepted; see HTTP status, do not claim submission success'
