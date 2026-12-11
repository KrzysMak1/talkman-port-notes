/* Direct3D 11 for the original Icaros *_Gpu ARC pipes on Android.
 * Stage 1 (probe): COM objects whose every vtable slot logs its method and
 * fails with E_NOTIMPL, to enumerate exactly what Icaros uses. */
#ifndef PRIVATE_D3D11_H
#define PRIVATE_D3D11_H
#include <stdint.h>
#include <stdio.h>
#include <string.h>
static const char *const d3d_device_names[50]={"QueryInterface","AddRef","Release","CreateBuffer","CreateTexture1D","CreateTexture2D","CreateTexture3D",
 "CreateShaderResourceView","CreateUnorderedAccessView","CreateRenderTargetView","CreateDepthStencilView","CreateInputLayout","CreateVertexShader",
 "CreateGeometryShader","CreateGeometryShaderWithStreamOutput","CreatePixelShader","CreateHullShader","CreateDomainShader","CreateComputeShader",
 "CreateClassLinkage","CreateBlendState","CreateDepthStencilState","CreateRasterizerState","CreateSamplerState","CreateQuery","CreatePredicate",
 "CreateCounter","CreateDeferredContext","OpenSharedResource","CheckFormatSupport","CheckMultisampleQualityLevels","CheckCounterInfo","CheckCounter",
 "CheckFeatureSupport","GetPrivateData","SetPrivateData","SetPrivateDataInterface","GetFeatureLevel","GetCreationFlags","GetDeviceRemovedReason",
 "GetImmediateContext","SetExceptionMode","GetExceptionMode",
 "GetImmediateContext1","CreateDeferredContext1","CreateBlendState1","CreateRasterizerState1","CreateDeviceContextState","OpenSharedResource1","OpenSharedResourceByName"};
static const char *const d3d_context_names[134]={"QueryInterface","AddRef","Release","GetDevice","GetPrivateData","SetPrivateData","SetPrivateDataInterface",
 "VSSetConstantBuffers","PSSetShaderResources","PSSetShader","PSSetSamplers","VSSetShader","DrawIndexed","Draw","Map","Unmap","PSSetConstantBuffers",
 "IASetInputLayout","IASetVertexBuffers","IASetIndexBuffer","DrawIndexedInstanced","DrawInstanced","GSSetConstantBuffers","GSSetShader",
 "IASetPrimitiveTopology","VSSetShaderResources","VSSetSamplers","Begin","End","GetData","SetPredication","GSSetShaderResources","GSSetSamplers",
 "OMSetRenderTargets","OMSetRenderTargetsAndUnorderedAccessViews","OMSetBlendState","OMSetDepthStencilState","SOSetTargets","DrawAuto",
 "DrawIndexedInstancedIndirect","DrawInstancedIndirect","Dispatch","DispatchIndirect","RSSetState","RSSetViewports","RSSetScissorRects",
 "CopySubresourceRegion","CopyResource","UpdateSubresource","CopyStructureCount","ClearRenderTargetView","ClearUnorderedAccessViewUint",
 "ClearUnorderedAccessViewFloat","ClearDepthStencilView","GenerateMips","SetResourceMinLOD","GetResourceMinLOD","ResolveSubresource",
 "ExecuteCommandList","HSSetShaderResources","HSSetShader","HSSetSamplers","HSSetConstantBuffers","DSSetShaderResources","DSSetShader",
 "DSSetSamplers","DSSetConstantBuffers","CSSetShaderResources","CSSetUnorderedAccessViews","CSSetShader","CSSetSamplers","CSSetConstantBuffers",
 "VSGetConstantBuffers","PSGetShaderResources","PSGetShader","PSGetSamplers","VSGetShader","PSGetConstantBuffers","IAGetInputLayout",
 "IAGetVertexBuffers","IAGetIndexBuffer","GSGetConstantBuffers","GSGetShader","IAGetPrimitiveTopology","VSGetShaderResources","VSGetSamplers",
 "GetPredication","GSGetShaderResources","GSGetSamplers","OMGetRenderTargets","OMGetRenderTargetsAndUnorderedAccessViews","OMGetBlendState",
 "OMGetDepthStencilState","SOGetTargets","RSGetState","RSGetViewports","RSGetScissorRects","HSGetShaderResources","HSGetShader","HSGetSamplers",
 "HSGetConstantBuffers","DSGetShaderResources","DSGetShader","DSGetSamplers","DSGetConstantBuffers","CSGetShaderResources",
 "CSGetUnorderedAccessViews","CSGetShader","CSGetSamplers","CSGetConstantBuffers","ClearState","Flush","GetType","GetContextFlags","FinishCommandList",
 "CopySubresourceRegion1","UpdateSubresource1","DiscardResource","DiscardView","VSSetConstantBuffers1","HSSetConstantBuffers1","DSSetConstantBuffers1",
 "GSSetConstantBuffers1","PSSetConstantBuffers1","CSSetConstantBuffers1","VSGetConstantBuffers1","HSGetConstantBuffers1","DSGetConstantBuffers1",
 "GSGetConstantBuffers1","PSGetConstantBuffers1","CSGetConstantBuffers1","SwapDeviceContextState","ClearView","DiscardView1"};
