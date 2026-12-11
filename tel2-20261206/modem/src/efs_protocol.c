// SPDX-License-Identifier: Apache-2.0
#include "efs_protocol.h"
#include <string.h>

const char *const efs_paths[] = {
    "/nv/item_files/ims/IMS_enable",  // First path for the one-file probe.
#include "efs_paths.inc"
    NULL,
};

_Static_assert(!EFS_ALLOWED(19, 5), "EFS WRITE forbidden");
_Static_assert(!EFS_ALLOWED(19, 8), "EFS UNLINK forbidden");
_Static_assert(!EFS_ALLOWED(19, 32), "EFS PUT forbidden");

bool efs_allowed(unsigned sub, unsigned operation)
{
    return EFS_ALLOWED(sub, operation);
}

static void put32(uint8_t *out, uint32_t value)
{
    for (unsigned i = 0; i < 4; ++i)
        out[i] = (uint8_t)(value >> (i * 8));
}

size_t efs_request(uint8_t packet[static 256], unsigned sub, unsigned operation,
                   const char *path, uint32_t fd, uint32_t count, uint32_t offset)
{
    if (!efs_allowed(sub, operation))
        return 0;
    memset(packet, 0, 256);
    packet[0] = 0x4b;
    packet[1] = (uint8_t)sub;
    packet[2] = (uint8_t)operation;
    if (operation == EFS_OPEN || operation == EFS_STAT) {
        if (!path || fd || count || offset)
            return 0;
        for (size_t i = 0; efs_paths[i]; ++i) {
            if (strcmp(path, efs_paths[i]))
                continue;
            // OPEN uses zero flags (O_RDONLY) and zero mode. STAT has no flags.
            size_t start = operation == EFS_OPEN ? 12 : 4;
            size_t length = strlen(efs_paths[i]) + 1;
            if (length > 256 - start)
                return 0;
            memcpy(packet + start, efs_paths[i], length);
            return start + length;
        }
        return 0;
    }
    if (path || fd > INT32_MAX)
        return 0;
    put32(packet + 4, fd);
    if (operation == EFS_CLOSE)
        return count == 0 && offset == 0 ? 8 : 0;
    if (count < 1 || count > 1024 || offset > 4096 - count)
        return 0;
    put32(packet + 8, count);
    put32(packet + 12, offset);
    return 16;
}
