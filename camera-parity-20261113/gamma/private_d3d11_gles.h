/* Direct3D 11.1 subset used by the original Icaros *_Gpu ARC pipes, executed
 * on the Lumia 950 GPU (Adreno 418) through EGL + OpenGL ES 3.2.
 * Shaders are the ORIGINAL Icaros DXBC, translated offline to GLSL ES 3.10
 * (icaros_shaders_gles.h); they are looked up by the SHA-256 of the bytecode
 * Icaros passes in, so nothing is substituted. All GL work runs on one GL
 * thread (D3D calls from any Icaros thread are forwarded synchronously).
 * Coordinate convention: vertex shaders flip y, so texture row 0 stays the
 * D3D top row in every pass, upload and read-back. TALKMAN_D3D11_TRACE=1 logs. */
#ifndef PRIVATE_D3D11_GLES_H
#define PRIVATE_D3D11_GLES_H

#include <dlfcn.h>
#include <time.h>
#include <pthread.h>
#include <stdint.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include "sha256_private.h"
#include "icaros_shaders_gles.h"

/* ---- minimal EGL/GLES declarations (loaded with dlopen) ---- */
typedef unsigned GLenum,GLuint,GLbitfield;typedef int GLint,GLsizei;typedef unsigned char GLboolean;typedef float GLfloat;typedef intptr_t GLintptr,GLsizeiptr;typedef char GLchar;
typedef void *EGLDisplay,*EGLConfig,*EGLContext,*EGLSurface;typedef int32_t EGLint;
#define GLF(X) \
 X(void,glGenTextures,(GLsizei,GLuint*)) X(void,glDeleteTextures,(GLsizei,const GLuint*)) X(void,glBindTexture,(GLenum,GLuint)) X(void,glTexStorage2D,(GLenum,GLsizei,GLenum,GLsizei,GLsizei)) \
 X(void,glTexSubImage2D,(GLenum,GLint,GLint,GLint,GLsizei,GLsizei,GLenum,GLenum,const void*)) X(void,glPixelStorei,(GLenum,GLint)) X(void,glActiveTexture,(GLenum)) \
 X(void,glGenBuffers,(GLsizei,GLuint*)) X(void,glDeleteBuffers,(GLsizei,const GLuint*)) X(void,glBindBuffer,(GLenum,GLuint)) X(void,glBufferData,(GLenum,GLsizeiptr,const void*,GLenum)) \
 X(void,glBufferSubData,(GLenum,GLintptr,GLsizeiptr,const void*)) X(void,glBindBufferBase,(GLenum,GLuint,GLuint)) \
 X(GLuint,glCreateShader,(GLenum)) X(void,glShaderSource,(GLuint,GLsizei,const GLchar*const*,const GLint*)) X(void,glCompileShader,(GLuint)) X(void,glGetShaderiv,(GLuint,GLenum,GLint*)) \
 X(void,glGetShaderInfoLog,(GLuint,GLsizei,GLsizei*,GLchar*)) X(GLuint,glCreateProgram,(void)) X(void,glAttachShader,(GLuint,GLuint)) X(void,glLinkProgram,(GLuint)) X(void,glGetProgramiv,(GLuint,GLenum,GLint*)) \
 X(void,glGetProgramInfoLog,(GLuint,GLsizei,GLsizei*,GLchar*)) X(void,glUseProgram,(GLuint)) X(GLint,glGetUniformLocation,(GLuint,const GLchar*)) X(void,glUniform1i,(GLint,GLint)) X(void,glDeleteShader,(GLuint)) \
 X(void,glDeleteProgram,(GLuint)) X(void,glGenFramebuffers,(GLsizei,GLuint*)) X(void,glBindFramebuffer,(GLenum,GLuint)) X(void,glFramebufferTexture2D,(GLenum,GLenum,GLenum,GLuint,GLint)) \
 X(GLenum,glCheckFramebufferStatus,(GLenum)) X(void,glDrawBuffers,(GLsizei,const GLenum*)) X(void,glReadBuffer,(GLenum)) X(void,glViewport,(GLint,GLint,GLsizei,GLsizei)) \
 X(void,glReadPixels,(GLint,GLint,GLsizei,GLsizei,GLenum,GLenum,void*)) X(void,glGenSamplers,(GLsizei,GLuint*)) X(void,glDeleteSamplers,(GLsizei,const GLuint*)) X(void,glBindSampler,(GLuint,GLuint)) \
 X(void,glSamplerParameteri,(GLuint,GLenum,GLint)) X(void,glGenVertexArrays,(GLsizei,GLuint*)) X(void,glBindVertexArray,(GLuint)) X(void,glEnableVertexAttribArray,(GLuint)) X(void,glDisableVertexAttribArray,(GLuint)) \
 X(void,glVertexAttribPointer,(GLuint,GLint,GLenum,GLboolean,GLsizei,const void*)) X(void,glDrawElementsBaseVertex,(GLenum,GLsizei,GLenum,const void*,GLint)) X(void,glDrawArrays,(GLenum,GLint,GLsizei)) \
 X(void,glDisable,(GLenum)) X(void,glClearBufferfv,(GLenum,GLint,const GLfloat*)) X(void,glCopyImageSubData,(GLuint,GLenum,GLint,GLint,GLint,GLint,GLuint,GLenum,GLint,GLint,GLint,GLint,GLsizei,GLsizei,GLsizei)) \
 X(GLenum,glGetError,(void)) X(void,glFinish,(void)) X(void,glFlush,(void)) X(void,glDispatchCompute,(GLuint,GLuint,GLuint)) X(void,glBindImageTexture,(GLuint,GLuint,GLint,GLboolean,GLint,GLenum,GLenum)) \
 X(void,glMemoryBarrier,(GLbitfield)) X(void,glTexParameteri,(GLenum,GLenum,GLint)) \
 X(void,glGetUniformIndices,(GLuint,GLsizei,const GLchar*const*,GLuint*)) X(void,glGetActiveUniformsiv,(GLuint,GLsizei,const GLuint*,GLenum,GLint*)) \
 X(void,glGetIntegerv,(GLenum,GLint*)) X(void*,glMapBufferRange,(GLenum,GLintptr,GLsizeiptr,GLbitfield)) X(GLboolean,glUnmapBuffer,(GLenum)) X(GLuint,glGetUniformBlockIndex,(GLuint,const GLchar*)) X(void,glGetActiveUniformBlockiv,(GLuint,GLuint,GLenum,GLint*))
#define GLDECL(r,n,a) static r (*p_##n)a;
GLF(GLDECL)
static EGLDisplay (*p_eglGetDisplay)(void*);static unsigned (*p_eglInitialize)(EGLDisplay,EGLint*,EGLint*);static unsigned (*p_eglChooseConfig)(EGLDisplay,const EGLint*,EGLConfig*,EGLint,EGLint*);
static EGLContext (*p_eglCreateContext)(EGLDisplay,EGLConfig,EGLContext,const EGLint*);static EGLSurface (*p_eglCreatePbufferSurface)(EGLDisplay,EGLConfig,const EGLint*);
static unsigned (*p_eglMakeCurrent)(EGLDisplay,EGLSurface,EGLSurface,EGLContext);static unsigned (*p_eglBindAPI)(unsigned);static void *(*p_eglGetProcAddress)(const char*);static EGLint (*p_eglGetError)(void);
#define GL_TEXTURE_2D 0x0DE1
#define GL_TEXTURE0 0x84C0
#define GL_ARRAY_BUFFER 0x8892
#define GL_ELEMENT_ARRAY_BUFFER 0x8893
#define GL_UNIFORM_BUFFER 0x8A11
#define GL_DYNAMIC_DRAW 0x88E8
#define GL_FRAGMENT_SHADER 0x8B30
#define GL_VERTEX_SHADER 0x8B31
#define GL_COMPUTE_SHADER 0x91B9
#define GL_COMPILE_STATUS 0x8B81
#define GL_LINK_STATUS 0x8B82
#define GL_FRAMEBUFFER 0x8D40
#define GL_READ_FRAMEBUFFER 0x8CA8
#define GL_DRAW_FRAMEBUFFER 0x8CA9
#define GL_COLOR_ATTACHMENT0 0x8CE0
#define GL_FRAMEBUFFER_COMPLETE 0x8CD5
#define GL_NONE 0
#define GL_RED 0x1903
#define GL_RG 0x8227
#define GL_RGBA 0x1908
#define GL_RED_INTEGER 0x8D94
#define GL_UNSIGNED_BYTE 0x1401
#define GL_UNSIGNED_SHORT 0x1403
#define GL_UNSIGNED_INT 0x1405
#define GL_FLOAT 0x1406
#define GL_HALF_FLOAT 0x140B
#define GL_R8 0x8229
#define GL_RG8 0x822B
#define GL_RGBA8 0x8058
#define GL_R16F 0x822D
#define GL_RG16F 0x822F
#define GL_RGBA16F 0x881A
#define GL_R32F 0x822E
#define GL_RG32F 0x8230
#define GL_RGBA32F 0x8814
#define GL_R16_EXT 0x822A
#define GL_RG16_EXT 0x822C
#define GL_RGBA16_EXT 0x805B
#define GL_UNPACK_ROW_LENGTH 0x0CF2
#define GL_UNPACK_ALIGNMENT 0x0CF5
#define GL_PACK_ROW_LENGTH 0x0D02
#define GL_PACK_ALIGNMENT 0x0D05
#define GL_TEXTURE_MIN_FILTER 0x2801
#define GL_TEXTURE_MAG_FILTER 0x2800
#define GL_TEXTURE_WRAP_S 0x2802
#define GL_TEXTURE_WRAP_T 0x2803
#define GL_NEAREST 0x2600
#define GL_LINEAR 0x2601
#define GL_CLAMP_TO_EDGE 0x812F
#define GL_REPEAT 0x2901
#define GL_MIRRORED_REPEAT 0x8370
#define GL_TRIANGLES 4
#define GL_TRIANGLE_STRIP 5
#define GL_BLEND 0x0BE2
#define GL_DEPTH_TEST 0x0B71
#define GL_CULL_FACE 0x0B44
#define GL_SCISSOR_TEST 0x0C11
#define GL_COLOR 0x1800
#define GL_WRITE_ONLY 0x88B9
#define GL_READ_WRITE 0x88BA
#define GL_ALL_BARRIER_BITS 0xFFFFFFFFu
#define GL_PIXEL_PACK_BUFFER 0x88EB
#define GL_STREAM_READ 0x88E1
#define GL_MAP_READ_BIT 0x1
#define GL_UNIFORM_OFFSET 0x8A3B
#define GL_UNIFORM_BLOCK_DATA_SIZE 0x8A40
#define GL_INVALID_INDEX 0xFFFFFFFFu
#define EGL_DEFAULT_DISPLAY ((void*)0)
#define EGL_NONE 0x3038
#define EGL_RENDERABLE_TYPE 0x3040
#define EGL_OPENGL_ES3_BIT 0x40
#define EGL_SURFACE_TYPE 0x3033
#define EGL_PBUFFER_BIT 0x1
#define EGL_WIDTH 0x3057
#define EGL_HEIGHT 0x3056
#define EGL_CONTEXT_MAJOR_VERSION 0x3098
#define EGL_CONTEXT_MINOR_VERSION 0x30FB
#define EGL_OPENGL_ES_API 0x30A0

