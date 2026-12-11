#!/usr/bin/env python3
"""Reconstruct the talkman vendor tree from verified dumps and pinned donors.
No phone operations. No guessed or empty files. Exit 2 when required data is absent.
"""
from __future__ import annotations
import collections, hashlib, json, pathlib, re, shutil, struct, subprocess, sys
WORK = pathlib.Path(__file__).resolve().parent
ANDROID = WORK / 'android'
DEVICE = ANDROID / 'device/msft/talkman'
VENDOR = ANDROID / 'vendor/msft/talkman'
PROP = VENDOR / 'proprietary'
LOCAL_VENDOR = WORK / 'local-resources/extracted/vendor-files'
LOCAL_SYSTEM = WORK / 'local-resources/extracted/system-files'
CLARK = WORK / 'research/clark-vendor/proprietary'
FIRMWARE = ANDROID / 'firmware/microsoft/talkman'
OIS = WORK / 'local-resources/extracted/ois'
REPORTS = WORK / 'vendor-audit'
# This generator reconstructs the original baseline. Later verified sensor
# wrappers and tuning adapters must not be silently overwritten by that step.
camera_rules = VENDOR / 'talkman-camera-xml.mk'
if camera_rules.is_file() and 'libmmcamera_mot_imx230_clark.so' in camera_rules.read_text():
    raise SystemExit('Preserved newer camera vendor checkpoint. Restore the complete vendor-source archive for this stage; this baseline generator cannot overwrite its verified camera adapters.')
