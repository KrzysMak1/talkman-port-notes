#define _GNU_SOURCE
#include <assert.h>
#include <stdio.h>
#include <string.h>
#include <sys/socket.h>
#include <unistd.h>
#include "lsc_client.h"
#include "winsrgb_diag.h"

enum server { EXTENDED, LEGACY, WRONG_SEQUENCE, SHORT_PACKET };
static enum server server;
static uint32_t last_magic, last_sequence;
static int last_fd, id = 100;
static const char *prop = "";

int __system_property_get(const char *name, char *value)
{
    assert(!strcmp(name, "persist.camera.talkman.winsrgb"));
    strcpy(value, prop);
    return strlen(prop);
}
int __wrap_socket(int domain, int type, int protocol)
{
    assert(domain == AF_UNIX && type == (SOCK_SEQPACKET | SOCK_CLOEXEC) && !protocol);
    return ++id;
}
int __wrap_setsockopt(int fd, int level, int name, const void *value, socklen_t len)
{
    assert(fd > 100 && level == SOL_SOCKET && value && len);
    assert(name == SO_RCVTIMEO || name == SO_SNDTIMEO);
    return 0;
}
int __wrap_connect(int fd, const struct sockaddr *address, socklen_t len)
{
    assert(fd > 100 && address->sa_family == AF_UNIX && len);
    return 0;
}
int __wrap_getsockopt(int fd, int level, int name, void *data, socklen_t *size)
{
    assert(fd > 100 && level == SOL_SOCKET && name == SO_PEERCRED);
    assert(*size >= sizeof(struct ucred));
    *(struct ucred *)data = (struct ucred){.uid = 1006};
    return 0;
}
int __wrap_close(int fd)
{
    assert(fd > 100);
    return 0;
}
ssize_t __wrap_send(int fd, const void *data, size_t size, int flags)
{
    assert(size == sizeof(struct color_original_request) && flags == MSG_NOSIGNAL);
    const struct color_original_request *r = data;
    assert(r->analog_q8 == 512 && r->digital_q8 == 300 && r->original_awb[111] == 0x7f);
    last_fd = fd;
    last_magic = r->magic;
    assert(r->sequence != last_sequence);
    last_sequence = r->sequence;
    return size;
}
ssize_t __wrap_recv(int fd, void *data, size_t size, int flags)
{
    int extended = last_magic == COLOR_SRGB_VIEW_MAGIC || last_magic == COLOR_SRGB_STILL_MAGIC;
    assert(fd == last_fd && flags == MSG_TRUNC);
    assert(size == (extended ? 88 : 52));
    if (server == LEGACY && extended)
        return 0;
    struct color_srgb_reply reply = {
        .plain = {.magic = last_magic, .sequence = last_sequence,
                  .matrix = {16384, 0, 0, 0, 16384, 0, 0, 0, 16384}},
        .full = {20000, -1, 0, 2, 30000, 0, 0, -3, 40000},
    };
    if (server == WRONG_SEQUENCE)
        reply.plain.sequence++;
    if (server == SHORT_PACKET)
        size -= 4;
    memcpy(data, &reply, size);
    return size;
}

int main(void)
{
    assert(!winsrgb_enabled());
    prop = "0";
    assert(!winsrgb_enabled());
    prop = "10";
    assert(!winsrgb_enabled());
    prop = "1";
    assert(winsrgb_enabled());

    struct color_original_request q = {
        .magic = COLOR_ORIGINAL_VIEW_MAGIC, .analog_q8 = 512, .digital_q8 = 300,
        .original_awb = {[111] = 0x7f},
    };
    struct color_reply plain;
    struct color_srgb_reply full;
    assert(!talkman_original_color_query(0, &q, &plain));
    int rear_legacy_fd = last_fd;
    assert(!talkman_srgb_query(0, &q, &full));
    assert(last_fd != rear_legacy_fd && last_magic == COLOR_SRGB_VIEW_MAGIC);
    assert(full.full[8] == 40000 && full.plain.matrix[8] == 16384);

    q.magic = COLOR_ORIGINAL_STILL_MAGIC;
    assert(!talkman_srgb_query(1, &q, &full));
    assert(last_magic == COLOR_SRGB_STILL_MAGIC);
    server = LEGACY;
    assert(talkman_srgb_query(0, &q, &full) == -1);
    assert(!talkman_original_color_query(0, &q, &plain));
    assert(last_fd == rear_legacy_fd && last_magic == COLOR_ORIGINAL_STILL_MAGIC);
    server = WRONG_SEQUENCE;
    assert(talkman_srgb_query(1, &q, &full) == -1);
    server = SHORT_PACKET;
    assert(talkman_original_color_query(1, &q, &plain) == -1);
    assert(talkman_srgb_query(2, &q, &full) == -1);
    q.magic = 0;
    assert(talkman_srgb_query(0, &q, &full) == -1);

    puts("PASS property, legacy/view/still, separate fallback, malformed replies, invalid sensor");
}
