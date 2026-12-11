// SPDX-License-Identifier: Apache-2.0
#define _POSIX_C_SOURCE 200809L
#include <errno.h>
#include <limits.h>
#include <pthread.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <time.h>
#include "qmi_cci.h"
#include "protocol.h"

// Legacy export names in the vendor libraries. Signatures match qmi_cci.h.
extern qmi_idl_service_object_type pdc_get_service_object_internal_v01(int, int, int);
extern qmi_idl_service_object_type dms_get_service_object_internal_v01(int, int, int);
extern qmi_cci_error_type qmi_client_get_service_list(qmi_idl_service_object_type,
        qmi_service_info *, unsigned *, unsigned *);
extern qmi_cci_error_type qmi_client_get_instance_id(qmi_service_info *,
        qmi_service_instance *);
extern qmi_cci_error_type qmi_client_init(qmi_service_info *, qmi_idl_service_object_type,
        qmi_client_ind_cb, void *, qmi_client_os_params *, qmi_client_type *);
extern qmi_cci_error_type qmi_client_release(qmi_client_type);
extern qmi_cci_error_type qmi_client_send_raw_msg_sync(qmi_client_type, unsigned,
        const void *, unsigned, void *, unsigned, unsigned *, unsigned);

static struct {
    pthread_mutex_t lock;
    pthread_cond_t ready;
    unsigned message;
    uint32_t token;
    unsigned length;
    uint8_t bytes[4096];
} indication = {.lock = PTHREAD_MUTEX_INITIALIZER};

static void receive_indication(qmi_client_type client, unsigned message, void *bytes,
                               unsigned length, void *cookie)
{
    (void)client;
    (void)cookie;
    if ((message != PDC_SELECTED && message != PDC_LIST) ||
        length == 0 || length > sizeof(indication.bytes))
        return;
    struct qmi_fields fields;
    if (!qmi_parse(bytes, length, &fields))
        return;
    pthread_mutex_lock(&indication.lock);
    if (indication.message == message && indication.length == 0 &&
        qmi_token_matches(&fields, indication.token)) {
        memcpy(indication.bytes, bytes, length);
        indication.length = length;
        pthread_cond_signal(&indication.ready);
    }
    pthread_mutex_unlock(&indication.lock);
}

static int read_query(qmi_client_type client, unsigned service, unsigned message,
                      unsigned type, int sub, uint32_t token)
{
    uint8_t request[32] = {0};
    uint8_t response[4096];
    unsigned length = 0;
    int request_size = qmi_request(service, message, type, sub, token, request);
    if (request_size < 0)
        return 1;
    printf("%s msg=0x%02x type=%u sub=%d\n",
           service == PDC ? "PDC" : "DMS", message, type, sub);
    if (service == PDC) {
        pthread_mutex_lock(&indication.lock);
        indication.message = message;
        indication.length = 0;
        indication.token = token;
        pthread_mutex_unlock(&indication.lock);
    }

    // Sole transmit call. qmi_request checks the service/message pair and builds
    // all TLVs from fixed types. No caller-supplied payload can reach QCCI.
    int rc = qmi_client_send_raw_msg_sync(client, message, request, (unsigned)request_size,
                                         response, sizeof(response), &length, 3500);
    if (rc) {
        printf("  transport_rc=%d\n", rc);
        return 1;
    }
    struct qmi_fields fields;
    if (length > sizeof(response) || !qmi_parse(response, length, &fields)) {
        puts("  malformed_ack");
        return 1;
    }
    rc = qmi_ack(&fields);
    printf("  ack=%d\n", rc);
    if (rc != 0)
        return 1;
    if (service == DMS) {
        rc = qmi_decode_caps(&fields);
        if (rc)
            puts("  malformed_capabilities");
        return rc != 0;
    }

    struct timespec deadline;
    if (clock_gettime(CLOCK_MONOTONIC, &deadline))
        return 1;
    deadline.tv_sec += 5;
    pthread_mutex_lock(&indication.lock);
    rc = 0;
    while (!indication.length && rc == 0)
        rc = pthread_cond_timedwait(&indication.ready, &indication.lock, &deadline);
    length = indication.length;
    memcpy(response, indication.bytes, length);
    indication.message = 0;
    pthread_mutex_unlock(&indication.lock);
    if (!length) {
        printf("  no_matching_indication wait_rc=%d\n", rc);
        return 1;
    }
    if (!qmi_parse(response, length, &fields))
        return 1;
    rc = message == PDC_SELECTED ? qmi_decode_selected(&fields, token)
                                 : qmi_decode_list(&fields, token, type);
    printf("  indication=%d\n", rc);
    return rc != 0;
}

