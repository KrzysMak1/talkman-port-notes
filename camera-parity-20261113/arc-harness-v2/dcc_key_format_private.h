/* Private research adapter: observed ASCII %d DCC / %s ARC key formatting.
 * Not a general CRT. Unknown formats/capacity errors abort, never fake success.
 * No floating point, tuning value conversion or image processing occurs here. */
#ifndef PRIVATE_DCC_KEY_FORMAT_H
#define PRIVATE_DCC_KEY_FORMAT_H
#include <stdarg.h>
static inline int private_ascii_key_format(char *out,size_t capacity,const char *format,const uint32_t *args,int strings){
 if(!out||!format||!capacity||capacity>65536)_Exit(81);
 size_t n=0;
 for(size_t i=0;format[i];i++){
  unsigned c=(unsigned char)format[i];if(c<32||c>126)_Exit(82);
  if(c!='%'){if(n+1>=capacity)_Exit(83);out[n++]=(char)c;continue;}
  c=(unsigned char)format[++i];
  if(c=='%'){if(n+1>=capacity)_Exit(83);out[n++]='%';continue;}
  if(c=='s'&&strings&&args){
   const char *text=(const char *)(uintptr_t)*args++;if(!text)_Exit(84);
   for(size_t k=0;text[k];k++){
    unsigned value=(unsigned char)text[k];if(value<32||value>126)_Exit(82);
    if(n+1>=capacity)_Exit(83);out[n++]=(char)value;
   }
   continue;
  }
  if(c!='d'||!args){fprintf(stderr,"UNSUPPORTED_PRIVATE_FORMAT format=%.100s caller=%p\n",format,__builtin_return_address(0));_Exit(84);}
  int32_t v=(int32_t)*args++;uint32_t magnitude=(uint32_t)v;char digits[10];unsigned count=0;
  if(v<0){if(n+1>=capacity)_Exit(83);out[n++]='-';magnitude=0u-magnitude;}
  do{digits[count++]=(char)('0'+magnitude%10u);magnitude/=10u;}while(magnitude);
  while(count){if(n+1>=capacity)_Exit(83);out[n++]=digits[--count];}
 }
 out[n]=0;return(int)n;
}
static inline int private_dcc_key_format(char *out,size_t capacity,const char *format,const uint32_t *args){return private_ascii_key_format(out,capacity,format,args,0);}
static int private_arc_key_format(char *out,size_t capacity,const char *format,const uint32_t *args){return private_ascii_key_format(out,capacity,format,args,1);}
/* Observed Icaros100b7898 error-name formatter has no conversion operands.
 * Real bounded copy/length, rejects conversion formats; not general sprintf. */
static int private_error_name_format(char *out,size_t capacity,const char *format,...){return private_ascii_key_format(out,capacity,format,NULL,0);}
/* Only original Icaros101ae428/101ae450's observed ASCII timestamp calls, not a general
 * CRT/locale implementation. Reject other formats, capacities or values. */
static int private_dng_time_format(char *out,size_t capacity,size_t count,const char *format,...){
 if(out&&capacity==4&&count==4&&format&&!strcmp(format,"%03d")){
  va_list args;va_start(args,format);unsigned value=(unsigned)va_arg(args,int);va_end(args);
  if(value>999)_Exit(84);
  out[0]=(char)('0'+value/100);out[1]=(char)('0'+(value/10)%10);out[2]=(char)('0'+value%10);out[3]=0;return 3;
 }
 if(!out||capacity!=20||count!=20||!format||strcmp(format,"%04d:%02d:%02d %02d:%02d:%02d"))_Exit(84);
 unsigned values[6];va_list args;va_start(args,format);
 for(unsigned i=0;i<6;i++)values[i]=(unsigned)va_arg(args,int);va_end(args);
 if(!values[0]||values[0]>9999||!values[1]||values[1]>12||!values[2]||values[2]>31||values[3]>23||values[4]>59||values[5]>60)_Exit(84);
 const char separators[]={':',':',' ',':',':'};unsigned n=0;
 for(unsigned i=0;i<6;i++){
  unsigned width=i?2:4,divisor=i?10:1000;
  for(unsigned digit=0;digit<width;digit++){out[n++]=(char)('0'+(values[i]/divisor)%10);divisor/=10;}
  if(i<5)out[n++]=separators[i];
 }
 out[n]=0;return(int)n;
}
#endif
