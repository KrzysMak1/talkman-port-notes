/*
 * Offline-input client adapted from the Lumia port's R02 arc_client_test.c.
 * Reads saved packet files, never opens a camera, and uses the existing ARC IPC.
 */
#define _GNU_SOURCE
#include <errno.h>
#include <fcntl.h>
#include <stdio.h>
#include <string.h>
#include <sys/mman.h>
#include <sys/socket.h>
#include <sys/stat.h>
#include <sys/time.h>
#include <sys/un.h>
#include <unistd.h>
#include "talkman_arc_protocol.h"

static int write_all(int fd, const char *data, size_t size)
{
    while (size) {
        ssize_t n = write(fd, data, size);
        if (n < 0 && errno == EINTR) continue;
        if (n <= 0) return -1;
        size -= (size_t)n;
        data += n;
    }
    return 0;
}

static int transfer(int src, int dst, size_t size)
{
    char block[65536];
    while (size) {
        ssize_t n = read(src, block, size < sizeof(block) ? size : sizeof(block));
        if (n < 0 && errno == EINTR) continue;
        if (n <= 0 || write_all(dst, block, n)) return -1;
        size -= (size_t)n;
    }
    return 0;
}

int main(int argc, char **argv)
{
    if (argc < 4) return 64;
    unsigned mode = 0, count = 1, artistic = 0, camera = 0;
    if (!strcmp(argv[1], "front")) camera = 1;
    else if (!strcmp(argv[1], "fnf")) { mode = 2; count = 2; }
    else if (!strcmp(argv[1], "hdr") || !strcmp(argv[1], "artistic")) {
        mode = 3;
        count = 3;
        artistic = !strcmp(argv[1], "artistic");
    } else if (strcmp(argv[1], "arc")) return 64;
    if (argc != (int)count + 3) return 64;

    int fds[4];
    uint32_t bytes = 0;
    for (unsigned i = 0; i < count; ++i) {
        int src = open(argv[i + 3], O_RDONLY | O_CLOEXEC);
        struct stat st;
        if (src < 0 || fstat(src, &st) || st.st_size < TALKMAN_ARC_PACKET_HEADER ||
            st.st_size > 64 * 1024 * 1024 || (i && (uint32_t)st.st_size != bytes)) return 65;
        bytes = (uint32_t)st.st_size;
        fds[i] = memfd_create("arc-replay-in", MFD_CLOEXEC);
        if (fds[i] < 0 || transfer(src, fds[i], bytes)) return 66;
        close(src);
    }
    fds[count] = memfd_create("arc-replay-out", MFD_CLOEXEC);
    if (fds[count] < 0) return 67;
    int sock = socket(AF_UNIX, SOCK_SEQPACKET | SOCK_CLOEXEC, 0);
    struct sockaddr_un address = {.sun_family = AF_UNIX, .sun_path = TALKMAN_ARC_SOCKET};
    struct timeval deadline = {510, 0};
    if (sock < 0 || setsockopt(sock, SOL_SOCKET, SO_RCVTIMEO, &deadline, sizeof(deadline)) ||
        connect(sock, (void *)&address, sizeof(address))) {
        perror("ARC replay socket");
        return 68;
    }

    struct talkman_arc_request q = {
        TALKMAN_ARC_MAGIC, mode ? 2 : TALKMAN_ARC_VERSION,
        camera | (mode << 8) | (mode ? count << 16 : 0) | (artistic << 24),
        bytes, (uint32_t)getpid()
    };
    unsigned fd_bytes = (count + 1) * sizeof(int);
    union { struct cmsghdr align; char data[CMSG_SPACE(sizeof(fds))]; } control = {0};
    struct iovec iov = {&q, sizeof(q)};
    struct msghdr message = {.msg_iov = &iov, .msg_iovlen = 1,
                             .msg_control = control.data, .msg_controllen = CMSG_SPACE(fd_bytes)};
    struct cmsghdr *cmsg = CMSG_FIRSTHDR(&message);
    cmsg->cmsg_level = SOL_SOCKET;
    cmsg->cmsg_type = SCM_RIGHTS;
    cmsg->cmsg_len = CMSG_LEN(fd_bytes);
    memcpy(CMSG_DATA(cmsg), fds, fd_bytes);
    if (sendmsg(sock, &message, MSG_NOSIGNAL) != sizeof(q)) return 69;

    struct talkman_arc_reply r;
    if (recv(sock, &r, sizeof(r), 0) != sizeof(r) ||
        r.magic != q.magic || r.sequence != q.sequence) return 70;
    printf("REPLY status=%u bytes=%u size=%ux%u elapsed_ms=%u seq=%u\n",
           r.status, r.output_bytes, r.width, r.height, r.elapsed_ms, r.sequence);
    uint64_t expected = (uint64_t)r.width * r.height * 3 / 2 * (artistic ? 2 : 1);
    struct stat result;
    if (r.status || !expected || expected != r.output_bytes ||
        fstat(fds[count], &result) || result.st_size != (off_t)r.output_bytes) return 71;
    int output = open(argv[2], O_WRONLY | O_CREAT | O_EXCL | O_CLOEXEC, 0600);
    if (output < 0) return 72;
    int failed = lseek(fds[count], 0, SEEK_SET) < 0 || transfer(fds[count], output, r.output_bytes);
    if (close(output) || failed) {
        unlink(argv[2]);
        return 73;
    }
    return 0;
}
