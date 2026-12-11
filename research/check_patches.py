import pathlib,re,urllib.request,concurrent.futures,subprocess,json
b=pathlib.Path(__file__).resolve().parent
patches=b/'android_device_msft_talkman/patches'
cases=[('kernel','archienz/android_kernel_mmo_msm8994','0e1474a94d729ba3773fe4ff0261f493d044d595',['0001-msm8992-chi-bind-batterydata-to-pmi8994_fg.patch','0002-dts-talkman-camera-usbc-charger-audio.patch']),('gps','LineageOS/android_hardware_qcom_gps','9bd070f8a1cb36c9ddc2900951b6874cd0ecd2cf',['0003-gps-msm8994-loc-modules-vendor.patch']),('media','LineageOS/android_hardware_qcom_media','4c1c087bbaa21349d3fc2686dc7849455f9e3b8e',['0004-media-msm8974-gralloc-c2d-includes.patch']),('display','LineageOS/android_hardware_qcom_display','818ef15669802f4e2ccbbd5a8d806f6ef7a12a5e',['0005-display-msm8994-gnu17-hwc-werror.patch'])]
results=[]
for label,repo,ref,patchnames in cases:
 root=b/('patch-check-'+label);root.mkdir(exist_ok=True)
 files=set()
 for n in patchnames:
  for m in re.finditer(r'^--- a/(.+)$',(patches/n).read_text(),re.M):files.add(m.group(1))
 def go(f):
  out=root/f;out.parent.mkdir(parents=True,exist_ok=True)
  try:out.write_bytes(urllib.request.urlopen(f'https://raw.githubusercontent.com/{repo}/{ref}/{f}',timeout=45).read());return f,None
  except Exception as e:return f,str(e)
 with concurrent.futures.ThreadPoolExecutor(max_workers=8) as ex:
  for f,err in ex.map(go,files):
   if err:print(label,f,err,flush=True)
 subprocess.run(['git','init','-q',str(root)],check=True)
 for n in patchnames:
  row={'project':repo,'revision':ref,'patch':n}
  for reverse in (False,True):
   cmd=['git','apply','--check']+(['--reverse'] if reverse else [])+[str(patches/n)]
   proc=subprocess.run(cmd,cwd=root,text=True,capture_output=True)
   row['reverse' if reverse else 'forward']={'exit':proc.returncode,'stderr':proc.stderr}
  results.append(row);print(json.dumps(row),flush=True)
(b/'patch-check-results.json').write_text(json.dumps(results,indent=2)+'\n')