static int d3g_trace;
#define D3G_LOG(...) do{if(d3g_trace)fprintf(stderr,"D3D11_GLES " __VA_ARGS__);}while(0)
#define D3G_FAIL(...) do{fprintf(stderr,"D3D11_GLES_ERROR " __VA_ARGS__);}while(0)

/* ---- DXGI formats used by Icaros ---- */
struct d3g_format{uint32_t dxgi;GLenum internal,format,type;uint32_t bytes,channels;};
static const struct d3g_format d3g_formats[]={
 {2,GL_RGBA32F,GL_RGBA,GL_FLOAT,16,4},{10,GL_RGBA16F,GL_RGBA,GL_HALF_FLOAT,8,4},{11,GL_RGBA16_EXT,GL_RGBA,GL_UNSIGNED_SHORT,8,4},
 {16,GL_RG32F,GL_RG,GL_FLOAT,8,2},{28,GL_RGBA8,GL_RGBA,GL_UNSIGNED_BYTE,4,4},{34,GL_RG16F,GL_RG,GL_HALF_FLOAT,4,2},{35,GL_RG16_EXT,GL_RG,GL_UNSIGNED_SHORT,4,2},
 {41,GL_R32F,GL_RED,GL_FLOAT,4,1},{49,GL_RG8,GL_RG,GL_UNSIGNED_BYTE,2,2},{54,GL_R16F,GL_RED,GL_HALF_FLOAT,2,1},{56,GL_R16_EXT,GL_RED,GL_UNSIGNED_SHORT,2,1},
 {61,GL_R8,GL_RED,GL_UNSIGNED_BYTE,1,1}};
static const struct d3g_format *d3g_fmt(uint32_t dxgi){for(unsigned i=0;i<sizeof d3g_formats/sizeof d3g_formats[0];i++)if(d3g_formats[i].dxgi==dxgi)return d3g_formats+i;return NULL;}
#define DXGI_NV12 103u

/* ---- objects ---- */
enum{G_BUF=1,G_TEX,G_SRV,G_RTV,G_UAV,G_VS,G_PS,G_CS,G_SMP,G_LAYOUT,G_STATE};
struct g_elem{char semantic[32];uint32_t index,format,slot,offset;};
struct gobj{uintptr_t *vtbl;int kind;uint32_t refs,id;
 /* resources */ uint32_t desc[11];GLuint name[2];uint32_t width,height,format,usage,bind;uint8_t *cpu;size_t cpu_bytes;uint32_t pitch;
 /* views */ struct gobj *res;uint32_t view_format;int plane;
 /* shaders */ const struct icaros_shader *shader;GLuint gl;
 /* layout */ struct g_elem elem[8];uint32_t nelem;
 /* staging async read-back */ GLuint pbo;int pending;uint32_t pending_fmt[2],pending_w[2],pending_h[2],pending_native[2];size_t pending_off[2];};
static uintptr_t g_res_vtbl[16],g_view_vtbl[16],g_misc_vtbl[16];
static uint32_t g_next_id;
static struct d3d_object g_device,g_context;
static uintptr_t g_device_vtbl[50],g_context_vtbl[134];

/* ---- GL thread ---- */
typedef uintptr_t (*g_fn8)(uintptr_t,uintptr_t,uintptr_t,uintptr_t,uintptr_t,uintptr_t,uintptr_t,uintptr_t);
static pthread_mutex_t g_call_lock=PTHREAD_MUTEX_INITIALIZER,g_rpc_lock=PTHREAD_MUTEX_INITIALIZER;static pthread_cond_t g_rpc_cond=PTHREAD_COND_INITIALIZER;
static g_fn8 g_rpc_fn;static uintptr_t g_rpc_arg[8],g_rpc_ret;static int g_rpc_state,g_ready;static pthread_t g_thread;
static EGLDisplay g_display;
static int g_load_gl(void){
 void *egl=dlopen("libEGL.so",RTLD_NOW|RTLD_LOCAL),*gles=dlopen("libGLESv3.so",RTLD_NOW|RTLD_LOCAL);if(!egl||!gles){D3G_FAIL("dlopen EGL/GLES failed\n");return 1;}
#define EGLS(n) if(!(*(void**)&p_##n=dlsym(egl,#n)))return 2;
 EGLS(eglGetDisplay)EGLS(eglInitialize)EGLS(eglChooseConfig)EGLS(eglCreateContext)EGLS(eglCreatePbufferSurface)EGLS(eglMakeCurrent)EGLS(eglBindAPI)EGLS(eglGetProcAddress)EGLS(eglGetError)
#define GLLOAD(r,n,a) if(!(*(void**)&p_##n=dlsym(gles,#n))&&!(*(void**)&p_##n=p_eglGetProcAddress(#n))){D3G_FAIL("missing %s\n",#n);return 3;}
 GLF(GLLOAD)
 return 0;
}
/* TALKMAN_D3D11_TRACE=3: GL-thread time per D3D entry point */
static struct{uintptr_t fn;double ms;unsigned calls;}g_prof[64];static unsigned g_nprof,g_prof_calls;
static void g_profile(uintptr_t fn,double ms){unsigned i;for(i=0;i<g_nprof&&g_prof[i].fn!=fn;i++){}if(i==g_nprof&&g_nprof<64)g_prof[g_nprof++].fn=fn;if(i<64){g_prof[i].ms+=ms;g_prof[i].calls++;}
 if(++g_prof_calls%2000==0){Dl_info d;for(unsigned k=0;k<g_nprof;k++)if(g_prof[k].ms>20){memset(&d,0,sizeof d);dladdr((void*)g_prof[k].fn,&d);
  fprintf(stderr,"D3D11_GLES_PROFILE %s %p calls=%u ms=%.0f\n",d.dli_sname?d.dli_sname:"?",(void*)g_prof[k].fn,g_prof[k].calls,g_prof[k].ms);}}}
