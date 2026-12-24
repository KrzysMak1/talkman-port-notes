// Czas Clarity (GPU) dla podglądu: pamięć zwykła i ION bez cache.
#include CLARITY
#include <cstdio>
#ifdef STARA
#define APPLY k.apply(p,n,w,h,w,off,0)
#else
#define APPLY k.apply(p,n,w,h,w,off,0,[]{})
#endif
#include <fcntl.h>
#include <sys/ioctl.h>
#include <sys/mman.h>
#include <time.h>
struct ion_alloc { size_t len, align; unsigned heap, flags; int handle; }; struct ion_fd { int handle, fd; };
static uint8_t *mem(size_t n,unsigned cached){int d=open("/dev/ion",O_RDONLY);ion_alloc a={(n+4095)&~size_t(4095),4096,1u<<25,cached,0};if(ioctl(d,_IOWR('I',0,ion_alloc),&a))return nullptr;ion_fd f={a.handle,-1};if(ioctl(d,_IOWR('I',4,ion_fd),&f))return nullptr;return (uint8_t*)mmap(nullptr,a.len,3,MAP_SHARED,f.fd,0);}
static double ms(){timespec t;clock_gettime(CLOCK_MONOTONIC,&t);return t.tv_sec*1e3+t.tv_nsec/1e6;}
int main(){const int w=1920,h=1080,off=1920*1088;const size_t n=off+1920*544;
 for(unsigned c=2;c-->0;){uint8_t*p=mem(n,c);if(!p)continue;static uint8_t ref[off+1920*544];unsigned x=7;for(size_t i=0;i<n;i++){x=x*1103515245+12345;ref[i]=(i<(size_t)off?((i%1920)/9+(i/1920)/12)&255:128)+((x>>20)&7);}
  TalkmanClarity k;double s=0,m=1e9;bool ok=true;uint32_t sum=0;for(int i=0;i<25;i++){memcpy(p,ref,n);double t=ms();ok&=APPLY;t=ms()-t;if(i>4){s+=t;if(t<m)m=t;}}
  for(size_t i=0;i<n;i++)sum=sum*31+p[i];printf("%s: ok %d sr %.1f min %.1f ms suma %08x\n",c?"cache":"bez cache",ok,s/20,m,sum);fflush(stdout);}
 _Exit(0);}
