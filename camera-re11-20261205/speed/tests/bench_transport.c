/* Time the daemon's exact wait and copy on recorded Icaros output. */
#define _GNU_SOURCE
#include <stddef.h>
#include <stdint.h>
/* This host test does not execute the ARM32 sensor callbacks. The original
 * assertions are active in the separate ARM32 compilation below. */
#define _Static_assert(...)
#include "../sensors/imx230_long_exposure/clark_sensor_abi.h"
#undef _Static_assert
#define main arc_daemon_main
#include "talkman_icarosd.c"
#undef main
#include <assert.h>

int __android_log_print(int priority, const char *tag, const char *format, ...)
{
    (void)priority;
    (void)tag;
    (void)format;
    return 0;
}

int __system_property_get(const char *name, char *value)
{
    (void)name;
    value[0] = 0;
    return 0;
}

static void equal_bytes(int expected, int actual, off_t start, size_t size)
{
    char a[65536], b[65536];
    for (size_t pos = 0; pos < size;) {
        size_t chunk = size - pos < sizeof(a) ? size - pos : sizeof(a);
        assert(pread(expected, a, chunk, pos) == (ssize_t)chunk);
        assert(pread(actual, b, chunk, start + pos) == (ssize_t)chunk);
        assert(!memcmp(a, b, chunk));
        pos += chunk;
    }
}

int main(int argc, char **argv)
{
    assert(argc == 4);
    int input = open(argv[1], O_RDONLY);
    int dng = open(argv[2], O_RDONLY);
    assert(input >= 0 && dng >= 0);
    struct stat st, dt;
    assert(!fstat(input, &st) && !fstat(dng, &dt));
    assert(st.st_size > 0 && dt.st_size > 0);
    uint64_t *finished = mmap(NULL, 4096, PROT_READ|PROT_WRITE,
                              MAP_SHARED|MAP_ANONYMOUS, -1, 0);
    assert(finished != MAP_FAILED);
    puts("series,mode,pass,wait_tail_us,copy_us,bytes");
    for (int repeat = 0; repeat < 12; repeat++) {
        for (int order = 0; order < 2; order++) {
            enum arcfast_mode mode = (repeat + order) % 2 ? ARCFAST_ON : ARCFAST_TRACE;
            int dest = memfd_create("arc-benchmark", MFD_CLOEXEC);
            assert(dest >= 0);
            for (int pass = 0; pass < 3; pass++) {
                const int is_dng = pass == 2;
                off_t offset = pass == 1 ? st.st_size : 0;
                off_t size = is_dng ? dt.st_size : st.st_size;
                assert(ftruncate(dest, offset + size) == 0);
                uint64_t start = now_ms();
                pid_t pid = fork();
                assert(pid >= 0);
                if (!pid) {
                    usleep(2000 + 1000 * ((repeat * 7 + pass * 3) % 16));
                    *finished = now_us();
                    _exit(0);
                }
                int status = 0;
                struct arc_wait_stats stats = {0};
                assert(arc_wait(pid, start, 1000, &status, mode, &stats) == 0);
                uint64_t copy_start = now_us();
                assert(WIFEXITED(status) && WEXITSTATUS(status) == 0 && !stats.fast_error);
                assert(copy_out(is_dng ? argv[2] : argv[1], dest, is_dng ? 0 : size, offset) == 0);
                uint64_t copy_end = now_us();
                assert(copied_bytes == (size_t)size);
                equal_bytes(is_dng ? dng : input, dest, offset, size);
                if (pass == 1) equal_bytes(input, dest, 0, st.st_size);
                printf("%s,%s,%d,%llu,%llu,%lld\n", argv[3],
                       mode == ARCFAST_ON ? "event" : "poll", pass,
                       (unsigned long long)(copy_start - *finished),
                       (unsigned long long)(copy_end - copy_start), (long long)size);
            }
            close(dest);
        }
    }
    close(input);
    close(dng);
    munmap(finished, 4096);
    return 0;
}