static void d3d_probe(int kind,int slot,uintptr_t caller){
 fprintf(stderr,"D3D11_PROBE %s.%s slot=%d caller=%#x\n",kind?"Context":"Device",kind?(slot<134?d3d_context_names[slot]:"?"):(slot<50?d3d_device_names[slot]:"?"),slot,(unsigned)caller);
}
#define D3D_STUB(k,n) static uintptr_t d3d_stub_##k##_##n(void){d3d_probe(k,n,(uintptr_t)__builtin_return_address(0));return 0x80004001u;}
#define D3D_10(k,b) D3D_STUB(k,b##0)D3D_STUB(k,b##1)D3D_STUB(k,b##2)D3D_STUB(k,b##3)D3D_STUB(k,b##4)D3D_STUB(k,b##5)D3D_STUB(k,b##6)D3D_STUB(k,b##7)D3D_STUB(k,b##8)D3D_STUB(k,b##9)
D3D_STUB(0,0)D3D_STUB(0,1)D3D_STUB(0,2)D3D_STUB(0,3)D3D_STUB(0,4)D3D_STUB(0,5)D3D_STUB(0,6)D3D_STUB(0,7)D3D_STUB(0,8)D3D_STUB(0,9)
D3D_10(0,1)D3D_10(0,2)D3D_10(0,3)D3D_10(0,4)
D3D_STUB(1,0)D3D_STUB(1,1)D3D_STUB(1,2)D3D_STUB(1,3)D3D_STUB(1,4)D3D_STUB(1,5)D3D_STUB(1,6)D3D_STUB(1,7)D3D_STUB(1,8)D3D_STUB(1,9)
D3D_10(1,1)D3D_10(1,2)D3D_10(1,3)D3D_10(1,4)D3D_10(1,5)D3D_10(1,6)D3D_10(1,7)D3D_10(1,8)D3D_10(1,9)D3D_10(1,10)
D3D_10(1,11)D3D_10(1,12)D3D_STUB(1,130)D3D_STUB(1,131)D3D_STUB(1,132)D3D_STUB(1,133)
#define D3D_P(k,n) (uintptr_t)d3d_stub_##k##_##n
#define D3D_P10(k,b) D3D_P(k,b##0),D3D_P(k,b##1),D3D_P(k,b##2),D3D_P(k,b##3),D3D_P(k,b##4),D3D_P(k,b##5),D3D_P(k,b##6),D3D_P(k,b##7),D3D_P(k,b##8),D3D_P(k,b##9)
static uintptr_t d3d_device_vtbl[50]={D3D_P(0,0),D3D_P(0,1),D3D_P(0,2),D3D_P(0,3),D3D_P(0,4),D3D_P(0,5),D3D_P(0,6),D3D_P(0,7),D3D_P(0,8),D3D_P(0,9),
 D3D_P10(0,1),D3D_P10(0,2),D3D_P10(0,3),D3D_P(0,40),D3D_P(0,41),D3D_P(0,42),D3D_P(0,43),D3D_P(0,44),D3D_P(0,45),D3D_P(0,46),D3D_P(0,47),D3D_P(0,48),D3D_P(0,49)};
