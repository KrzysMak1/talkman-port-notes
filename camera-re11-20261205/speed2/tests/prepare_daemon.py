#!/usr/bin/env python3
"""Add level 2 to the first-pass daemon after applying the selected v21/v22 patches."""
from pathlib import Path
import sys

daemon = Path(sys.argv[1])
s = daemon.read_text()


def replace(old, new):
    global s
    if s.count(old) != 1:
        raise ValueError(f"unmatched daemon anchor: {old}")
    s = s.replace(old, new)


replace('#define HDR_EXE "/vendor/bin/talkman-icaros-hdr"',
        '''#define HDR_EXE "/vendor/bin/talkman-icaros-hdr"
#define HDR_TEMP_EXE "/vendor/bin/talkman-icaros-temp-hdr"
#include "talkman_arc_hdr_temperature.h"
/* The handler serves a single request at a time. Children see this mapping
 * only during Natural + Artistic. Parent reads it after reaping each child. */
static struct arc_hdr_temperature *hdr_temperature;''')
replace('  if(count==1)execl(exe,exe,ICAROS_IMAGE', '''  if(snapshot){
   if(!reuse_temperature&&arc_hdr_temperature_save(snapshot,!strcmp(exe,HDR_TEMP_EXE)))
    LOG("ARC_HDR_TEMP_FALLBACK worker=%ld reason=temperature-env-size",(long)getpid());
   if(snapshot->ready)
    LOG("ARC_STAGE worker=%ld hdr_temperature=%s",(long)getpid(),
        reuse_temperature?"reused":"selected");
  }
  if(count==1)execl(exe,exe,ICAROS_IMAGE''')

# temp2 replaces v21's scalar-only selection at exactly this point.
start = s.index('  if(add_inputs){ /* the DNG encoder')
start = s.index('  }\n', start) + len('  }\n')
end = s.index('  if(fast!=ARCFAST_OFF)', start)
selection = s[start:end]
assert selection.count('if(camera==0&&prop_on(TALKMAN_TEMP_PROP))') == 1
s = s[:start] + '''  struct arc_hdr_temperature *snapshot=!strcmp(exe,HDR_EXE)?hdr_temperature:NULL;
  int reuse_temperature=snapshot&&snapshot->ready;
  if(reuse_temperature){
   if(arc_hdr_temperature_restore(snapshot))_exit(134);
   if(snapshot->worker)exe=HDR_TEMP_EXE;
  }else{
''' + ''.join(' '+line for line in selection.splitlines(keepends=True)) + '''  }
''' + s[end:]
replace('     if(count>1){\n      if(ftruncate', '''     if(count>1){
      if(artistic&&fast_mode()==ARCFAST_SECOND){
       void *shared=mmap(NULL,sizeof(*hdr_temperature),PROT_READ|PROT_WRITE,
                         MAP_SHARED|MAP_ANONYMOUS,-1,0);
       if(shared!=MAP_FAILED)hdr_temperature=shared;
       else LOG("ARC_HDR_TEMP_FALLBACK seq=%u errno=%d",q.sequence,errno);
      }
      if(ftruncate''')
replace('     }else if(zoom[0]){\n', '''      if(hdr_temperature){
       munmap(hdr_temperature,sizeof(*hdr_temperature));
       hdr_temperature=NULL;
      }
     }else if(zoom[0]){
''')
daemon.write_text(s)

header=daemon.with_name("talkman_arc_wait.h")
h=header.read_text()
assert h.count("    ARCFAST_ON,") == 1 and h.count("    if (mode == ARCFAST_ON)") == 1
h=h.replace("    ARCFAST_ON,", "    ARCFAST_ON,\n    ARCFAST_SECOND,")
h=h.replace('    if (!strcmp(value, "1"))', '    if (!strcmp(value, "2")) return ARCFAST_SECOND;\n    if (!strcmp(value, "1"))')
h=h.replace("    if (mode == ARCFAST_ON)", "    if (mode == ARCFAST_ON || mode == ARCFAST_SECOND)")
header.write_text(h)