CLARK_REF = 'e7d7ee73da86b24f2cf626fc7438491bb7dc15b2'
FIRMWARE_REF = 'e9e9fac86db9dfd0a1992062987cfcbfd92403c7'
BANNED = re.compile(r'imx377|ov5693|nanohub|activity\.napp|double_twist\.napp|pickup_gesture\.napp|sig_motion\.napp|napp_list\.cfg|fpctzappfingerprint|fingerprint\.bullhead|lib_fpc_tac_shared|context_hub\.default|omadm|DCMO|DMConfigUpdate|entitlement|LifeTimer|libsensor_lge_cal|sensors\.qcom|sensors\.ssc|libactuator_lc898212xd|brcb032gwz|m24c64s|experimental2016|tof\.vl6180|activity_recognition|privapp-permissions-bullhead', re.I)
EXCLUDED = {'vendor/lib64/libmmcamera2_q3a_core.so', 'vendor/lib64/libmmcamera2_stats_algorithm.so','vendor/lib/libgoog_rownr.so','vendor/lib/libgoog_eis_armeabi-v7a.so'}
XML_DESTS = {f'{p}/etc/camera/{f}' for p in ['system','vendor'] for f in ['msm8992_camera.xml','mot_imx230_chromatix.xml']}
# Exactly these existing modem payloads move storage to system after a proven
# vendor-image overflow. Their logical vendor paths and source bytes stay fixed.
MODEM_FIRMWARE_FILES = (
    'modem.mdt', 'modem.b00', 'modem.b01', 'modem.b03', 'modem.b04',
    'modem.b05', 'modem.b06', 'modem.b07', 'modem.b08', 'modem.b09',
    'modem.b10', 'modem.b11', 'modem.b12', 'modem.b13', 'modem.b14',
    'modem.b18', 'modem.b19', 'modem.b20', 'modem.b22',
)
assert len(MODEM_FIRMWARE_FILES) == len(set(MODEM_FIRMWARE_FILES)) == 19
MODEM_STORAGE = {
    'vendor/firmware/' + name: 'system/etc/firmware/talkman/' + name
    for name in MODEM_FIRMWARE_FILES
}
DAEMONS = set('ATFWD-daemon btnvtool cnd cnss-daemon ims_rtp_daemon imsdatadaemon imsqmidaemon irsc_util loc_launcher location-mq lowi-server msm_irqbalance thermal-engine netmgrd nl_listener pm-proxy pm-service qmakernote-xtract qmuxd rmt_storage subsystem_ramdump'.split())
SOURCE_BUILT = set('libtime_genoff.so libaudioroute.so libgps.utils.so libloc_core.so libloc_eng.so librmnetctl.so librilutils.so libcld80211.so libwpa_client.so libsensor.so libstagefright.so libstagefright_foundation.so libart.so libart-compiler.so libRS_internal.so libbcinfo.so libcompiler_rt.so libchrome.so libprotobuf-cpp-lite.so libtinyxml2.so libc.so libm.so libdl.so liblog.so libutils.so libcutils.so libc++.so libstdc++.so libz.so libbase.so libbinder.so libhwbinder.so libhidlbase.so libhidltransport.so libhardware.so libhardware_legacy.so libsync.so libui.so libgui.so libcamera_client.so libcamera_metadata.so libmmcamera_interface.so libmmjpeg_interface.so libqomx_core.so libqdMetaData.so libstagefrighthw.so libmedia.so libaudioclient.so libandroid.so libnativewindow.so libion.so libicuuc.so libicui18n.so libssl.so libcrypto.so libexpat.so libjpeg.so libpng.so libsqlite.so libprocessgroup.so libselinux.so libvndksupport.so libbacktrace.so libunwind.so libvorbisidec.so libfmq.so libhidlmemory.so libhidlallocatorutils.so libmemtrack.so libRS.so libRSCpuRef.so libspeexresampler.so libtinyalsa.so libtinyxml.so libaudio-resampler.so libqcomvoiceprocessing.so libqcomvisualizer.so libqcompostprocbundle.so libeffects.so libnbaio.so libsoundtrigger.so libandroid_runtime.so libnativehelper.so libEGL.so libGLESv1_CM.so libGLESv2.so libril.so libnetutils.so libnl.so'.split())
CACHE={}
def sha(p):return hashlib.sha256(p.read_bytes()).hexdigest()
def elf(p):
    p=pathlib.Path(p)
    key=str(p)
    if key in CACHE:return CACHE[key]
    raw=p.read_bytes()
    if raw[:4]!=b'\x7fELF':CACHE[key]=None;return None
    cls=raw[4];end='<' if raw[5]==1 else '>'
    hdr=struct.unpack_from(end+('HHIIIIIHHHHHH' if cls==1 else 'HHIQQQIHHHHHH'),raw,16)
    machine=hdr[1];phoff=hdr[4];phsize=hdr[8];phnum=hdr[9]
    loads=[];dyn=None
    for i in range(phnum):
        off=phoff+i*phsize
        if cls==1:
            typ,fo,va,pa,fs,ms,flags,align=struct.unpack_from(end+'IIIIIIII',raw,off)
        else:
            typ,flags,fo,va,pa,fs,ms,align=struct.unpack_from(end+'IIQQQQQQ',raw,off)
        if typ==1:loads.append((va,fo,fs))
        if typ==2:dyn=(fo,fs)
    tags=[]
    if dyn:
        for off in range(dyn[0],dyn[0]+dyn[1],8 if cls==1 else 16):
            tag,val=struct.unpack_from(end+('iI' if cls==1 else 'qQ'),raw,off)
            if tag==0:break
            tags.append((tag,val))
    st=next((v for t,v in tags if t==5),None)
    sto=next((fo+st-va for va,fo,fs in loads if st is not None and va<=st<va+fs),None)
    def cstr(n):
        start=sto+n;endp=raw.index(b'\0',start);return raw[start:endp].decode('ascii','replace')
    needed=[cstr(v) for t,v in tags if t==1] if sto is not None else []
    soname=next((cstr(v) for t,v in tags if t==14),None) if sto is not None else None
    result={'class':32 if cls==1 else 64,'machine':machine,'needed':needed,'soname':soname}
    CACHE[key]=result;return result

def src_path(dest):
    if dest.startswith('vendor/etc/camera/'):return pathlib.Path('etc/camera')/dest.split('/')[-1]
    if dest.startswith('system/etc/camera/'):return pathlib.Path('etc/camera')/dest.split('/')[-1]
    if dest=='vendor/etc/thermal-engine-8992.conf':return pathlib.Path('etc/thermal-engine-8992.conf')
    if dest.startswith('vendor/bin/') and dest.split('/')[-1] in DAEMONS:return pathlib.Path('bin')/dest.split('/')[-1]
    if re.fullmatch(r'vendor/lib(64)?/libloc_(api_v02|ds_api)\.so',dest):return pathlib.Path(dest.removeprefix('vendor/'))
    if dest.startswith('system/etc/'):return pathlib.Path('etc')/dest.removeprefix('system/etc/')
    if dest.startswith('system/lib/'):return pathlib.Path('lib')/dest.removeprefix('system/lib/')
    if dest.startswith('system/lib64/'):return pathlib.Path('lib64')/dest.removeprefix('system/lib64/')
    return pathlib.Path(dest)

