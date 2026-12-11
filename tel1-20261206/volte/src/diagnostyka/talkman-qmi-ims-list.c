// SPDX-License-Identifier: Apache-2.0
#include <stdio.h>
#include "qmi_cci.h"

// Export names and IDL versions verified against Talkman's libqmiservices.so.
#define SERVICE_OBJECT(name) \
    extern qmi_idl_service_object_type name##_get_service_object_internal_v01(int, int, int)
SERVICE_OBJECT(nas);
SERVICE_OBJECT(wds);
SERVICE_OBJECT(imsa);
SERVICE_OBJECT(imss);
SERVICE_OBJECT(pdc);

extern qmi_cci_error_type qmi_client_get_service_list(qmi_idl_service_object_type service,
        qmi_service_info *entries, unsigned int *entry_count, unsigned int *service_count);
extern qmi_cci_error_type qmi_client_get_instance_id(qmi_service_info *entry,
        qmi_service_instance *instance);
extern qmi_cci_error_type qmi_client_get_service_instance(qmi_idl_service_object_type service,
        qmi_service_instance instance, qmi_service_info *entry);

static void list(const char *name, qmi_idl_service_object_type service) {
    if (!service) {
        printf("%s: IDL object unavailable\n", name);
        return;
    }
    const unsigned int rild_instance = 128; // qcril v22 master port from log
    qmi_service_info entries[16];
    qmi_service_info match;
    unsigned int count = sizeof(entries) / sizeof(entries[0]);
    unsigned int total = 0;
    int result = qmi_client_get_service_list(service, entries, &count, &total);
    int matched = qmi_client_get_service_instance(service, rild_instance, &match);
    printf("%s: list_rc=%d count=%u total=%u lookup_%u_rc=%d\n",
            name, result, count, total, rild_instance, matched);
    if (result != QMI_NO_ERR) {
        return;
    }
    if (count > sizeof(entries) / sizeof(entries[0])) {
        count = sizeof(entries) / sizeof(entries[0]);
    }
    for (unsigned int i = 0; i < count; ++i) {
        qmi_service_instance instance = 0;
        int rc = qmi_client_get_instance_id(&entries[i], &instance);
        if (rc == QMI_NO_ERR) {
            printf("  instance=%u\n", instance);
        } else {
            printf("  instance_rc=%d\n", rc);
        }
    }
}

int main(void) {
    list("NAS", nas_get_service_object_internal_v01(1, 0x8b, 6));
    list("WDS", wds_get_service_object_internal_v01(1, 0x67, 6));
    list("IMSA", imsa_get_service_object_internal_v01(1, 0x12, 6));
    list("IMSS", imss_get_service_object_internal_v01(1, 0x20, 6));
    list("PDC", pdc_get_service_object_internal_v01(1, 0x08, 6));
    return 0;
}