static void *g_thread_main(void *arg){
 (void)arg;int ok=!g_load_gl();
 if(ok){
  g_display=p_eglGetDisplay(EGL_DEFAULT_DISPLAY);EGLint maj,min,n=0;EGLConfig cfg;
  const EGLint ca[]={EGL_RENDERABLE_TYPE,EGL_OPENGL_ES3_BIT,EGL_SURFACE_TYPE,EGL_PBUFFER_BIT,EGL_NONE},sa[]={EGL_WIDTH,16,EGL_HEIGHT,16,EGL_NONE},
   xa[]={EGL_CONTEXT_MAJOR_VERSION,3,EGL_CONTEXT_MINOR_VERSION,2,EGL_NONE};
  ok=g_display&&p_eglInitialize(g_display,&maj,&min)&&p_eglBindAPI(EGL_OPENGL_ES_API)&&p_eglChooseConfig(g_display,ca,&cfg,1,&n)&&n==1;
  EGLContext ctx=ok?p_eglCreateContext(g_display,cfg,NULL,xa):NULL;EGLSurface surf=ctx?p_eglCreatePbufferSurface(g_display,cfg,sa):NULL;
  ok=ctx&&surf&&p_eglMakeCurrent(g_display,surf,surf,ctx);
  if(!ok)D3G_FAIL("EGL init failed err=%#x\n",p_eglGetError?p_eglGetError():0);
  else{p_glDisable(GL_BLEND);p_glDisable(GL_DEPTH_TEST);p_glDisable(GL_CULL_FACE);p_glDisable(GL_SCISSOR_TEST);D3G_LOG("EGL ES %d.%d ready\n",maj,min);}
 }
 pthread_mutex_lock(&g_rpc_lock);g_ready=ok?1:-1;pthread_cond_broadcast(&g_rpc_cond);
 for(;;){
  while(g_rpc_state!=1)pthread_cond_wait(&g_rpc_cond,&g_rpc_lock);
  g_fn8 fn=g_rpc_fn;uintptr_t a[8];memcpy(a,g_rpc_arg,sizeof a);pthread_mutex_unlock(&g_rpc_lock);
  struct timespec t0,t1;if(d3g_trace>2)clock_gettime(CLOCK_MONOTONIC,&t0);
  uintptr_t r=fn(a[0],a[1],a[2],a[3],a[4],a[5],a[6],a[7]);
  if(d3g_trace>2){clock_gettime(CLOCK_MONOTONIC,&t1);g_profile((uintptr_t)fn,(t1.tv_sec-t0.tv_sec)*1e3+(t1.tv_nsec-t0.tv_nsec)/1e6);}
  pthread_mutex_lock(&g_rpc_lock);g_rpc_ret=r;g_rpc_state=2;pthread_cond_broadcast(&g_rpc_cond);
 }
 return NULL;
}
static int g_start(void){
 pthread_mutex_lock(&g_rpc_lock);
 if(!g_ready){pthread_attr_t a;pthread_attr_init(&a);pthread_attr_setstacksize(&a,1u<<20);pthread_attr_setdetachstate(&a,PTHREAD_CREATE_DETACHED);
  if(pthread_create(&g_thread,&a,g_thread_main,NULL))g_ready=-1;pthread_attr_destroy(&a);
  while(!g_ready)pthread_cond_wait(&g_rpc_cond,&g_rpc_lock);}
 int r=g_ready;pthread_mutex_unlock(&g_rpc_lock);return r==1?0:1;
}
static uintptr_t g_call(g_fn8 fn,uintptr_t a0,uintptr_t a1,uintptr_t a2,uintptr_t a3,uintptr_t a4,uintptr_t a5,uintptr_t a6,uintptr_t a7){
 if(pthread_equal(pthread_self(),g_thread))return fn(a0,a1,a2,a3,a4,a5,a6,a7);
 pthread_mutex_lock(&g_call_lock);pthread_mutex_lock(&g_rpc_lock);
 g_rpc_fn=fn;g_rpc_arg[0]=a0;g_rpc_arg[1]=a1;g_rpc_arg[2]=a2;g_rpc_arg[3]=a3;g_rpc_arg[4]=a4;g_rpc_arg[5]=a5;g_rpc_arg[6]=a6;g_rpc_arg[7]=a7;
 struct timespec w0,w1;if(d3g_trace>2)clock_gettime(CLOCK_MONOTONIC,&w0);
 g_rpc_state=1;pthread_cond_broadcast(&g_rpc_cond);while(g_rpc_state!=2)pthread_cond_wait(&g_rpc_cond,&g_rpc_lock);
 if(d3g_trace>2){static double wait;static unsigned n;clock_gettime(CLOCK_MONOTONIC,&w1);wait+=(w1.tv_sec-w0.tv_sec)*1e3+(w1.tv_nsec-w0.tv_nsec)/1e6;if(++n%2000==0)fprintf(stderr,"D3D11_GLES_CALLER_WAIT calls=%u ms=%.0f\n",n,wait);}
 uintptr_t r=g_rpc_ret;g_rpc_state=0;pthread_mutex_unlock(&g_rpc_lock);pthread_mutex_unlock(&g_call_lock);return r;
}
#define GT(fn) static uintptr_t gt_##fn(uintptr_t a0,uintptr_t a1,uintptr_t a2,uintptr_t a3,uintptr_t a4,uintptr_t a5,uintptr_t a6,uintptr_t a7){return g_call((g_fn8)(uintptr_t)fn,a0,a1,a2,a3,a4,a5,a6,a7);}

/* ---- generic COM object methods ---- */
static struct gobj *g_new(int kind,uintptr_t *vtbl){struct gobj *o=calloc(1,sizeof *o);if(!o)abort();o->vtbl=vtbl;o->kind=kind;o->refs=1;o->id=++g_next_id;return o;}
static uint32_t g_obj_qi(struct gobj *o,const uint8_t *iid,void **out){(void)iid;if(out){*out=o;o->refs++;}return 0;}
static uint32_t g_obj_addref(struct gobj *o){return ++o->refs;}
static void g_destroy(struct gobj *o){
 switch(o->kind){
  case G_BUF:if(o->name[0])p_glDeleteBuffers(1,o->name);break;
  case G_TEX:if(o->name[0])p_glDeleteTextures(o->name[1]?2:1,o->name);break;
  case G_SRV:case G_RTV:case G_UAV:break;
  case G_VS:case G_PS:case G_CS:if(o->gl)p_glDeleteShader(o->gl);break;
  case G_SMP:if(o->gl)p_glDeleteSamplers(1,&o->gl);break;
 }
 free(o->cpu);free(o);
}
static uint32_t g_obj_release_gl(struct gobj *o){uint32_t n=--o->refs;if(!n){struct gobj *res=o->res;g_destroy(o);if(res&&!--res->refs)g_destroy(res);}return n;}
GT(g_obj_release_gl)
static void g_obj_getdevice(struct gobj *o,struct d3d_object **out){(void)o;if(out)*out=&g_device;}
static uint32_t g_obj_notimpl(void){return 0x80004001u;}
static uint32_t g_res_gettype(struct gobj *o,uint32_t *t){if(t)*t=o->kind==G_BUF?1:3;return 0;}
static uint32_t g_res_noop(void){return 0;}
static void g_res_getdesc(struct gobj *o,void *out){if(out)memcpy(out,o->desc,o->kind==G_BUF?24:44);}
static void g_view_getresource(struct gobj *o,struct gobj **out){if(out){*out=o->res;o->res->refs++;}}
static void g_view_getdesc(struct gobj *o,void *out){if(out){uint32_t d[5]={o->view_format,4,0,o->kind==G_SRV?1u:0u,0};memcpy(out,d,sizeof d);}}
static void g_misc_getdesc(struct gobj *o,void *out){if(out)memcpy(out,o->desc,sizeof o->desc);}

/* ---- device ---- */
static uint32_t g_create_buffer(struct d3d_object *d,const uint32_t *desc,const uintptr_t *init,struct gobj **out){(void)d;
 struct gobj *o=g_new(G_BUF,g_res_vtbl);memcpy(o->desc,desc,24);o->usage=desc[1];o->bind=desc[2];o->cpu_bytes=desc[0];o->cpu=calloc(1,o->cpu_bytes+16);
 if(!o->cpu)abort();if(init&&init[0])memcpy(o->cpu,(void*)init[0],o->cpu_bytes);
 p_glGenBuffers(1,o->name);GLenum target=(o->bind&2)?GL_ELEMENT_ARRAY_BUFFER:(o->bind&4)?GL_UNIFORM_BUFFER:GL_ARRAY_BUFFER;
 p_glBindBuffer(target,o->name[0]);p_glBufferData(target,(GLsizeiptr)o->cpu_bytes,o->cpu,GL_DYNAMIC_DRAW);p_glBindBuffer(target,0);
 D3G_LOG("CreateBuffer #%u %u bytes bind=%#x usage=%u\n",o->id,desc[0],o->bind,o->usage);if(out)*out=o;return 0;}
static int g_tex_storage(struct gobj *o){
 if(o->format==DXGI_NV12){p_glGenTextures(2,o->name);
  p_glBindTexture(GL_TEXTURE_2D,o->name[0]);p_glTexStorage2D(GL_TEXTURE_2D,1,GL_R8,o->width,o->height);
  p_glBindTexture(GL_TEXTURE_2D,o->name[1]);p_glTexStorage2D(GL_TEXTURE_2D,1,GL_RG8,o->width/2,o->height/2);p_glBindTexture(GL_TEXTURE_2D,0);return 0;}
 const struct d3g_format *f=d3g_fmt(o->format);if(!f)return 1;
 p_glGenTextures(1,o->name);p_glBindTexture(GL_TEXTURE_2D,o->name[0]);p_glTexStorage2D(GL_TEXTURE_2D,1,f->internal,o->width,o->height);
 p_glTexParameteri(GL_TEXTURE_2D,GL_TEXTURE_MIN_FILTER,GL_NEAREST);p_glTexParameteri(GL_TEXTURE_2D,GL_TEXTURE_MAG_FILTER,GL_NEAREST);p_glBindTexture(GL_TEXTURE_2D,0);return 0;
}
static uint32_t g_cpu_layout(struct gobj *o){
 if(o->format==DXGI_NV12){o->pitch=o->width;o->cpu_bytes=(size_t)o->pitch*o->height*3/2;return 0;}
 const struct d3g_format *f=d3g_fmt(o->format);if(!f)return 1;o->pitch=o->width*f->bytes;o->cpu_bytes=(size_t)o->pitch*o->height;return 0;}
static void g_upload(struct gobj *o,const uint8_t *src,uint32_t pitch,uint32_t x,uint32_t y,uint32_t w,uint32_t h){
 const struct d3g_format *f=d3g_fmt(o->format);if(!f||!o->name[0])return;
 p_glBindTexture(GL_TEXTURE_2D,o->name[0]);p_glPixelStorei(GL_UNPACK_ALIGNMENT,1);p_glPixelStorei(GL_UNPACK_ROW_LENGTH,(GLint)(pitch/f->bytes));
 p_glTexSubImage2D(GL_TEXTURE_2D,0,x,y,w,h,f->format,f->type,src);p_glPixelStorei(GL_UNPACK_ROW_LENGTH,0);p_glBindTexture(GL_TEXTURE_2D,0);}
