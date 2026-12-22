// Single-thread fixture. No allocator, HAL callbacks, devices or Android properties.
#include <cassert>
#include <cstdio>
#include <cstring>
#include <pthread.h>
#include "talkman_arc_hal.h"

namespace qcamera {
constexpr int64_t trigger = 10000000000LL;
pthread_mutex_t gLock = PTHREAD_MUTEX_INITIALIZER;
int talkmanZslProp() { return 1; }
uint64_t nowUs() { return trigger / 1000; }
int property_get_int32(const char*, int) { return 0; }
#include "selection.inc"

void history(int64_t delta = 0) {
    static uint8_t dummy;
    for (unsigned i = 0; i < 8; ++i) {
        // Deliberately wrap the physical order. No pixel accesses in this test.
        auto &slot = gZslRaw[(i + 2) % 8];
        slot.packed = &dummy;
        slot.valid = true;
        slot.frameIdx = 100 + i;
        slot.timestampNs = trigger + delta + i * 33333300LL;
        slot.seq = i + 1;
        gZslMeta[i] = {0, 100+i, slot.timestampNs-70814388, 32000000, 35000000, 100, 0, 1};
    }
}

void request(unsigned id, bool flash = false) {
    TalkmanZslCaptureInfo cap{};
    cap.halFrameNumber = id;
    cap.triggerNs = trigger + (id == 42 ? 33333300 : 0);
    cap.flags.zsl_prop = 1;
    cap.flags.flash_active = flash;
    cap.flags.full_fov = 1;
    talkmanZslRegisterCapture(cap);
}

void check(int expected, unsigned id, unsigned frame = 0, int match = 0) {
    ZslRawSlot raw{};
    talkman_zsl_meta_entry meta{};
    TalkmanZslCaptureInfo cap{};
    uint32_t lag = 0, count = 0, pick = 0;
    uint64_t target = 0, diff = 0, epoch = 0;
    int mode = 0;
    pthread_mutex_lock(&gLock);
    int rc = trySelectZslLocked(0, true, &raw, &meta, &cap, &lag, &target,
                                &diff, &count, &pick, &mode, &epoch);
    pthread_mutex_unlock(&gLock);
    printf("rc=%d req=%u raw=%u meta=%u match=%d dt_us=%lld\n", rc, cap.halFrameNumber,
           raw.frameIdx, meta.driver_frame, mode, (long long)(raw.valid ?
           (raw.timestampNs - cap.triggerNs)/1000 : 0));
    assert(rc == expected && cap.halFrameNumber == id);
    assert(raw.frameIdx == frame && mode == match);
    if (!id) assert(cap.triggerSource == TALKMAN_ZSL_TRIG_CAPTURE_CLOCK);
    if (mode == TALKMAN_ZSL_META_TS_DIRECT) assert(meta.driver_frame == 101);
}
}

int main() {
    using namespace qcamera;
    request(1);
    check(TALKMAN_ZSL_SKIP_NO_HISTORY, 1);
    history();
    request(2, true);
    check(TALKMAN_ZSL_SKIP_FLASH, 2);
    request(3);
    check(TALKMAN_ZSL_OK, 3, 100, TALKMAN_ZSL_META_FRAME_IDX);
    history(501000000);
    request(4);
    check(TALKMAN_ZSL_SKIP_NO_HISTORY, 4);
    puts("RISK two outstanding requests 41 flash then 42 normal, callbacks in issue order");
    history();
    request(41, true);
    request(42);
    check(TALKMAN_ZSL_OK, 42, 101, TALKMAN_ZSL_META_FRAME_IDX);
    check(TALKMAN_ZSL_SKIP_FLASH, 41);
    puts("RISK missing request");
    check(TALKMAN_ZSL_OK, 0, 100, TALKMAN_ZSL_META_FRAME_IDX);
    puts("RISK late selection after overwrite");
    history(300000000);
    request(5);
    check(TALKMAN_ZSL_OK, 5, 100, TALKMAN_ZSL_META_FRAME_IDX);
    puts("RISK missing metadata, adjacent id within direct tolerance");
    history();
    memset(gZslMeta, 0, sizeof(gZslMeta));
    gZslMeta[1] = {0, 101, trigger+5000000, 32000000, 35000000, 100, 0, 1};
    request(6);
    check(TALKMAN_ZSL_OK, 6, 100, TALKMAN_ZSL_META_TS_DIRECT);
    puts("PASS N5b controls and reproduction of four risks");
}
