"""Instrument the F1b build's private copies only. Stop on harness drift."""
from pathlib import Path
import sys
out = Path(sys.argv[1])
gamma = Path('camera-parity-20261113/gamma')
for name in ('private_d3d11.h','test_icaros_math.c'):
    (out/name).write_bytes((gamma/name).read_bytes())
def replace(s, pattern, repl, n=1):
    assert s.count(pattern)==n, pattern
    return s.replace(pattern,repl)
g = (gamma/'private_d3d11_gles.h').read_text()
g = replace(g,'(void)arg;int ok=!g_load_gl();','uint64_t t_egl=arc_tick(); (void)arg;int ok=!g_load_gl();')
g = replace(g,'g_ready=ok?1:-1;', 'if(arc_diag) egl_us=arc_tick()-t_egl; g_ready=ok?1:-1;')
for what, start, end, count in [
    ('compile','p_glCompileShader(s);','p_glGetShaderiv(s,GL_COMPILE_STATUS,&ok);',1),
    ('link','p_glLinkProgram(p);','p_glGetProgramiv(p,GL_LINK_STATUS,&ok);',2)]:
    g = replace(g,start,'uint64_t ts=arc_tick();'+start,count)
    g = replace(g,end,end+'if(arc_diag){'+what+'_us+=arc_tick()-ts;'+what+'_n++;}',count)
(out/'private_d3d11_gles.h').write_text(g)
f = out/'test_hdr_framework.c'
s = '''#include <time.h>
static int arc_diag;
static uint64_t egl_us,compile_us,link_us;
static unsigned compile_n,link_n;
static inline uint64_t arc_tick(void){
 struct timespec t;
 if(!arc_diag || clock_gettime(CLOCK_MONOTONIC,&t))return 0;
 return (uint64_t)t.tv_sec*1000000+t.tv_nsec/1000;
}
''' + f.read_text()
for pattern, mark in [(' int debug=argc','entry'),(' if(map_extra','pe'),(' size_t dcc_bytes','mapped'),
                      (' uint32_t status=FN(framework_f2,0x100b7c98)','init'),
                      (' uintptr_t tuning=','ready'),('  status=FN(framework_f7,0x100b899c)','feed'),
                      ('  uint32_t count=*(uint32_t *)(task+12)','fed'),('   FILE *f;','output')]:
    init = ''' const char *origin=getenv("TALKMAN_ARC_START_US");
 arc_diag=origin!=NULL;
''' if mark=='entry' else ''
    s=replace(s,pattern,init+' uint64_t t_'+mark+'=arc_tick();\n'+pattern)
marker='   printf("ORIGINAL_WHOLE_HDR_PIXELS'
s=replace(s,marker,'''   if(arc_diag){
    uint64_t end=arc_tick(),start=strtoull(origin,NULL,10);
    __android_log_print(4,"TalkmanWindowsARC",
      "RE16_ARC_TIME start_us=%llu pe_us=%llu calib_us=%llu init_us=%llu egl_us=%llu compile_us=%llu link_us=%llu compiles=%u links=%u setup_us=%llu feed_us=%llu reserve_us=%llu output_us=%llu direct=%d",
      t_entry-start,t_mapped-t_pe,t_init-t_mapped,t_ready-t_init,egl_us,compile_us,link_us,
      compile_n,link_n,t_feed-t_ready,t_fed-t_feed,t_output-t_fed,end-t_output,direct!=NULL);
   }
'''+marker)
f.write_text(s)
