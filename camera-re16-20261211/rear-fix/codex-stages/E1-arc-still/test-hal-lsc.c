#define _GNU_SOURCE
#include <assert.h>
#include <errno.h>
#include <fcntl.h>
#include <math.h>
#include <stdio.h>
#include <sys/mman.h>
#include <unistd.h>
#include "talkman_arc_hal_lsc.h"

static int mfd_with(const char *name, const void *data, size_t size)
{
    int fd = memfd_create(name, MFD_CLOEXEC);
    assert(fd >= 0);
    assert(write(fd, data, size) == (ssize_t)size);
    return fd;
}

#include "talkman_arc_hal_lsc.inc"

int main(void)
{
    int listener = open_hal_lsc_socket();

    struct talkman_arc_hal_lsc map = { .raw_ns = 12000001112223 };
    for (unsigned i = 0; i < TALKMAN_ARC_LSC_FLOATS; ++i)
        map.gains[i] = 1.0f + i / 1024.0f;
    assert(talkman_arc_lsc_valid(&map));
    float last = map.gains[TALKMAN_ARC_LSC_FLOATS - 1];
    map.gains[TALKMAN_ARC_LSC_FLOATS - 1] = NAN;
    assert(!talkman_arc_lsc_valid(&map));
    map.gains[TALKMAN_ARC_LSC_FLOATS - 1] = last;
    if (listener < 0 && (errno == EPERM || errno == EACCES)) {
        puts("SKIP HAL LSC kernel credentials: sandbox denied SO_PASSCRED");
    } else {
        assert(listener >= 0);
        int sender = socket(AF_UNIX, SOCK_DGRAM | SOCK_CLOEXEC, 0);
        assert(sender >= 0);
        struct sockaddr_un address;
        size_t addr_size = talkman_arc_lsc_address(&address);
        assert(sendto(sender, &map, sizeof(map), 0,
                      (struct sockaddr *)&address, addr_size) == sizeof(map));
        receive_hal_lsc(listener);
        if (getuid() != 1047 && getuid() != 1006)
            assert(next_hal_map == 0);
        else
            assert(next_hal_map == 1);
        close(sender);
        close(listener);
        puts("PASS HAL LSC Unix datagram and kernel UID filter");
    }

    /* A trusted map in the parent ring is inherited across fork. */
    hal_maps[3] = map;
    uint8_t header[56] = {0};
    uint64_t stamp = map.raw_ns + 1, actual = 0;
    memcpy(header + 40, &stamp, sizeof(stamp));
    int packet = mfd_with("packet", header, sizeof(header));
    assert(find_hal_lsc(packet, &actual) < 0 && actual == stamp);
    assert(pwrite(packet, &map.raw_ns, sizeof(map.raw_ns), 40) == sizeof(map.raw_ns));
    int lsc = find_hal_lsc(packet, &actual);
    assert(lsc >= 0 && actual == map.raw_ns);
    float mesh[TALKMAN_ARC_LSC_FLOATS];
    assert(pread(lsc, mesh, sizeof(mesh), 0) == sizeof(mesh));
    assert(!memcmp(mesh, map.gains, sizeof(mesh)));
    close(lsc);
    close(packet);

    puts("PASS HAL LSC full nanosecond matching and exact mesh export");
}