static uint32_t g_create_tex2d(struct d3d_object *d,const uint32_t *desc,const uintptr_t *init,struct gobj **out){(void)d;
 struct gobj *o=g_new(G_TEX,g_res_vtbl);memcpy(o->desc,desc,44);o->width=desc[0];o->height=desc[1];o->format=desc[4];o->usage=desc[7];o->bind=desc[8];
 if(desc[2]>1||desc[3]>1||desc[5]>1||g_cpu_layout(o)){D3G_FAIL("unsupported texture %ux%u mips=%u arr=%u fmt=%u samples=%u\n",desc[0],desc[1],desc[2],desc[3],desc[4],desc[5]);free(o);return 0x80070057u;}
 if(o->usage==2||o->usage==3){o->cpu=calloc(1,o->cpu_bytes+64);if(!o->cpu)abort();}
 if(o->usage!=3&&g_tex_storage(o)){D3G_FAIL("texture format %u\n",o->format);free(o->cpu);free(o);return 0x80070057u;}
 if(init&&init[0]){if(o->cpu)for(uint32_t r=0;r<o->height;r++)memcpy(o->cpu+(size_t)r*o->pitch,(uint8_t*)init[0]+(size_t)r*init[1],o->pitch);
  if(o->usage!=3)g_upload(o,(const uint8_t*)init[0],(uint32_t)init[1],0,0,o->width,o->height);}
 D3G_LOG("CreateTexture2D #%u %ux%u fmt=%u usage=%u bind=%#x\n",o->id,o->width,o->height,o->format,o->usage,o->bind);if(out)*out=o;return 0;}
static uint32_t g_create_view(int kind,struct gobj *res,const uint32_t *desc,struct gobj **out){
 struct gobj *o=g_new(kind,g_view_vtbl);o->res=res;res->refs++;o->view_format=desc?desc[0]:res->format;
 o->plane=res->format==DXGI_NV12&&o->view_format==49?1:0;
 if(desc&&desc[1]!=4){D3G_FAIL("view dimension %u\n",desc[1]);}
 D3G_LOG("Create%s #%u of #%u fmt=%u plane=%d\n",kind==G_SRV?"SRV":kind==G_RTV?"RTV":"UAV",o->id,res->id,o->view_format,o->plane);if(out)*out=o;return 0;}
static uint32_t g_create_srv(struct d3d_object *d,struct gobj *r,const uint32_t *desc,struct gobj **o){(void)d;return g_create_view(G_SRV,r,desc,o);}
static uint32_t g_create_rtv(struct d3d_object *d,struct gobj *r,const uint32_t *desc,struct gobj **o){(void)d;return g_create_view(G_RTV,r,desc,o);}
static uint32_t g_create_uav(struct d3d_object *d,struct gobj *r,const uint32_t *desc,struct gobj **o){(void)d;return g_create_view(G_UAV,r,desc,o);}
static GLuint g_compile(GLenum type,const char *src,const char *sha){
 GLuint s=p_glCreateShader(type);p_glShaderSource(s,1,&src,NULL);p_glCompileShader(s);GLint ok=0;p_glGetShaderiv(s,GL_COMPILE_STATUS,&ok);
 if(!ok){char log[2048]={0};p_glGetShaderInfoLog(s,sizeof log-1,NULL,log);D3G_FAIL("compile %s: %s\n",sha,log);p_glDeleteShader(s);return 0;}return s;}
static uint32_t g_create_shader(int kind,const void *code,size_t len,struct gobj **out){
 uint8_t h[32];char sha[17];private_sha256(code,len,h);for(int i=0;i<8;i++)snprintf(sha+2*i,3,"%02x",h[i]);
 const struct icaros_shader *s=NULL;for(unsigned i=0;i<sizeof icaros_shaders/sizeof icaros_shaders[0];i++)if(!strcmp(icaros_shaders[i].sha,sha))s=icaros_shaders+i;
 if(!s){D3G_FAIL("no translation for shader %s (%u bytes)\n",sha,(unsigned)len);return 0x80004005u;}
 GLuint gl=g_compile(kind==G_VS?GL_VERTEX_SHADER:kind==G_PS?GL_FRAGMENT_SHADER:GL_COMPUTE_SHADER,s->glsl,sha);if(!gl)return 0x80004005u;
 struct gobj *o=g_new(kind,g_misc_vtbl);o->shader=s;o->gl=gl;D3G_LOG("CreateShader #%u %s\n",o->id,sha);if(out)*out=o;return 0;}
static uint32_t g_create_vs(struct d3d_object *d,const void *c,size_t n,uintptr_t l,struct gobj **o){(void)d;(void)l;return g_create_shader(G_VS,c,n,o);}
static uint32_t g_create_ps(struct d3d_object *d,const void *c,size_t n,uintptr_t l,struct gobj **o){(void)d;(void)l;return g_create_shader(G_PS,c,n,o);}
static uint32_t g_create_cs(struct d3d_object *d,const void *c,size_t n,uintptr_t l,struct gobj **o){(void)d;(void)l;return g_create_shader(G_CS,c,n,o);}
static GLint g_address(uint32_t a){return a==1?GL_REPEAT:a==2?GL_MIRRORED_REPEAT:GL_CLAMP_TO_EDGE;}
static uint32_t g_create_sampler(struct d3d_object *d,const uint32_t *desc,struct gobj **out){(void)d;
 struct gobj *o=g_new(G_SMP,g_misc_vtbl);memcpy(o->desc,desc,44);p_glGenSamplers(1,&o->gl);
 uint32_t f=desc[0];GLint mag=(f&0x4)?GL_LINEAR:GL_NEAREST,min=(f&0x10)?GL_LINEAR:GL_NEAREST;
 if(f&~0x15u||desc[1]>3||desc[2]>3)D3G_FAIL("sampler filter %#x address %u/%u approximated\n",f,desc[1],desc[2]);
 p_glSamplerParameteri(o->gl,GL_TEXTURE_MIN_FILTER,min);p_glSamplerParameteri(o->gl,GL_TEXTURE_MAG_FILTER,mag);
 p_glSamplerParameteri(o->gl,GL_TEXTURE_WRAP_S,g_address(desc[1]));p_glSamplerParameteri(o->gl,GL_TEXTURE_WRAP_T,g_address(desc[2]));
 if(out)*out=o;return 0;}
static uint32_t g_create_state(const uint32_t *desc,unsigned words,struct gobj **out){struct gobj *o=g_new(G_STATE,g_misc_vtbl);if(desc)memcpy(o->desc,desc,4*(words>11?11:words));if(out)*out=o;return 0;}
static uint32_t g_create_blend(struct d3d_object *d,const uint32_t *desc,struct gobj **o){(void)d;if(desc&&(desc[2]))D3G_FAIL("blend enable requested, not implemented\n");return g_create_state(desc,11,o);}
static uint32_t g_create_rast(struct d3d_object *d,const uint32_t *desc,struct gobj **o){(void)d;return g_create_state(desc,10,o);}
static uint32_t g_create_layout(struct d3d_object *d,const uint32_t *descs,uint32_t n,const void *c,size_t len,struct gobj **out){(void)d;(void)c;(void)len;
 struct gobj *o=g_new(G_LAYOUT,g_misc_vtbl);if(n>8)n=8;o->nelem=n;
 for(uint32_t i=0;i<n;i++){const uint32_t *e=descs+7*i;snprintf(o->elem[i].semantic,32,"%s",(const char*)(uintptr_t)e[0]);o->elem[i].index=e[1];o->elem[i].format=e[2];o->elem[i].slot=e[3];o->elem[i].offset=e[4];
  if(e[5])D3G_FAIL("instanced input element\n");}
 if(out)*out=o;return 0;}
static void g_get_context(struct d3d_object *d,struct d3d_object **out){(void)d;if(out)*out=&g_context;}
static uint32_t g_feature_level(struct d3d_object *d){(void)d;return 0xb100;}
static uint32_t g_check_format(struct d3d_object *d,uint32_t f,uint32_t *out){(void)d;if(out)*out=(f==DXGI_NV12||d3g_fmt(f))?0xffffffffu:0;return 0;}
static uint32_t g_dev_qi(struct d3d_object *self,const uint8_t *iid,void **out){(void)iid;if(out)*out=self;return 0;}
static uint32_t g_dev_ref(struct d3d_object *self){(void)self;return 2;}
GT(g_create_buffer)GT(g_create_tex2d)GT(g_create_srv)GT(g_create_rtv)GT(g_create_uav)GT(g_create_vs)GT(g_create_ps)GT(g_create_cs)GT(g_create_sampler)GT(g_create_blend)GT(g_create_rast)GT(g_create_layout)

/* ---- context state ---- */
#define G_SLOTS 16
struct g_stage{struct gobj *shader,*srv[G_SLOTS],*smp[G_SLOTS],*cb[G_SLOTS],*uav[8];};
static struct{struct g_stage vs,ps,cs;struct gobj *rtv[8];uint32_t nrtv;GLint vp[4];struct gobj *layout,*vb[8],*ib;uint32_t stride[8],vboff[8],ibfmt,iboff,topology;
 GLuint fbo,read_fbo,vao;}gs;
