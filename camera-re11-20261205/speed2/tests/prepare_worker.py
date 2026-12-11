#!/usr/bin/env python3
"""Stage a timed copy of the archived temp2 production worker sources."""
from pathlib import Path
import shutil
import sys

out = Path(__file__).resolve().parents[1]
root = out.parents[1]
source = root / "camera-re9-20261204/temp2/build/temperature-worker"
target = Path(sys.argv[1])
target.mkdir(parents=True, exist_ok=True)
text = (source / "test_hdr_framework.c").read_text()


def insert(anchor, extra):
    global text
    if text.count(anchor) != 1:
        raise ValueError(f"Unmatched worker source at {anchor}")
    text = text.replace(anchor, extra + anchor)


timing = """
static uint64_t arc_bench_us(clockid_t clock)
{
 struct timespec value;
 if(clock_gettime(clock,&value))return 0;
 return (uint64_t)value.tv_sec*1000000u+value.tv_nsec/1000u;
}

static void arc_bench_stage(const char *stage,unsigned frame)
{
 static uint64_t wall_before,cpu_before;
 uint64_t wall=arc_bench_us(CLOCK_MONOTONIC);
 uint64_t cpu=arc_bench_us(CLOCK_PROCESS_CPUTIME_ID);
 if(wall_before)
  printf("ARC_BENCH stage=%s frame=%u wall_us=%llu cpu_us=%llu\\n",stage,frame,
         (unsigned long long)(wall-wall_before),(unsigned long long)(cpu-cpu_before));
 wall_before=wall;
 cpu_before=cpu;
}

"""
insert("int main(int argc,char **argv){", timing)
insert(" struct rlimit limit=", ' arc_bench_stage("start",0);\n')
insert(" size_t dcc_bytes=", ' arc_bench_stage("pe_crt_map",0);\n')
insert(" uintptr_t engine=0;", ' arc_bench_stage("dcc_nvm_factory",0);\n')
insert(" uintptr_t pools[3]", ' arc_bench_stage("engine_init",0);\n')
insert(" const size_t bytes=", ' arc_bench_stage("packet_read_hash",0);\n')
insert(" uint8_t task[", ' arc_bench_stage("metadata_raw_copy",0);\n')
insert(" for(unsigned n=0;n<ORIGINAL_PRIVATE_FRAME_COUNT;n++){\n  status=FN(framework_f7",
       ' arc_bench_stage("begin",0);\n')
insert("  uint32_t count=*(uint32_t *)(task+12);", '  arc_bench_stage("feed",n);\n')
insert("   printf(\"ORIGINAL_WHOLE_HDR_PIXELS", '   arc_bench_stage("reserve_write_nv12",n);\n')
insert("   /* ReserveOutput", '   arc_bench_stage("hash_nv12",n);\n')
insert(" int complete=task[8]", '  arc_bench_stage("metadata_release_output",0);\n')
insert(" if(factory||private_live_bytes>4096)", ' arc_bench_stage("end_cleanup",0);\n')
# Mark each descriptor independently, before the next FeedImage.
text = text.replace(" if(FN(f3,0x100b9390)(engine,(uintptr_t)task,i))return 84;",
                    " if(FN(f3,0x100b9390)(engine,(uintptr_t)task,i))return 84;\n"
                    '   arc_bench_stage("metadata_release_descriptor",n);')
insert("int main(int argc,char **argv){", '#include "talkman_arc_bench.h"\n')
insert(" uintptr_t engine=0;", """ int prewarm=arc_bench_prewarm(argv);
 if(prewarm)return prewarm<0?0:prewarm;
""")
a = text.index("   if(FN(f3,0x100bfe80)(request,(uintptr_t)\"FrameCount\",1)")
b = text.index("\n  }", a)
text = text[:a] + """   int both=cfg&&!strcmp(cfg,"Both");
   if(FN(f3,0x100bfe80)(request,(uintptr_t)"FrameCount",both?2:1)||
      FN(f3,0x100c034c)(request,(uintptr_t)"Frame[0].Name",(uintptr_t)(art?"HDR.Artistic":"HDR.Natural"))||
      FN(f3,0x100c034c)(request,(uintptr_t)"Frame[0].Config",(uintptr_t)(art?"Artistic":"Natural")))return 98;
   if(both&&(FN(f3,0x100c034c)(request,(uintptr_t)"Frame[1].Name",(uintptr_t)"HDR.Artistic")||
             FN(f3,0x100c034c)(request,(uintptr_t)"Frame[1].Config",(uintptr_t)"Artistic")))return 98;
   if(!n)printf("ARC_HDR_CONFIG %s\\n",both?"Both":art?"Artistic":"Natural");""" + text[b:]
(target / "test_hdr_framework.c").write_text(text)
shutil.copyfile(source / "talkman_icaros_gpu.c", target / "talkman_icaros_gpu.c")
