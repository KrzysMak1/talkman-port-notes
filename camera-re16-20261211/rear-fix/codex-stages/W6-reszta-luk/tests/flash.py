import subprocess,tempfile
from pathlib import Path
p=Path('android-19/device/msft/talkman/camera/QCamera2/HAL3/QCamera3PostProc.cpp').read_text()
code=p.split('int32_t zslExifState =',1)[1].split('\n                }',1)[0]
with tempfile.TemporaryDirectory() as t:
    subprocess.run(['c++','-std=c++14','-x','c++','-','-o',t+'/flash'],input='''
#include <stdint.h>
#include <initializer_list>
#define CAM_FLASH_STATE_READY 2
#define CAM_FLASH_MODE_OFF 0
#define ADD_SET_PARAM_ENTRY_TO_BATCH(m,k,v) k=v
int main(){
for (bool zslHasFlashExif: {false,true}) {
int CAM_INTF_META_FLASH_MODE=4, CAM_INTF_META_FLASH_STATE=3;
int zslFlashState=1,zslFlashMode=1;
int32_t zslExifState ='''+code+'''
if (CAM_INTF_META_FLASH_MODE!=(zslHasFlashExif?1:0) ||
 CAM_INTF_META_FLASH_STATE!=(zslHasFlashExif?1:2))return 1;
}}''',text=True,check=True)
    subprocess.run([t+'/flash'],check=True)
print('PASS ZSL no current flash mode leak')
