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

static uint64_t time_us = 10000000;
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
    ts->tv_sec = time_us / 1000000;
    ts->tv_nsec = (time_us % 1000000) * 1000;
    return 0;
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

static int sample_before_close_is_absent(void)
{
    struct talkman_temp_sample value;
    return !talkman_temp_read(time_us, time_us, time_us, &value);
}

static int mock_ioctl(int fd, unsigned long request, void *arg)
{
    if ((uint32_t)request == TEMP_SENSOR_RELEASE || (uint32_t)request == TEMP_SENSOR_SHUTDOWN) {
        assert(fd == 11 && sample_before_close_is_absent());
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

static void tick(void) { write_reg(11, 0x0104, 0); }

static int sample(uint64_t frame)
{
    struct talkman_temp_sample value;
    return talkman_temp_read(time_us, frame, frame, &value) ? value.celsius : -128;
}

int main(int argc, char **argv)
{
    if (argc > 1)
        enabled = !strcmp(argv[1], "unset") ? -1 : 0;
    unlink(TALKMAN_TEMP_PATH);
    struct ack_cfg info = {.type = 8};
    struct ack_reg ctrl = {0x0100, 1, 0};
    struct ack_setting on = {.regs = &ctrl, .size = 1, .addr_type = 2, .data_type = 1};
    struct ack_cfg config = {.type = 2, .value.setting = &on};
    assert(tlio0(11, ACK_IOCTL_TEST, &info) == 0);
    assert(tlio0(11, ACK_IOCTL_TEST, &config) == 0); /* Old imports stay passive. */
    ctrl.address = 0x0104;
    ctrl.value = 0;
    assert(tlio0(11, ACK_IOCTL_TEST, &config) == 0);
    assert(enables == 0 && reads == 0);
    assert(tlcl0(11) == 0 && errno == ECHILD);
    call(12, 8, NULL);
    write_reg(12, 0x0100, 1);
    write_reg(12, 0x0104, 0);
    assert(enables == 0 && reads == 0);
    tick();
    native_result = -1;
    write_reg(11, 0x0100, 1);
    native_result = 0;
    assert(enables == 0 && reads == 0);
    write_reg(11, 0x0100, 1);
    if (enabled <= 0) {
        tick();
        assert(enables == 0 && reads == 0 && sample(time_us) == -128);
        puts("PASS default off, front ignored, failed start, passive legacy import");
        return 0;
    }
    assert(enables == 1 && reads == 0);
    tick();
    assert(reads == 1 && sample(time_us) == 40);
    uint64_t first = time_us;
    raw = 0xff;
    time_us += 999999;
    tick();
    assert(reads == 1);
    ++time_us;
    tick();
    assert(reads == 2 && sample(time_us) == -1 && sample(first) == 40);
    assert(sample(time_us + 1) == -128);
    struct talkman_temp_sample bracket;
    assert(talkman_temp_read(time_us, first, time_us, &bracket) && bracket.celsius == 40);
    assert(!talkman_temp_read(time_us, first - 1, time_us, &bracket));
    time_us += 1000000;
    raw = 0x80;
    tick();
    assert(reads == 3 && sample(time_us) == -128 && sample(first) == -128);
    time_us += 1000000;
    read_result = -1;
    tick();
    assert(reads == 4 && sample(time_us) == -128);
    read_result = 0;
    raw = 44;
    write_reg(11, 0x0100, 0);
    tick();
    assert(reads == 4 && sample(time_us) == -128);

    struct ack_seq_reg reg = {.address = 0xff, .data = {0, 1}, .size = 2};
    struct ack_seq_setting seq = {.regs = &reg, .size = 1, .addr_type = 2};
    call(11, 4, &seq);
    tick();
    assert(reads == 4); /* rate limit survives stop/start */
    time_us += 1000000;
    tick();
    assert(reads == 5 && sample(time_us) == 44);
    time_us += 2000001;
    assert(sample(time_us) == -128);
    tick();
    assert(reads == 6 && sample(time_us) == 44);
    reg.data[1] = 0;
    call(11, 4, &seq);
    assert(sample(time_us) == -128);
    tick();
    assert(reads == 6);
    write_reg(11, 0x0100, 1);
    time_us += 1000000;
    tick();
    assert(reads == 7 && sample(time_us) == 44);
    assert(tlcl0(11) == 0 && sample(time_us) == -128);
    time_us += 1000000;
    tick(); /* same device and same integer fd, new open */
    assert(reads == 7);
    enable_result = -1;
    write_reg(11, 0x0100, 1);
    tick();
    assert(reads == 7);
    enable_result = 0;
    write_reg(11, 0x0100, 1);
    write_reg(11, 0x0104, 1);
    assert(reads == 7);
    tick();
    assert(reads == 8);
    native_result = -1;
    call(11, 2, (void *)1);
    native_result = 0;
    assert(sample(time_us) == -128);
    tick();
    assert(reads == 8);
    write_reg(11, 0x0100, 1);
    time_us += 1000000;
    tick();
    assert(reads == 9);
    call(11, 6, NULL);
    assert(sample(time_us) == -128);
    write_reg(11, 0x0100, 1);
    time_us += 1000000;
    tick();
    assert(reads == 10);
    enabled = 0;
    time_us += 1000000;
    tick();
    assert(reads == 10 && sample(time_us) == -128);
    enabled = 1;
    write_reg(11, 0x0100, 1);
    time_us += 1000000;
    tick();
    assert(reads == 11 && sample(time_us) == 44);
    assert(tlit0(11, TEMP_SENSOR_RELEASE, NULL) == 0 && errno == EBUSY);
    tick();
    assert(reads == 11 && sample(time_us) == -128);

    write_reg(11, 0x0100, 1);
    time_us += 1000000;
    tick();
    assert(reads == 12 && sample(time_us) == 44);
    rear_identity = 13;
    time_us += 1000000;
    tick(); /* Same integer, but no longer the verified sensor. */
    assert(reads == 12 && sample(time_us) == -128);
    rear_identity = 11;

    /* After writer death the old file still exists. Its lock does not. */
    pid_t pid = fork();
    assert(pid >= 0);
    if (!pid) {
        write_reg(11, 0x0100, 1);
        tick();
        assert(sample(time_us) == 44);
        _exit(0);
    }
    int status;
    assert(waitpid(pid, &status, 0) == pid && WIFEXITED(status) && WEXITSTATUS(status) == 0);
    assert(access(TALKMAN_TEMP_PATH, F_OK) == 0 && sample(time_us) == -128);
    puts("PASS stream, signed values, 1 Hz, RAW timestamps, lock on writer exit, fd reuse, errors and teardown");
    unlink(TALKMAN_TEMP_PATH);
    return 0;
}
