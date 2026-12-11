// SPDX-License-Identifier: Apache-2.0
#ifndef TALKMAN_MODEM_PROTOCOL_H
#define TALKMAN_MODEM_PROTOCOL_H
#include <stdbool.h>
#include <stddef.h>
#include <stdint.h>

enum { DMS = 0x02, PDC = 0x24 };
enum { DMS_CAPABILITIES = 0x20, PDC_SELECTED = 0x22, PDC_LIST = 0x24 };

#define QMI_READ_ALLOWED(service, message) \
    (((service) == DMS && (message) == DMS_CAPABILITIES) || \
     ((service) == PDC && ((message) == PDC_SELECTED || (message) == PDC_LIST)))

struct qmi_fields {
    const uint8_t *value[256];
    uint16_t size[256];
};

bool qmi_read_allowed(unsigned service, unsigned id);
int qmi_request(unsigned service, unsigned id, unsigned type, int subscription,
                uint32_t token, uint8_t out[static 32]);
bool qmi_parse(const uint8_t *data, size_t size, struct qmi_fields *fields);
uint32_t qmi_le32(const uint8_t *bytes);
int qmi_ack(const struct qmi_fields *fields);
bool qmi_token_matches(const struct qmi_fields *fields, uint32_t token);
int qmi_decode_selected(const struct qmi_fields *fields, uint32_t token);
int qmi_decode_list(const struct qmi_fields *fields, uint32_t token, unsigned type);
int qmi_decode_caps(const struct qmi_fields *fields);
#endif