static qmi_client_type connect_service(const char *name, qmi_idl_service_object_type obj,
                                       int instance, qmi_client_ind_cb callback)
{
    if (!obj) {
        printf("%s idl_unavailable\n", name);
        return NULL;
    }
    qmi_service_info entries[16];
    unsigned count = sizeof(entries) / sizeof(entries[0]), total = 0;
    int rc = qmi_client_get_service_list(obj, entries, &count, &total);
    printf("%s discovery_rc=%d count=%u total=%u\n", name, rc, count, total);
    if (rc || !count || count != total || count > sizeof(entries) / sizeof(entries[0]))
        return NULL;

    qmi_service_info *selected = NULL;
    unsigned matches = 0;
    bool complete = true;
    for (unsigned i = 0; i < count; ++i) {
        qmi_service_instance discovered;
        rc = qmi_client_get_instance_id(&entries[i], &discovered);
        if (rc) {
            printf("%s instance_id_rc=%d\n", name, rc);
            complete = false;
            continue;
        }
        printf("%s discovered_instance=%u\n", name, discovered);
        if (instance == -1 || discovered == (qmi_service_instance)instance) {
            selected = &entries[i];
            ++matches;
        }
    }
    if (!complete || matches != 1) {
        printf("%s selection_matches=%u complete=%d\n", name, matches, complete);
        return NULL;
    }

    qmi_client_type client = NULL;
    rc = qmi_client_init(selected, obj, callback, NULL, NULL, &client);
    printf("%s instance_arg=%d init_rc=%d\n", name, instance, rc);
    return rc == 0 ? client : NULL;
}

static int pdc_read(int instance, bool dsds)
{
    qmi_client_type pdc = connect_service("PDC",
            pdc_get_service_object_internal_v01(1, 0x08, 6), instance, receive_indication);
    if (!pdc)
        return 1;
    int failed = read_query(pdc, PDC, PDC_SELECTED, 0, -1, 1);
    failed |= read_query(pdc, PDC, PDC_SELECTED, 1, -1, 2);
    failed |= read_query(pdc, PDC, PDC_SELECTED, 1, 0, 3);
    if (dsds)
        failed |= read_query(pdc, PDC, PDC_SELECTED, 1, 1, 4);
    failed |= read_query(pdc, PDC, PDC_LIST, 0, -1, 5);
    failed |= read_query(pdc, PDC, PDC_LIST, 1, -1, 6);
    int rc = qmi_client_release(pdc);
    printf("PDC release_rc=%d\n", rc);
    return failed || rc;
}

int main(int argc, char **argv)
{
    bool dsds = false;
    int instance = -1;
    for (int i = 1; i < argc; ++i) {
        if (!strcmp(argv[i], "--dsds") && !dsds) {
            dsds = true;
        } else if (!strcmp(argv[i], "--instance") && instance == -1 && i + 1 < argc) {
            const char *arg = argv[++i];
            char *end = NULL;
            errno = 0;
            long value = strtol(arg, &end, 10);
            if (errno || arg == end || *end || value < 0 || value > 0xfffe)
                goto usage;
            instance = (int)value;
        } else {
            goto usage;
        }
    }

    setvbuf(stdout, NULL, _IOLBF, 0);
    pthread_condattr_t attr;
    if (pthread_condattr_init(&attr))
        return 2;
    int rc = pthread_condattr_setclock(&attr, CLOCK_MONOTONIC);
    if (rc == 0)
        rc = pthread_cond_init(&indication.ready, &attr);
    pthread_condattr_destroy(&attr);
    if (rc)
        return 2;

    qmi_client_type dms = connect_service("DMS",
            dms_get_service_object_internal_v01(1, 0x2f, 6), -1, NULL);
    int failed = 1;
    if (dms) {
        failed = read_query(dms, DMS, DMS_CAPABILITIES, 0, -1, 0);
        rc = qmi_client_release(dms);
        printf("DMS release_rc=%d\n", rc);
        failed |= rc != 0;
    }
    return (failed | pdc_read(instance, dsds)) ? 1 : 0;

usage:
    fputs("Usage: talkman-modem-read [--dsds] [--instance ID]\n", stderr);
    return 2;
}