static uintptr_t d3d_context_vtbl[134]={D3D_P(1,0),D3D_P(1,1),D3D_P(1,2),D3D_P(1,3),D3D_P(1,4),D3D_P(1,5),D3D_P(1,6),D3D_P(1,7),D3D_P(1,8),D3D_P(1,9),
 D3D_P10(1,1),D3D_P10(1,2),D3D_P10(1,3),D3D_P10(1,4),D3D_P10(1,5),D3D_P10(1,6),D3D_P10(1,7),D3D_P10(1,8),D3D_P10(1,9),D3D_P10(1,10),
 D3D_P10(1,11),D3D_P10(1,12),D3D_P(1,130),D3D_P(1,131),D3D_P(1,132),D3D_P(1,133)};
struct d3d_object{uintptr_t *vtbl;};
static struct d3d_object d3d_device={d3d_device_vtbl},d3d_context={d3d_context_vtbl};
static uint32_t d3d_query_interface(struct d3d_object *self,const uint8_t *iid,void **out){
 uint32_t d1;uint16_t d2,d3;memcpy(&d1,iid,4);memcpy(&d2,iid+4,2);memcpy(&d3,iid+6,2);
 fprintf(stderr,"D3D11_PROBE %s.QueryInterface iid={%08x-%04x-%04x-%02x%02x-%02x%02x%02x%02x%02x%02x} caller=%#x\n",self==&d3d_device?"Device":"Context",
  d1,d2,d3,iid[8],iid[9],iid[10],iid[11],iid[12],iid[13],iid[14],iid[15],(unsigned)(uintptr_t)__builtin_return_address(0));
 static const uint32_t ok_dev[]={0x00000000u,0xdb6f6ddbu,0xa04bfb29u},ok_ctx[]={0x00000000u,0xc0bfa96cu,0xbb2c6faau};
 const uint32_t *ok=self==&d3d_device?ok_dev:ok_ctx;
 for(unsigned i=0;i<3;i++)if(d1==ok[i]){if(out)*out=self;return 0;}
 if(out)*out=NULL;return 0x80004002u;
}
static uint32_t d3d_addref(struct d3d_object *self){(void)self;return 2;}
static uint32_t d3d_release(struct d3d_object *self){(void)self;return 1;}
static void d3d_install(void){
 d3d_device_vtbl[0]=d3d_context_vtbl[0]=(uintptr_t)d3d_query_interface;
 d3d_device_vtbl[1]=d3d_context_vtbl[1]=(uintptr_t)d3d_addref;d3d_device_vtbl[2]=d3d_context_vtbl[2]=(uintptr_t)d3d_release;
}
/* ---- recording null device: real objects in RAM, every call logged ---- */
#include <stdlib.h>
#include "sha256_private.h"
enum{D3K_BUF=1,D3K_TEX2D,D3K_SRV,D3K_RTV,D3K_UAV,D3K_VS,D3K_PS,D3K_CS,D3K_SAMPLER,D3K_LAYOUT,D3K_BLEND,D3K_RAST,D3K_QUERY,D3K_DSS};
static const char *const d3k_names[]={"?","Buffer","Texture2D","SRV","RTV","UAV","VS","PS","CS","Sampler","InputLayout","Blend","Rasterizer","Query","DepthStencil"};
struct d3d_res{uintptr_t *vtbl;int kind;uint32_t refs,id;uint32_t desc[16];struct d3d_res *resource;uint8_t *mem;size_t bytes;uint32_t pitch;char sha[17];};
static uint32_t d3d_next_id;
static uintptr_t d3d_obj_vtbl[16];
static const char *d3d_fmt(uint32_t f){static char b[16];snprintf(b,sizeof b,"fmt%u",f);return b;}
static uint32_t d3d_fmt_bytes(uint32_t f){switch(f){case 2:return 16;case 10:case 11:case 12:case 13:case 14:return 8;case 16:return 8;case 24:case 26:case 27:case 28:case 29:case 31:case 41:case 42:case 43:case 87:case 88:return 4;
 case 34:case 35:case 36:case 37:case 38:case 49:case 50:case 51:case 52:case 53:case 54:return 2;case 55:case 56:case 57:case 58:case 59:case 60:case 61:case 62:case 63:case 64:return 2;case 65:return 1;default:return 4;}}
static struct d3d_res *d3d_new(int kind){struct d3d_res *r=calloc(1,sizeof *r);if(!r)abort();r->vtbl=d3d_obj_vtbl;r->kind=kind;r->refs=1;r->id=++d3d_next_id;return r;}
static uint32_t d3d_obj_qi(struct d3d_res *self,const uint8_t *iid,void **out){uint32_t d1;memcpy(&d1,iid,4);
 fprintf(stderr,"D3D11_PROBE %s#%u.QueryInterface %08x\n",d3k_names[self->kind],self->id,d1);if(out){*out=self;self->refs++;}return 0;}
