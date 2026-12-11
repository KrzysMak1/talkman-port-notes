"""Cross-check actual public Camera2/native CAMIF and independent Camera1."""
import json,pathlib,re,sys
P=pathlib.Path(__file__).resolve().parent
D=P/'private'/('postboot' if '--postboot' in sys.argv else '')
c1=(D/'live-roi-camera1-left-right-reset.log').read_text()
c1_windows=re.findall(r'ORIGINAL_AF_WINDOW frame=\d+ ROI=(\d+)/(\d+)/(\d+)/(\d+)',c1)
assert len(c1_windows)==2
rows=[]
for n,region in enumerate(['left','right','top','bottom']):
 text=(D/('live-roi-camera2-'+region+'.log')).read_text()
 a=re.search(r'PUBLIC_AF_REGION.*crop=Rect\((\d+), (\d+) - (\d+), (\d+)\) requested=\(x:(\d+), y:(\d+), w:(\d+), h:(\d+),',text)
 assert a,region
 l,t,r,b,x,y,w,h=map(int,a.groups());assert (l,t,r,b)==(176,0,5168,3744)
 raw=tuple(map(int,re.search(r'ORIGINAL_AF_BEGIN .*touch=1 requested=(\d+)/(\d+)/(\d+)/(\d+)',text).groups()))
 assert raw==(x-l,y-t,w,h)
 window=re.findall(r'ORIGINAL_AF_WINDOW frame=\d+ ROI=(\d+)/(\d+)/(\d+)/(\d+)',text)[-1]
 if region in ['left','right']:assert window==c1_windows[n],(region,window,c1_windows[n])
 assert 'PASS_PUBLIC_CAMERA2_AF' in text and 'RESTORE_NATIVE' not in text
 rows.append(dict(region=region,measured_public_crop=[l,t,r-l,b-t],public_region=[x,y,w,h],actual_native_CAMIF_region=list(raw),original_Windows_BF_window=list(map(int,window)),equals_Camera1_window=region in ['left','right']))
(P/('mapped-region-crosscheck-postboot.json' if '--postboot' in sys.argv else 'mapped-region-crosscheck.json')).write_text(json.dumps(dict(status='PASS',regions=rows,all_public_regions_map_exactly=True,left_and_right_BF_windows_equal_Camera1=True,optical_parity=False,scope='real unzoomed4:3 readout, field selection and geometry; no claim of full AF/image parity'),indent=2)+'\n')
print('PASS four exact public-to-native regions; both side Windows AF windows equal Camera1.')
