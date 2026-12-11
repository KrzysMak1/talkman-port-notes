// SPDX-License-Identifier: Apache-2.0
#ifndef TALKMAN_EFS_PROTOCOL_H
#define TALKMAN_EFS_PROTOCOL_H
#include <stdbool.h>
#include <stddef.h>
#include <stdint.h>

enum { EFS_OPEN = 2, EFS_CLOSE = 3, EFS_READ = 4, EFS_STAT = 15 };
#define EFS_ALLOWED(sub, op) \
    (((sub) == 19 || (sub) == 62) && \
     ((op) == EFS_OPEN || (op) == EFS_CLOSE || (op) == EFS_READ || (op) == EFS_STAT))

extern const char *const efs_paths[];
bool efs_allowed(unsigned sub, unsigned operation);
size_t efs_request(uint8_t packet[static 256], unsigned sub, unsigned operation,
                   const char *path, uint32_t fd, uint32_t count, uint32_t offset);
#endif