def first_file(paths):return next((p for p in paths if p.is_file()),None)
def candidates(dest,donor_priority=False):
    paths=[]
    # The Talkman IZat/LBS/slim stack uses loc_core::MsgTask. Clark's v02
    # has the older global MsgTask ABI and cannot load with this stack.
    # Keep both LOC transports from the same original local ROM instead.
    if re.fullmatch(r'vendor/lib(?:64)?/libloc_(api_v02|ds_api)\.so', dest):
        rel = dest.removeprefix('vendor/')
        return [LOCAL_SYSTEM/('system/' + rel), LOCAL_VENDOR/rel]
    if dest in XML_DESTS:return [DEVICE/'camera'/pathlib.Path(dest).name]
    if dest.endswith('.kar'):return [OIS/pathlib.Path(dest).name]
    if dest=='vendor/etc/thermal-engine-8992.conf':return [LOCAL_SYSTEM/'system/etc/thermal-engine-8992.conf']
    if re.fullmatch(r'vendor/lib(?:64)?/libEGL_adreno\.so',dest):return [LOCAL_VENDOR/dest.removeprefix('vendor/').replace('/libEGL_adreno.so','/egl/libEGL_adreno.so')]
    if dest.startswith('system/etc/acdbdata/'):
        return [FIRMWARE/'acdb'/pathlib.Path(dest).name]
    if dest in MODEM_STORAGE:
        paths.extend([LOCAL_SYSTEM/MODEM_STORAGE[dest], LOCAL_SYSTEM/('system/' + MODEM_STORAGE[dest])])
    if donor_priority:paths.append(CLARK/dest)
    if dest.startswith('vendor/'):
        paths.append(LOCAL_VENDOR/dest.removeprefix('vendor/'))
    elif dest.startswith(('system/','product/')):
        paths.append(LOCAL_SYSTEM/dest)
    if not donor_priority:paths.append(CLARK/dest)
    if dest.startswith('vendor/firmware/'):
        name=pathlib.Path(dest).name
        paths.append(WORK/'local-resources/extracted/modem-firmware/image'/name)
        if name=='mba.mbn':paths.append(FIRMWARE/'qcdsp1v28992.mbn')
        paths.append(FIRMWARE/name)
        aliases={'btfw32.tlv':'rampatch_tlv_3.2.tlv','btnv32.bin':'nvm_tlv_3.2.bin'}
        if name in aliases:paths.append(FIRMWARE/aliases[name])
    if dest.startswith('vendor/lib') and '/libloc_' in dest:
        paths.extend([LOCAL_SYSTEM/('system/'+dest.removeprefix('vendor/')),CLARK/('system/'+dest.removeprefix('vendor/'))])
    return paths

def origin(p):
    p=p.resolve()
    try:
        part=p.relative_to(CLARK.resolve()).as_posix()
        return {'kind':'Clark lineage-17.1 donor','repository':'TheMuppets/proprietary_vendor_motorola','revision':CLARK_REF,'repository_path':'clark/proprietary/'+part,'url':f'https://raw.githubusercontent.com/TheMuppets/proprietary_vendor_motorola/{CLARK_REF}/clark/proprietary/{part}'}
    except ValueError:pass
    try:
        part=p.relative_to(FIRMWARE.resolve()).as_posix()
        return {'kind':'talkman firmware repository','repository':'Android4Lumia950/firmware-microsoft-talkman','revision':FIRMWARE_REF,'repository_path':part,'url':f'https://raw.githubusercontent.com/Android4Lumia950/firmware-microsoft-talkman/{FIRMWARE_REF}/{part}'}
    except ValueError:pass
    try:
        p.relative_to(DEVICE.resolve())
        return {'kind':'archienz device source','revision':'e33ff2c731eacefe9f827f9bd8bc404e4c75c86e','local_source':str(p)}
    except ValueError:pass
    if OIS.resolve() in p.parents:return {'kind':'Windows DCC DTI block extraction','local_source':str(p),'provenance_manifest':str(OIS/'manifest.json')}
    if (WORK/'local-resources/extracted/modem-firmware').resolve() in p.parents:
        return {'kind':'original installer modem FAT image; validated FAT bounds and modem segment hashes','local_source':str(p),'provenance_manifests':[str(WORK/'local-resources/modem-fat-verification.json'),str(WORK/'local-resources/modem-elf-verification.json')]}
    return {'kind':'existing local talkman ROM dump','local_source':str(p),'archive':'lineage-18.1-20260522-UNOFFICIAL-talkman.zip','archive_sha256':'cdd80af93a87c55b31ca580f971d3da3cab09b5ae4adb3152acd9dbfe1698782'}

