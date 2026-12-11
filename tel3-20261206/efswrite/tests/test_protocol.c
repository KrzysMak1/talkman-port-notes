// SPDX-License-Identifier: Apache-2.0
#include <assert.h>
#include <stdio.h>
#include <string.h>
#include "efs_protocol.h"

int main(void)
{
    uint8_t packet[256];
    const uint8_t old = 0, on = 1, invalid[] = {7, 1};
    const char *path = "/nv/item_files/ims/IMS_enable";
    struct efs_request req = {.item = 0};
    for (unsigned op = 0; op <= 0xffff; ++op) {
        req.op = op;
        bool accepted = efs_request(packet, EFS_STATUS, false, req) != 0;
        assert(accepted == (op == 2 || op == 3 || op == 4 || op == 15));
    }

    req = (struct efs_request){.op = 2, .item = 0};
    assert(efs_request(packet, EFS_STATUS, false, req) == 12 + strlen(path) + 1);
    assert(!memcmp(packet, "\x4b\x13\x02\0\0\0\0\0\0\0\0\0", 12));
    assert(!strcmp((char *)packet + 12, path));

    req.type = EFS_REGULAR;
    req.payload = &on;
    req.size = 1;
    assert(!efs_request(packet, EFS_STATUS, false, req));
    assert(!efs_request(packet, EFS_RESTORE, false, req));
    assert(efs_request(packet, EFS_APPLY, false, req) == 12 + strlen(path) + 1);
    assert(!memcmp(packet + 4, "\x01\x02\0\0\0\0\0\0", 8));
    req.op = 5;
    req.fd = 3;
    assert(efs_request(packet, EFS_APPLY, false, req) == 13);
    assert(!memcmp(packet, "\x4b\x13\x05\0\x03\0\0\0\0\0\0\0\x01", 13));

    req.op = 38;
    req.fd = 0;
    assert(!efs_request(packet, EFS_APPLY, false, req)); // PUT only for S_IFITM.
    req.type = EFS_ITEM;
    assert(efs_request(packet, EFS_APPLY, false, req) == 15 + strlen(path) + 1);
    assert(!memcmp(packet, "\x4b\x13\x26\0\x01\0\0\0\0\0\0\0\0\0\x01", 15));
    assert(!strcmp((char *)packet + 15, path));
    req.payload = invalid;
    assert(!efs_request(packet, EFS_APPLY, false, req));
    req.payload = &on;
    req.size = 2;
    assert(!efs_request(packet, EFS_APPLY, false, req));
    req.size = 1;
    req.payload = &old;
    assert(efs_request(packet, EFS_RESTORE, false, req));
    req.item = 4;
    assert(!efs_request(packet, EFS_APPLY, true, req));
    const uint8_t opmode = 5;
    req.item = 3;
    req.payload = &opmode;
    assert(!efs_request(packet, EFS_APPLY, false, req));
    assert(efs_request(packet, EFS_APPLY, true, req));
    assert(!efs_request(packet, EFS_RESTORE, true, req));
    puts("EFS request allowlist: OK");
}