static uint32_t d3d_obj_addref(struct d3d_res *self){return ++self->refs;}
static uint32_t d3d_obj_release(struct d3d_res *self){uint32_t n=--self->refs;if(!n){fprintf(stderr,"D3D11_PROBE free %s#%u\n",d3k_names[self->kind],self->id);free(self->mem);free(self);}return n;}
static void d3d_obj_getdevice(struct d3d_res *self,struct d3d_object **out){(void)self;if(out)*out=&d3d_device;}
static uint32_t d3d_obj_private(void){return 0x80004001u;}
/* slot7: Resource.GetType / View.GetResource / State.GetDesc ; slot8..10 Resource prio/GetDesc ; View GetDesc slot8 */
static uint32_t d3d_obj_slot7(struct d3d_res *self,void *out){
 if(self->kind==D3K_BUF||self->kind==D3K_TEX2D){if(out)*(uint32_t *)out=self->kind==D3K_BUF?1:3;return 0;}
 if(self->kind>=D3K_SRV&&self->kind<=D3K_UAV){if(out){*(struct d3d_res **)out=self->resource;self->resource->refs++;}return 0;}
 if(out)memcpy(out,self->desc,sizeof self->desc);fprintf(stderr,"D3D11_PROBE %s#%u.GetDesc7\n",d3k_names[self->kind],self->id);return 0;}
static uint32_t d3d_obj_slot8(struct d3d_res *self,void *out){fprintf(stderr,"D3D11_PROBE %s#%u.slot8\n",d3k_names[self->kind],self->id);if(out&&self->kind>=D3K_SRV&&self->kind<=D3K_UAV)memcpy(out,self->desc,32);return 0;}
static uint32_t d3d_obj_slot9(struct d3d_res *self,void *out){(void)out;fprintf(stderr,"D3D11_PROBE %s#%u.slot9\n",d3k_names[self->kind],self->id);return 0;}
static void d3d_obj_slot10(struct d3d_res *self,void *out){if(out)memcpy(out,self->desc,self->kind==D3K_BUF?24:44);}
static uint32_t d3d_create_buffer(struct d3d_object *dev,const uint32_t *desc,const uintptr_t *init,struct d3d_res **out){(void)dev;
 struct d3d_res *r=d3d_new(D3K_BUF);memcpy(r->desc,desc,24);r->bytes=desc[0];r->mem=calloc(1,r->bytes+16);if(init&&init[0])memcpy(r->mem,(void *)init[0],r->bytes);
 fprintf(stderr,"D3D11_PROBE CreateBuffer #%u bytes=%u usage=%u bind=%#x cpu=%#x misc=%#x stride=%u init=%d\n",r->id,desc[0],desc[1],desc[2],desc[3],desc[4],desc[5],init!=0);
 if(out)*out=r;return 0;}
static uint32_t d3d_create_tex2d(struct d3d_object *dev,const uint32_t *desc,const uintptr_t *init,struct d3d_res **out){(void)dev;
 struct d3d_res *r=d3d_new(D3K_TEX2D);memcpy(r->desc,desc,44);r->pitch=desc[0]*d3d_fmt_bytes(desc[4]);r->bytes=(size_t)r->pitch*desc[1];r->mem=calloc(1,r->bytes+16);
 if(init&&init[0])for(uint32_t y=0;y<desc[1];y++)memcpy(r->mem+(size_t)y*r->pitch,(uint8_t *)init[0]+(size_t)y*init[1],r->pitch);
 fprintf(stderr,"D3D11_PROBE CreateTexture2D #%u %ux%u mips=%u arr=%u %s samples=%u usage=%u bind=%#x cpu=%#x misc=%#x init=%d\n",r->id,desc[0],desc[1],desc[2],desc[3],d3d_fmt(desc[4]),desc[5],desc[7],desc[8],desc[9],desc[10],init!=0);
 if(out)*out=r;return 0;}