def install(dest,source,reason):
    if BANNED.search(dest):raise ValueError('Refusing banned destination '+dest)
    rel=src_path(dest);out=PROP/rel
    row={'destination':dest,'vendor_source':rel.as_posix(),'reason':reason}
    if source is None:
        row['status']='missing';return row
    einfo=elf(source)
    if einfo and ('/lib64/' in dest or dest.startswith('product/lib64/')) and einfo['class']!=64:raise ValueError('Wrong ELF class '+dest)
    if einfo and '/lib/' in dest and einfo['class']!=32:raise ValueError('Wrong ELF class '+dest)
    out.parent.mkdir(parents=True,exist_ok=True)
    digest=sha(source)
    if not out.exists() or sha(out)!=digest:shutil.copyfile(source,out)
    row.update(status='present',size=out.stat().st_size,sha256=digest,source=origin(source))
    if einfo:row['elf']=einfo
    return row

for d in [VENDOR,PROP,REPORTS]:d.mkdir(parents=True,exist_ok=True)
listed=[x.strip() for x in (DEVICE/'proprietary-files.txt').read_text().splitlines() if x.strip() and not x.strip().startswith('#')]
assert len(listed)==len(set(listed))
active=set(listed)-EXCLUDED
# Camera roots and plugins: use the complete matching 32-bit Clark family;
# front sensor/EEPROM libraries and wrong bullhead actuator remain excluded.
camera=set()
for p in (CLARK/'vendor/lib').glob('*.so'):
    name=p.name
    if BANNED.search(name):continue
    if name.startswith(('libmmcamera','libchromatix_mot_imx230','libactuator_mot_','libmmjpeg','libmmqjpeg','libjpegd','libjpege','libqomx_jpeg','libgoog_')) or name in {'liboemcamera.so','libSonyIMX230PdafLibrary.so','libflash_sky81296.so','libmotocalibration.so','libsensor1.so','libAisAdapter.so','libAlAisLib.so','libAlAisTune.so','libAlAisWrap.so','libllvd_smore.so','libmbs.so','libmot_lux_standardization.so','libmot_sensorlistener.so'}:
        camera.add('vendor/lib/'+name)
camera.add('vendor/bin/mm-qcamera-daemon')
# Clark thermal daemon and clients are one matching userspace set.
thermal={'vendor/bin/thermal-engine','vendor/lib/libthermalclient.so','vendor/lib64/libthermalclient.so','vendor/lib64/libthermalioctl.so','vendor/lib/libqti-perfd-client.so','vendor/lib64/libqti-perfd-client.so'}
# Recursively collect DT_NEEDED dependencies available in the same donor.
queue=list(camera|thermal)
while queue:
    dest=queue.pop()
    source=CLARK/dest
    if not source.is_file():continue
    info=elf(source)
    if not info:continue
    for name in info['needed']:
        if name in SOURCE_BUILT:continue
        dep=f'vendor/lib{"64" if info["class"]==64 else ""}/{name}'
        if BANNED.search(dep):continue
        if (CLARK/dep).is_file() and dep not in camera|thermal:
            camera.add(dep);queue.append(dep)
