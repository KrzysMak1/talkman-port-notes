// SPDX-License-Identifier: Apache-2.0
#include "protocol.h"
#include <openssl/sha.h>
#include <stdio.h>
#include <string.h>

_Static_assert(!QMI_READ_ALLOWED(PDC, 0x23), "PDC SET_SELECTED forbidden");
_Static_assert(!QMI_READ_ALLOWED(PDC, 0x25), "PDC DELETE forbidden");
_Static_assert(!QMI_READ_ALLOWED(PDC, 0x26), "PDC LOAD forbidden");
_Static_assert(!QMI_READ_ALLOWED(PDC, 0x27), "PDC ACTIVATE forbidden");

bool qmi_read_allowed(unsigned service, unsigned id)
{
    return QMI_READ_ALLOWED(service, id);
}

static uint16_t le16(const uint8_t *bytes)
{
    return (uint16_t)(bytes[0] | (bytes[1] << 8));
}

uint32_t qmi_le32(const uint8_t *bytes)
{
    return (uint32_t)le16(bytes) | ((uint32_t)le16(bytes + 2) << 16);
}

static void tlv32(uint8_t *out, uint8_t tag, uint32_t value)
{
    out[0] = tag;
    out[1] = 4;
    out[2] = 0;
    for (unsigned i = 0; i < 4; ++i)
        out[3 + i] = (uint8_t)(value >> (i * 8));
}

int qmi_request(unsigned service, unsigned id, unsigned type, int subscription,
                uint32_t token, uint8_t out[static 32])
{
    if (!qmi_read_allowed(service, id))
        return -1;
    if (service == DMS)
        return type == 0 && subscription == -1 && token == 0 ? 0 : -1;
    if (type > 1 || subscription < -1 || subscription > 1 || token == 0)
        return -1;
    if (id == PDC_LIST) {
        if (subscription != -1)
            return -1;
        tlv32(out, 0x10, token);
        tlv32(out + 7, 0x11, type);
        return 14;
    }
    tlv32(out, 0x01, type);
    tlv32(out + 7, 0x10, token);
    if (subscription == -1)
        return 14;
    if (type != 1)
        return -1;
    tlv32(out + 14, 0x11, (uint32_t)subscription);
    return 21;
}

bool qmi_parse(const uint8_t *data, size_t size, struct qmi_fields *fields)
{
    memset(fields, 0, sizeof(*fields));
    while (size) {
        if (size < 3)
            return false;
        uint8_t tag = data[0];
        uint16_t len = le16(data + 1);
        if (len > size - 3 || fields->value[tag])
            return false;
        fields->value[tag] = data + 3;
        fields->size[tag] = len;
        size -= (size_t)len + 3;
        data += (size_t)len + 3;
    }
    return true;
}

int qmi_ack(const struct qmi_fields *fields)
{
    if (fields->size[2] != 4)
        return -1;
    const uint8_t *result = fields->value[2];
    uint16_t error = le16(result + 2);
    return le16(result) == 0 ? (error == 0 ? 0 : -1) : (error ? error : -1);
}

bool qmi_token_matches(const struct qmi_fields *fields, uint32_t token)
{
    return fields->size[0x10] == 4 && qmi_le32(fields->value[0x10]) == token;
}

static int pdc_status(const struct qmi_fields *fields, uint32_t token)
{
    if (fields->size[1] != 2 || !qmi_token_matches(fields, token))
        return -1;
    return le16(fields->value[1]);
}

static void print_id(const char *label, const uint8_t *bytes, size_t size)
{
    uint8_t digest[SHA256_DIGEST_LENGTH];
    SHA256(bytes, size, digest);
    printf("  %s len=%zu sha256=", label, size);
    for (size_t i = 0; i < sizeof(digest); ++i)
        printf("%02x", digest[i]);
    putchar('\n');
}

int qmi_decode_selected(const struct qmi_fields *fields, uint32_t token)
{
    int status = pdc_status(fields, token);
    if (status)
        return status;
    const char *names[] = {"active", "pending"};
    for (unsigned i = 0; i < 2; ++i) {
        unsigned tag = 0x11 + i;
        size_t len = fields->size[tag];
        const uint8_t *value = fields->value[tag];
        if (!value) {
            printf("  %s absent_tlv\n", names[i]);
            continue;
        }
        if (len < 1 || value[0] > 124 || (size_t)value[0] != len - 1)
            return -1;
        print_id(names[i], value + 1, len - 1);
    }
    return 0;
}

int qmi_decode_list(const struct qmi_fields *fields, uint32_t token, unsigned type)
{
    int status = pdc_status(fields, token);
    if (status)
        return status;
    size_t len = fields->size[0x11];
    const uint8_t *value = fields->value[0x11];
    if (len < 1 || value[0] > 25)
        return -1;
    unsigned count = *value++;
    --len;
    printf("  list_count=%u\n", count);
    for (unsigned i = 0; i < count; ++i) {
        if (len < 5 || qmi_le32(value) != type || value[4] > 124 || value[4] > len - 5)
            return -1;
        size_t id_len = value[4];
        print_id("config", value + 5, id_len);
        len -= 5 + id_len;
        value += 5 + id_len;
    }
    return len ? -1 : 0;
}

int qmi_decode_caps(const struct qmi_fields *fields)
{
    size_t len = fields->size[1];
    const uint8_t *value = fields->value[1];
    if (len < 11 || (size_t)value[10] != len - 11)
        return -1;
    printf("  max_tx_bps=%u max_rx_bps=%u data_capability=%u sim_capability=%u rat_ids=",
           qmi_le32(value), qmi_le32(value + 4), value[8], value[9]);
    for (size_t i = 11; i < len; ++i)
        printf("%s%u", i == 11 ? "" : ",", value[i]);
    putchar('\n');
    return 0;
}
