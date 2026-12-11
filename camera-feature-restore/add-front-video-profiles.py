"""Add front-only profiles without changing existing rear profile contents."""
from pathlib import Path
import xml.etree.ElementTree as ET

front = ET.Element('CamcorderProfiles',cameraId='1')
for quality,width,height,bitrate in [('low',640,480,6000000),
                                    ('high',1920,1080,17000000),
                                    ('480p',640,480,6000000),
                                    ('720p',1280,720,12000000),
                                    ('1080p',1920,1080,17000000)]:
    profile = ET.SubElement(front,'EncoderProfile',quality=quality,fileFormat='mp4',duration='30')
    ET.SubElement(profile,'Video',codec='h264',bitRate=str(bitrate),
                  width=str(width),height=str(height),frameRate='30')
    ET.SubElement(profile,'Audio',codec='aac',bitRate='96000',sampleRate='48000',channels='1')
for quality in ['95','80','70']:
    ET.SubElement(front,'ImageEncoding',quality=quality)
ET.SubElement(front,'ImageDecoding',memCap='80000000')
ET.SubElement(front,'Image',width='2592',height='1944')
ET.SubElement(front,'Camera')
ET.indent(front,space='    ',level=1)
block = '    <!-- Original Ducati front sensor: no rear-only 4K/high-speed profiles. -->\n    '
block += ET.tostring(front,encoding='unicode')+'\n\n'
for name in ['media_profiles.xml','media_profiles_V1_0.xml']:
    p = Path(__file__).resolve().parents[1]/'android/device/msft/talkman/configs'/name
    source = p.read_text()
    old = ET.fromstring(source)
    assert old.find("CamcorderProfiles[@cameraId='1']") is None
    marker = '    <EncoderOutputFileFormat name="3gp" />'
    assert source.count(marker)==1
    source = source.replace('<!ELEMENT MediaSettings (CamcorderProfiles,',
                            '<!ELEMENT MediaSettings (CamcorderProfiles+,',1)
    source = source.replace(marker,block+marker,1)
    new = ET.fromstring(source)
    old_rear = old.find("CamcorderProfiles[@cameraId='0']")
    new_rear = new.find("CamcorderProfiles[@cameraId='0']")
    old_rear.tail = new_rear.tail = None
    assert ET.tostring(old_rear)==ET.tostring(new_rear)
    p.write_text(source)
    print('PASS front profiles added; rear unchanged:',name)
