#define _GNU_SOURCE
#include <assert.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <sys/mman.h>
#include <unistd.h>

static ssize_t test_pwrite(int fd, const void *buf, size_t count, off_t offset);
#define pwrite test_pwrite
#include "talkman_arc_direct_output.inc"
#undef pwrite

static unsigned calls;
static ssize_t test_pwrite(int fd, const void *buf, size_t count, off_t offset)
{
    if (calls++ == 0) {
        errno = EINTR;
        return -1;
    }
    return pwrite(fd, buf, count > 7 ? 7 : count, offset);
}

int main(void)
{
    const char pixels[] = "Analyzer NV12 bytes, including NULs\0 and last byte";
    char received[sizeof(pixels)] = {0};
    const int fd = memfd_create("arc-output-test", MFD_CLOEXEC);
    assert(fd >= 3);
    char descriptor[32];
    snprintf(descriptor, sizeof(descriptor), "%d", fd);
    assert(arc_write_direct(descriptor, pixels, sizeof(pixels)) == 0);
    assert(pread(fd, received, sizeof(received), 0) == sizeof(received));
    assert(memcmp(received, pixels, sizeof(pixels)) == 0);
    assert(lseek(fd, 0, SEEK_END) == sizeof(pixels));
    assert(arc_write_direct("2", pixels, sizeof(pixels)) == -1);
    assert(arc_write_direct("3invalid", pixels, sizeof(pixels)) == -1);
    assert(arc_write_direct("999999999999999999999999", pixels, sizeof(pixels)) == -1);
    close(fd);
    assert(arc_write_direct(descriptor, pixels, sizeof(pixels)) == -1);
    puts("PASS memfd output, exact bytes and size, EINTR, partial and failing writes");
}
