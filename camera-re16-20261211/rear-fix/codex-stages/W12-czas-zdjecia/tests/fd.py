"""Compile the W12 worker's own FD, reserve and v6 admission code."""
from pathlib import Path
import tempfile,subprocess
w=Path(__file__).resolve().parents[1]
a=w.parents[3]/'android-19/device/msft/talkman/camera/windows_arc'
s=(a/'talkman_icaros_worker.c').read_text()
mgr=(a/'talkman_arc_worker_mgr.inc').read_text()
d=(a/'talkman_icarosd.c').read_text()
def block(s,x,y):
    i=s.index(x)
    return s[i:s.index(y,i)]
code='''#define _GNU_SOURCE
#include <errno.h>
#include <fcntl.h>
#include <stdio.h>
#include <sys/stat.h>
#include <unistd.h>
#include <sys/mman.h>
#include <assert.h>
#include "talkman_arc_worker_protocol.h"
int raw_fd;
'''+block(s,'static uint8_t *reserve_packet','#include "test_icaros_math.c"')+block(s,'static uint8_t *read_whole_fd','static int write_fd_all')+'''
static void check(int fd,int expected,int n) {
 int fds[]={fd};
 size_t pkt_bytes=0;
'''+block(s,'        void *mapping = MAP_FAILED;', '        if (!pkt) {')+'''
 if(!n){assert(!pkt);return;}
 assert(pkt && pkt_bytes==(size_t)n);
 assert((mapping!=MAP_FAILED)==expected);
 for(int i=56;i<n;i++) assert(pkt[i]==(uint8_t)(i%239));
 if(expected){
   assert(ftruncate(fd,n-1)<0);
   assert(pwrite(fd,"X",1,56)<0);
   pkt[56]=9;
   unsigned char x; assert(pread(fd,&x,1,56)==1 && x==56);
 } else if(reserve_capacity) assert(pkt==reserve_packet && !((uintptr_t)(pkt+56)%32));
'''+block(s,'        if (mapping!=MAP_FAILED) munmap','        send(client, &rep, sizeof(rep), MSG_NOSIGNAL);')+'''
}
static uint64_t available;
#define PROP_VALUE_MAX 92
#define ARC_HWJPEG_PROP "hwjpeg"
#define ARC_WIN1TO1_PROP "arcwin1to1"
#define __system_property_get(k,v) ((void)0)
#define use_analyzer() 1
static int read_memavailable_kb(uint64_t *a,int *err){*a=available;return available>0;}
static int prop_on(const char *k){return !!strstr(k,"arcbackground");}
static unsigned limit(uint64_t mem) {
 available=mem;
 struct {unsigned height;} r;
'''+block(d,'    /* W12: reserved v6','   }else if(dng_req)')+'''
 return r.height>>4;
}
int main(){
 assert(!limit(0) && !limit(555007) && limit(555008)==1 && limit(653311)==1 && limit(653312)==2);
 for(int c=0;c<=1;c++){
  int n=56+(c?2592*1944:5344*3744)*2;
  for (int seals=0;seals<=1;seals++){
   int fd=memfd_create("raw",seals?MFD_ALLOW_SEALING:0);
   assert(fd>=0 && !ftruncate(fd,n));
   unsigned char *plane=mmap(NULL,n,PROT_READ|PROT_WRITE,MAP_SHARED,fd,0);
   for(int i=0;i<n;i++)plane[i]=i%239;
   munmap(plane,n);
   raw_fd=0;check(fd,0,n);
   setenv("W12_arcreserve","1",1); reserve_job(c);assert(reserve_capacity==(size_t)n);
   check(fd,0,n);check(fd,0,n);release_job();assert(!reserve_packet&&!reserve_capacity);
   raw_fd=1;reserve_job(c);assert(!reserve_packet);check(fd,seals,n);
   close(fd);
  }
 }
 int bad=memfd_create("empty",MFD_ALLOW_SEALING);check(bad,0,0);close(bad);
 puts("PASS W2 queue thresholds, two geometries, map/denied/short, COW, seals, aligned reserve reuse and release");
}
'''
with tempfile.TemporaryDirectory() as tmp:
    f=Path(tmp)/'fd.c'; f.write_text(code)
    subprocess.run(['cc','-g','-O1','-fsanitize=address,undefined','-fno-sanitize-recover=all','-no-pie','-I',a,f,'-o',f.with_suffix('')],check=True)
    subprocess.run([f.with_suffix('')],check=True)
