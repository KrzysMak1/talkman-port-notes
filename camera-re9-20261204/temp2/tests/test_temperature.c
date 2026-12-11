#define _GNU_SOURCE
#include <assert.h>
#include <errno.h>
#include <stdint.h>
#include <stdio.h>
#include <string.h>
#include <unistd.h>
#include <sys/stat.h>
#include <sys/ioctl.h>
#include <sys/wait.h>
#include <time.h>
#define PROP_VALUE_MAX 92

static int mock_ioctl(int fd, unsigned long request, void *arg);
static int mock_close(int fd);
static int mock_fstat(int fd, struct stat *st);
static int mock_clock(clockid_t clock, struct timespec *ts);
static int mock_property(const char *name, char *value);
#define ioctl mock_ioctl
#define fstat mock_fstat
#define clock_gettime mock_clock
#define __system_property_get mock_property
#define SENSOR_ACK_MODEL_TEST
#define TALKMAN_TEMP_TEST
#include "sensor_ack.c"
#undef fstat
#undef clock_gettime

#ifdef TALKMAN_TEMP_TEST_MANUAL
static uint64_t time_us = 10000000;
#endif
static int enabled = 1, kernel_stream, read_result, native_result, enable_result;
static uint16_t raw = 40;
static unsigned enables, reads;
static int rear_identity = 11;
static int original_close(int fd) { return close(fd); }

static int mock_fstat(int fd, struct stat *st)
{
    if (fd != 11 && fd != 12)
        return fstat(fd, st);
    int identity = fd == 11 ? rear_identity : fd;
    *st = (struct stat){.st_mode = S_IFCHR, .st_rdev = identity, .st_ino = identity};
    return 0;
}

static int mock_clock(clockid_t clock, struct timespec *ts)
{
    assert(clock == CLOCK_MONOTONIC);
#ifdef TALKMAN_TEMP_TEST_MANUAL
    ts->tv_sec = time_us / 1000000;
    ts->tv_nsec = (time_us % 1000000) * 1000;
    return 0;
#else
    return clock_gettime(clock, ts);
#endif
}

static int mock_property(const char *name, char *value)
{
    assert(!strcmp(name, TALKMAN_TEMP_PROP));
    if (enabled < 0)
        return 0;
    strcpy(value, enabled ? "1" : "0");
    return 1;
}

static int mock_close(int fd)
{
    if (fd != 11 && fd != 12)
        return original_close(fd);
    if (fd == 11)
        kernel_stream = 0;
    errno = ECHILD;
    return 0;
}

static int mock_ioctl(int fd, unsigned long request, void *arg)
{
    if ((uint32_t)request == TEMP_SENSOR_RELEASE || (uint32_t)request == TEMP_SENSOR_SHUTDOWN) {
        assert(fd == 11 && temp_fd == -1);
        kernel_stream = 0;
        errno = EBUSY;
        return 0;
    }
    assert((uint32_t)request == ACK_IOCTL_TEST);
    struct ack_cfg *cfg = arg;
    if (is_temp_ioctl(arg)) {
        const struct temp_cfg *extra = arg;
        assert(fd == 11 && kernel_stream);
        assert(pthread_mutex_trylock(&temp_guard) == EBUSY);
        if (extra->type == 2) {
            const struct ack_setting *s = extra->setting;
            assert(s->size == 1 && s->addr_type == 2 && s->data_type == 1);
            assert(s->regs[0].address == 0x0138 && s->regs[0].value == 1);
            ++enables;
            errno = EBADF;
            return enable_result;
        }
        struct temp_i2c_read *p = extra->setting;
        assert(extra->type == 1 && p->slave == 0x20 && p->reg == 0x013a && p->data_type == 1);
        p->data = raw;
        ++reads;
        errno = EBADF;
        return read_result;
    }
    errno = EBUSY;
    if (native_result)
        return native_result;
    if (cfg->type == 8)
        strcpy(cfg->value.name, fd == 11 ? "mot_imx230" : "ducati");
    if (fd == 11 && cfg->type == 2) {
        const struct ack_setting *s = cfg->value.setting;
        for (unsigned i = 0; i < s->size; ++i)
            if (s->regs[i].address == 0x0100)
                kernel_stream = s->regs[i].value == 1;
    }
    if (fd == 11 && cfg->type == 4) {
        const struct ack_seq_setting *s = (void *)cfg->value.setting;
        for (unsigned i = 0; i < s->size; ++i) {
            const struct ack_seq_reg *r = s->regs + i;
            if (r->address <= 0x0100 && 0x0100 - r->address < r->size)
                kernel_stream = r->data[0x0100 - r->address] == 1;
        }
    }
    if (fd == 11 && cfg->type == 6)
        kernel_stream = 0;
    return 0;
}

