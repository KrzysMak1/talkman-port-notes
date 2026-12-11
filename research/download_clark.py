import json,pathlib,urllib.request,hashlib,time,concurrent.futures,os
base=pathlib.Path(__file__).resolve().parent
repo='TheMuppets/proprietary_vendor_motorola';ref='e7d7ee73da86b24f2cf626fc7438491bb7dc15b2'
obj=json.loads((base/'TheMuppets__proprietary_vendor_motorola__lineage-17.1__tree.json').read_text())
items=[x for x in obj['tree'] if x['path'].startswith('clark/') and x['type']=='blob']
assert sum(x.get('size',0) for x in items) < 2*1024**3
outbase=base/'clark-vendor';outbase.mkdir(exist_ok=True)
def go(x):
 p=outbase/x['path'].removeprefix('clark/');p.parent.mkdir(parents=True,exist_ok=True)
 url=f'https://raw.githubusercontent.com/{repo}/{ref}/{x["path"]}'
 for attempt in range(4):
  try:
   if p.is_symlink() and x['mode']=='120000':raw=os.readlink(p).encode()
   elif p.exists():raw=p.read_bytes()
   else:raw=urllib.request.urlopen(url,timeout=60).read()
   blobsha=hashlib.sha1(b'blob '+str(len(raw)).encode()+b'\0'+raw).hexdigest()
   if blobsha!=x['sha']:raise ValueError(f'Git blob mismatch {x["path"]}: {blobsha}')
   if not p.exists():p.write_bytes(raw)
   return {'repo':repo,'revision':ref,'repository_path':x['path'],'local_path':str(p),'url':url,'size':len(raw),'git_blob_sha1':blobsha,'git_mode':x['mode'],'sha256':hashlib.sha256(raw).hexdigest()}
  except Exception as e:
   if attempt==3:return {'repository_path':x['path'],'error':repr(e)}
   time.sleep(attempt+1)
rows=[]
with concurrent.futures.ThreadPoolExecutor(max_workers=8) as ex:
 for i,r in enumerate(ex.map(go,items),1):
  rows.append(r)
  if i%50==0:print('Downloaded',i,'/',len(items),flush=True)
(base/'clark-vendor-provenance.json').write_text(json.dumps(rows,indent=2)+'\n')
for r in rows:
 if r.get('git_mode')=='120000' and 'error' not in r:
  p=pathlib.Path(r['local_path']);target=os.readlink(p) if p.is_symlink() else p.read_text();r['symlink_target']=target;r['sha256_scope']='raw Git symlink-target blob'
  if not p.is_symlink():p.unlink();p.symlink_to(target)
(base/'clark-vendor-provenance.json').write_text(json.dumps(rows,indent=2)+'\n')
errors=[r for r in rows if 'error' in r]
print('COMPLETE',len(rows),'files',sum(r.get('size',0) for r in rows),'bytes','ERRORS',errors,flush=True)
