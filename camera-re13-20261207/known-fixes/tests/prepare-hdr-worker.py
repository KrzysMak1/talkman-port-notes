"""Add the pair contract to the archived production harness."""
from pathlib import Path
import sys

source = Path(sys.argv[1]).read_text()


def replace(old, new):
    global source
    if source.count(old) != 1:
        raise ValueError(f"Unexpected temp2 harness around {old!r}")
    source = source.replace(old, new)


replace("int main(int argc,char **argv){", '''#include "talkman_hdr_pair_worker.inc"
int main(int argc,char **argv){
 const char *render=getenv("TALKMAN_HDR_CONFIG");
 const int hdr_pair=render&&!strcmp(render,"Both");
 if(hdr_pair&&ORIGINAL_PRIVATE_FRAME_COUNT!=3)return 64;''')
replace("alarm(debug?180:(real_raw?300:60));",
        "alarm(hdr_pair?45:debug?180:(real_raw?300:60));")
replace('   if(FN(f3,0x100bfe80)(request,(uintptr_t)"FrameCount",1)||\n'
        '      FN(f3,0x100c034c)(request,(uintptr_t)"Frame[0].Name",(uintptr_t)(art?',
        '''   if(hdr_pair){
    if(shared_hdr_request(pools[n],request))return 98;
   }else if(FN(f3,0x100bfe80)(request,(uintptr_t)"FrameCount",1)||
      FN(f3,0x100c034c)(request,(uintptr_t)"Frame[0].Name",(uintptr_t)(art?''')
replace('   /* only the first output of the target size', '''   if(hdr_pair){
    if(shared_hdr_output(argv[5],n,i,written_outputs,desc,width,height,
                         (const void *)data,output_bytes))return 108;
    if(FN(f3,0x100b9390)(engine,(uintptr_t)task,i))return 84;
    ++written_outputs;
    continue;
   }
   /* only the first output of the target size''')
replace(' printf("ORIGINAL_WHOLE_HDR_RELEASE', ''' if(hdr_pair){
  if(status||ended||!complete||written_outputs!=2)return 109;
  __android_log_print(ANDROID_LOG_INFO,"TalkmanHdrPair",
                      "HDR_PAIR_COMPLETE feeds=3 outputs=%u",written_outputs);
 }
 printf("ORIGINAL_WHOLE_HDR_RELEASE''')
Path(sys.argv[2]).write_text(source)