active |= camera|thermal
# Prefer original shared system providers when every required donor import is
# available. This prevents globally replacing newer Adreno/RIL/audio support
# with an older Clark provider. The mm-camera family itself stays all Clark.
SYMCACHE={}
def dynsym(p):
    key=str(p)
    if key in SYMCACHE:return SYMCACHE[key]
    proc=subprocess.run(['readelf','--dyn-syms','--wide',str(p)],capture_output=True,text=True,check=True)
    exports=set();imports=set()
    for raw in proc.stdout.splitlines():
        parts=raw.split()
        if len(parts)<8 or not parts[0].rstrip(':').isdigit():continue
        _,value,size,typ,bind,vis,ndx,name,*_=parts
        if bind not in ['GLOBAL','WEAK']:continue
        name=name.split('@')[0]
        if ndx=='UND' and bind=='GLOBAL':imports.add(name)
        elif ndx!='UND' and vis in ['DEFAULT','PROTECTED']:exports.add(name)
    SYMCACHE[key]=(exports,imports);return exports,imports
core_prefixes=('libmmcamera','libchromatix_mot_imx230','libactuator_mot_','libmmjpeg','libmmqjpeg','libjpegd','libjpege','libqomx_jpeg','libgoog_')
core_names={'liboemcamera.so','libSonyIMX230PdafLibrary.so','libflash_sky81296.so','libmotocalibration.so','libsensor1.so','libAisAdapter.so','libAlAisLib.so','libAlAisTune.so','libAlAisWrap.so','libllvd_smore.so','libmbs.so','libmot_lux_standardization.so','libmot_sensorlistener.so'}
def is_core(dest):return dest=='vendor/bin/mm-qcamera-daemon' or pathlib.Path(dest).name.startswith(core_prefixes) or pathlib.Path(dest).name in core_names
selection_notes=[];selected={}
for dest in sorted(active):
    donor=dest in camera|thermal or is_core(dest)
    source=first_file(candidates(dest,donor))
    if is_core(dest):source=first_file([CLARK/dest])
    if donor and not is_core(dest) and dest not in thermal and dest.startswith('vendor/'):
        original=LOCAL_VENDOR/dest.removeprefix('vendor/')
        donor_file=CLARK/dest
        if original.is_file() and donor_file.is_file() and elf(original) and elf(donor_file):
            original_exports=dynsym(original)[0];donor_exports=dynsym(donor_file)[0]
            required=set();users=[]
            for user in camera|thermal:
                p=CLARK/user
                if not p.is_file():continue
                info=elf(p)
                if not info or info['class']!=elf(original)['class']:continue
                if pathlib.Path(dest).name in info['needed']:
                    required|=dynsym(p)[1]&donor_exports;users.append(user)
            missing=required-original_exports
            if not missing:source=original
            selection_notes.append({'provider':dest,'donor_consumers':sorted(users),'donor_imports_from_provider':sorted(required),'unavailable_in_original_provider':sorted(missing),'selected':'original local ROM' if not missing else 'Clark donor','limitation':'symbol-name coverage, not semantic ABI certification'})
    selected[dest]=source
# Complete ordinary DT_NEEDED closure from available local/donor libraries.
# Source-built Android/HIDL libraries are kept source-built, never copied from
# an old ROM merely because they happen to be present in its vendor partition.
queue=list(selected)
while queue:
    dest=queue.pop();p=selected[dest]
    if not p:continue
    info=elf(p)
    if not info:continue
    for name in info['needed']:
        if name in SOURCE_BUILT or re.match(r'(android\.hardware\.|android\.hidl\.|vendor\.)',name):continue
        dep=f'vendor/lib{"64" if info["class"]==64 else ""}/{name}'
        if dep in selected or BANNED.search(dep):continue
        source=first_file(candidates(dep,False))
        if source:
            selected[dep]=source;active.add(dep);queue.append(dep)
entries=[]
for dest in sorted(active):
    source=selected[dest]
    reason='Clark matched camera/thermal stack and dependency closure' if source and CLARK.resolve() in source.resolve().parents else 'upstream extraction manifest or required ELF dependency'
    row=install(dest,source,reason)
    if dest in MODEM_STORAGE:
        row['storage_destination'] = MODEM_STORAGE[dest]
        row['runtime_symlink'] = '/' + MODEM_STORAGE[dest]
    if dest=='vendor/firmware/mba.mbn' and source:
        # pil-msa.c requests mba.mbn then unwraps ELF32 PT_LOAD when present.
        raw=source.read_bytes();assert raw[:5]==b'\x7fELF\x01'
        h=struct.unpack_from('<HHIIIIIHHHHHH',raw,16)
        loads=[struct.unpack_from('<IIIIIIII',raw,h[4]+i*h[8]) for i in range(h[9])]
        loads=[x for x in loads if x[0]==1 and x[4]]
        assert len(loads)==1
        ph=loads[0];payload=raw[ph[1]:ph[1]+ph[4]]
        expected=(WORK/'local-resources/extracted/modem-firmware/image/mba.b00').read_bytes()
        assert payload==expected
        row['derivation']={'operation':'exact ELF wrapper renamed to the filename requested by pil-msa.c','pt_load_offset':ph[1],'pt_load_bytes':ph[4],'pt_load_equals_modem_mba_b00':True,'pt_load_sha256':hashlib.sha256(payload).hexdigest()}
    entries.append(row)