struct g_program{GLuint vs,ps,program;GLint loc[32];};static struct g_program g_programs[64];static unsigned g_nprograms;
static void g_set_list(struct gobj **dst,uint32_t start,uint32_t n,struct gobj *const *src){for(uint32_t i=0;i<n&&start+i<G_SLOTS;i++)dst[start+i]=src?src[i]:NULL;}
#define G_LIST(name,stage,field) static void g_##name(struct d3d_object *c,uint32_t s,uint32_t n,struct gobj *const *v){(void)c;g_set_list(gs.stage.field,s,n,v);}
G_LIST(vs_cb,vs,cb)G_LIST(ps_srv,ps,srv)G_LIST(ps_smp,ps,smp)G_LIST(ps_cb,ps,cb)G_LIST(vs_srv,vs,srv)G_LIST(vs_smp,vs,smp)G_LIST(cs_srv,cs,srv)G_LIST(cs_smp,cs,smp)G_LIST(cs_cb,cs,cb)
static void g_cs_uav(struct d3d_object *c,uint32_t s,uint32_t n,struct gobj *const *v,const uint32_t *counts){(void)c;(void)counts;for(uint32_t i=0;i<n&&s+i<8;i++)gs.cs.uav[s+i]=v?v[i]:NULL;}
static void g_vs(struct d3d_object *c,struct gobj *s){(void)c;gs.vs.shader=s;}
static void g_ps(struct d3d_object *c,struct gobj *s){(void)c;gs.ps.shader=s;}
static void g_cs(struct d3d_object *c,struct gobj *s){(void)c;gs.cs.shader=s;}
static void g_om(struct d3d_object *c,uint32_t n,struct gobj *const *v,struct gobj *ds){(void)c;(void)ds;gs.nrtv=n>8?8:n;for(uint32_t i=0;i<8;i++)gs.rtv[i]=i<gs.nrtv&&v?v[i]:NULL;}
static void g_viewports(struct d3d_object *c,uint32_t n,const float *v){(void)c;if(n){gs.vp[0]=(GLint)v[0];gs.vp[1]=(GLint)v[1];gs.vp[2]=(GLint)v[2];gs.vp[3]=(GLint)v[3];}}
static void g_topology(struct d3d_object *c,uint32_t t){(void)c;gs.topology=t;}
static void g_set_layout(struct d3d_object *c,struct gobj *l){(void)c;gs.layout=l;}
static void g_vb(struct d3d_object *c,uint32_t s,uint32_t n,struct gobj *const *v,const uint32_t *st,const uint32_t *off){(void)c;
 for(uint32_t i=0;i<n&&s+i<8;i++){gs.vb[s+i]=v?v[i]:NULL;gs.stride[s+i]=st?st[i]:0;gs.vboff[s+i]=off?off[i]:0;}}
static void g_ib(struct d3d_object *c,struct gobj *b,uint32_t fmt,uint32_t off){(void)c;gs.ib=b;gs.ibfmt=fmt;gs.iboff=off;}
static GLuint g_view_texture(const struct gobj *v){return v->res->name[v->plane];}
static struct g_program *g_program(struct gobj *vs,struct gobj *ps){
 for(unsigned i=0;i<g_nprograms;i++)if(g_programs[i].vs==vs->gl&&g_programs[i].ps==(ps?ps->gl:0))return g_programs+i;
 if(g_nprograms==64)return NULL;GLuint p=p_glCreateProgram();p_glAttachShader(p,vs->gl);if(ps)p_glAttachShader(p,ps->gl);p_glLinkProgram(p);GLint ok=0;p_glGetProgramiv(p,GL_LINK_STATUS,&ok);
 if(!ok){char log[2048]={0};p_glGetProgramInfoLog(p,sizeof log-1,NULL,log);D3G_FAIL("link %s+%s: %s\n",vs->shader->sha,ps?ps->shader->sha:"-",log);return NULL;}
 struct g_program *r=g_programs+g_nprograms++;r->vs=vs->gl;r->ps=ps?ps->gl:0;r->program=p;
 const struct icaros_shader *s=ps?ps->shader:NULL;for(unsigned i=0;s&&i<s->nbind&&i<32;i++)r->loc[i]=s->bind[i].tex>=0?p_glGetUniformLocation(p,s->bind[i].name):-1;
 return r;}
/* D3D cbuffer packing (HLSL register rules) -> GL std140, member by member. */
struct g_ubo_layout{GLuint program;const struct icaros_shader_bind *bind;GLint size;unsigned n;uint32_t d3d[32],gl[32],bytes[32];GLuint ubo;uint8_t *scratch;};
static struct g_ubo_layout g_ubo_layouts[256];static unsigned g_nubo;
static struct g_ubo_layout *g_ubo_layout(GLuint program,const struct icaros_shader_bind *b){
 for(unsigned i=0;i<g_nubo;i++)if(g_ubo_layouts[i].program==program&&g_ubo_layouts[i].bind==b)return g_ubo_layouts+i;
 if(g_nubo==256||!b->block||!b->vars)return NULL;struct g_ubo_layout *l=g_ubo_layouts+g_nubo;memset(l,0,sizeof *l);l->program=program;l->bind=b;
 GLuint bi=p_glGetUniformBlockIndex(program,b->block);if(bi==GL_INVALID_INDEX){D3G_FAIL("block %s not found\n",b->block);return NULL;}
 p_glGetActiveUniformBlockiv(program,bi,GL_UNIFORM_BLOCK_DATA_SIZE,&l->size);
 const char *v=b->vars;while(*v&&l->n<32){char name[96];const char *c=strchr(v,':');if(!c)break;size_t k=(size_t)(c-v);
  snprintf(name,sizeof name,"%s.%.*s",b->block,(int)k,v);unsigned off=0,len=0;if(sscanf(c+1,"%u:%u",&off,&len)!=2)break;
  const GLchar *nm=name;GLuint idx=GL_INVALID_INDEX;p_glGetUniformIndices(program,1,&nm,&idx);
  if(idx!=GL_INVALID_INDEX){GLint go=0;p_glGetActiveUniformsiv(program,1,&idx,GL_UNIFORM_OFFSET,&go);l->d3d[l->n]=off;l->gl[l->n]=(uint32_t)go;l->bytes[l->n]=len;l->n++;
   if(d3g_trace)D3G_LOG("cb %s d3d=%u gl=%d size=%u\n",name,off,go,len);}
  v=strchr(c,';');if(!v)break;v++;}
 l->scratch=calloc(1,(size_t)l->size+16);p_glGenBuffers(1,&l->ubo);p_glBindBuffer(GL_UNIFORM_BUFFER,l->ubo);p_glBufferData(GL_UNIFORM_BUFFER,l->size,NULL,GL_DYNAMIC_DRAW);
 g_nubo++;return l;}
static int g_bind_stage(const struct g_stage *st,const GLint *loc,GLuint program,int *unit){
 const struct icaros_shader *s=st->shader->shader;
 for(unsigned i=0;i<s->nbind;i++){const struct icaros_shader_bind *b=s->bind+i;
  if(b->cb>=0){int slot=b->cb>=16?b->cb-16:b->cb;struct gobj *buf=st->cb[slot];if(!buf){D3G_FAIL("%s cb%d unbound\n",s->sha,slot);return 1;}
   struct g_ubo_layout *l=g_ubo_layout(program,b);if(!l){D3G_FAIL("%s cb layout\n",s->sha);return 1;}
   memset(l->scratch,0,(size_t)l->size);
   for(unsigned k=0;k<l->n;k++)if(l->d3d[k]+l->bytes[k]<=buf->cpu_bytes&&l->gl[k]+l->bytes[k]<=(uint32_t)l->size)memcpy(l->scratch+l->gl[k],buf->cpu+l->d3d[k],l->bytes[k]);
   p_glBindBuffer(GL_UNIFORM_BUFFER,l->ubo);p_glBufferData(GL_UNIFORM_BUFFER,l->size,l->scratch,GL_DYNAMIC_DRAW); /* orphan: no wait for draws still reading it */p_glBindBufferBase(GL_UNIFORM_BUFFER,b->cb,l->ubo);}
  if(b->tex>=0){struct gobj *v=st->srv[b->tex];if(!v){D3G_FAIL("%s t%d unbound\n",s->sha,b->tex);return 1;}
   GLint l=loc?loc[i]:p_glGetUniformLocation(program,b->name);if(l<0)continue;
   p_glActiveTexture(GL_TEXTURE0+*unit);p_glBindTexture(GL_TEXTURE_2D,g_view_texture(v));p_glBindSampler(*unit,b->smp>=0&&st->smp[b->smp]?st->smp[b->smp]->gl:0);
   p_glUniform1i(l,*unit);(*unit)++;}
  if(b->image>=0){struct gobj *v=st->uav[b->image];if(!v){D3G_FAIL("%s u%d unbound\n",s->sha,b->image);return 1;}
   const struct d3g_format *f=d3g_fmt(v->res->format==DXGI_NV12?(v->plane?49:61):v->res->format);
   p_glBindImageTexture(b->image,g_view_texture(v),0,0,0,GL_READ_WRITE,f?f->internal:GL_RGBA32F);}
 }
 return 0;}
