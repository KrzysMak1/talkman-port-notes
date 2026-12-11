#include <assert.h>
#include <stdio.h>
#include <string.h>
#include "efs_protocol.h"

int main(void)
{
    for (unsigned sub = 0; sub < 256; ++sub)
        for (unsigned op = 0; op <= 0xffff; ++op)
            assert(efs_allowed(sub, op) ==
                   ((sub == 19 || sub == 62) &&
                    (op == 2 || op == 3 || op == 4 || op == 15)));
    uint8_t packet[256];
    const char *path = "/nv/item_files/ims/IMS_enable";
    assert(efs_request(packet,19,2,path,0,0,0) == 12 + strlen(path) + 1);
    for (unsigned i = 4; i < 12; ++i)
        assert(packet[i] == 0);
    assert(!strcmp((char *)packet + 12, path));
    assert(!efs_request(packet,19,2,"/nv/item_files/imei",0,0,0));
    assert(!efs_request(packet,19,5,path,0,0,0));
    assert(!efs_request(packet,19,4,NULL,12,1025,0));
    assert(efs_request(packet,19,4,NULL,12,1024,0) == 16);
    assert(packet[4] == 12 && packet[8] == 0 && packet[9] == 4);
    assert(efs_request(packet,62,3,NULL,12,0,0) == 8);
    assert(efs_request(packet,19,15,path,0,0,0) == 4 + strlen(path) + 1);
    puts("EFS allowlist, fixed paths and O_RDONLY: OK");
}
