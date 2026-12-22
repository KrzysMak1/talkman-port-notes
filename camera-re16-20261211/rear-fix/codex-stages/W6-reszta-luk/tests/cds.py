from pathlib import Path
import subprocess, tempfile
src = Path('android-19/device/msft/talkman/camera/QCamera2/HAL3/QCamera3HWI.cpp').read_text()
cfg = src[src.index("if (talkmanTnrWinEnabled()) {"):src.index("if (talkmanTnrDiagEnabled()) {")]
with tempfile.TemporaryDirectory() as t:
    exe = t + '/cds'
    subprocess.run(['c++','-std=c++14','-x','c++','-','-o',exe],input='''
#define ALOGI(...)
#define CAM_QCOM_FEATURE_CPP_TNR 0x20000
int main(){
    for(int enabled=0;enabled<=1;enabled++) for(int bit=0;bit<=1;bit++){
        auto talkmanTnrWinEnabled=[&](){return enabled;};
        bool mTalkmanTnrActive=false;
        int i=0;
        struct { int postprocess_mask[1]; } mStreamConfigInfo={{bit<<17}};
        ''' + cfg + '''
        if (mTalkmanTnrActive != enabled || mStreamConfigInfo.postprocess_mask[0]!=((bit|enabled)<<17))return 1;
    }
}''',text=True,check=True)
    subprocess.run([exe],check=True)
print('PASS CDS 0/1 x feature 0/0x20000')