static int g_element(uint32_t fmt,GLint *n){switch(fmt){case 16:*n=2;return 1;case 6:*n=3;return 1;case 2:*n=4;return 1;case 41:*n=1;return 1;}return 0;}
static int g_find_input(const struct icaros_shader *vs,const char *sem,uint32_t idx){
 char key[48];snprintf(key,sizeof key,"%s%u=",sem,idx);const char *p=strstr(vs->ins,key);if(!p||(p!=vs->ins&&p[-1]!=';'))return -1;return atoi(p+strlen(key));}
static int g_prepare_draw(void){
 if(!gs.vs.shader||!gs.layout||!gs.nrtv)return 1;
 struct g_program *pr=g_program(gs.vs.shader,gs.ps.shader);if(!pr)return 2;p_glUseProgram(pr->program);
 if(!gs.fbo){p_glGenFramebuffers(1,&gs.fbo);p_glGenFramebuffers(1,&gs.read_fbo);p_glGenVertexArrays(1,&gs.vao);}
 p_glBindFramebuffer(GL_DRAW_FRAMEBUFFER,gs.fbo);GLenum bufs[8];
 for(uint32_t i=0;i<8;i++){GLuint t=i<gs.nrtv&&gs.rtv[i]?g_view_texture(gs.rtv[i]):0;p_glFramebufferTexture2D(GL_DRAW_FRAMEBUFFER,GL_COLOR_ATTACHMENT0+i,GL_TEXTURE_2D,t,0);bufs[i]=t?GL_COLOR_ATTACHMENT0+i:GL_NONE;}
 p_glDrawBuffers(gs.nrtv,bufs);
 if(p_glCheckFramebufferStatus(GL_DRAW_FRAMEBUFFER)!=GL_FRAMEBUFFER_COMPLETE){D3G_FAIL("framebuffer incomplete rtv fmt=%u\n",gs.rtv[0]?gs.rtv[0]->view_format:0);return 3;}
 p_glViewport(gs.vp[0],gs.vp[1],gs.vp[2],gs.vp[3]);
 int unit=0;if(g_bind_stage(&gs.vs,NULL,pr->program,&unit)||(gs.ps.shader&&g_bind_stage(&gs.ps,pr->loc,pr->program,&unit)))return 4;
 p_glBindVertexArray(gs.vao);
 for(GLuint a=0;a<8;a++)p_glDisableVertexAttribArray(a);
 for(uint32_t i=0;i<gs.layout->nelem;i++){const struct g_elem *e=gs.layout->elem+i;GLint n;int loc=g_find_input(gs.vs.shader->shader,e->semantic,e->index);
  if(loc<0)continue;if(!g_element(e->format,&n)||!gs.vb[e->slot]){D3G_FAIL("vertex element %s fmt %u\n",e->semantic,e->format);return 5;}
  p_glBindBuffer(GL_ARRAY_BUFFER,gs.vb[e->slot]->name[0]);p_glEnableVertexAttribArray(loc);
  p_glVertexAttribPointer(loc,n,GL_FLOAT,0,gs.stride[e->slot],(const void*)(uintptr_t)(gs.vboff[e->slot]+e->offset));}
 return 0;}
/* TALKMAN_D3D11_TRACE=2: mean of the middle row of every bound render target after a draw */
static void g_debug_target(uint32_t count){
 for(uint32_t i=0;i<gs.nrtv;i++){struct gobj *v=gs.rtv[i];if(!v)continue;uint32_t w=gs.vp[2],y=gs.vp[1]+gs.vp[3]/2;float *row=malloc((size_t)w*16);if(!row)return;
  p_glBindFramebuffer(GL_READ_FRAMEBUFFER,gs.read_fbo);p_glFramebufferTexture2D(GL_READ_FRAMEBUFFER,GL_COLOR_ATTACHMENT0,GL_TEXTURE_2D,g_view_texture(v),0);p_glReadBuffer(GL_COLOR_ATTACHMENT0);
  const struct d3g_format *f=d3g_fmt(v->res->format==DXGI_NV12?(v->plane?49:61):v->res->format);double m[4]={0};
  if(f&&f->type==GL_UNSIGNED_BYTE){uint8_t *b=(uint8_t*)row;p_glReadPixels(gs.vp[0],y,w,1,GL_RGBA,GL_UNSIGNED_BYTE,b);for(uint32_t x=0;x<w;x++)for(int c=0;c<4;c++)m[c]+=b[4*x+c]/255.0;}
  else if(f&&f->type==GL_UNSIGNED_SHORT){uint16_t *b=(uint16_t*)row;p_glReadPixels(gs.vp[0],y,w,1,GL_RGBA,GL_UNSIGNED_SHORT,b);for(uint32_t x=0;x<w;x++)for(int c=0;c<4;c++)m[c]+=b[4*x+c]/65535.0;}
  else{p_glReadPixels(gs.vp[0],y,w,1,GL_RGBA,GL_FLOAT,row);for(uint32_t x=0;x<w;x++)for(int c=0;c<4;c++)m[c]+=row[4*x+c];}
  fprintf(stderr,"D3D11_GLES_PASS vs=%s ps=%s n=%u rt%u fmt=%u %ux%u mean=%.5g %.5g %.5g %.5g\n",gs.vs.shader->shader->sha,gs.ps.shader?gs.ps.shader->shader->sha:"-",count,i,
   v->view_format,gs.vp[2],gs.vp[3],m[0]/w,m[1]/w,m[2]/w,m[3]/w);free(row);}
 p_glBindFramebuffer(GL_READ_FRAMEBUFFER,0);}
static GLenum g_mode(void){return gs.topology==5?GL_TRIANGLE_STRIP:GL_TRIANGLES;}
static void g_draw_indexed(struct d3d_object *c,uint32_t count,uint32_t start,int32_t base){(void)c;
 struct timespec t0,t1,t2;if(d3g_trace>2)clock_gettime(CLOCK_MONOTONIC,&t0);
 if(g_prepare_draw()||!gs.ib){D3G_FAIL("DrawIndexed skipped\n");return;}
 if(d3g_trace>2)clock_gettime(CLOCK_MONOTONIC,&t1);
 uint32_t isz=gs.ibfmt==42?4:2;p_glBindBuffer(GL_ELEMENT_ARRAY_BUFFER,gs.ib->name[0]);
 p_glDrawElementsBaseVertex(g_mode(),count,isz==4?GL_UNSIGNED_INT:GL_UNSIGNED_SHORT,(const void*)(uintptr_t)(gs.iboff+start*isz),base);
 if(d3g_trace>2){clock_gettime(CLOCK_MONOTONIC,&t2);static double pa,dr;static unsigned n;pa+=(t1.tv_sec-t0.tv_sec)*1e3+(t1.tv_nsec-t0.tv_nsec)/1e6;dr+=(t2.tv_sec-t1.tv_sec)*1e3+(t2.tv_nsec-t1.tv_nsec)/1e6;
  if(++n%200==0)fprintf(stderr,"D3D11_GLES_DRAWSPLIT n=%u prepare_ms=%.0f draw_ms=%.0f\n",n,pa,dr);}
 if(d3g_trace==1||d3g_trace==2){GLenum e=p_glGetError();if(e)D3G_FAIL("GL error %#x after draw\n",e);}
 if(d3g_trace==2)g_debug_target(count);}
static void g_draw(struct d3d_object *c,uint32_t count,uint32_t start){(void)c;if(g_prepare_draw()){D3G_FAIL("Draw skipped\n");return;}p_glDrawArrays(g_mode(),start,count);}
static void g_dispatch(struct d3d_object *c,uint32_t x,uint32_t y,uint32_t z){(void)c;
 if(!gs.cs.shader)return;static GLuint progs[8][2];static unsigned n;GLuint p=0;
 for(unsigned i=0;i<n;i++)if(progs[i][0]==gs.cs.shader->gl)p=progs[i][1];
 if(!p){p=p_glCreateProgram();p_glAttachShader(p,gs.cs.shader->gl);p_glLinkProgram(p);GLint ok=0;p_glGetProgramiv(p,GL_LINK_STATUS,&ok);if(!ok){D3G_FAIL("cs link\n");return;}if(n<8){progs[n][0]=gs.cs.shader->gl;progs[n++][1]=p;}}
 p_glUseProgram(p);int unit=0;if(g_bind_stage(&gs.cs,NULL,p,&unit))return;p_glDispatchCompute(x,y,z);p_glMemoryBarrier(GL_ALL_BARRIER_BITS);}
/* read a GPU texture plane into tightly packed bytes of its own format */
static void g_readback_plane_(GLuint tex,uint32_t w,uint32_t h,uint32_t fmt,uint8_t *dst,uint32_t pitch);
static void g_readback_plane(GLuint tex,uint32_t w,uint32_t h,uint32_t fmt,uint8_t *dst,uint32_t pitch){
 struct timespec t0,t1;clock_gettime(CLOCK_MONOTONIC,&t0);g_readback_plane_(tex,w,h,fmt,dst,pitch);clock_gettime(CLOCK_MONOTONIC,&t1);
 if(d3g_trace>2)fprintf(stderr,"D3D11_GLES_READMS fmt=%u ms=%.1f\n",fmt,(t1.tv_sec-t0.tv_sec)*1e3+(t1.tv_nsec-t0.tv_nsec)/1e6);}
