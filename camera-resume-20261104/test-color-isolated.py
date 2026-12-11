from pathlib import Path
import subprocess,json,shlex,hashlib
p=Path(__file__).resolve().parent;a=['adb','-s','<SERIAL>'];d='/data/local/tmp/talkman-camera-resume'
def sh(s):
 r=subprocess.run(a+['shell',s],capture_output=True,text=True,timeout=20);r.check_returncode();return r.stdout.strip()
prior=sh('getprop persist.camera.talkman.wincolor');prior_owner=sh('getprop persist.camera.talkman.ownercolor');rows=[]
assert 'Active Camera Clients:\n[]' in sh('dumpsys media.camera')
try:
 for label,plugin,chromatix,enabled,existing in [
 ('owner-candidate','libmmcamera_isp_color_correct40.so','mot_imx230_snapshot',1,4),
 ('owner-original-matrix','original-color.so','mot_imx230_snapshot',0,6),
 ('original-off','original-color.so','mot_imx230_snapshot',0,0),
 ('candidate-off','libmmcamera_isp_color_correct40.so','mot_imx230_snapshot',0,0),
 ('candidate-enabled','libmmcamera_isp_color_correct40.so','mot_imx230_snapshot',1,0),
 ('candidate-native-awb','libmmcamera_isp_color_correct40.so','mot_imx230_snapshot',1,4),
 ('original-flash','original-color.so','mot_imx230_snapshot',0,2),
 ('candidate-flash','libmmcamera_isp_color_correct40.so','mot_imx230_snapshot',1,2),
 ('original-windows-matrix','original-color.so','mot_imx230_snapshot',0,3),
 ('candidate-video','libmmcamera_isp_color_correct40.so','mot_imx230_default_video',1,0),
 ('candidate-hfr','libmmcamera_isp_color_correct40.so','mot_imx230_hfr_120',1,0),
 ('candidate-night','libmmcamera_isp_color_correct40.so','mot_imx230_snapshot_night',1,0),
 ('original-manual','original-color.so','mot_imx230_snapshot',0,1),
 ('candidate-manual','libmmcamera_isp_color_correct40.so','mot_imx230_snapshot',1,1),
 ('original-front','original-color.so','ov5693_snapshot',0,0),
 ('candidate-front-off','libmmcamera_isp_color_correct40.so','ov5693_snapshot',0,0),
 ('original-front-windows','original-color.so','ov5693_snapshot',0,5),
 ('candidate-front-video','libmmcamera_isp_color_correct40.so','ov5693_video',1,0),
 ('original-front-manual','original-color.so','ov5693_snapshot',0,1),
 ('candidate-front-manual','libmmcamera_isp_color_correct40.so','ov5693_snapshot',1,1),
 ('candidate-front','libmmcamera_isp_color_correct40.so','ov5693_snapshot',1,0)]:
  sh('setprop persist.camera.talkman.ownercolor '+('1' if label.startswith('owner-') else '0'));sh('setprop persist.camera.talkman.wincolor '+str(enabled));dest=d+'/'+label+'.bin'
  r=sh('LD_LIBRARY_PATH='+d+':/vendor/lib:/system/lib '+shlex.join([d+'/test-color-consumer',d+'/'+plugin,'/vendor/lib/libchromatix_'+chromatix+'.so',dest,str(existing)]))
  subprocess.run(a+['pull',dest,str(p/'private'/(label+'.bin'))],capture_output=True,check=True)
  rows.append(dict(label=label,output=r,sha256=hashlib.sha256((p/'private'/(label+'.bin')).read_bytes()).hexdigest()));(p/'color-isolated-results.json').write_text(json.dumps(rows,indent=2));print(label,r,flush=True)
finally:sh('setprop persist.camera.talkman.wincolor '+(prior or '0')+'; setprop persist.camera.talkman.ownercolor '+(prior_owner or '0'))
(p/'color-isolated-results.json').write_text(json.dumps(rows,indent=2))
by={r['label']:r for r in rows};assert by['owner-candidate']['sha256']==by['owner-original-matrix']['sha256'];assert by['owner-candidate']['sha256']!=by['candidate-enabled']['sha256'];assert by['candidate-enabled']['sha256']==by['original-windows-matrix']['sha256'];assert by['candidate-native-awb']['sha256']==by['candidate-enabled']['sha256'];assert by['candidate-flash']['sha256']==by['original-flash']['sha256'];assert by['original-off']['sha256']==by['candidate-off']['sha256'];assert by['original-manual']['sha256']==by['candidate-manual']['sha256'];assert by['original-front']['sha256']==by['candidate-front-off']['sha256'];assert by['original-front-windows']['sha256']==by['candidate-front']['sha256'];assert by['original-front-windows']['sha256']==by['candidate-front-video']['sha256'];assert by['original-front-manual']['sha256']==by['candidate-front-manual']['sha256'];assert by['candidate-enabled']['sha256']!=by['original-off']['sha256'];print('PASS: off/manual/flash preserved; rear+front Windows matrices consumed exactly')
