// Porównanie starej i nowej pętli yboost: zgodność bajt w bajt i czas; pamięć zwykła i ION bez cache.
#include "old.h"
#undef TALKMAN_YBOOST_PROP
#include "new.h"
#include <cstdio>
#include <cstdlib>
#include <time.h>
#ifdef __ANDROID__
#include <fcntl.h>
#include <sys/ioctl.h>
#include <sys/mman.h>
#include <unistd.h>
struct ion_alloc { size_t len, align; unsigned heap, flags; int handle; };
struct ion_fd { int handle, fd; };
static uint8_t *uncached(size_t n) {
    int d=open("/dev/ion",O_RDONLY); ion_alloc a={(n+4095)&~size_t(4095),4096,1u<<25,0,0};
    if (d<0 || ioctl(d,_IOWR('I',0,ion_alloc),&a)) { perror("ion"); return nullptr; }
    ion_fd f={a.handle,-1}; if (ioctl(d,_IOWR('I',4,ion_fd),&f)) { perror("ion map"); return nullptr; }
    void *p=mmap(nullptr,a.len,PROT_READ|PROT_WRITE,MAP_SHARED,f.fd,0); return p==MAP_FAILED?nullptr:(uint8_t*)p;
}
#else
static uint8_t *uncached(size_t) { return nullptr; }
#endif
static double ms() { timespec t; clock_gettime(CLOCK_MONOTONIC,&t); return t.tv_sec*1e3+t.tv_nsec/1e6; }
int main() {
    static YOld a; static TalkmanYBoost b; int bad=0; unsigned cases=0;
    const unsigned dims[][3]={{1920,1080,1920},{1280,720,1280},{514,1024,640},{2,2,128},{962,6,1024},{1922,4,2048}};
    const unsigned gains[]={256,300,2048,2049,3000,4096,5000,8192,9000,20000,40000}; srand(1);
    for (auto &d:dims) for (unsigned cam=0;cam<2;++cam) for (unsigned g:gains) for (int line=0;line<2;++line) {
        size_t n=size_t(d[2])*(d[1]/2); uint8_t *p=(uint8_t*)malloc(n),*q=(uint8_t*)malloc(n);
        for (size_t i=0;i<n;++i) p[i]=rand()>>7;
        if (d[1]==1024) for (unsigned y=0;y<512;++y) for (unsigned x=0;x<257;++x) { p[y*d[2]+2*x]=x; p[y*d[2]+2*x+1]=y; } // wszystkie kolory
        memcpy(q,p,n); bool r=a.apply(p,n,d[0],d[1],d[2],cam,g,line), s=b.apply(q,n,d[0],d[1],d[2],cam,g,line);
        bad += r!=s || memcmp(p,q,n); ++cases; free(p); free(q);
    }
    printf("przypadki %u rozne %d\n",cases,bad);
    const size_t n=1920*544; uint8_t *mem[2]={(uint8_t*)malloc(n),uncached(n)}; const char *name[]={"cache","bez cache"};
    for (int m=0;m<2;++m) if (mem[m]) for (int v=0;v<2;++v) {
        for (size_t i=0;i<n;++i) mem[m][i]=118+(i*2654435761u>>28);
        double best=1e9,sum=0; for (int k=0;k<40;++k) { double t=ms(); v?b.apply(mem[m],n,1920,1080,1920,0,8192):a.apply(mem[m],n,1920,1080,1920,0,8192); t=ms()-t; if (k) sum+=t; if (t<best) best=t; }
        printf("%s %s: sr %.1f ms min %.1f ms\n",name[m],v?"nowa":"stara",sum/39,best);
    }
    for (int v=0;v<2;++v) { double t=ms(); for (int k=0;k<20;++k) v?b.apply(mem[0],n,2,2,1920,0,8200+k*50):a.apply(mem[0],n,2,2,1920,0,8200+k*50); printf("zmiana wzmocnienia %s: %.1f ms\n",v?"nowa":"stara",(ms()-t)/20); }
    fflush(stdout); _Exit(bad!=0); // test telefonu linkowany bez crtend
}
