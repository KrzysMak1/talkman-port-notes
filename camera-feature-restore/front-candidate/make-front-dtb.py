#!/usr/bin/env python3
"""Isolated front Ducati DTB candidate based on the validated torch DTB.

Only camera@1 and scanner status change. All front wiring is translated
from the author's existing Talkman hardware DTB, then supplied with the real
Ducati module identity and measured two-lane protocol. No phone access.
"""
from pathlib import Path
import copy
import hashlib
import importlib.util
import json
import struct
import subprocess

HERE=Path(__file__).resolve().parent
WORK=HERE.parents[1]
spec=importlib.util.spec_from_file_location('talkman_fdt',WORK/'camera-bringup/make-camera-dtb.py')
mod=importlib.util.module_from_spec(spec)
spec.loader.exec_module(mod)
FDT,state,cells,pack=mod.FDT,mod.state,mod.cells,mod.pack
sha=lambda data:hashlib.sha256(data).hexdigest()
base_path=WORK/'camera-feature-restore/torch-dtb/old-dtb-camera-duke.dtb'
source_path=WORK/'boot-diagnostics/new-dtb-8392087.dtb'
base_raw=base_path.read_bytes();source_raw=source_path.read_bytes()
assert sha(base_raw)=='88c28f80661ea97dd8a6846d0e64369dea10d0fb4e8e34a2a535c32244268c2a'
assert sha(source_raw)=='e9824eb3dc89404375fe3f26b6964964675c3d4e2fb6c82f9294dc0ca6398f4f'
base,source=FDT(base_raw),FDT(source_raw)
before=state(base)
nodes=base.nodes();source_nodes=source.nodes()
base_handles=base.handles();source_handles=source.handles()
target_handles={path:handle for handle,path in base_handles.items()}
camera='/soc/qcom,cci@fda0c000/qcom,camera@1'
scanner='/soc/talkman-cci-scan'
allowed={camera,scanner}
new=copy.deepcopy(source_nodes[camera])
mapping=[]
for prop,value in list(new.props.items()):
    if prop in ('phandle','linux,phandle'):
        new.props.pop(prop)
        continue
    indexes=mod.refs(prop,value,source)
    if indexes:
        words=cells(value)
        for index in indexes:
            old=words[index]
            provider=source_handles[old]
            assert provider in target_handles,(prop,provider)
            words[index]=target_handles[provider]
            mapping.append({'property':prop,'index':index,'provider':provider,
                            'source_handle':old,'target_handle':words[index]})
        new.props[prop]=pack(words)
for prop in ('phandle','linux,phandle'):
    if prop in nodes[camera].props:new.props[prop]=nodes[camera].props[prop]
new.props.update({
    'status':b'ok\0', 'qcom,sensor-name':b'ducati\0',
    'qcom,slave-id':pack([0x20,0,0x2140]),
    'qcom,csi-lane-assign':pack([0x4320]),'qcom,csi-lane-mask':pack([7]),
    'qcom,cam-power-seq-type':b'sensor_gpio\0sensor_vreg\0sensor_clk\0sensor_gpio\0',
    'qcom,cam-power-seq-val':b'sensor_gpio_reset\0cam_vana\0sensor_cam_mclk\0sensor_gpio_reset\0',
    'qcom,cam-power-seq-cfg-val':pack([0,1,9600000,2]),
    'qcom,cam-power-seq-delay':pack([1,5,5,20]),
})
cci=nodes['/soc/qcom,cci@fda0c000']
index=next(i for i,n in enumerate(cci.children)if n.name=='qcom,camera@1')
cci.children[index]=new
# Scanner currently requests GPIO104 at probe. Disable its whole separate
# diagnostic instance so the real front driver can exclusively own reset.
nodes[scanner].props['status']=b'disabled\0'
raw=base.encode()
candidate=HERE/'talkman-front-ducati-candidate.dtb'
candidate.write_bytes(raw)
parsed=FDT(raw)
after=state(parsed)
assert parsed.reserve==FDT(base_raw).reserve
assert parsed.header[5:8]==FDT(base_raw).header[5:8]
assert parsed.handles()==base_handles
assert set(before)==set(after)
changed=[]
for path in sorted(before):
    if before[path]==after[path]:continue
    assert path in allowed,path
    props=[]
    for name in sorted(before[path].keys()|after[path].keys()):
        a,b=before[path].get(name),after[path].get(name)
        if a!=b:props.append({'property':name,'before_hex':a,'after_hex':b})
    changed.append({'path':path,'properties':props})
assert {x['path']for x in changed}==allowed
for prop,val in parsed.nodes()[camera].props.items():mod.refs(prop,val,parsed)
assert parsed.nodes()['/soc/qcom,cci@fda0c000/qcom,camera@0'].props==FDT(base_raw).nodes()['/soc/qcom,cci@fda0c000/qcom,camera@0'].props
dtc=WORK/'android/out/host/linux-x86/bin/dtc'
dts=candidate.with_suffix('.dts');roundtrip=HERE/'front-roundtrip.dtb';logs=[]
for cmd in ([str(dtc),'-I','dtb','-O','dts','-o',str(dts),str(candidate)],
            [str(dtc),'-I','dts','-O','dtb','-o',str(roundtrip),str(dts)]):
    run=subprocess.run(cmd,text=True,capture_output=True)
    assert run.returncode==0,run.stderr
    logs.append(run.stderr)
assert state(FDT(roundtrip.read_bytes()))==after
(HERE/'front-dtc-validation.log').write_text('\n'.join(logs))
manifest={'status':'PASS_OFFLINE_DTB_TRANSFORM','base':str(base_path),'base_sha256':sha(base_raw),
    'source':str(source_path),'source_sha256':sha(source_raw),'candidate':str(candidate),
    'size':len(raw),'sha256':sha(raw),'changed_paths':changed,'translated_phandles':mapping,
    'all_other_nodes_properties_byte_identical':True,'reserve_map_unchanged':True,
    'existing_phandles_unchanged':True,'dtc_roundtrip_semantic_equivalence':True,
    'installed':False,'hardware_tested':False,
    'unverified':'Physical CSI2 lane assignment and settle remain candidates. No CSID2 DT override is added, so sensor-lib lane properties can be adjusted without another boot image.'}
(HERE/'front-dtb-manifest.json').write_text(json.dumps(manifest,indent=2)+'\n')
print(manifest['size'],manifest['sha256'],candidate)