# Only established, non-obsolete packages whose files were actually recovered.
module_names={'CNEService','atfwd','qcrilmsgtunnel','cneapiclient','qcrilhook','rcsimssettings','rcsservice','libtime_genoff','datastatusnotification'}
community=(WORK/'research/Android4Lumia950__android_vendor_msft_talkman/Android.mk').read_text()
blocks=re.split(r'(?=include \$\(CLEAR_VARS\))',community)
module_blocks=[];module_records=[];missing_modules=[]
for block in blocks:
    match=re.search(r'^LOCAL_MODULE\s*:?=\s*(\S+)',block,re.M)
    if not match or match.group(1) not in module_names:continue
    name=match.group(1);block=block.split('include $(BUILD_PREBUILT)')[0]+'include $(BUILD_PREBUILT)\n'
    files=re.findall(r'^LOCAL_SRC_FILES(?:_32|_64)?\s*:?=\s*(\S+)',block,re.M)
    okay=True
    for rel in files:
        if not rel.startswith('proprietary/'):continue
        r=rel.removeprefix('proprietary/');source=first_file([LOCAL_SYSTEM/('system/'+r),LOCAL_VENDOR/r.removeprefix('vendor/'),CLARK/r])
        out=PROP/r
        if source is None:missing_modules.append({'module':name,'file':rel});okay=False;continue
        out.parent.mkdir(parents=True,exist_ok=True);shutil.copyfile(source,out)
        row={'module':name,'vendor_source':r,'source':origin(source),'size':out.stat().st_size,'sha256':sha(source)}
        info=elf(source)
        if info:row['elf']=info
        module_records.append(row)
    if okay:module_blocks.append((name,block))
modules=sorted(x[0] for x in module_blocks)
(VENDOR/'modem-firmware-files.txt').write_text('\n'.join(MODEM_FIRMWARE_FILES) + '\n')
modem_symlinks = r'''
# Payload storage is system; the kernel keeps the same vendor firmware names.
# Keep the path saved above: BUILD_PREBUILT includes may change LOCAL_PATH.
TALKMAN_MODEM_FIRMWARE_FILES := $(strip $(shell cat $(TALKMAN_VENDOR_PATH)/modem-firmware-files.txt))
$(foreach talkman_modem_name,$(TALKMAN_MODEM_FIRMWARE_FILES),\
    $(call symlink-file,$(TARGET_OUT)/etc/firmware/talkman/$(talkman_modem_name),/system/etc/firmware/talkman/$(talkman_modem_name),$(TARGET_OUT_VENDOR)/firmware/$(talkman_modem_name)))
ALL_DEFAULT_INSTALLED_MODULES += $(addprefix $(TARGET_OUT_VENDOR)/firmware/,$(TALKMAN_MODEM_FIRMWARE_FILES))
'''
(VENDOR/'Android.mk').write_text('# Reconstructed from public community module definitions; source files and hashes in vendor-provenance.json.\nTALKMAN_VENDOR_PATH := $(call my-dir)\nLOCAL_PATH := $(TALKMAN_VENDOR_PATH)\nifeq ($(TARGET_DEVICE),talkman)\n\n'+'\n'.join(x[1] for x in module_blocks)+modem_symlinks+'\nendif\n')
(VENDOR/'Android.bp').write_text('soong_namespace {\n}\n')
(VENDOR/'BoardConfigVendor.mk').write_text('# ELF prebuilts retain the original explicit PRODUCT_COPY_FILES layout.\n# This is the Android 11 opt-in for the existing proprietary COPY_FILES approach.\nBUILD_BROKEN_ELF_PREBUILT_PRODUCT_COPY_FILES := true\n')
groups=collections.defaultdict(list)
for row in entries:
    dest=row['destination']
    if dest in XML_DESTS:group='talkman-camera-xml.mk'
    elif dest.endswith('.kar'):group='talkman-ois.mk'
    elif re.match(r'vendor/firmware/(adsp|cpe|venus)\.',dest):group='talkman-dsp.mk'
    elif dest in camera|thermal:group='talkman-camera-xml.mk'
    else:group='talkman-vendor.mk'
    groups[group].append(row)
