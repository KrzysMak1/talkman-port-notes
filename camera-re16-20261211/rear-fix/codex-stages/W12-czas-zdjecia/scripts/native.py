# Recreate edits from W11 backups locally, never overwrite parallel changes.
from pathlib import Path
w=Path(__file__).resolve().parents[1]
a=Path('android-19/device/msft/talkman/camera/windows_arc')
def change(p,pairs):
    src=(w/'orig'/p).read_text()
    out=src
    for old,new in pairs:
        assert out.count(old)==1,(old,out.count(old))
        out=out.replace(old,new)
    assert p.read_text() in (src,out)
    p.write_text(out)
change(a/'../QCamera2/HAL3/QCamera3Channel.cpp', [('    /* Move this back down once verified */\n    if (mRawDump)', '''    char shot[PROPERTY_VALUE_MAX];
    if (property_get("persist.vendor.camera.talkman.re16.shottime", shot, "0") == 1 && shot[0]=='1') {
        struct timespec t;
        clock_gettime(CLOCK_MONOTONIC, &t);
        ALOGI("RE16_SHOT_TIME stage=raw_hal us=%lld frame=%u",
              (long long)t.tv_sec*1000000+t.tv_nsec/1000, super_frame->bufs[0]->frame_idx);
    }
    /* Move this back down once verified */
    if (mRawDump)''')])
change(a/'talkman_icarosd.c',[('    for(unsigned k=0;k<count&&!check;k++){check=check_packet', '''    if(prop_on("persist.vendor.camera.talkman.re16.shottime"))
     LOG("RE16_SHOT_TIME stage=raw_daemon us=%llu seq=%u",(unsigned long long)now_us(),q.sequence);
    for(unsigned k=0;k<count&&!check;k++){check=check_packet''')])
opts=['shottime','rawfd','arcpbo','arccache','arcreserve']
change(a/'talkman_arc_worker_mgr.inc',[('    const int warm = prop_on(ARC_PREWARM_PROP);','''    const int warm = prop_on(ARC_PREWARM_PROP);
'''+''.join('    const int w12_'+o+' = prop_on("persist.vendor.camera.talkman.re16.'+o+'");\n' for o in opts)+'''    // Two RAW-sized buffers including page rounding. Keep W2 headroom.
    const int reserve_ok = avail_kb >= ARC_WORKER_MIN_AVAIL_MEM_KB + (camera ? 20480u : 79872u);
'''),('        if (warm) setenv(',''.join('        if (w12_'+o+(' && reserve_ok' if o=='arcreserve' else '')+') setenv("W12_'+o+'", "1", 1);\n' for o in opts)+'        if (warm) setenv(')])
change(a/'talkman_icaros_worker.c',[
('#include <sys/resource.h>','#include <sys/resource.h>\n#include <sys/mman.h>'),
('static int worker_feedopt, worker_warm;', '''static int worker_feedopt, worker_warm;
static int shot_time, raw_fd, pbo_flush, program_cache;
static uint64_t read_end_us;
static uint8_t *reserve_packet;
static size_t reserve_capacity;
static void reserve_job(unsigned camera)
{
    if (!getenv("W12_arcreserve") || raw_fd) return;
    size_t n = 64 + (camera ? 2592u*1944 : 5344u*3744)*2;
    uint8_t *mem = malloc(n+31);
    if (!mem) return;
    // Keep a single pre-touched region. Offset 8 aligns the plane after header 56.
    reserve_packet = (uint8_t *)(((uintptr_t)mem+31)&~(uintptr_t)31) + 8;
    reserve_capacity = n-8;
    for (size_t i=0;i<reserve_capacity;i+=4096) ((volatile uint8_t *)reserve_packet)[i]=0;
    ((volatile uint8_t *)reserve_packet)[reserve_capacity-1]=0;
    reserve_base = mem;
}
static void release_job(void)
{
    free(reserve_base);
    reserve_base = reserve_packet = NULL;
    reserve_capacity = 0;
}'''.replace('static uint8_t *reserve_packet;', 'static uint8_t *reserve_packet, *reserve_base;')),
('    uint8_t *p = malloc(n);','    uint8_t *p = n <= reserve_capacity ? reserve_packet : malloc(n);'),
('            free(p);\n            return NULL;','            if (p != reserve_packet) free(p);\n            return NULL;'),
('    raw = private_aligned_malloc(bytes, 32);','''    const int borrowed = arg->packet == reserve_packet || arg->direct_raw;
    raw = borrowed ? (uint16_t *)(arg->packet+56) : private_aligned_malloc(bytes, 32);'''),
('    memcpy(raw, arg->packet + 56, bytes);','    if (!borrowed) memcpy(raw, arg->packet + 56, bytes);'),
('    if (raw)\n        private_guarded_free(raw);','    if (raw && !borrowed)\n        private_guarded_free(raw);'),
('    size_t packet_bytes;', '    size_t packet_bytes;\n    int direct_raw;'),
('    uint64_t t_feed = worker_tick_us();','''    read_end_us = 0;
    uint64_t t_feed = worker_tick_us();
    if (shot_time) WLOG("RE16_SHOT_TIME stage=feed_begin us=%llu seq=%u borrowed=%d",
                        (unsigned long long)t_feed,arg->sequence,borrowed);'''),
('    uint64_t t_fed = worker_tick_us();','''    uint64_t t_fed = worker_tick_us();
    if (shot_time) {
        if (read_end_us) WLOG("RE16_SHOT_TIME stage=read_end us=%llu seq=%u",
                              (unsigned long long)read_end_us,arg->sequence);
        WLOG("RE16_SHOT_TIME stage=feed_end us=%llu seq=%u",(unsigned long long)t_fed,arg->sequence);
    }'''),
('        uint8_t *pkt = read_whole_fd(fds[0], &pkt_bytes);','''        void *mapping = MAP_FAILED;
        if (raw_fd) {
            // Freeze after the daemon has filled gains. No mutable aliases or SIGBUS on shrink.
            struct stat sb;
            if (fcntl(fds[0],F_ADD_SEALS,F_SEAL_WRITE|F_SEAL_GROW|F_SEAL_SHRINK)==0 &&
                !fstat(fds[0],&sb) && sb.st_size>=56 && sb.st_size<=64000000) {
                pkt_bytes = (size_t)sb.st_size;
                mapping = mmap(NULL,pkt_bytes,PROT_READ|PROT_WRITE,MAP_PRIVATE,fds[0],0);
            }
        }
        uint8_t *pkt = mapping==MAP_FAILED ? read_whole_fd(fds[0], &pkt_bytes) : mapping;'''),
('            .packet_bytes = pkt_bytes,','            .packet_bytes = pkt_bytes,\n            .direct_raw = mapping!=MAP_FAILED,'),
('        worker_run_job(ws, &rarg, &rep);\n        free(pkt);','''        worker_run_job(ws, &rarg, &rep);
        if (mapping!=MAP_FAILED) munmap(mapping,pkt_bytes);
        else if (pkt!=reserve_packet) free(pkt);'''),
('    worker_feedopt = getenv', '''    shot_time = getenv("W12_shottime")!=NULL;
    pbo_flush = getenv("W12_arcpbo")!=NULL;
    raw_fd = getenv("W12_rawfd")!=NULL;
    program_cache = getenv("W12_arccache")!=NULL;
    worker_feedopt = getenv'''),
('            .packet_bytes = pbytes,','            .packet_bytes = pbytes,\n                .direct_raw = raw_fd,'),
('    run_daemon_loop(&ws, listen_fd);','    reserve_job(camera);\n    run_daemon_loop(&ws, listen_fd);\n    release_job();')])