static uint32_t d3d_create_view(int kind,struct d3d_res *res,const uint32_t *desc,struct d3d_res **out){
 struct d3d_res *r=d3d_new(kind);r->resource=res;res->refs++;if(desc)memcpy(r->desc,desc,32);
 fprintf(stderr,"D3D11_PROBE Create%s #%u of %s#%u desc=%s fmt=%u dim=%u\n",d3k_names[kind],r->id,d3k_names[res->kind],res->id,desc?"yes":"null",desc?desc[0]:0,desc?desc[1]:0);
 if(out)*out=r;return 0;}
static uint32_t d3d_create_srv(struct d3d_object *d,struct d3d_res *res,const uint32_t *desc,struct d3d_res **out){(void)d;return d3d_create_view(D3K_SRV,res,desc,out);}
static uint32_t d3d_create_uav(struct d3d_object *d,struct d3d_res *res,const uint32_t *desc,struct d3d_res **out){(void)d;return d3d_create_view(D3K_UAV,res,desc,out);}
static uint32_t d3d_create_rtv(struct d3d_object *d,struct d3d_res *res,const uint32_t *desc,struct d3d_res **out){(void)d;return d3d_create_view(D3K_RTV,res,desc,out);}
static uint32_t d3d_create_shader(int kind,const void *code,size_t len,struct d3d_res **out){
 struct d3d_res *r=d3d_new(kind);uint8_t h[32];private_sha256(code,len,h);for(int i=0;i<8;i++)snprintf(r->sha+2*i,3,"%02x",h[i]);
 fprintf(stderr,"D3D11_PROBE Create%s #%u sha=%s len=%u\n",d3k_names[kind],r->id,r->sha,(unsigned)len);if(out)*out=r;return 0;}
static uint32_t d3d_create_vs(struct d3d_object *d,const void *c,size_t n,uintptr_t l,struct d3d_res **o){(void)d;(void)l;return d3d_create_shader(D3K_VS,c,n,o);}
static uint32_t d3d_create_ps(struct d3d_object *d,const void *c,size_t n,uintptr_t l,struct d3d_res **o){(void)d;(void)l;return d3d_create_shader(D3K_PS,c,n,o);}
static uint32_t d3d_create_cs(struct d3d_object *d,const void *c,size_t n,uintptr_t l,struct d3d_res **o){(void)d;(void)l;return d3d_create_shader(D3K_CS,c,n,o);}
static uint32_t d3d_create_state(int kind,const uint32_t *desc,unsigned words,struct d3d_res **out){struct d3d_res *r=d3d_new(kind);if(desc)memcpy(r->desc,desc,4*words);
 fprintf(stderr,"D3D11_PROBE Create%s #%u",d3k_names[kind],r->id);for(unsigned i=0;desc&&i<words;i++)fprintf(stderr," %#x",desc[i]);fputc('\n',stderr);if(out)*out=r;return 0;}
static uint32_t d3d_create_sampler(struct d3d_object *d,const uint32_t *desc,struct d3d_res **o){(void)d;return d3d_create_state(D3K_SAMPLER,desc,13,o);}
static uint32_t d3d_create_blend(struct d3d_object *d,const uint32_t *desc,struct d3d_res **o){(void)d;return d3d_create_state(D3K_BLEND,desc,2+8*8,o);}
static uint32_t d3d_create_rast(struct d3d_object *d,const uint32_t *desc,struct d3d_res **o){(void)d;return d3d_create_state(D3K_RAST,desc,10,o);}
static uint32_t d3d_create_query(struct d3d_object *d,const uint32_t *desc,struct d3d_res **o){(void)d;return d3d_create_state(D3K_QUERY,desc,2,o);}
static uint32_t d3d_create_layout(struct d3d_object *d,const uint32_t *descs,uint32_t n,const void *c,size_t len,struct d3d_res **o){(void)d;(void)c;(void)len;
 fprintf(stderr,"D3D11_PROBE CreateInputLayout elements=%u\n",n);for(uint32_t i=0;i<n;i++){const uint32_t *e=descs+7*i;fprintf(stderr,"  elem %s idx=%u fmt=%u slot=%u off=%u\n",(const char *)(uintptr_t)e[0],e[1],e[2],e[3],e[4]);}
 return d3d_create_state(D3K_LAYOUT,NULL,0,o);}