for group in ['talkman-vendor.mk','talkman-dsp.mk','talkman-ois.mk','talkman-camera-xml.mk']:
    content='# Reconstructed by work/prepare_vendor.py; full provenance and unresolved files in work/vendor-audit/.\n'
    if group=='talkman-vendor.mk':
        content+='PRODUCT_SOONG_NAMESPACES += vendor/msft/talkman\nPRODUCT_PACKAGES += '+ ' '.join(modules)+'\n'
    if group=='talkman-camera-xml.mk':
        content+='# One Clark lineage-17.1 32-bit mm-camera stack, with matching custom dependencies.\n# The four XML destinations are already installed by camera/Android.mk ETC modules.\n# Do not duplicate their install rules with PRODUCT_COPY_FILES.\n# mot_imx230 is present in Clark sensor_modules; no imx230 alias is necessary.\n'
    copies=[]
    for row in groups[group]:
        dest=row['destination']
        if dest in XML_DESTS:continue
        source='vendor/msft/talkman/proprietary/'+row['vendor_source']
        storage_dest = row.get('storage_destination', dest)
        partition,rest=storage_dest.split('/',1)
        target={'vendor':'$(TARGET_COPY_OUT_VENDOR)','system':'$(TARGET_COPY_OUT_SYSTEM)','product':'$(TARGET_COPY_OUT_PRODUCT)'}[partition]+'/'+rest
        if row['status']=='missing':content+='# REQUIRED SOURCE NOT AVAILABLE: '+source+' -> '+dest+'\n'
        copies.append(source+':'+target)
    if copies:content+='PRODUCT_COPY_FILES += \\\n    '+' \\\n    '.join(copies)+'\n'
    (VENDOR/group).write_text(content)
baseline_path=WORK/'research/android_device_msft_talkman/proprietary-files.txt'
baseline={x.strip() for x in baseline_path.read_text().splitlines() if x.strip() and not x.strip().startswith('#')}
extra=sorted(active-baseline);excluded=sorted(baseline&EXCLUDED)
missing=[r['destination'] for r in entries if r['status']=='missing']
provenance={'device_revision':'e33ff2c731eacefe9f827f9bd8bc404e4c75c86e','clark_revision':CLARK_REF,'firmware_revision':FIRMWARE_REF,'manifest_entries':len(listed),'active_destinations':len(active),'xml_installed_by_modules':sorted(XML_DESTS),'excluded_unused_64bit_camera':excluded,'additional_camera_dependency_destinations':extra,'files':entries,'modules':module_records,'missing_destinations':missing,'missing_module_sources':missing_modules,'shared_provider_selection':selection_notes,'modem_firmware_files':list(MODEM_FIRMWARE_FILES)}
(REPORTS/'vendor-provenance.json').write_text(json.dumps(provenance,indent=2)+'\n')
(REPORTS/'missing-vendor-files.txt').write_text('\n'.join(missing)+'\n')
(REPORTS/'additional-vendor-files.txt').write_text('\n'.join(extra)+'\n')
(REPORTS/'excluded-vendor-files.txt').write_text('\n'.join(excluded)+'\n')
checks={'manifest_entries':len(listed),'active_destinations':len(active),'present_destinations':len(entries)-len(missing),'missing_destinations':len(missing),'installed_modules':modules,'unavailable_module_sources':missing_modules,'additional_destinations':len(extra),'excluded_destinations':excluded,'all_sources_nonempty':all((PROP/r['vendor_source']).stat().st_size>0 for r in entries if r['status']=='present')}
(REPORTS/'vendor-summary.json').write_text(json.dumps(checks,indent=2)+'\n')
print(json.dumps(checks,indent=2));print('MISSING:',missing)
sys.exit(2 if missing or missing_modules else 0)
