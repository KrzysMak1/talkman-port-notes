/* Private diagnostic allocator, real storage with checked front/tail guards.
 * Does not forgive corruption, invalid ownership or a duplicate free. On error
 * terminates this isolated test BEFORE libc receives the damaged allocation.
 */
#ifndef TALKMAN_PRIVATE_CRT_MEMORY_H
#define TALKMAN_PRIVATE_CRT_MEMORY_H
#ifdef PRIVATE_FAST_CRT
/* Production allocator for the ARC service: same guard bytes and fatal checks
 * on free, O(1) bookkeeping, no global write scanning (that diagnostic made
 * every memcpy/memset of the original code take a global lock). */
#define PRIVATE_ALIGNED_MEMORY 1
struct private_fast_header{void *base;size_t size;uint32_t magic,pad;};
static unsigned private_memory_used;static size_t private_live_bytes,private_peak_bytes,private_largest_allocation;
static void *private_guard_allocate(size_t size,size_t alignment,uintptr_t origin){
 (void)origin;if(!alignment||(alignment&(alignment-1))||size>256u*1024*1024){errno=ENOMEM;return NULL;}
 if(alignment<16)alignment=16;
 uint8_t *base=malloc(size+alignment+64);if(!base)return NULL;
 uint8_t *p=(uint8_t *)(((uintptr_t)base+32+sizeof(struct private_fast_header)+alignment-1)&~(alignment-1));
 struct private_fast_header *h=(struct private_fast_header *)(p-16-sizeof *h);h->base=base;h->size=size;h->magic=0x5af3c0deu;
 memset(p-16,0xa6,16);memset(p+size,0xd9,16);
 __atomic_add_fetch(&private_memory_used,1,__ATOMIC_RELAXED);size_t live=__atomic_add_fetch(&private_live_bytes,size,__ATOMIC_RELAXED);
 if(live>private_peak_bytes)private_peak_bytes=live;if(size>private_largest_allocation)private_largest_allocation=size;return p;
}
static void *private_guarded_malloc(size_t size){return private_guard_allocate(size,8,0);}
static void *private_guarded_calloc(size_t count,size_t size){if(size&&count>SIZE_MAX/size)return NULL;void *p=private_guard_allocate(count*size,8,0);if(p)memset(p,0,count*size);return p;}
static void *private_aligned_malloc(size_t size,size_t alignment){return private_guard_allocate(size,alignment,0);}
static void private_guarded_free(void *pointer){
 if(!pointer)return;uint8_t *p=pointer;struct private_fast_header *h=(struct private_fast_header *)(p-16-sizeof *h);
 if(h->magic!=0x5af3c0deu){fprintf(stderr,"PRIVATE_INVALID_FREE pointer=%p caller=%p\n",pointer,__builtin_return_address(0));_Exit(91);}
 for(unsigned i=0;i<16;i++)if(p[-16+(int)i]!=0xa6||p[h->size+i]!=0xd9){fprintf(stderr,"PRIVATE_ALLOCATION_CORRUPTION bytes=%u caller=%p\n",(unsigned)h->size,__builtin_return_address(0));_Exit(93);}
 h->magic=0;__atomic_sub_fetch(&private_live_bytes,h->size,__ATOMIC_RELAXED);free(h->base);
}
static void *private_checked_memset(void *pointer,int value,size_t size){return memset(pointer,value,size);}
static void *private_checked_memcpy(void *pointer,const void *source,size_t size){return memcpy(pointer,source,size);}
static void *private_checked_memmove(void *pointer,const void *source,size_t size){return memmove(pointer,source,size);}
#else
#define PRIVATE_ALIGNED_MEMORY 1
#ifndef PRIVATE_ALLOCATION_HISTORY_CAPACITY
#define PRIVATE_ALLOCATION_HISTORY_CAPACITY 16384u
#endif
#if PRIVATE_ALLOCATION_HISTORY_CAPACITY < 16384 || PRIVATE_ALLOCATION_HISTORY_CAPACITY > 65536
#error Private allocation history must remain bounded to 16384..65536 entries
#endif
#ifdef PRIVATE_SIGNAL_SAFE_ALLOCATION_VIEW
#define PRIVATE_ALLOCATION_LIVE _Atomic int
#define PRIVATE_ALLOCATION_COUNT _Atomic unsigned
#else
#define PRIVATE_ALLOCATION_LIVE int
#define PRIVATE_ALLOCATION_COUNT unsigned
#endif
struct private_allocation {void *pointer,*base;size_t size;uintptr_t origin;PRIVATE_ALLOCATION_LIVE live;size_t mapped_size;};
static struct private_allocation private_memory[PRIVATE_ALLOCATION_HISTORY_CAPACITY];static PRIVATE_ALLOCATION_COUNT private_memory_used;
static size_t private_live_bytes,private_peak_bytes,private_largest_allocation;
static pthread_mutex_t private_memory_guard=PTHREAD_MUTEX_INITIALIZER;
#ifdef PRIVATE_ALLOCATION_DIAGNOSTICS
#define PRIVATE_ALLOC_FAIL(reason) fprintf(stderr,"PRIVATE_REAL_ALLOC_FAILURE reason=%s bytes=%u alignment=%u origin=%p entries=%u live_bytes=%u errno=%d\n",reason,(unsigned)size,(unsigned)alignment,(void *)origin,private_memory_used,(unsigned)private_live_bytes,errno)
#else
#define PRIVATE_ALLOC_FAIL(reason) ((void)0)
#endif
static void *private_guard_allocate(size_t size,size_t alignment,uintptr_t origin){
 if(!alignment||(alignment&(alignment-1))){errno=EINVAL;PRIVATE_ALLOC_FAIL("alignment");return NULL;}
 if(size>256u*1024*1024||alignment>1024u*1024){errno=ENOMEM;PRIVATE_ALLOC_FAIL("bounds");return NULL;}
 if(alignment<sizeof(void *))alignment=sizeof(void *);
 size_t mapped_size=0;void *base=NULL;uint8_t *p=NULL;
#ifdef PRIVATE_FRONT_GUARD_PROBE
 if(origin==0x101afbcb&&size==640){
  mapped_size=8192;base=mmap(NULL,mapped_size,PROT_READ|PROT_WRITE,MAP_PRIVATE|MAP_ANONYMOUS,-1,0);if(base==MAP_FAILED)return NULL;p=(uint8_t *)base+4096;
  fprintf(stderr,"PRIVATE_PAGE_GUARD active_for_original_buffer bytes=%u\n",(unsigned)size);
 }else
#endif
 {base=malloc(size+alignment+32);if(!base){PRIVATE_ALLOC_FAIL("libc");return NULL;}p=(uint8_t *)(((uintptr_t)base+16+alignment-1)&~(alignment-1));}
 memset(p-16,0xa6,16);memset(p+size,0xd9,16);if(mapped_size&&mprotect(base,4096,PROT_NONE))_Exit(95);
 pthread_mutex_lock(&private_memory_guard);
 if(private_memory_used==PRIVATE_ALLOCATION_HISTORY_CAPACITY){pthread_mutex_unlock(&private_memory_guard);if(mapped_size)munmap(base,mapped_size);else free(base);errno=ENOMEM;PRIVATE_ALLOC_FAIL("history");return NULL;}
 /* Publish the initialized immutable range before its index becomes visible
  * to the optional signal-safe diagnostic reader. Normal guarded users retain
  * the same mutex, limits, ownership checks and allocation count. */
 unsigned index=private_memory_used;private_memory[index]=(struct private_allocation){p,base,size,origin,1,mapped_size};private_memory_used=index+1;private_live_bytes+=size;
 if(private_live_bytes>private_peak_bytes)private_peak_bytes=private_live_bytes;if(size>private_largest_allocation)private_largest_allocation=size;
 pthread_mutex_unlock(&private_memory_guard);return p;
}
static void *private_guarded_malloc(size_t size){return private_guard_allocate(size,sizeof(void *),(uintptr_t)__builtin_return_address(0));}
static void *private_guarded_calloc(size_t count,size_t size){
 if(size&&count>SIZE_MAX/size){errno=ENOMEM;return NULL;}void *p=private_guard_allocate(count*size,sizeof(void *),(uintptr_t)__builtin_return_address(0));if(p)memset(p,0,count*size);return p;
}
static void *private_aligned_malloc(size_t size,size_t alignment){return private_guard_allocate(size,alignment,(uintptr_t)__builtin_return_address(0));}
static void private_guarded_free(void *pointer){
 if(!pointer)return;uintptr_t caller=(uintptr_t)__builtin_return_address(0);pthread_mutex_lock(&private_memory_guard);
 struct private_allocation *found=NULL;for(unsigned i=private_memory_used;i>0;i--)if(private_memory[i-1].pointer==pointer){found=private_memory+i-1;break;}
 if(!found){fprintf(stderr,"PRIVATE_INVALID_FREE pointer=%p caller=%p\n",pointer,(void *)caller);_Exit(91);}
 if(!found->live){fprintf(stderr,"PRIVATE_DUPLICATE_FREE origin=%p caller=%p bytes=%u\n",(void *)found->origin,(void *)caller,(unsigned)found->size);_Exit(92);}
 uint8_t *p=pointer;
 for(unsigned i=0;i<16;i++)if((!found->mapped_size&&p[-16+(int)i]!=0xa6)||p[found->size+i]!=0xd9){
  fprintf(stderr,"PRIVATE_ALLOCATION_CORRUPTION origin=%p free_caller=%p bytes=%u guard_index=%u front=%02x tail=%02x\n",(void *)found->origin,(void *)caller,(unsigned)found->size,i,found->mapped_size?0:p[-16+(int)i],p[found->size+i]);_Exit(90);
 }
 found->live=0;private_live_bytes-=found->size;void *base=found->base;size_t mapped_size=found->mapped_size;pthread_mutex_unlock(&private_memory_guard);if(mapped_size)munmap(base,mapped_size);else free(base);
}
static void private_check_write(void *pointer,size_t size,uintptr_t caller){
 uintptr_t start=(uintptr_t)pointer;if(size>UINTPTR_MAX-start)_Exit(94);uintptr_t end=start+size;if(!size)return;
 pthread_mutex_lock(&private_memory_guard);
 for(unsigned i=0;i<private_memory_used;i++)if(private_memory[i].live){
  struct private_allocation *a=private_memory+i;uintptr_t p=(uintptr_t)a->pointer;
  if((start<p&&end>p-16)||(start<p+a->size+16&&end>p+a->size)){
   fprintf(stderr,"PRIVATE_WRITE_OUTSIDE_ALLOCATION origin=%p writer=%p bytes=%u write_offset=%d write_size=%u\n",(void *)a->origin,(void *)caller,(unsigned)a->size,(int)(start-p),(unsigned)size);_Exit(93);
  }
 }
 pthread_mutex_unlock(&private_memory_guard);
}
static void *private_checked_memset(void *pointer,int value,size_t size){private_check_write(pointer,size,(uintptr_t)__builtin_return_address(0));return memset(pointer,value,size);}
static void *private_checked_memcpy(void *pointer,const void *source,size_t size){private_check_write(pointer,size,(uintptr_t)__builtin_return_address(0));return memcpy(pointer,source,size);}
static void *private_checked_memmove(void *pointer,const void *source,size_t size){private_check_write(pointer,size,(uintptr_t)__builtin_return_address(0));return memmove(pointer,source,size);}
#endif
#endif
