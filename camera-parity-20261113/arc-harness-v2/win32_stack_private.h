/* Private Windows ARM __chkstk OS adaptation. Original algorithm bytes and
 * calibration stay unchanged. Microsoft ARM ABI: r4 words in, bytes out.
 * Query the ACTUAL current pthread stack; touch every page, never invent TEB
 * bounds or disable stack overflow checking. Unsupported/bad ranges abort.
 */
#ifndef TALKMAN_WIN32_STACK_PRIVATE_H
#define TALKMAN_WIN32_STACK_PRIVATE_H
static __attribute__((used,noinline)) uintptr_t win_probe_real_stack(uintptr_t words,uintptr_t caller_sp){
 pthread_attr_t attr;void *base=NULL;size_t size=0;
 if(words>UINTPTR_MAX/4||pthread_getattr_np(pthread_self(),&attr))_Exit(87);
 int err=pthread_attr_getstack(&attr,&base,&size);pthread_attr_destroy(&attr);
 uintptr_t low=(uintptr_t)base,bytes=words*4;
 if(err||size>UINTPTR_MAX-low||caller_sp<low||caller_sp>low+size||bytes>caller_sp-low)_Exit(88);
 uintptr_t target=caller_sp-bytes,at=caller_sp;volatile uint8_t touched=0;
 while(at-target>4096){at-=4096;touched^=*(volatile uint8_t *)at;}
 if(bytes)touched^=*(volatile uint8_t *)target;
 (void)touched;return bytes;
}
static __attribute__((used,naked)) void win_icaros_chkstk(void){
 __asm__ volatile("push {r0-r3,r12,lr}\nmov r0,r4\nadd r1,sp,#24\nbl win_probe_real_stack\nmov r4,r0\npop {r0-r3,r12,pc}\n");
}
static int win_bind_icaros_stack(uint8_t *image,size_t size){
 const size_t offset=0x36154;const uint8_t expected[8]={0xbd,0xeb,0x84,0x0c,0x1d,0xee,0x50,0x4f};
 if(size<offset+8||memcmp(image+offset,expected,8))return 1;
 const uint8_t jump[4]={0xdf,0xf8,0x00,0xf0};uint32_t target=(uint32_t)(uintptr_t)win_icaros_chkstk;
 memcpy(image+offset,jump,4);memcpy(image+offset+4,&target,4);return 0;
}
#endif
