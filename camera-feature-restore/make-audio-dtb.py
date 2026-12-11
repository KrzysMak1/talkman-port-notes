#!/usr/bin/env python3
"""Restore the author's missing TAS2553/QUAT DAI dependencies on bootable DTB."""
import argparse,copy,hashlib,importlib.util,json,pathlib,subprocess
work=pathlib.Path(__file__).resolve().parents[1]
spec=importlib.util.spec_from_file_location('fdt',work/'camera-bringup/make-camera-dtb.py');m=importlib.util.module_from_spec(spec);spec.loader.exec_module(m)
ap=argparse.ArgumentParser();ap.add_argument('--base',default=str(work/'camera-feature-restore/torch-dtb/old-dtb-camera-duke.dtb'));ap.add_argument('--outdir',default=str(work/'camera-feature-restore/audio-dtb'));args=ap.parse_args()
out=pathlib.Path(args.outdir);out.mkdir(parents=True,exist_ok=True)
raw=pathlib.Path(args.base).read_bytes();sraw=(work/'boot-diagnostics/new-dtb-8392087.dtb').read_bytes();assert hashlib.sha256(sraw).hexdigest()=='e9824eb3dc89404375fe3f26b6964964675c3d4e2fb6c82f9294dc0ca6398f4f'
t,src=m.FDT(raw),m.FDT(sraw);before=m.state(t);oldhandles=t.handles();sh=src.handles();sn=src.nodes();allowed=set();imports=[];maps=[];next_handle=max(oldhandles)+1
def handle(path):
 global next_handle
 n=t.nodes()[path]
 if 'phandle' not in n.props:
  n.props['phandle']=m.U32(next_handle);n.props['linux,phandle']=m.U32(next_handle);next_handle+=1;allowed.add(path)
 return m.cells(n.props['phandle'])[0]
def import_node(path):
 n=copy.deepcopy(sn[path]);parent,name=path.rsplit('/',1);pn=t.nodes()[parent];existing=t.nodes().get(path)
 def clear(node,p):
  for k in ['phandle','linux,phandle']:node.props.pop(k,None)
  allowed.add(p)
  for c in node.children:clear(c,p+'/'+c.name)
 clear(n,path)
 if existing:
  assert not existing.children,'Do not replace an existing subtree implicitly'
  for k in ['phandle','linux,phandle']:
   if k in existing.props:n.props[k]=existing.props[k]
  pn.children[pn.children.index(existing)]=n
 else:pn.children.append(n)
 imports.append(path)

pin='/soc/pinctrl@fd510000'
for p in [pin+'/pmx_quat_mi2s',pin+'/pmx_quat_mi2s_sd2',
          '/soc/qcom,msm-dai-mi2s/qcom,msm-dai-q6-mi2s-quat',
          '/soc/i2c@f9924000/tas2552@40']:
 import_node(p)
tas='/soc/i2c@f9924000/tas2552@40'
gpio_provider=sh[m.cells(sn[tas].props['ti,enable-gpio'])[0]]
assert 'pm8994@0' in gpio_provider,gpio_provider
gpio=[p for p,n in sn.items() if p.startswith(gpio_provider+'/') and n.props.get('qcom,pin-num')==m.U32(12)]
assert len(gpio)==1,gpio
import_node(gpio[0])
for root in imports:
 for path,n in t.nodes().items():
  if path!=root and not path.startswith(root+'/'):continue
  for prop,value in list(n.props.items()):
   if prop in ['phandle','linux,phandle']:continue
   indexes=([0] if prop=='ti,enable-gpio' else m.refs(prop,value,src))
   if indexes:
    words=m.cells(value)
    for i in indexes:
     provider=sh[words[i]];new=handle(provider);maps.append({'node':path,'property':prop,'cell':i,'provider':provider,'new_handle':new});words[i]=new
    n.props[prop]=m.pack(words)
nodes=t.nodes();nodes[tas].props['ti,pga-gain']=m.U32(0x12)
nodes['/soc/i2c@f9924000'].props['status']=b'ok\0';allowed.add('/soc/i2c@f9924000')
sound=nodes['/soc/sound'];quat='/soc/qcom,msm-dai-mi2s/qcom,msm-dai-q6-mi2s-quat'
assert b'msm-dai-q6-mi2s.3\0' not in sound.props['asoc-cpu-names']
sound.props['asoc-cpu']+=m.U32(handle(quat));sound.props['asoc-cpu-names']+=b'msm-dai-q6-mi2s.3\0';allowed.add('/soc/sound')
data=t.encode();parsed=m.FDT(data);after=m.state(parsed);assert after==m.state(t)
assert parsed.reserve==m.FDT(raw).reserve and parsed.header[5:8]==m.FDT(raw).header[5:8]
assert set(before)<=set(after)
hs=parsed.handles()
for h,p in oldhandles.items():assert hs[h]==p
for p in after:
 if before.get(p)!=after[p]:assert p in allowed,p
for mapping in maps:
 n=parsed.nodes()[mapping['node']];assert hs[m.cells(n.props[mapping['property']])[mapping['cell']]]==mapping['provider']
for key in ['asoc-cpu','asoc-platform','asoc-codec']:
 for h in m.cells(parsed.nodes()['/soc/sound'].props[key]):assert h in hs
dtb=out/'talkman-audio-candidate.dtb';dtb.write_bytes(data);dts=dtb.with_suffix('.dts');rt=out/'roundtrip.dtb';dtc=str(work/'android/out/host/linux-x86/bin/dtc');logs=[]
for cmd in [[dtc,'-I','dtb','-O','dts','-o',str(dts),str(dtb)],[dtc,'-I','dts','-O','dtb','-o',str(rt),str(dts)]]:
 r=subprocess.run(cmd,capture_output=True,text=True);assert r.returncode==0,r.stderr;logs.append(r.stderr)
(out/'dtc.log').write_text('\n'.join(logs));assert m.state(m.FDT(rt.read_bytes()))==after
changes=[{'path':p,'before':before.get(p),'after':after[p]} for p in sorted(after) if before.get(p)!=after[p]]
report={'status':'PASS_OFFLINE','base_sha256':hashlib.sha256(raw).hexdigest(),'candidate_sha256':hashlib.sha256(data).hexdigest(),'candidate_size':len(data),'candidate':str(dtb),'all_other_properties_unchanged':True,'old_phandles_preserved':True,'reserve_map_unchanged':True,'dtc_roundtrip':'PASS','pga_gain_register':18,'translated_references':maps,'semantic_diff':changes}
(out/'manifest.json').write_text(json.dumps(report,indent=2));print(json.dumps({k:v for k,v in report.items() if k not in ['semantic_diff','translated_references']},indent=2))