static void g_readback_plane_(GLuint tex,uint32_t w,uint32_t h,uint32_t fmt,uint8_t *dst,uint32_t pitch){
 const struct d3g_format *f=d3g_fmt(fmt);if(!f)return;
 p_glBindFramebuffer(GL_READ_FRAMEBUFFER,gs.read_fbo);p_glFramebufferTexture2D(GL_READ_FRAMEBUFFER,GL_COLOR_ATTACHMENT0,GL_TEXTURE_2D,tex,0);p_glReadBuffer(GL_COLOR_ATTACHMENT0);
 p_glPixelStorei(GL_PACK_ALIGNMENT,1);
 GLint rf=0,rt=0;p_glGetIntegerv(0x8B9B,&rf);p_glGetIntegerv(0x8B9A,&rt);
 if(d3g_trace>2)fprintf(stderr,"D3D11_GLES_READ %ux%u fmt=%u impl=%#x/%#x want=%#x/%#x\n",w,h,fmt,rf,rt,f->format,f->type);
 if((GLenum)rf==f->format&&(GLenum)rt==f->type&&pitch%f->bytes==0){ /* native layout: one read straight into the mapped memory */
  p_glPixelStorei(GL_PACK_ROW_LENGTH,(GLint)(pitch/f->bytes));p_glReadPixels(0,0,w,h,f->format,f->type,dst);p_glPixelStorei(GL_PACK_ROW_LENGTH,0);
  p_glBindFramebuffer(GL_READ_FRAMEBUFFER,0);return;}
 if(f->type==GL_UNSIGNED_BYTE&&pitch%f->bytes==0){ /* Adreno reads R8/RG8 natively though it reports another preferred pair */
  while(p_glGetError()){}
  p_glPixelStorei(GL_PACK_ROW_LENGTH,(GLint)(pitch/f->bytes));p_glReadPixels(0,0,w,h,f->format,f->type,dst);p_glPixelStorei(GL_PACK_ROW_LENGTH,0);
  if(!p_glGetError()){p_glBindFramebuffer(GL_READ_FRAMEBUFFER,0);return;}}
 GLenum type=f->type==GL_HALF_FLOAT||f->type==GL_FLOAT?GL_FLOAT:f->type;uint32_t cbytes=type==GL_FLOAT?4:type==GL_UNSIGNED_SHORT?2:1;
 uint8_t *rgba=malloc((size_t)w*h*4*cbytes);if(!rgba)abort();p_glReadPixels(0,0,w,h,GL_RGBA,type,rgba);
 for(uint32_t y=0;y<h;y++){uint8_t *row=dst+(size_t)y*pitch;const uint8_t *src=rgba+(size_t)y*w*4*cbytes;
  if(f->type!=GL_HALF_FLOAT&&cbytes==1&&f->channels==1)for(uint32_t x=0;x<w;x++)row[x]=src[4*x];
  else if(f->type!=GL_HALF_FLOAT&&cbytes==1&&f->channels==2)for(uint32_t x=0;x<w;x++){row[2*x]=src[4*x];row[2*x+1]=src[4*x+1];}
  else for(uint32_t x=0;x<w;x++)for(uint32_t ch=0;ch<f->channels;ch++){const uint8_t *s=src+((size_t)x*4+ch)*cbytes;
   if(f->type==GL_HALF_FLOAT){float v;memcpy(&v,s,4);__fp16 hv=(__fp16)v;memcpy(row+((size_t)x*f->channels+ch)*2,&hv,2);}
   else memcpy(row+((size_t)x*f->channels+ch)*cbytes,s,cbytes);}}
 free(rgba);p_glBindFramebuffer(GL_READ_FRAMEBUFFER,0);}
/* D3D semantics: CopyResource into a staging texture is queued; Map waits.
 * glReadPixels into a pixel-pack buffer starts the transfer without stalling Icaros. */
static void g_queue_readback(struct gobj *d,int plane,GLuint tex,uint32_t w,uint32_t h,uint32_t fmt){
 const struct d3g_format *f=d3g_fmt(fmt);if(!f)return;
 size_t need=(size_t)d->cpu_bytes*2+(size_t)w*h*16;if(!d->pbo){p_glGenBuffers(1,&d->pbo);p_glBindBuffer(GL_PIXEL_PACK_BUFFER,d->pbo);p_glBufferData(GL_PIXEL_PACK_BUFFER,(GLsizeiptr)need,NULL,GL_STREAM_READ);}
 else p_glBindBuffer(GL_PIXEL_PACK_BUFFER,d->pbo);
 size_t off=plane?(size_t)d->cpu_bytes:0;
 p_glBindFramebuffer(GL_READ_FRAMEBUFFER,gs.read_fbo);p_glFramebufferTexture2D(GL_READ_FRAMEBUFFER,GL_COLOR_ATTACHMENT0,GL_TEXTURE_2D,tex,0);p_glReadBuffer(GL_COLOR_ATTACHMENT0);
 p_glPixelStorei(GL_PACK_ALIGNMENT,1);int native=f->type==GL_UNSIGNED_BYTE;
 while(p_glGetError()){}
 if(native)p_glReadPixels(0,0,w,h,f->format,f->type,(void*)off);
 if(!native||p_glGetError()){native=0;p_glReadPixels(0,0,w,h,GL_RGBA,f->type==GL_HALF_FLOAT?GL_FLOAT:f->type,(void*)off);}
 p_glBindBuffer(GL_PIXEL_PACK_BUFFER,0);p_glBindFramebuffer(GL_READ_FRAMEBUFFER,0);
 d->pending_fmt[plane]=fmt;d->pending_w[plane]=w;d->pending_h[plane]=h;d->pending_native[plane]=native;d->pending_off[plane]=off;}
static void g_complete_readback(struct gobj *d){
 if(!d->pending)return;p_glBindBuffer(GL_PIXEL_PACK_BUFFER,d->pbo);
 for(int pl=0;pl<d->pending;pl++){const struct d3g_format *f=d3g_fmt(d->pending_fmt[pl]);uint32_t w=d->pending_w[pl],h=d->pending_h[pl];
  uint32_t cb=d->pending_native[pl]?f->bytes:4*(f->type==GL_HALF_FLOAT||f->type==GL_FLOAT?4:f->type==GL_UNSIGNED_SHORT?2:1);
  const uint8_t *m=p_glMapBufferRange(GL_PIXEL_PACK_BUFFER,(GLintptr)d->pending_off[pl],(GLsizeiptr)((size_t)w*h*cb),GL_MAP_READ_BIT);if(!m){D3G_FAIL("map pack buffer\n");break;}
  uint8_t *dst=d->cpu+(pl?(size_t)d->pitch*d->height:0);
  for(uint32_t y=0;y<h;y++){uint8_t *row=dst+(size_t)y*d->pitch;const uint8_t *src=m+(size_t)y*w*cb;
   if(d->pending_native[pl])memcpy(row,src,(size_t)w*f->bytes);
   else{uint32_t c=cb/4;for(uint32_t x=0;x<w;x++)for(uint32_t ch=0;ch<f->channels;ch++){const uint8_t *sp=src+((size_t)x*4+ch)*c;
     if(f->type==GL_HALF_FLOAT){float v;memcpy(&v,sp,4);__fp16 hv=(__fp16)v;memcpy(row+((size_t)x*f->channels+ch)*2,&hv,2);}
     else memcpy(row+((size_t)x*f->channels+ch)*c,sp,c);}}}
  p_glUnmapBuffer(GL_PIXEL_PACK_BUFFER);}
 p_glBindBuffer(GL_PIXEL_PACK_BUFFER,0);d->pending=0;}
static void g_copy(struct d3d_object *c,struct gobj *d,struct gobj *s){(void)c;
 if(d->kind==G_TEX&&s->kind==G_TEX&&d->usage==3&&s->name[0]){
  if(s->format==DXGI_NV12){g_queue_readback(d,0,s->name[0],s->width,s->height,61);g_queue_readback(d,1,s->name[1],s->width/2,s->height/2,49);}
  else g_queue_readback(d,0,s->name[0],s->width,s->height,s->format);
  d->pending=s->format==DXGI_NV12?2:1;return;}
 if(d->kind==G_TEX&&s->kind==G_TEX&&d->name[0]&&s->name[0]){for(int pl=0;pl<(s->format==DXGI_NV12?2:1);pl++)
  {p_glCopyImageSubData(s->name[pl],GL_TEXTURE_2D,0,0,0,0,d->name[pl],GL_TEXTURE_2D,0,0,0,0,pl?s->width/2:s->width,pl?s->height/2:s->height,1);}
  return;}
 if(d->kind==G_TEX&&s->kind==G_TEX&&s->usage==3&&d->name[0]){g_upload(d,s->cpu,s->pitch,0,0,d->width,d->height);return;}
 if(d->kind==G_BUF&&s->kind==G_BUF){memcpy(d->cpu,s->cpu,d->cpu_bytes<s->cpu_bytes?d->cpu_bytes:s->cpu_bytes);p_glBindBuffer(GL_ARRAY_BUFFER,d->name[0]);p_glBufferSubData(GL_ARRAY_BUFFER,0,(GLsizeiptr)d->cpu_bytes,d->cpu);return;}
 D3G_FAIL("CopyResource kinds %d<-%d usage %u<-%u not handled\n",d->kind,s->kind,d->usage,s->usage);}
