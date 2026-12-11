/* Original ARC engine entrypoints. Private process, no HAL or device access.
 * Null config deliberately exercises original defaults, not invented metadata.
 * No successful initialization is claimed as actual image processing.
 */
#define PRIVATE_ICAROS_EMBEDDED
#define PRIVATE_FRONT_GUARD_PROBE 1
#include "test_icaros_math.c"
#include <signal.h>
typedef uintptr_t(*arc_f2)(uintptr_t,uintptr_t);
typedef uintptr_t(*arc_f7)(uintptr_t,uintptr_t,uintptr_t,uintptr_t,uintptr_t,uintptr_t,uintptr_t);
static uint8_t *arc_read_input(const char *path,size_t *size){
 FILE *f=fopen(path,"rb");if(!f||fseek(f,0,SEEK_END))return NULL;long n=ftell(f);if(n<=0||n>64*1024*1024||fseek(f,0,SEEK_SET))return NULL;
 uint8_t *p=malloc((size_t)n);if(!p||fread(p,1,(size_t)n,f)!=(size_t)n||fclose(f))return NULL;*size=(size_t)n;return p;
}
int main(int argc,char **argv){
 if(argc==2&&!strcmp(argv[1],"--allocator-overrun")){uint8_t *p=private_guarded_malloc(8);p[8]=0;private_guarded_free(p);return 85;}
 if(argc==2&&!strcmp(argv[1],"--allocator-duplicate")){void *p=private_guarded_malloc(8);private_guarded_free(p);private_guarded_free(p);return 85;}
 /* Optional actual completed Windows AWB result for this still: the original
  * kernel converter48efa4 builds the full TAWB (Icaros ctor1009f40c defaults
  * for fields it does not own) and the original writer101df5f0 puts the60
  * R.AWB.* tags into Image, as IcarosStashWriter::Write_Results3A_AWB. */
 const char *awb_path=NULL,*gamma_path=NULL;
 for(;;){
  if(argc>=3&&!strcmp(argv[argc-2],"--awb-file")){awb_path=argv[argc-1];argc-=2;continue;}
  if(argc>=3&&!strcmp(argv[argc-2],"--gamma-file")){gamma_path=argv[argc-1];argc-=2;continue;}
  break;
 }
 if(gamma_path&&!awb_path)return 116;
 int debug=argc>=4&&!strcmp(argv[argc-1],"--debug");int inputs=argc-debug;
 int real_raw=inputs==8&&!strcmp(argv[6],"--raw-file");
 if(inputs!=3&&inputs!=5&&inputs!=6&&!real_raw)return 64;
 alarm(debug?180:(real_raw?120:30));setvbuf(stdout,NULL,_IONBF,0);
 unsigned width=640,height=480,stride=1280,bits=10,bayer=1,exposure_us=0,iso=0,raw_offset=48,analog_q8=0,digital_q8=0;
 uint8_t *packet=NULL;size_t packet_size=0;uint64_t timestamp=0;
 if(real_raw){
  packet=arc_read_input(argv[7],&packet_size);if(!packet||packet_size<48)return 96;
  const uint32_t *h=(const uint32_t *)packet;
  if(h[1]!=2){fprintf(stderr,"REAL_RAW_REJECTED: actual component gain PROGRAM required; Android ISO is not Windows ISO\n");return 100;}
  width=h[2];height=h[3];stride=h[4];bits=h[5];bayer=h[6];exposure_us=h[7];iso=h[8];memcpy(&timestamp,packet+40,8);
  if(h[1]==2){if(packet_size<56)return 96;raw_offset=56;analog_q8=h[12];digital_q8=h[13];if(analog_q8<256||analog_q8>65535||digital_q8<256||digital_q8>65535)return 97;}
  if(h[0]!=0x5741524c||(h[1]!=1&&h[1]!=2)||width<512||height<512||width>8192||height>8192||width%2||height%2||
     stride<width*2||stride%2||bits<8||bits>16||bayer<1||bayer>4||!exposure_us||!iso||!timestamp||
     (uint64_t)stride*height!=h[9]||(uint64_t)h[9]+raw_offset!=packet_size)return 97;
  printf("REAL_RAW_INPUT dimensions=%ux%u stride_bytes=%u bits=%u bayer=%u exposure_us=%u iso=%u timestamp=%llu fnv=%08x\n",width,height,stride,bits,bayer,exposure_us,iso,(unsigned long long)timestamp,fnv(packet+raw_offset,packet_size-raw_offset));
 }
 struct rlimit limit={512u*1024*1024,512u*1024*1024};if(setrlimit(RLIMIT_AS,&limit))return 90;
 if(map_extra(argv[1],ICAROS_BASE,ICAROS_SIZE,ICAROS_FNV)||map_extra(argv[2],CRT_BASE,CRT_SIZE,CRT_FNV))return 65;
 for(unsigned i=0;i<sizeof(extra_imports)/sizeof(extra_imports[0]);i++)*(uintptr_t *)extra_imports[i].slot=resolve_extra(extra_imports+i);
 protect_extra(ICAROS_BASE,ICAROS_SIZE,icaros_sections,sizeof(icaros_sections)/sizeof(icaros_sections[0]));protect_extra(CRT_BASE,CRT_SIZE,crt_sections,sizeof(crt_sections)/sizeof(crt_sections[0]));
 if(debug){puts("PRIVATE_DEBUG_READY; no camera access");raise(SIGSTOP);}
 uint32_t words[]={0,1,1024,8192};
 for(unsigned i=0;i<4;i++){
  register uint32_t a __asm__("r0")=0x12345678,b __asm__("r1")=0xfedcba98,c __asm__("r2")=0x01020304,d __asm__("r3")=0xa5a5a5a5;
  register uint32_t count __asm__("r4")=words[i];
  __asm__ volatile("blx %[entry]":"+r"(a),"+r"(b),"+r"(c),"+r"(d),"+r"(count):[entry]"r"(0x10036155u):"lr","r12","cc","memory");
  if(a!=0x12345678||b!=0xfedcba98||c!=0x01020304||d!=0xa5a5a5a5||count!=words[i]*4)return 71;
 }
 puts("PRIVATE_STACK_PROBE register_preservation4 actual_stack_pages=true");
 const char *keypart="ImageOriginal";uint32_t keyargs[]={(uint32_t)(uintptr_t)keypart,0xffffffffu};char formatted[64];
 if(private_arc_key_format(formatted,sizeof(formatted),"Reference[%s].%d",keyargs)!=27||strcmp(formatted,"Reference[ImageOriginal].-1"))return 81;
#ifdef PRIVATE_ALIGNED_MEMORY
 size_t aligns[]={1,2,4,32,64,4096};size_t sizes[]={1,127,32768};
 for(unsigned i=0;i<6;i++)for(unsigned j=0;j<3;j++){
  uint8_t *p=private_aligned_malloc(sizes[j],aligns[i]);if(!p||(uintptr_t)p%aligns[i])return 82;
  p[0]=0x58;p[sizes[j]-1]=0xa5;if(p[sizes[j]-1]!=0xa5)return 83;private_guarded_free(p);
 }
 if(private_aligned_malloc(20,3)||private_aligned_malloc(20,0))return 84;
 puts("PRIVATE_ALIGNED_MEMORY actual_allocations18 invalid_alignments_rejected2");
#else
 return 82;
#endif
 struct timespec started,finished;clock_gettime(CLOCK_MONOTONIC,&started);
 uintptr_t engine=0,status=FN(f1,0x100b7964)((uintptr_t)&engine);
 printf("ORIGINAL_ARC_NEW status=%08x nonnull=%d\n",(unsigned)status,engine!=0);if(status||!engine)return 66;
 if(*(uintptr_t *)engine!=0x102d7a80u)return 67;
 status=FN(arc_f2,0x100b7c98)(engine,0);printf("ORIGINAL_ARC_INITIALIZE_DEFAULTS status=%08x\n",(unsigned)status);
 uintptr_t metadata=0,tuning=0;uint8_t *dcc=NULL,*nvm=NULL;uint16_t *raw=NULL;size_t dcc_size=0,nvm_size=0;
 if(!status&&inputs>=5){
  dcc=arc_read_input(argv[3],&dcc_size);nvm=arc_read_input(argv[4],&nvm_size);if(!dcc||!nvm)return 73;
  tuning=FN(f0,0x100bfca0)();if(!tuning)return 74;
  status=FN(f3,0x100c034c)(tuning,(uintptr_t)"CameraId",(uintptr_t)"private-original");if(status)return 75;
  /* The kernel producer tags original CDCC/NVM blobs10000/20000. Original
   * Icaros GetValue_BinaryBlob reads actual pointer/size; no placeholder bytes. */
  status=FN(f5,0x100c03ac)(tuning,(uintptr_t)"CDCC",(uintptr_t)dcc,dcc_size,0x10000);if(status)return 76;
  status=FN(f5,0x100c03ac)(tuning,(uintptr_t)"NVM",(uintptr_t)nvm,nvm_size,0x20000);if(status)return 77;
  status=FN(f3,0x100b7e0c)(engine,tuning,0);printf("ORIGINAL_ARC_LOAD_DCC_NVM status=%08x bytes=%u/%u\n",(unsigned)status,(unsigned)dcc_size,(unsigned)nvm_size);
  if(!status){
   metadata=FN(f0,0x100bb7e0)();uintptr_t image=0;if(!metadata||FN(f3,0x100bba90)(metadata,(uintptr_t)"Image",(uintptr_t)&image)||!image)return 78;
   /* Stride is bytes, as QC raw header420f4c computes width*5/4 for packed10.
    * The first128fixture was too small: original SIMD101c0da8 processes an
    * eight-pixel tail with pyramid width4. Use640x480; never patch that math. */
   const char *keys[]={"Width","Height","Stride","BitDepth","BayerOrder"};uint32_t values[]={width,height,stride,bits,bayer};
   for(unsigned i=0;i<5;i++)if(FN(f3,0x100bfe80)(image,(uintptr_t)keys[i],values[i]))return 79;
   if(FN(f3,0x100c034c)(image,(uintptr_t)"CameraId",(uintptr_t)"private-original"))return 80;
   if(real_raw){
    /* Main-pipe101829ae reads Image.R.AEC.ExposureTimeUs as uint32.
     * Its original ISO fallback10182b06 reads Public.AEC.IsoValue and does
     * the conversion itself. Do not invent analog/digital gains from ISO. */
    if(FN(f3,0x100bfe80)(image,(uintptr_t)"R.AEC.ExposureTimeUs",exposure_us))return 98;
    if(analog_q8){
     if(FN(f3,0x100bfe64)(image,(uintptr_t)"R.AEC.AnalogGain",analog_q8)||
        FN(f3,0x100bfe64)(image,(uintptr_t)"R.AEC.DigitalGainSensor",digital_q8))return 99;
     printf("REAL_METADATA geometry+CFA+exposure analogQ8=%u sensorDigitalQ8=%u source=steady-manual-sensor-PROGRAM sensor_applied_frame_proven=false ISP_gain_unbound=true\n",analog_q8,digital_q8);
    }else{
     uintptr_t public_values=0;
     if(FN(f3,0x100bba90)(metadata,(uintptr_t)"Public",(uintptr_t)&public_values)||!public_values||
        FN(f3,0x100bfe80)(public_values,(uintptr_t)"AEC.IsoValue",iso))return 99;
     puts("REAL_METADATA geometry+CFA+exposure ISO_original_fallback=true actual_gains_unbound=true ISO_domains_differ=true");
    }
    if(awb_path){
     /* Windows chain for the still's Results3A AWB (frame 452442..4524e2):
      * kernel CResults ctor48ea2c -> full-WB48efa4(original 113-byte result)
      * -> gamma48f41c(original byte curve) -> colour48fef8/490204 on the
      * same DCC+owner NVM, matrices copied to TAWB M(+624)/PM(+64c) exactly
      * like 45247c..4524e2 -> Icaros Write_Results3A_AWB101df5f0 into Image. */
     size_t awb_size=0;uint8_t *awb=arc_read_input(awb_path,&awb_size);
     if(!awb||awb_size!=132||((uint32_t *)awb)[3]!=113||awb[16+112]>1)return 110;
     if(!load_image("/vendor/etc/camera/windows-iq-mapped.bin"))return 111;
     uint8_t *results=private_guarded_calloc(1,0x1a80);if(!results)return 112;
     FN(f1,0x48ea2c)((uintptr_t)results);
     uint32_t colour_defaults[23];memcpy(colour_defaults,results+0x1974,sizeof(colour_defaults));
     FN(f3,0x48efa4)((uintptr_t)results,(uintptr_t)(awb+16),0);
     if(results[0x1970]!=awb[16+112])return 114;
     if(gamma_path){
      size_t gamma_size=0;uint8_t *gamma=arc_read_input(gamma_path,&gamma_size);if(!gamma||gamma_size!=256)return 117;
      uint32_t desc[4]={0,256,8,(uint32_t)(uintptr_t)gamma};
      FN(f3,0x48f41c)(0,(uintptr_t)desc,(uintptr_t)(results+8));
      if(*(uint16_t *)(results + 0x68 + 0x21e + 2*255)!=(uint16_t)(gamma[255]*257u))return 118;
      printf("REAL_METADATA_GAMMA source=original-gamma-byte-curve kernel48f41c last=%u\n",gamma[255]);free(gamma);
     }
     {
      uintptr_t wrapper=FN(f0,0x456c88)();if(!wrapper)return 119;
      uintptr_t parser=*(uint32_t *)(wrapper+4);
      if(FN(f4,0x49b348)(parser,(uintptr_t)dcc,dcc_size,0))return 120;
      uintptr_t iq=get_block(parser,6),af=get_block(parser,0x21);if(!iq)return 121;
      uintptr_t colour=FN(f5,0x482848)(iq,af,(uintptr_t)nvm,0,0);if(!colour)return 122;
      uintptr_t colour_core=FN(f3,0x48f844)(colour+4,0,0);if(!colour_core)return 123;
      /* Same 92-byte WB argument as the live ISP colour path (original_color_math.h). */
      uint32_t wbarg[23];memcpy(wbarg,colour_defaults,sizeof(wbarg));
      const unsigned to[]={0,4,8,12,16,20,24,28,32,36,44,48,52},from[]={24,56,60,64,44,48,52,0,4,8,76,80,72};
      for(unsigned k=0;k<13;++k)memcpy((uint8_t *)wbarg+to[k],awb+16+from[k],4);
      memcpy((uint8_t *)wbarg+72,awb+16+92,20);
      uint32_t ae[8]={0,digital_q8?digital_q8:256,analog_q8?analog_q8:256,0,0,0,0,0},mode[8]={0,2,0,0,0,0,0,0};
      FN(f5,0x48fef8)(colour_core,(uintptr_t)ae,0,(uintptr_t)wbarg,(uintptr_t)mode);
      uintptr_t out=FN(f1,0x490204)(colour_core);if(!out)return 124;
      memcpy(results+0x68c,(void *)(out+4),36);memcpy(results+0x6b4,(void *)(out+0x2c),36);
      const int32_t *m=(const int32_t *)(results+0x68c),*pm=(const int32_t *)(results+0x6b4);
      printf("REAL_METADATA_CCM M=%d,%d,%d/%d,%d,%d/%d,%d,%d PM=%d,%d,%d/%d,%d,%d/%d,%d,%d\n",m[0],m[1],m[2],m[3],m[4],m[5],m[6],m[7],m[8],pm[0],pm[1],pm[2],pm[3],pm[4],pm[5],pm[6],pm[7],pm[8]);
     }
     /* Icaros TAWB is plain data; the kernel object keeps vtable pointers at
      * +0/+620/+648/+6b4. Those four words keep the Icaros constructor value. */
     uint8_t *tawb=private_guarded_calloc(1,0xae0);if(!tawb)return 125;
     if(FN(f3,0x1009f40c)((uintptr_t)tawb,0,0))return 113;
     const unsigned vt[]={0,0x620,0x648,0x6b4};uint32_t keep[4];
     for(unsigned k=0;k<4;k++)keep[k]=*(uint32_t *)(tawb+vt[k]);
     /* Contrast LUTs (+6d8..+ad7) are not initialised by the kernel ctor43e978;
      * Windows fills them in its GBCE stage (not ported). Keep the Icaros
      * neutral defaults there instead of zero tables. */
     uint8_t contrast[0xad8-0x6d8];memcpy(contrast,tawb+0x6d8,sizeof(contrast));
     memcpy(tawb,results+0x68,0xae0);for(unsigned k=0;k<4;k++)*(uint32_t *)(tawb+vt[k])=keep[k];
     if(getenv("ARC_KERNEL_CONTRAST")==NULL)memcpy(tawb+0x6d8,contrast,sizeof(contrast));
     /* Diagnostic only (never set in production): ARC_TAWB_SET="off:value,..." 32-bit words. */
     {const char *o=getenv("ARC_TAWB_SET");while(o&&*o){char *e;unsigned long off=strtoul(o,&e,0);if(*e!=':')break;
       unsigned long val=strtoul(e+1,&e,0);if(off+4<=0xae0){*(uint32_t *)(tawb+off)=(uint32_t)val;printf("DIAG_TAWB_SET %#lx=%#lx\n",off,val);}o=*e==','?e+1:e;if(!*e)break;}}
     if(FN(arc_f2,0x101df5f0)(image,(uintptr_t)tawb))return 115;
     printf("REAL_METADATA_AWB profile=%u sequence=%u frame=%u CCT=%u fullGainsQ8=%u/%u/%u source=original-completed-AWB kernel48ea2c+48efa4 writer101df5f0\n",
      ((uint32_t *)awb)[0],((uint32_t *)awb)[1],((uint32_t *)awb)[2],*(uint32_t *)(awb+16+24),*(uint32_t *)(awb+16+44),*(uint32_t *)(awb+16+48),*(uint32_t *)(awb+16+52));
     private_guarded_free(tawb);private_guarded_free(results);free(awb);
    }
   }
  }
 }
 if(!status){
  status=FN(f3,0x100b7f4c)(engine,(uintptr_t)"Default",0);
  printf("ORIGINAL_ARC_HAS_DEFAULT_PIPE status=%08x\n",(unsigned)status);
  if(!status){
   uint8_t task[0xa70];memset(task,0xa5,sizeof(task));
   status=FN(f3,0x100b8084)(engine,(uintptr_t)task,0);
   printf("ORIGINAL_ARC_BEGIN_DEFAULT_TASK status=%08x\n",(unsigned)status);
   for(unsigned i=0xa60;i<sizeof(task);i++)if(task[i]!=0xa5)return 72;
   if(!status){
    if(metadata){
     /* Deliberate synthetic RAW16 math fixture, NOT a camera image or physical
      * sensor claim. Consumer100ba334..100ba48c proves format6 unpacked16 and
      * Image Width/Height/Stride/BitDepth/BayerOrder. Actual pixel work still
      * requires output verification; a successful feed is not that proof. */
     size_t raw_size=(size_t)stride*height;raw=private_aligned_malloc(raw_size,32);if(!raw)return 87;
     if(real_raw){memcpy(raw,packet+raw_offset,raw_size);free(packet);packet=NULL;}
     else for(unsigned y=0;y<height;y++)for(unsigned x=0;x<width;x++)raw[y*width+x]=(uint16_t)(128+x*512/width+((x*31+y*17)%29));
     status=FN(arc_f7,0x100b899c)(engine,(uintptr_t)task,(uintptr_t)raw,raw_size,6,metadata,1);
     printf("ORIGINAL_ARC_FEED_RAW16 status=%08x actual_camera_input=%s verified_output=false\n",(unsigned)status,real_raw?"true":"false");
     uint32_t count=*(uint32_t *)(task+12);printf("ORIGINAL_ARC_OUTPUT_COUNT %u\n",count);if(count>20)return 86;
     for(unsigned i=0;!status&&i<count;i++){
      const uint32_t *desc=(const uint32_t *)(task+0x10+i*0x84);
      printf("ORIGINAL_ARC_OUTPUT index=%u type=%u format=%u field8=%u width=%u height=%u bit_depth=%u field24=%u\n",i,desc[0],desc[1],desc[2],desc[3],desc[4],desc[5],desc[6]);
      uintptr_t data=0,result_metadata=0;status=FN(f5,0x100b9098)(engine,(uintptr_t)task,i,(uintptr_t)&data,(uintptr_t)&result_metadata);
      printf("ORIGINAL_ARC_RESERVE_OUTPUT index=%u status=%08x nonnull=%d\n",i,(unsigned)status,data!=0);
      if(!status){
       size_t bytes=FN(f1,0x100c488c)((uintptr_t)(desc+1));if(!data||!bytes||bytes>64u*1024*1024)return 88;
       printf("ORIGINAL_ARC_OUTPUT_BYTES index=%u bytes=%u fnv=%08x\n",i,(unsigned)bytes,fnv((void *)data,bytes));
       if((inputs==6||real_raw)&&i==0){FILE *f=fopen(argv[5],"wb");if(!f||fwrite((void *)data,1,bytes,f)!=bytes||fclose(f))return 89;}
       uintptr_t released=FN(f3,0x100b9390)(engine,(uintptr_t)task,i);printf("ORIGINAL_ARC_FREE_OUTPUT index=%u status=%08x\n",i,(unsigned)released);if(released)status=released;
      }
     }
    }
    uintptr_t ended=FN(arc_f2,0x100b972c)(engine,(uintptr_t)task);printf("ORIGINAL_ARC_END_TASK status=%08x\n",(unsigned)ended);if(!status)status=ended;
   }
  }
 }
 FN(f1,0x100a55dc)((uintptr_t)&engine);if(engine)return 68;
 if(raw)private_guarded_free(raw);
 if(metadata)FN(f1,0x100bb7f0)((uintptr_t)&metadata);if(tuning)FN(f1,0x100bfcb0)((uintptr_t)&tuning);free(dcc);free(nvm);free(packet);
 for(unsigned i=0;i<win_used;i++)if(!win_objects[i].closed)return 69;
 clock_gettime(CLOCK_MONOTONIC,&finished);struct rusage usage;if(getrusage(RUSAGE_SELF,&usage))return 91;
 printf("ORIGINAL_ARC_DELETE all_handles_closed=true handles=%u peak_heap_bytes=%u largest_allocation=%u remaining_heap_bytes=%u max_rss_KiB=%ld elapsed_ms=%lld verified_output=false\n",win_used,(unsigned)private_peak_bytes,(unsigned)private_largest_allocation,(unsigned)private_live_bytes,usage.ru_maxrss,(long long)(finished.tv_sec-started.tv_sec)*1000+(finished.tv_nsec-started.tv_nsec)/1000000);
 return status?70:0;
}
