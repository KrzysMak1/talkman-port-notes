#!/usr/bin/env python3
"""Enable only the guarded real EACA actuator on the tested front/audio DTB."""
import hashlib,importlib.util,json,pathlib,subprocess
root=pathlib.Path(__file__).resolve().parent;work=root.parent;out=root/'eaca-candidate';out.mkdir(exist_ok=True)
sp=importlib.util.spec_from_file_location('fdt',work/'camera-bringup/make-camera-dtb.py');m=importlib.util.module_from_spec(sp);sp.loader.exec_module(m)
raw=(root/'front-audio-dtb/talkman-audio-candidate.dtb').read_bytes();assert hashlib.sha256(raw).hexdigest()=='37ff3fded40a239254b0e4b7871651c951d6ae6d55b17812f6a0fbf82b8e5a94'
t=m.FDT(raw);before=m.state(t);nodes=t.nodes();act='/soc/qcom,cci@fda0c000/qcom,actuator@0';cam='/soc/qcom,cci@fda0c000/qcom,camera@0';n=nodes[act]
# WRONG (found 2026-12-12): the rear sensor does NOT own the L23 VAF vote at
# runtime, so removing the supply left the VCM unpowered. The current compat DTB
# re-adds cam_vaf to this node (see dts/mmo/compat/README.md, 2026-12-12).
for p in list(n.props):
 if p.startswith('qcom,cam-vreg-') or p.endswith('-supply'):del n.props[p]
n.props.update({'qcom,cci-master':m.U32(1),'microsoft,talkman-eaca-actuator':b'','status':b'ok\0'})
nodes[cam].props['qcom,actuator-src']=n.props['phandle']
data=t.encode();p=out/'talkman-eaca-front-audio.dtb';p.write_bytes(data);parsed=m.FDT(data);after=m.state(parsed)
assert set(before)==set(after) and parsed.handles()==m.FDT(raw).handles() and parsed.reserve==m.FDT(raw).reserve
changes=[{'path':q,'before':before[q],'after':after[q]} for q in sorted(before) if before[q]!=after[q]];assert {x['path'] for x in changes}=={cam,act}
assert parsed.handles()[m.cells(nodes[cam].props['qcom,actuator-src'])[0]]==act
dtc=str(work/'android/out/host/linux-x86/bin/dtc');dts=p.with_suffix('.dts');rt=out/'roundtrip.dtb';logs=[]
for cmd in [[dtc,'-I','dtb','-O','dts','-o',str(dts),str(p)],[dtc,'-I','dts','-O','dtb','-o',str(rt),str(dts)]]:
 r=subprocess.run(cmd,capture_output=True,text=True);assert r.returncode==0,r.stderr;logs.append(r.stderr)
assert m.state(m.FDT(rt.read_bytes()))==after
(out/'dtc.log').write_text('\n'.join(logs));report={'status':'PASS_OFFLINE','sha256':hashlib.sha256(data).hexdigest(),'bytes':len(data),'semantic_diff':changes,'all_other_nodes_and_properties_unchanged':True,'dtc_roundtrip':'PASS'};(out/'dtb-manifest.json').write_text(json.dumps(report,indent=2));print(report['sha256'],len(data))