static void d3d_get_context(struct d3d_object *d,struct d3d_object **out){(void)d;if(out)*out=&d3d_context;}
static uint32_t d3d_feature_level(struct d3d_object *d){(void)d;return 0xb000;}
static uint32_t d3d_check_format(struct d3d_object *d,uint32_t f,uint32_t *out){(void)d;fprintf(stderr,"D3D11_PROBE CheckFormatSupport %u\n",f);if(out)*out=0xffffffffu;return 0;}
/* context */
static void d3d_log_list(const char *what,uint32_t start,uint32_t n,struct d3d_res *const *v){
 fprintf(stderr,"D3D11_PROBE %s start=%u n=%u:",what,start,n);for(uint32_t i=0;v&&i<n;i++)fprintf(stderr," %s#%u",v[i]?d3k_names[v[i]->kind]:"null",v[i]?v[i]->id:0);fputc('\n',stderr);}
#define D3D_LIST(name) static void d3d_ctx_##name(struct d3d_object *c,uint32_t s,uint32_t n,struct d3d_res *const *v){(void)c;d3d_log_list(#name,s,n,v);}
D3D_LIST(VSSetConstantBuffers)D3D_LIST(PSSetShaderResources)D3D_LIST(PSSetSamplers)D3D_LIST(PSSetConstantBuffers)D3D_LIST(VSSetShaderResources)D3D_LIST(VSSetSamplers)
D3D_LIST(CSSetShaderResources)D3D_LIST(CSSetSamplers)D3D_LIST(CSSetConstantBuffers)
static void d3d_ctx_cs_uav(struct d3d_object *c,uint32_t s,uint32_t n,struct d3d_res *const *v,const uint32_t *counts){(void)c;(void)counts;d3d_log_list("CSSetUnorderedAccessViews",s,n,v);}
static void d3d_ctx_set_shader(const char *w,struct d3d_res *sh){fprintf(stderr,"D3D11_PROBE %s %s\n",w,sh?sh->sha:"null");}
static void d3d_ctx_vs(struct d3d_object *c,struct d3d_res *s,uintptr_t a,uint32_t n){(void)c;(void)a;(void)n;d3d_ctx_set_shader("VSSetShader",s);}
static void d3d_ctx_ps(struct d3d_object *c,struct d3d_res *s,uintptr_t a,uint32_t n){(void)c;(void)a;(void)n;d3d_ctx_set_shader("PSSetShader",s);}
static void d3d_ctx_cs(struct d3d_object *c,struct d3d_res *s,uintptr_t a,uint32_t n){(void)c;(void)a;(void)n;d3d_ctx_set_shader("CSSetShader",s);}
static void d3d_ctx_draw(struct d3d_object *c,uint32_t n,uint32_t s){(void)c;fprintf(stderr,"D3D11_PROBE Draw %u %u\n",n,s);}
static void d3d_ctx_dispatch(struct d3d_object *c,uint32_t x,uint32_t y,uint32_t z){(void)c;fprintf(stderr,"D3D11_PROBE Dispatch %u %u %u\n",x,y,z);}
static uint32_t d3d_ctx_map(struct d3d_object *c,struct d3d_res *r,uint32_t sub,uint32_t type,uint32_t flags,uintptr_t *out){(void)c;
 fprintf(stderr,"D3D11_PROBE Map %s#%u sub=%u type=%u flags=%u\n",d3k_names[r->kind],r->id,sub,type,flags);
 if(out){out[0]=(uintptr_t)r->mem;out[1]=r->kind==D3K_TEX2D?r->pitch:(uint32_t)r->bytes;out[2]=(uint32_t)r->bytes;}return 0;}
static void d3d_ctx_unmap(struct d3d_object *c,struct d3d_res *r,uint32_t sub){(void)c;fprintf(stderr,"D3D11_PROBE Unmap %s#%u sub=%u\n",d3k_names[r->kind],r->id,sub);}
static void d3d_ctx_om(struct d3d_object *c,uint32_t n,struct d3d_res *const *v,struct d3d_res *ds){(void)c;(void)ds;d3d_log_list("OMSetRenderTargets",0,n,v);}
static void d3d_ctx_viewports(struct d3d_object *c,uint32_t n,const float *v){(void)c;fprintf(stderr,"D3D11_PROBE RSSetViewports n=%u %g %g %g %g\n",n,n?v[0]:0,n?v[1]:0,n?v[2]:0,n?v[3]:0);}
static void d3d_ctx_topology(struct d3d_object *c,uint32_t t){(void)c;fprintf(stderr,"D3D11_PROBE IASetPrimitiveTopology %u\n",t);}
static void d3d_ctx_layout(struct d3d_object *c,struct d3d_res *l){(void)c;fprintf(stderr,"D3D11_PROBE IASetInputLayout #%u\n",l?l->id:0);}
static void d3d_ctx_vb(struct d3d_object *c,uint32_t s,uint32_t n,struct d3d_res *const *v,const uint32_t *st,const uint32_t *off){(void)c;(void)st;(void)off;d3d_log_list("IASetVertexBuffers",s,n,v);}
static void d3d_ctx_copy(struct d3d_object *c,struct d3d_res *d,struct d3d_res *s){(void)c;fprintf(stderr,"D3D11_PROBE CopyResource %s#%u <- %s#%u\n",d3k_names[d->kind],d->id,d3k_names[s->kind],s->id);
 if(d->mem&&s->mem)memcpy(d->mem,s->mem,d->bytes<s->bytes?d->bytes:s->bytes);}
