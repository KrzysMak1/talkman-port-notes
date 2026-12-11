// SPDX-License-Identifier: Apache-2.0
#include "efs_protocol.h"
#include <string.h>

const struct ims_item ims_items[IMS_ITEMS] = {
    {"/nv/item_files/ims/IMS_enable", 0x00, 0x01},
    {"/nv/item_files/modem/mmode/voice_domain_pref", 0x00, 0x03},
    {"/nv/item_files/modem/mmode/sms_domain_pref", 0x00, 0x01},
    {"/nv/item_files/ims/ims_operation_mode", 0x02, 0x05},
};

static void put32(uint8_t *out, uint32_t value)
{
    for (unsigned i = 0; i < 4; ++i)
        out[i] = (uint8_t)(value >> (i * 8));
}

size_t efs_request(uint8_t packet[static 256], enum efs_mode mode, bool with_opmode,
                   struct efs_request request)
{
    if ((mode != EFS_STATUS && mode != EFS_APPLY && mode != EFS_RESTORE) ||
        request.item >= IMS_ITEMS || request.fd > INT32_MAX)
        return 0;

    if (request.op == DIAG_SPC_F) {
        static const uint8_t spc[] = {DIAG_SPC_F, '0', '0', '0', '0', '0', '0'};
        if (mode == EFS_STATUS || request.item || request.fd || request.type || request.payload ||
            request.size || request.write_handle)
            return 0;
        memcpy(packet, spc, sizeof(spc));
        return sizeof(spc);
    }
    if (request.op != EFS_WRITE && request.write_handle)
        return 0;

    const struct ims_item *item = &ims_items[request.item];
    bool writing = request.payload != NULL;
    bool file_type = request.type == EFS_REGULAR || request.type == EFS_ITEM;
    if (writing) {
        if (mode == EFS_STATUS || request.size != 1 ||
            (request.item >= IMS_BASE_ITEMS && !with_opmode))
            return 0;
        if (*request.payload != item->old_value &&
            (mode != EFS_APPLY || *request.payload != item->new_value))
            return 0;
    } else if (request.size || request.type != EFS_UNKNOWN) {
        return 0;
    }

    memset(packet, 0, 256);
    packet[0] = 0x4b;
    packet[1] = 19;  // Tel2 readback used DIAG_SUBSYS_FS on MPSS.
    size_t path_offset;
    switch (request.op) {
    case EFS_STAT:
        if (writing || request.fd)
            return 0;
        path_offset = 4;
        break;
    case EFS_OPEN:
        if (request.fd || (writing && !file_type))
            return 0;
        // EFS2 O_WRONLY | O_TRUNC. O_CREAT (0x40) is absent.
        if (writing)
            put32(packet + 4, 0x201);
        path_offset = 12;
        break;
    case EFS_PUT:
        if (!writing || request.fd || request.type != EFS_ITEM)
            return 0;
        // Firmware handler 0xc0bdc200: length, flags, sequence, bytes, path.
        put32(packet + 4, 1);
        packet[14] = *request.payload;
        path_offset = 15;
        break;
    case EFS_WRITE:
        if (!writing || !file_type || !request.write_handle ||
            request.write_handle->item != request.item || request.write_handle->fd != request.fd ||
            request.write_handle->value != *request.payload)
            return 0;
        packet[2] = EFS_WRITE;
        put32(packet + 4, request.fd);
        packet[12] = *request.payload;
        return 13;
    case EFS_CLOSE:
    case EFS_READ:
        if (writing)
            return 0;
        packet[2] = (uint8_t)request.op;
        put32(packet + 4, request.fd);
        // Request two bytes at offset zero to detect trailing bytes.
        if (request.op == EFS_READ)
            put32(packet + 8, 2);
        return request.op == EFS_READ ? 16 : 8;
    default:
        return 0;
    }

    packet[2] = (uint8_t)request.op;
    size_t path_size = strlen(item->path) + 1;
    memcpy(packet + path_offset, item->path, path_size);
    return path_offset + path_size;
}
