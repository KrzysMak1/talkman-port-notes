#include <assert.h>
#include <stdio.h>
#include <string.h>
#include "protocol.h"

int main(void)
{
    for (unsigned service = 0; service < 256; ++service) {
        for (unsigned id = 0; id <= 0xffff; ++id) {
            assert(qmi_read_allowed(service, id) ==
                   ((service == 0x24 && (id == 0x22 || id == 0x24)) ||
                    (service == 0x02 && id == 0x20)));
        }
    }

    uint8_t out[32];
    const uint8_t selected[] = {1,4,0,1,0,0,0, 0x10,4,0,7,0,0,0,
                                0x11,4,0,1,0,0,0};
    const uint8_t list[] = {0x10,4,0,8,0,0,0, 0x11,4,0,1,0,0,0};
    assert(qmi_request(0x24,0x22,1,1,7,out) == sizeof(selected));
    assert(!memcmp(out,selected,sizeof(selected)));
    assert(qmi_request(0x24,0x22,0,-1,7,out) == 14);
    assert(qmi_request(0x24,0x24,1,-1,8,out) == sizeof(list));
    assert(!memcmp(out,list,sizeof(list)));
    assert(qmi_request(0x24,0x23,1,0,1,out) < 0);
    assert(qmi_request(0x24,0x22,1,2,1,out) < 0);
    assert(qmi_request(2,0x20,0,-1,0,out) == 0);

    const uint8_t ack[] = {2,4,0,0,0,0,0};
    const uint8_t get[] = {1,2,0,0,0, 0x10,4,0,7,0,0,0,
                           0x11,4,0,3,'I','D','0'};
    const uint8_t malformed[] = {1,2,0,0,0, 0x10,4,0,7,0};
    const uint8_t duplicate[] = {1,0,0, 1,0,0};
    const uint8_t pending_only[] = {1,2,0,0,0, 0x10,4,0,7,0,0,0,
                                    0x12,2,0,1,'X'};
    const uint8_t listed[] = {1,2,0,0,0, 0x10,4,0,8,0,0,0,
                              0x11,7,0,1,1,0,0,0,1,'X'};
    const uint8_t caps[] = {1,13,0,0x00,0x10,0,0,0,0x20,0,0,1,2,2,5,8};
    struct qmi_fields fields;
    assert(qmi_parse(ack,sizeof(ack),&fields) && qmi_ack(&fields) == 0);
    assert(qmi_parse(get,sizeof(get),&fields));
    assert(qmi_decode_selected(&fields,7) == 0);
    assert(qmi_decode_selected(&fields,8) < 0);
    assert(qmi_parse(pending_only,sizeof(pending_only),&fields));
    assert(qmi_decode_selected(&fields,7) == 0);
    assert(qmi_parse(listed,sizeof(listed),&fields));
    assert(qmi_decode_list(&fields,8,1) == 0);
    assert(qmi_decode_list(&fields,8,0) < 0);
    assert(qmi_parse(caps,sizeof(caps),&fields));
    assert(qmi_decode_caps(&fields) == 0);
    assert(!qmi_parse(malformed,sizeof(malformed),&fields));
    assert(!qmi_parse(duplicate,sizeof(duplicate),&fields));
    puts("QMI allowlist and replay: OK");
}