static void d3d_ctx_copyregion(struct d3d_object *c,struct d3d_res *d,uint32_t ds,uint32_t x,uint32_t y,uint32_t z,struct d3d_res *s,uint32_t ss,const uint32_t *box){(void)c;(void)z;
 fprintf(stderr,"D3D11_PROBE CopySubresourceRegion %s#%u(%u) at %u,%u <- %s#%u(%u) box=%s\n",d3k_names[d->kind],d->id,ds,x,y,d3k_names[s->kind],s->id,ss,box?"yes":"null");}
static void d3d_ctx_update(struct d3d_object *c,struct d3d_res *d,uint32_t sub,const uint32_t *box,const void *src,uint32_t pitch,uint32_t depth){(void)c;(void)depth;
 fprintf(stderr,"D3D11_PROBE UpdateSubresource %s#%u sub=%u box=%s pitch=%u\n",d3k_names[d->kind],d->id,sub,box?"yes":"null",pitch);(void)src;}
static void d3d_ctx_clear_rtv(struct d3d_object *c,struct d3d_res *v,const float *col){(void)c;fprintf(stderr,"D3D11_PROBE ClearRenderTargetView #%u %g %g %g %g\n",v->id,col[0],col[1],col[2],col[3]);}
static void d3d_ctx_void(struct d3d_object *c){(void)c;}
static void d3d_ctx_flush(struct d3d_object *c){(void)c;fprintf(stderr,"D3D11_PROBE Flush\n");}
static void d3d_ctx_state(struct d3d_object *c,struct d3d_res *s){(void)c;fprintf(stderr,"D3D11_PROBE SetState %s#%u\n",s?d3k_names[s->kind]:"null",s?s->id:0);}
static void d3d_ctx_blend(struct d3d_object *c,struct d3d_res *s,const float *f,uint32_t m){(void)c;(void)f;(void)m;d3d_ctx_state(c,s);}
static void d3d_ctx_begin(struct d3d_object *c,struct d3d_res *q){(void)c;fprintf(stderr,"D3D11_PROBE Begin #%u\n",q->id);}
static void d3d_ctx_end(struct d3d_object *c,struct d3d_res *q){(void)c;fprintf(stderr,"D3D11_PROBE End #%u\n",q->id);}
static uint32_t d3d_ctx_getdata(struct d3d_object *c,struct d3d_res *q,void *data,uint32_t size,uint32_t flags){(void)c;(void)flags;fprintf(stderr,"D3D11_PROBE GetData #%u size=%u\n",q->id,size);if(data)memset(data,0,size);return 0;}
static void d3d_install_recorder(void){
 d3d_obj_vtbl[0]=(uintptr_t)d3d_obj_qi;d3d_obj_vtbl[1]=(uintptr_t)d3d_obj_addref;d3d_obj_vtbl[2]=(uintptr_t)d3d_obj_release;d3d_obj_vtbl[3]=(uintptr_t)d3d_obj_getdevice;
 d3d_obj_vtbl[4]=d3d_obj_vtbl[5]=d3d_obj_vtbl[6]=(uintptr_t)d3d_obj_private;d3d_obj_vtbl[7]=(uintptr_t)d3d_obj_slot7;d3d_obj_vtbl[8]=(uintptr_t)d3d_obj_slot8;
 d3d_obj_vtbl[9]=(uintptr_t)d3d_obj_slot9;d3d_obj_vtbl[10]=(uintptr_t)d3d_obj_slot10;
 uintptr_t *D=d3d_device_vtbl,*C=d3d_context_vtbl;
 D[3]=(uintptr_t)d3d_create_buffer;D[5]=(uintptr_t)d3d_create_tex2d;D[7]=(uintptr_t)d3d_create_srv;D[8]=(uintptr_t)d3d_create_uav;D[9]=(uintptr_t)d3d_create_rtv;
 D[11]=(uintptr_t)d3d_create_layout;D[12]=(uintptr_t)d3d_create_vs;D[15]=(uintptr_t)d3d_create_ps;D[18]=(uintptr_t)d3d_create_cs;D[20]=(uintptr_t)d3d_create_blend;
 D[22]=(uintptr_t)d3d_create_rast;D[23]=(uintptr_t)d3d_create_sampler;D[24]=(uintptr_t)d3d_create_query;D[29]=(uintptr_t)d3d_check_format;
 D[37]=(uintptr_t)d3d_feature_level;D[40]=(uintptr_t)d3d_get_context;
 C[7]=(uintptr_t)d3d_ctx_VSSetConstantBuffers;C[8]=(uintptr_t)d3d_ctx_PSSetShaderResources;C[9]=(uintptr_t)d3d_ctx_ps;C[10]=(uintptr_t)d3d_ctx_PSSetSamplers;
 C[11]=(uintptr_t)d3d_ctx_vs;C[13]=(uintptr_t)d3d_ctx_draw;C[14]=(uintptr_t)d3d_ctx_map;C[15]=(uintptr_t)d3d_ctx_unmap;C[16]=(uintptr_t)d3d_ctx_PSSetConstantBuffers;
 C[17]=(uintptr_t)d3d_ctx_layout;C[18]=(uintptr_t)d3d_ctx_vb;C[24]=(uintptr_t)d3d_ctx_topology;C[25]=(uintptr_t)d3d_ctx_VSSetShaderResources;C[26]=(uintptr_t)d3d_ctx_VSSetSamplers;
 C[27]=(uintptr_t)d3d_ctx_begin;C[28]=(uintptr_t)d3d_ctx_end;C[29]=(uintptr_t)d3d_ctx_getdata;C[33]=(uintptr_t)d3d_ctx_om;C[35]=(uintptr_t)d3d_ctx_blend;
 C[41]=(uintptr_t)d3d_ctx_dispatch;C[43]=(uintptr_t)d3d_ctx_state;C[44]=(uintptr_t)d3d_ctx_viewports;C[46]=(uintptr_t)d3d_ctx_copyregion;C[47]=(uintptr_t)d3d_ctx_copy;
 C[48]=(uintptr_t)d3d_ctx_update;C[50]=(uintptr_t)d3d_ctx_clear_rtv;C[67]=(uintptr_t)d3d_ctx_CSSetShaderResources;C[68]=(uintptr_t)d3d_ctx_cs_uav;
 C[69]=(uintptr_t)d3d_ctx_cs;C[70]=(uintptr_t)d3d_ctx_CSSetSamplers;C[71]=(uintptr_t)d3d_ctx_CSSetConstantBuffers;C[108]=(uintptr_t)d3d_ctx_void;C[109]=(uintptr_t)d3d_ctx_flush;
}
/* HRESULT D3D11CreateDevice(adapter,driverType,software,flags,levels,nLevels,sdk,ppDevice,pLevel,ppContext) */
static __attribute__((unused)) uint32_t private_d3d11_create_device(uintptr_t adapter,uint32_t driver,uintptr_t software,uint32_t flags,const uint32_t *levels,uint32_t count,
 uint32_t sdk,struct d3d_object **device,uint32_t *level,struct d3d_object **context){
 fprintf(stderr,"D3D11_PROBE D3D11CreateDevice adapter=%#x driver=%u flags=%#x levels=%u first=%#x sdk=%u\n",(unsigned)adapter,driver,flags,count,count&&levels?levels[0]:0,sdk);
 (void)software;d3d_install();d3d_install_recorder();
 if(device)*device=&d3d_device;if(context)*context=&d3d_context;if(level)*level=0xb000;return 0;
}
#ifdef PRIVATE_D3D11_GLES
#include "private_d3d11_gles.h"
#define PRIVATE_D3D11_CREATE private_d3d11_gles_create
#else
#define PRIVATE_D3D11_CREATE private_d3d11_create_device
#endif
#endif
