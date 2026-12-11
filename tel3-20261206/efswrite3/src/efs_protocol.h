// SPDX-License-Identifier: Apache-2.0
#ifndef TALKMAN_EFS_IMS_PROTOCOL_H
#define TALKMAN_EFS_IMS_PROTOCOL_H

#include <stdbool.h>
#include <stddef.h>
#include <stdint.h>

enum { EFS_OPEN = 2, EFS_CLOSE = 3, EFS_READ = 4, EFS_WRITE = 5, EFS_STAT = 15, EFS_PUT = 38 };
enum { DIAG_SPC_F = 0x41, DIAG_BAD_SPC_MODE_F = 0x42, DIAG_BAD_SEC_MODE_F = 0x47 };
enum { IMS_BASE_ITEMS = 3, IMS_ITEMS = 4 };
enum efs_mode { EFS_STATUS, EFS_APPLY, EFS_RESTORE };
enum efs_type { EFS_UNKNOWN = 0, EFS_REGULAR = 0100000, EFS_ITEM = 0160000 };

struct ims_item {
    const char *path;
    uint8_t old_value;
    uint8_t new_value;
};

struct efs_write_handle {
    size_t item;
    uint32_t fd;
    uint8_t value;
};

struct efs_request {
    unsigned op;
    size_t item;
    uint32_t fd;
    enum efs_type type;
    const uint8_t *payload;
    size_t size;
    const struct efs_write_handle *write_handle;
};

extern const struct ims_item ims_items[IMS_ITEMS];

size_t efs_request(uint8_t packet[static 256], enum efs_mode mode, bool with_opmode,
                   struct efs_request request);
#endif
