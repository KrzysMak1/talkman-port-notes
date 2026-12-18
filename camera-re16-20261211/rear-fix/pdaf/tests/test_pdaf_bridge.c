#define _GNU_SOURCE
/* 32-bit host test of af_live_bridge.c / af_measure_event.h PDAF logging (P0-1 & P0-6):
 *  - Verifies pdaforient=2 does NOT suppress PDAF RDI capture or attachment.
 *  - Verifies PDAF_DIVERT uses persist.camera.talkman.pdafconf (default 230, opt-in 120).
 *  - Verifies PDAF_GRID_MISS reports reason=no-rdi-divert when VFE delivers 0 RDI0 buffers
 *    (matching V1-orient2 behavior) instead of failing silently. */
#include <android/log.h>
char test_log[1 << 16];
#include <sys/system_properties.h>
static const char *props[24][2];
static unsigned nprops;
static void setprop(const char *k, const char *v)
{
    for (unsigned i = 0; i < nprops; ++i)
        if (!strcmp(props[i][0], k)) { props[i][1] = v; return; }
    props[nprops][0] = k;
    props[nprops++][1] = v;
}
int __system_property_get(const char *name, char *value)
{
    for (unsigned i = 0; i < nprops; ++i)
        if (!strcmp(props[i][0], name)) { strcpy(value, props[i][1]); return (int)strlen(value); }
    value[0] = 0;
    return 0;
}
#include "../../../../../android-19/device/msft/talkman/camera/windows_af/af_live_bridge.c"
int talkman_aec_timing_v1(unsigned profile, uint64_t start, uint64_t now, unsigned lines,
                          struct talkman_aec_timing *out)
{
    (void)profile; (void)start; (void)now; (void)lines; (void)out;
    return -1;
}
#include <assert.h>
#include <stdio.h>

static void build_raw8_plane(uint8_t *plane, uint8_t conf, int phase)
{
    memset(plane, 0, AF_PD_CLARK_RDI_CAPACITY);
    plane[0] = 0x00; plane[1] = 0x15; plane[2] = 0x55; plane[3] = 0x55;
    for (unsigned i = 0; i < AF_PD_CELLS; ++i) {
        uint8_t *p = plane + 4 * (1 + i);
        if (i == 10 || i == 25 || i == 42) {
            unsigned code = (unsigned)(phase & 0x3ff);
            p[0] = conf;
            p[1] = (uint8_t)((code >> 2) & 0xff);
            p[2] = (uint8_t)(((code & 3u) << 6) | 0x15u);
            p[3] = 0x55;
        } else {
            p[0] = 0x00; p[1] = 0x80; p[2] = 0x15; p[3] = 0x55;
        }
    }
}

static void inject_rdi_divert(struct af_measure_port *m, uint8_t *page_aligned_plane,
                              uint32_t frame, uint32_t identity)
{
    struct v4l2_plane vplane;
    memset(&vplane, 0, sizeof(vplane));
    vplane.bytesused = 0;
    vplane.length = AF_PD_CLARK_RDI_CAPACITY;
    vplane.m.userptr = (unsigned long)(uintptr_t)page_aligned_plane;

    uint8_t divert[0x80];
    memset(divert, 0, sizeof(divert));
    put32(divert, 4, (uint32_t)(uintptr_t)page_aligned_plane);
    put32(divert, 8, (uint32_t)(uintptr_t)page_aligned_plane);
    put32(divert, 0x74, 2);

    struct v4l2_buffer buf;
    memset(&buf, 0, sizeof(buf));
    buf.type = V4L2_BUF_TYPE_VIDEO_CAPTURE_MPLANE;
    buf.memory = V4L2_MEMORY_USERPTR;
    buf.length = 1;
    buf.sequence = frame;
    buf.m.planes = &vplane;
    memcpy(divert + 0x0c, &buf, sizeof(buf));

    uint8_t event[32];
    memset(event, 0, sizeof(event));
    put32(event, 20, (uint32_t)(uintptr_t)divert);
    af_measure_pd_event(m, event, identity);
}

