/* System-wide stock Windows base color only: no claim of complete IQ/3A.
 * The lossless table stores original pre-WB CCM results for Q8 responses.
 * Native WB, manual transform, flash, effects, tone, NR and AEC remain native.
 */
#include <stdint.h>
#include <stddef.h>
#include <string.h>
#include <math.h>
#include <fcntl.h>
#include <unistd.h>
#include <sys/mman.h>
#include <sys/stat.h>
#include <sys/system_properties.h>
#include <pthread.h>
#include <android/log.h>
#include "color_table_identity.h"
#define LOG(...) __android_log_print(4,"TalkmanWindowsColor",__VA_ARGS__)
struct run {uint16_t end,reserved;int32_t matrix[9];};
_Static_assert(sizeof(struct run)==40,"RLE format ABI");
struct table {const uint32_t *rows;const struct run *runs;};
static struct table tables[3];
static pthread_once_t once[3]={PTHREAD_ONCE_INIT,PTHREAD_ONCE_INIT,PTHREAD_ONCE_INIT};
static unsigned reported[2];
static uint32_t fnv(const uint8_t *b,size_t n) {
 uint32_t h=2166136261u;for(size_t i=0;i<n;++i)h=(h^b[i])*16777619u;return h;
}
static void load_table(unsigned sensor) {
 const struct expected_color_table *e=expected_tables+sensor;
 int fd=open(e->path,O_RDONLY|O_CLOEXEC|O_NOFOLLOW);
 if(fd<0){LOG("Stock base-color table absent sensor=%u; retaining native CCM",sensor);return;}
 struct stat st;if(fstat(fd,&st)||st.st_size!=e->bytes){close(fd);LOG("Invalid color-table size sensor=%u",sensor);return;}
 const uint32_t *p=mmap(NULL,st.st_size,PROT_READ,MAP_PRIVATE,fd,0);close(fd);if(p==MAP_FAILED)return;
 if(p[0]!=0x324d434c||p[1]!=2||p[2]!=32||p[3]!=512||p[4]!=481||p[5]!=9||p[6]!=14||
    p[7]!=e->raw_fnv||p[8]!=e->dcc_fnv||p[9]!=e->pe_fnv||p[11]!=e->payload_fnv||p[12]!=e->sensor||
    p[10]!=e->runs||p[10]!=(e->bytes-64-482*4)/40||p[13]!=e->nvm_fnv||p[14]!=e->otp_fnv||p[15]!=e->schema||fnv((const uint8_t *)(p+16),st.st_size-64)!=p[11])goto invalid;
 const uint32_t *rows=p+16;const struct run *runs=(const struct run *)(rows+482);
 if(rows[0]!=0||rows[481]!=p[10])goto invalid;
 for(unsigned r=0;r<481;++r){
  if(rows[r]>=rows[r+1]||rows[r+1]>p[10])goto invalid;
  int previous=-1;
  for(unsigned n=rows[r];n<rows[r+1];++n){if(runs[n].end<=previous||runs[n].end>=481||runs[n].reserved)goto invalid;previous=runs[n].end;}
  if(previous!=480)goto invalid;
 }
 tables[sensor].rows=rows;tables[sensor].runs=runs;
 LOG("Original Windows base-color table verified slot=%u points=231361 Q14 losslessRLE nvm=%08x defaultAEC",sensor,e->nvm_fnv);return;
invalid:
 munmap((void *)p,st.st_size);LOG("Color-table identity/checksum failed sensor=%u; retaining native CCM",sensor);
}
static void load_rear(void){load_table(0);}static void load_front(void){load_table(1);}static void load_owner(void){load_table(2);}
typedef int (*original_fn)(void *,void *,void *);
__attribute__((visibility("default")))
int talkman_windows_color_awb(void *module,void *context,void *event,original_fn original) {
 char enabled[PROP_VALUE_MAX]={0};__system_property_get("persist.camera.talkman.wincolor",enabled);
 if(!module||!context||!event||enabled[0]!='1'||enabled[1])return original(module,context,event);
 const uint8_t *ctx=context,*chromatix=*(const uint8_t *const *)(ctx+0x1c);
 if(!chromatix)return original(module,context,event);
 uint32_t identity=fnv(chromatix+0x4080,0x104);unsigned sensor;
 if(identity==0x352a339e||identity==0x519d04c0)sensor=0;
 else if(identity==0xcb872a85||identity==0xa0973fbe)sensor=1;
 else return original(module,context,event);
 const uint8_t *awb=*(const uint8_t *const *)((const uint8_t *)event+0x14);
 const uint8_t *state=*(const uint8_t *const *)(ctx+0x312c);
 if(!awb||!state)return original(module,context,event);
 /* AWB+0x150 is the donor automatic CCM enable flag, NOT manual override.
  * These exact context fields are read by the stock manual_update/flash path.
  * Explicit transform (mode0) and non-OFF flash keep the unmodified consumer. */
 uint32_t correction,flash;memcpy(&correction,ctx+0x88,4);memcpy(&flash,state+0xcbc,4);
 char diagnostic[PROP_VALUE_MAX]={0};__system_property_get("persist.camera.talkman.windiag",diagnostic);
 int trace=diagnostic[0]=='1';
 if(trace)
  LOG("CCM gates sensor=%u fingerprint=%08x correction=%u flash=%u",sensor,identity,correction,flash);
 if(!correction||flash)return original(module,context,event);
 float gains[3];memcpy(gains,awb+8,sizeof(gains));
 for(unsigned i=0;i<3;++i)if(!isfinite(gains[i])||gains[i]<0.0625f||gains[i]>32.0f)return original(module,context,event);
 float rr=256.0f*gains[1]/gains[0],bb=256.0f*gains[1]/gains[2];
 if(rr<31.5f||rr>=512.5f||bb<31.5f||bb>=512.5f)return original(module,context,event);
 unsigned red=(unsigned)(rr+0.5f),blue=(unsigned)(bb+0.5f);
 unsigned profile=sensor;
 if(!sensor){char owner[PROP_VALUE_MAX]={0};__system_property_get("persist.camera.talkman.ownercolor",owner);
  if(owner[0]=='1'&&!owner[1]){pthread_once(&once[2],load_owner);if(tables[2].rows)profile=2;}}
 pthread_once(&once[profile],profile==2?load_owner:profile==1?load_front:load_rear);const struct table *t=tables+profile;
 if(!t->rows)return original(module,context,event);
 unsigned lo=t->rows[red-32],hi=t->rows[red-31];
 while(lo<hi){unsigned mid=lo+(hi-lo)/2;if(t->runs[mid].end<blue-32)lo=mid+1;else hi=mid;}
 const int32_t *matrix=t->runs[lo].matrix;
 /* The original consumer reads only event+0x14 and AWB through0x177.
  * Make private copies: other stats consumers must see their original data. */
 uint32_t copied_event[6],copied_awb[0x178/4];memcpy(copied_event,event,sizeof(copied_event));memcpy(copied_awb,awb,sizeof(copied_awb));
 copied_event[5]=(uintptr_t)copied_awb;copied_awb[0x150/4]=1;
 float native_matrix[9];for(unsigned i=0;i<9;++i)native_matrix[i]=(float)matrix[i]/16384.0f;
 memcpy((uint8_t *)copied_awb+0x154,native_matrix,sizeof(native_matrix));
 int status=original(module,context,copied_event);
 if(status){
  pthread_mutex_t *lock=(pthread_mutex_t *)((uint8_t *)context+0x10);
  pthread_mutex_lock(lock);*(uint32_t *)((uint8_t *)context+0x48)=1;pthread_mutex_unlock(lock);
  if(trace||__atomic_fetch_add(&reported[sensor],1,__ATOMIC_RELAXED)<8)
   LOG("Windows base CCM consumed sensor=%u profile=%u response=%u/%u nativeCCT=%u row0=%.5f/%.5f/%.5f",sensor,profile,red,blue,*(const uint32_t *)(awb+0x14),native_matrix[0],native_matrix[1],native_matrix[2]);
 }
 return status;
}
