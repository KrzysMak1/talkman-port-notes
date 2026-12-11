// SPDX-License-Identifier: Apache-2.0
#include <assert.h>
#include <stdlib.h>
#include <string.h>
#include "qmi_cci.h"

static unsigned active_service;
static qmi_client_ind_cb callback;
static unsigned sends;
static unsigned dms_object;
static unsigned pdc_object;

qmi_idl_service_object_type dms_get_service_object_internal_v01(int major, int minor, int tool)
{
    assert(major == 1 && minor == 0x2f && tool == 6);
    return (qmi_idl_service_object_type)&dms_object;
}

qmi_idl_service_object_type pdc_get_service_object_internal_v01(int major, int minor, int tool)
{
    assert(major == 1 && minor == 8 && tool == 6);
    return (qmi_idl_service_object_type)&pdc_object;
}

qmi_cci_error_type qmi_client_get_service_list(qmi_idl_service_object_type object,
        qmi_service_info *info, unsigned *count, unsigned *total)
{
    assert(*count >= 2);
    memset(info, 0, sizeof(*info));
    info->info[0] = object == (qmi_idl_service_object_type)&dms_object ? 2 : 0x24;
    info->info[1] = 128;
    *count = 1;
    const char *replay = getenv("PDC_REPLAY");
    if (info->info[0] == 0x24 && replay) {
        info[1] = info[0];
        info[1].info[1] = !strcmp(replay, "duplicate") ? 128 : 0;
        *count = 2;
    }
    *total = *count;
    return QMI_NO_ERR;
}

qmi_cci_error_type qmi_client_get_instance_id(qmi_service_info *info,
        qmi_service_instance *instance)
{
    *instance = info->info[1];
    return QMI_NO_ERR;
}

qmi_cci_error_type qmi_client_init(qmi_service_info *info, qmi_idl_service_object_type object,
        qmi_client_ind_cb cb, void *cookie, qmi_client_os_params *os, qmi_client_type *client)
{
    (void)object;
    assert(!cookie && !os && !active_service);
    active_service = info->info[0];
    callback = cb;
    *client = (qmi_client_type)&active_service;
    sends = 0;
    return QMI_NO_ERR;
}

qmi_cci_error_type qmi_client_release(qmi_client_type client)
{
    assert(client == (qmi_client_type)&active_service);
    assert(active_service == 2 ? sends == 1 : sends == 5 || sends == 6);
    active_service = 0;
    return QMI_NO_ERR;
}

qmi_cci_error_type qmi_client_send_raw_msg_sync(qmi_client_type client, unsigned message,
        const void *input, unsigned input_size, void *resp, unsigned capacity, unsigned *size,
        unsigned timeout_ms)
{
    const uint8_t ack[] = {2,4,0,0,0,0,0};
    const uint8_t caps[] = {1,13,0,0,0x10,0,0,0,0x20,0,0,3,2,2,5,8};
    assert(client == (qmi_client_type)&active_service && timeout_ms == 3500);
    assert(capacity >= sizeof(ack) + sizeof(caps));
    memcpy(resp, ack, sizeof(ack));
    *size = sizeof(ack);
    ++sends;
    if (active_service == 2) {
        assert(message == 0x20 && input_size == 0 && callback == NULL);
        memcpy((uint8_t *)resp + *size, caps, sizeof(caps));
        *size += sizeof(caps);
    } else {
        const uint8_t *request = input;
        assert(active_service == 0x24 && (message == 0x22 || message == 0x24) && callback);
        assert(input_size == 14 || (message == 0x22 && input_size == 21));
        // Deliver a stale indication first, then a matching one before the ACK.
        uint8_t ind[] = {1,2,0,0,0, 0x10,4,0,0xff,0,0,0,
                         0x11,2,0,1,'X',0,0,0,0,0};
        unsigned ind_size = 17;
        if (message == 0x24) {
            ind[13] = 7;
            ind[16] = request[10];
            ind[20] = 1;
            ind[21] = 'X';
            ind_size = 22;
        }
        callback(client, message, ind, ind_size, NULL);
        ind[8] = request[message == 0x22 ? 10 : 3];
        callback(client, message, ind, ind_size, NULL);
    }
    return QMI_NO_ERR;
}