int main(void)
{
    void *plane_mem = NULL;
    assert(posix_memalign(&plane_mem, 4096, AF_PD_CLARK_RDI_CAPACITY) == 0);
    uint8_t *plane = (uint8_t *)plane_mem;
    uint8_t *obj = calloc(1, 0x9000);
    assert(obj != NULL);

    /* Case 1: pdaforient=2 + pdafgrid=1 + pdafconf=0 (stock 230) with conf=160 cells:
     * RDI divert is accepted, attach_pd succeeds, PDAF_DIVERT logs confident=0 confidentMin=0 minConf=230. */
    memset(slots, 0, sizeof(slots));
    memset(measure_ports, 0, sizeof(measure_ports));
    test_log[0] = 0; nprops = 0;
    setprop("persist.camera.talkman.pdaf", "1");
    setprop("persist.camera.talkman.pdafrdi", "1");
    setprop("persist.camera.talkman.pdafgrid", "1");
    setprop("persist.camera.talkman.pdaforient", "2");
    setprop("persist.camera.talkman.pdafconf", "0");

    struct af_live *s = find(obj, 1);
    s->object = obj; s->fd = -1; s->native_pdaf = 1;
    put32(obj, 0x3b64, 2496); put32(obj, 0x3b60, 1872);
    struct af_measure_port *m = measure_ports + (s - slots);
    m->port = (void *)0x1234; m->epoch = 1; m->measured.session = 0x0001000f;

    build_raw8_plane(plane, 160, -180);
    inject_rdi_divert(m, plane, 12, 0x0001000f);
    assert(strstr(test_log, "PDAF_DIVERT frame=12") != NULL);
    assert(strstr(test_log, "phased=3 confident=0 confidentMin=0 minConf=230") != NULL);
    assert(af_measure_pd_reports(s) == 1);

    struct af_pd_sample sample;
    assert(af_measure_attach_pd(s, 12, AF_PD_LAYOUT_DCC12, &sample) == 1);
    assert(sample.layout == AF_PD_LAYOUT_DCC12);
    assert(sample.frame == 12);
    puts("PASS [P0-6/P0-1] pdaforient=2 RDI divert & attach succeed; stock pdafconf=0 reports confident=0 confidentMin=0 minConf=230");

    /* Case 2: pdaforient=2 + pdafconf=1 (minConf=120) with conf=160 cells:
     * PDAF_DIVERT immediately reports confident=3 minConf=120. */
    test_log[0] = 0;
    setprop("persist.camera.talkman.pdafconf", "1");
    inject_rdi_divert(m, plane, 13, 0x0001000f);
    assert(strstr(test_log, "PDAF_DIVERT frame=13") != NULL);
    assert(strstr(test_log, "phased=3 confident=0 confidentMin=3 minConf=120") != NULL);
    assert(af_measure_attach_pd(s, 13, AF_PD_LAYOUT_DCC12, &sample) == 1);
    puts("PASS [P0-1] pdafconf=1 reports confident=0 confidentMin=3 minConf=120 in PDAF_DIVERT");

    /* Case 3: Simulate V1-orient2 (0 RDI0 diverts from VFE): exchange() with pdafgrid=1
     * emits PDAF_GRID_MISS ... orient=2 pdReports=0 reason=no-rdi-divert instead of silence. */
    int sv[2];
    assert(socketpair(AF_UNIX, SOCK_SEQPACKET, 0, sv) == 0);
    s->fd = sv[0];
    m->pd_reports = 0;
    memset(m->pd, 0, sizeof(m->pd));
    s->pd_grid_misses = 0;
    test_log[0] = 0;
    struct af_request q;
    struct af_reply r;
    memset(&q, 0, sizeof(q));
    memset(&r, 0, sizeof(r));
    q.command = 2; q.frame = 20; q.busy = 0;
    /* No responder on sv[1]: send() succeeds after logging PDAF_GRID_MISS, then recv fails
     * once we close sv[1] or set short timeout. Close sv[1] right after? No, close would make
     * send() return EPIPE; instead set 1ms recv timeout on sv[0]. */
    struct timeval tv = {0, 1000};
    setsockopt(sv[0], SOL_SOCKET, SO_RCVTIMEO, &tv, sizeof(tv));
    (void)exchange(s, &q, &r);
    close(sv[1]);
    assert(strstr(test_log, "PDAF_GRID_MISS frame=20 layout=6 rdi=1 orient=2 pdReports=0 size=2496x1872 reason=no-rdi-divert") != NULL);
    puts("PASS [P0-6] PDAF_GRID_MISS logs reason=no-rdi-divert orient=2 when VFE delivers 0 RDI0 buffers");

    /* Case 4 (P0-5): the legacy (non-RDI) PD path is only offered for WIDE frames,
     * so AF_PD_LAYOUT_LEGACY data always carries the WIDE y0=224 origin. A full-frame
     * 5344x4016 non-RDI frame must be refused with reason=layout-unsupported. */
    setprop("persist.camera.talkman.pdafrdi", "0");
    struct { unsigned w, h; const char *reason; } legacy[] = {
        {5344, 4016, "layout-unsupported"}, {4992, 3744, "layout-unsupported"},
        {2496, 1872, "layout-unsupported"}, {5344, 3006, "no-rdi-divert"}, {5344, 3008, "no-rdi-divert"}};
    for (unsigned c = 0; c < sizeof(legacy) / sizeof(legacy[0]); ++c) {
        put32(obj, 0x3b64, legacy[c].w); put32(obj, 0x3b60, legacy[c].h);
        m->pd_reports = 0;
        memset(m->pd, 0, sizeof(m->pd));
        s->pd_grid_misses = 0;
        test_log[0] = 0;
        q.frame = 30 + c;
        assert(socketpair(AF_UNIX, SOCK_SEQPACKET, 0, sv) == 0); /* exchange() closes sv[0] on failure */
        s->fd = sv[0];
        setsockopt(sv[0], SOL_SOCKET, SO_RCVTIMEO, &tv, sizeof(tv));
        (void)exchange(s, &q, &r);
        close(sv[1]);
        char want[160];
        snprintf(want, sizeof(want), "rdi=0 orient=2 pdReports=0 size=%ux%u reason=%s",
                 legacy[c].w, legacy[c].h, legacy[c].reason);
        assert(strstr(test_log, "PDAF_GRID_MISS") != NULL);
        assert(strstr(test_log, want) != NULL);
    }
    puts("PASS [P0-5] non-RDI (LEGACY y0=224) PD path accepted only for 5344x3006/3008 WIDE frames");

    free(obj);
    free(plane_mem);
    puts("ALL BRIDGE PDAF TESTS PASSED");
    return 0;
}