static void call(int fd, uint32_t type, void *setting)
{
    struct ack_cfg cfg = {.type = type, .value.setting = setting};
    assert(tlit0(fd, ACK_IOCTL_TEST, &cfg) == native_result && errno == EBUSY);
}

static void write_reg(int fd, uint16_t address, uint16_t value)
{
    struct ack_reg reg = {address, value, 0};
    struct ack_setting table = {.regs = &reg, .size = 1, .addr_type = 2, .data_type = 1};
    call(fd, 2, &table);
}

#ifdef TALKMAN_TEMP_TEST_MANUAL
static void tick(void)
{
    pthread_mutex_lock(&temp_guard);
    temp_poll();
    pthread_mutex_unlock(&temp_guard);
}

static enum talkman_temp_status lookup(uint64_t frame, int c)
{
    struct talkman_temp_record record;
    enum talkman_temp_status status = talkman_temp_snapshot(&record);
    if (status != TEMP_OK)
        return status;
    struct talkman_temp_sample value;
    status = talkman_temp_select(&record, time_us, frame, &value);
    if (status == TEMP_OK)
        assert(value.celsius == c);
    return status;
}
#endif

int main(int argc, char **argv)
{
    unlink(TALKMAN_TEMP_PATH);
    unlink(TALKMAN_TEMP_PATH ".new");
    if (argc > 1)
        enabled = !strcmp(argv[1], "unset") ? -1 : 0;
    struct ack_cfg info = {.type = 8};
    struct ack_reg ctrl = {0x0100, 1, 0};
    struct ack_setting on = {.regs = &ctrl, .size = 1, .addr_type = 2, .data_type = 1};
    struct ack_cfg config = {.type = 2, .value.setting = &on};
    assert(tlio0(11, ACK_IOCTL_TEST, &info) == 0);
    assert(tlio0(11, ACK_IOCTL_TEST, &config) == 0);
    assert(enables == 0 && reads == 0);
    assert(tlcl0(11) == 0 && errno == ECHILD);
    call(12, 8, NULL);
    write_reg(12, 0x0100, 1);
    assert(enables == 0 && reads == 0);
    native_result = -1;
    write_reg(11, 0x0100, 1);
    native_result = 0;
    assert(enables == 0 && reads == 0);
    write_reg(11, 0x0100, 1);
#ifdef TALKMAN_TEMP_TEST_MANUAL
    if (enabled <= 0) {
        tick();
        assert(!enables && !reads && lookup(time_us, 0) == TEMP_OPEN);
        puts("PASS default off, front ignored, failed start, passive legacy import");
        return 0;
    }
    assert(enables == 1 && reads == 0);
    uint64_t first = time_us;
    time_us += TEMP_WARMUP_US - 1;
    tick();
    assert(reads == 0);
    ++time_us;
    tick();
    assert(reads == 1 && lookup(first, 40) == TEMP_OK);
    uint64_t sample = time_us;
    raw = 0xff;
    time_us += 999999;
    tick();
    assert(reads == 1);
    ++time_us;
    tick();
    assert(reads == 2 && lookup(time_us, -1) == TEMP_OK);
    write_reg(11, 0x0104, 1);
    time_us += 1000000;
    tick();
    assert(reads == 2);
    write_reg(11, 0x0104, 0);
    raw = 0x80;
    tick();
    assert(reads == 3 && lookup(time_us, -1) == TEMP_OK);
    time_us += 1000000;
    read_result = -1;
    tick();
    assert(reads == 4 && lookup(sample, 40) == TEMP_OK);
    ++time_us;
    assert(lookup(time_us, 0) == TEMP_NO_NEAR_SAMPLE);
    read_result = 0;
    raw = 44;
    write_reg(11, 0x0100, 0);
    assert(lookup(sample, 40) == TEMP_OK && lookup(time_us, 0) == TEMP_NO_STREAM);
    tick();
    assert(reads == 4);

    struct ack_seq_reg reg = {.address = 0xff, .data = {0, 1}, .size = 2};
    struct ack_seq_setting seq = {.regs = &reg, .size = 1, .addr_type = 2};
    call(11, 4, &seq);
    time_us += TEMP_WARMUP_US;
    tick();
    assert(reads == 4); /* rate limit survives stop/start */
    time_us = temp_last_read + TALKMAN_TEMP_READ_INTERVAL_US;
    tick();
    assert(reads == 5 && lookup(time_us, 44) == TEMP_OK);
    assert(lookup(sample, 40) == TEMP_OK); /* queued RAW from old generation */
    assert(lookup(time_us + 1, 0) == TEMP_RAW_CLOCK);
    time_us += 20000000;
    for (unsigned i = 0; i < 10; ++i, time_us += 1000000)
        tick();
    assert(lookup(sample, 40) == TEMP_OK); /* HDR second pass after intervening samples */
    assert(reads == 15);
    reg.data[1] = 0;
    call(11, 4, &seq);
    assert(lookup(time_us, 0) == TEMP_NO_STREAM);
    write_reg(11, 0x0100, 1);
    time_us += TEMP_WARMUP_US;
    tick();
    assert(reads == 16);
    ++time_us;
    assert(tlit0(11, TEMP_SENSOR_RELEASE, NULL) == 0 && errno == EBUSY);
    tick();
    assert(reads == 16 && lookup(time_us, 0) == TEMP_NO_STREAM);
    write_reg(11, 0x0100, 1);
    time_us += 1000000;
    tick();
    assert(reads == 17);
    rear_identity = 13;
    time_us += 1000000;
    tick();
    assert(reads == 17 && temp_fd == -1);
    assert(lookup(time_us, 0) == TEMP_NO_STREAM);
    rear_identity = 11;
    write_reg(11, 0x0100, 1);
    enabled = 0;
    tick();
    assert(lookup(sample, 0) == TEMP_OPEN);
    enabled = 1;

    pid_t pid = fork();
    assert(pid >= 0);
    if (!pid) {
        write_reg(11, 0x0100, 1);
        time_us += TEMP_WARMUP_US;
        tick();
        assert(lookup(time_us, 44) == TEMP_OK);
        _exit(0);
    }
    int status;
    assert(waitpid(pid, &status, 0) == pid && WIFEXITED(status) && WEXITSTATUS(status) == 0);
    assert(lookup(sample, 0) == TEMP_UNLOCKED);
    puts("PASS warmup, read budget, static AE, hold, signed/sentinel, delayed HDR, generation bounds, property off, writer exit, fd reuse");
#else
    /* Real condvar and worker, with no native writes to drive the reads. */
    unsigned read_count = 0;
    for (unsigned i = 0; i < 100 && read_count < 2; ++i) {
        usleep(30000);
        pthread_mutex_lock(&temp_guard);
        read_count = reads;
        pthread_mutex_unlock(&temp_guard);
    }
    assert(read_count == 2);
    struct talkman_temp_record record;
    assert(talkman_temp_snapshot(&record) == TEMP_OK && record.count == 2);
    assert(record.samples[1].time_us - record.samples[0].time_us >= 1000000);
    assert(tlcl0(11) == 0 && errno == ECHILD);
    usleep(1100000);
    pthread_mutex_lock(&temp_guard);
    assert(reads == 2 && temp_fd == -1);
    pthread_mutex_unlock(&temp_guard);
    puts("PASS background worker samples with no native writes and stops on close");
#endif
    unlink(TALKMAN_TEMP_PATH);
    return 0;
}
