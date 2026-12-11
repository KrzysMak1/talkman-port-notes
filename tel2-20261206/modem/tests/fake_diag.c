// SPDX-License-Identifier: Apache-2.0
#include <assert.h>
#include <stdbool.h>
#include <stdint.h>
#include <string.h>

static unsigned step;
static bool absent;

bool Diag_LSM_Init(void *unused)
{
    assert(!unused);
    return true;
}

bool Diag_LSM_DeInit(void)
{
    assert(step == (absent ? 1u : 4u));
    return true;
}

int diag_get_dci_support_list(uint16_t *mask)
{
    *mask = 2;
    return 1001;
}

int diag_register_dci_client(int *id, uint16_t *mask, int proc, int *signal_number)
{
    assert(*mask == 2 && proc == 0 && *signal_number == 0);
    *id = 42;
    return 1001;
}

int diag_release_dci_client(int *id)
{
    assert(*id == 42);
    return 1001;
}

int diag_send_dci_async_req(int id, unsigned char *request, int length, unsigned char *response,
                            int capacity, void (*callback)(unsigned char *, int, void *),
                            void *cookie)
{
    assert(id == 42 && capacity >= 32 && request[0] == 0x4b && request[3] == 0);
    assert(request[1] == 19 || request[1] == 62);
    absent = request[1] == 62;
    memset(response, 0, (size_t)capacity);
    memcpy(response, request, 4);
    int reply_length = 0;
    switch (step++) {
    case 0:
        assert(request[2] == 15 && length > 4);
        assert(!strcmp((char *)request + 4, "/nv/item_files/ims/IMS_enable"));
        if (absent) {
            response[4] = 2;
        } else {
            response[9] = 0x80;  // S_IFREG
            response[12] = 1;
        }
        reply_length = 32;
        break;
    case 1:
        assert(request[2] == 2 && length > 12);
        for (unsigned i = 4; i < 12; ++i)
            assert(request[i] == 0);
        response[4] = 12;
        reply_length = 12;
        break;
    case 2:
        assert(request[2] == 4 && length == 16 && request[4] == 12 && request[8] == 1);
        response[4] = 12;
        response[12] = 1;
        response[20] = 1;
        reply_length = 21;
        break;
    case 3:
        assert(request[2] == 3 && length == 8 && request[4] == 12);
        reply_length = 8;
        break;
    default:
        assert(false);
    }
    callback(response, reply_length, cookie);
    return 1001;
}
