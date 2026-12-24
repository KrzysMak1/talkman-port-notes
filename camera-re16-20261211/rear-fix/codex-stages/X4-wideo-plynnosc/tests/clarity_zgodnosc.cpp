
#include CLARITY
#include <cstdio>
#include <time.h>
#include <cmath>
#ifdef STARA
#define AP k.apply(p,n,w,h,st,off,cam)
#else
#define AP k.apply(p,n,w,h,st,off,cam,[]{})
#endif
int main(int argc,char**argv){FILE*raw=argc>1?fopen(argv[1],"wb"):nullptr;static uint8_t buf[2048*1120*2];const int dm[][2]={{1920,1080},{1280,720},{1440,1080},{640,480}};
 for(auto&d:dm)for(int cam=0;cam<2;cam++)for(int sc=0;sc<4;sc++){int w=d[0],h=d[1],st=(w+127)&~127,off=st*((h+31)&~31);size_t n=off+st*(h/2);uint8_t*p=buf;unsigned x=99+sc;
  for(size_t i=0;i<n;i++){x=x*1103515245u+12345;unsigned r=x>>16;int c=i%st,y=i/st;p[i]= sc==0?r&255: sc==1?((c*255/st+y*200/h)&255): i<(size_t)off?(90+(r&63)+(c/40)%60): sc==2?((i&1)?150+(r&15):100+(r&15)):128+int(100*sin(c/50.0+y/30.0));}
  TalkmanClarity k;bool ok=AP;unsigned s=7;for(size_t i=0;i<n;i++)s=s*31+p[i];if(raw)for(int y=0;y<h;y++)fwrite(p+size_t(y)*st,1,w,raw);printf("%dx%d k%d s%d %d %08x\n",w,h,cam,sc,ok,s);}
 fflush(stdout);if(raw)fclose(raw);_Exit(0);}