static void g_copy_region(struct d3d_object *c,struct gobj *d,uint32_t ds,uint32_t x,uint32_t y,uint32_t z,struct gobj *s,uint32_t ss,const uint32_t *box){(void)c;(void)ds;(void)z;(void)ss;
 uint32_t l=box?box[0]:0,t=box?box[1]:0,r=box?box[3]:s->width,b=box?box[4]:s->height;
 if(d->name[0]&&s->name[0]&&s->format!=DXGI_NV12){p_glCopyImageSubData(s->name[0],GL_TEXTURE_2D,0,l,t,0,d->name[0],GL_TEXTURE_2D,0,x,y,0,r-l,b-t,1);return;}
 if(d->usage==3&&s->name[0]&&s->format!=DXGI_NV12&&!x&&!y&&!l&&!t&&r==s->width){g_readback_plane(s->name[0],s->width,b,s->format,d->cpu,d->pitch);return;}
 D3G_FAIL("CopySubresourceRegion not handled\n");}
static void g_update(struct d3d_object *c,struct gobj *d,uint32_t sub,const uint32_t *box,const void *src,uint32_t pitch,uint32_t depth){(void)c;(void)sub;(void)depth;
 if(d->kind==G_BUF){uint32_t off=box?box[0]:0,len=box?box[3]-box[0]:(uint32_t)d->cpu_bytes;memcpy(d->cpu+off,src,len);
  p_glBindBuffer(GL_UNIFORM_BUFFER,d->name[0]);p_glBufferSubData(GL_UNIFORM_BUFFER,off,len,src);return;}
 g_upload(d,src,pitch,box?box[0]:0,box?box[1]:0,box?box[3]-box[0]:d->width,box?box[4]-box[1]:d->height);}
static uint32_t g_map(struct d3d_object *c,struct gobj *r,uint32_t sub,uint32_t type,uint32_t flags,uintptr_t *out){(void)c;(void)sub;(void)type;(void)flags;
 if(!r->cpu)return 0x80070057u;g_complete_readback(r);if(out){out[0]=(uintptr_t)r->cpu;out[1]=r->kind==G_TEX?r->pitch:(uint32_t)r->cpu_bytes;out[2]=(uint32_t)r->cpu_bytes;}return 0;}
static void g_unmap(struct d3d_object *c,struct gobj *r,uint32_t sub){(void)c;(void)sub;
 if(r->kind==G_BUF){GLenum t=(r->bind&2)?GL_ELEMENT_ARRAY_BUFFER:(r->bind&4)?GL_UNIFORM_BUFFER:GL_ARRAY_BUFFER;p_glBindBuffer(t,r->name[0]);p_glBufferSubData(t,0,(GLsizeiptr)r->cpu_bytes,r->cpu);}
 else if(r->usage==2)g_upload(r,r->cpu,r->pitch,0,0,r->width,r->height);}
static void g_clear_rtv(struct d3d_object *c,struct gobj *v,const float *col){(void)c;
 if(!gs.fbo){p_glGenFramebuffers(1,&gs.fbo);p_glGenFramebuffers(1,&gs.read_fbo);p_glGenVertexArrays(1,&gs.vao);}
 p_glBindFramebuffer(GL_DRAW_FRAMEBUFFER,gs.fbo);p_glFramebufferTexture2D(GL_DRAW_FRAMEBUFFER,GL_COLOR_ATTACHMENT0,GL_TEXTURE_2D,g_view_texture(v),0);
 GLenum b=GL_COLOR_ATTACHMENT0;p_glDrawBuffers(1,&b);p_glClearBufferfv(GL_COLOR,0,col);}
static void g_flush(struct d3d_object *c){(void)c;p_glFlush();}
static void g_ctx_noop(void){}
static void g_clear_state(struct d3d_object *c){(void)c;GLuint f=gs.fbo,r=gs.read_fbo,v=gs.vao;memset(&gs,0,sizeof gs);gs.fbo=f;gs.read_fbo=r;gs.vao=v;}
GT(g_vs_cb)GT(g_ps_srv)GT(g_ps_smp)GT(g_ps_cb)GT(g_vs_srv)GT(g_vs_smp)GT(g_cs_srv)GT(g_cs_smp)GT(g_cs_cb)GT(g_cs_uav)GT(g_vs)GT(g_ps)GT(g_cs)GT(g_om)GT(g_viewports)
GT(g_topology)GT(g_set_layout)GT(g_vb)GT(g_ib)GT(g_draw_indexed)GT(g_draw)GT(g_dispatch)GT(g_copy)GT(g_copy_region)GT(g_update)GT(g_map)GT(g_unmap)GT(g_clear_rtv)GT(g_flush)GT(g_clear_state)

static void g_install(void){
 for(int i=0;i<50;i++)g_device_vtbl[i]=d3d_device_vtbl[i];for(int i=0;i<134;i++)g_context_vtbl[i]=d3d_context_vtbl[i];
 g_device.vtbl=g_device_vtbl;g_context.vtbl=g_context_vtbl;
 uintptr_t *T[3]={g_res_vtbl,g_view_vtbl,g_misc_vtbl};
 for(int k=0;k<3;k++){for(int i=0;i<16;i++)T[k][i]=(uintptr_t)g_obj_notimpl;T[k][0]=(uintptr_t)g_obj_qi;T[k][1]=(uintptr_t)g_obj_addref;T[k][2]=(uintptr_t)gt_g_obj_release_gl;T[k][3]=(uintptr_t)g_obj_getdevice;}
 g_res_vtbl[7]=(uintptr_t)g_res_gettype;g_res_vtbl[8]=g_res_vtbl[9]=(uintptr_t)g_res_noop;g_res_vtbl[10]=(uintptr_t)g_res_getdesc;
 g_view_vtbl[7]=(uintptr_t)g_view_getresource;g_view_vtbl[8]=(uintptr_t)g_view_getdesc;g_misc_vtbl[7]=(uintptr_t)g_misc_getdesc;
 uintptr_t *D=g_device_vtbl,*C=g_context_vtbl;
 D[0]=C[0]=(uintptr_t)g_dev_qi;D[1]=D[2]=C[1]=C[2]=(uintptr_t)g_dev_ref;
 D[3]=(uintptr_t)gt_g_create_buffer;D[5]=(uintptr_t)gt_g_create_tex2d;D[7]=(uintptr_t)gt_g_create_srv;D[8]=(uintptr_t)gt_g_create_uav;D[9]=(uintptr_t)gt_g_create_rtv;
 D[11]=(uintptr_t)gt_g_create_layout;D[12]=(uintptr_t)gt_g_create_vs;D[15]=(uintptr_t)gt_g_create_ps;D[18]=(uintptr_t)gt_g_create_cs;D[20]=(uintptr_t)gt_g_create_blend;
 D[22]=(uintptr_t)gt_g_create_rast;D[23]=(uintptr_t)gt_g_create_sampler;D[29]=(uintptr_t)g_check_format;D[37]=(uintptr_t)g_feature_level;D[40]=(uintptr_t)g_get_context;
 D[43]=(uintptr_t)g_get_context;
 C[3]=(uintptr_t)g_obj_getdevice;
 C[7]=(uintptr_t)gt_g_vs_cb;C[8]=(uintptr_t)gt_g_ps_srv;C[9]=(uintptr_t)gt_g_ps;C[10]=(uintptr_t)gt_g_ps_smp;C[11]=(uintptr_t)gt_g_vs;C[12]=(uintptr_t)gt_g_draw_indexed;C[13]=(uintptr_t)gt_g_draw;
 C[14]=(uintptr_t)gt_g_map;C[15]=(uintptr_t)gt_g_unmap;C[16]=(uintptr_t)gt_g_ps_cb;C[17]=(uintptr_t)gt_g_set_layout;C[18]=(uintptr_t)gt_g_vb;C[19]=(uintptr_t)gt_g_ib;
 C[24]=(uintptr_t)gt_g_topology;C[25]=(uintptr_t)gt_g_vs_srv;C[26]=(uintptr_t)gt_g_vs_smp;C[33]=(uintptr_t)gt_g_om;C[35]=C[36]=C[43]=(uintptr_t)g_ctx_noop;
 C[41]=(uintptr_t)gt_g_dispatch;C[44]=(uintptr_t)gt_g_viewports;C[45]=(uintptr_t)g_ctx_noop;C[46]=(uintptr_t)gt_g_copy_region;C[47]=(uintptr_t)gt_g_copy;C[48]=(uintptr_t)gt_g_update;
 C[50]=(uintptr_t)gt_g_clear_rtv;C[67]=(uintptr_t)gt_g_cs_srv;C[68]=(uintptr_t)gt_g_cs_uav;C[69]=(uintptr_t)gt_g_cs;C[70]=(uintptr_t)gt_g_cs_smp;C[71]=(uintptr_t)gt_g_cs_cb;
 C[108]=(uintptr_t)gt_g_clear_state;C[109]=(uintptr_t)gt_g_flush;C[117]=C[118]=C[133]=(uintptr_t)g_ctx_noop;
}
static uint32_t private_d3d11_gles_create(uintptr_t adapter,uint32_t driver,uintptr_t software,uint32_t flags,const uint32_t *levels,uint32_t count,
 uint32_t sdk,struct d3d_object **device,uint32_t *level,struct d3d_object **context){
 (void)adapter;(void)driver;(void)software;(void)flags;(void)levels;(void)count;(void)sdk;
 const char *t=getenv("TALKMAN_D3D11_TRACE");d3g_trace=t?atoi(t):0;
 if(g_start())return 0x887a0004u; /* DXGI_ERROR_UNSUPPORTED: Icaros keeps its CPU pipes */
 g_install();if(device)*device=&g_device;if(context)*context=&g_context;if(level)*level=0xb100;return 0;
}
#endif
