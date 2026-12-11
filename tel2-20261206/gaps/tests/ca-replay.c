#define _POSIX_C_SOURCE 200809L
#include <assert.h>
#include <stdint.h>
#include <stdio.h>
#include <string.h>

#include "ca_decode.h"

static int run(const uint8_t *data, size_t len, char *out, size_t capacity) {
    memset(out, 0, capacity);
    FILE *stream = fmemopen(out, capacity, "w");
    assert(stream);
    int status = ca_decode(data, len, stream);
    fclose(stream);
    return status;
}

int main(void) {
    const uint8_t data[] = {
        2, 4, 0, 0, 0, 0, 0,
        0x11, 4, 0, 2, 0, 0, 0,
        0x13, 10, 0, 42, 0, 0x64, 0, 5, 0, 0, 0, 120, 0,
        0x15, 16, 0, 1, 21, 0, 0x20, 0x03, 2, 0, 0, 0, 122, 0, 2, 0, 0, 0, 3,
    };
    char out[1024];
    assert(run(data, sizeof(data), out, sizeof(out)) == 0);
    assert(strstr(out, "pcell pci=42 earfcn=100 band_qmi=120 dl_khz=20000"));
    assert(strstr(out, "scell pci=21 earfcn=800 band_qmi=122 dl_khz=5000 state=active index=3"));
    assert(run(data, sizeof(data) - 1, out, sizeof(out)) != 0 && !*out);
    assert(run(data + 7, sizeof(data) - 7, out, sizeof(out)) != 0 && !*out);
    uint8_t bad[sizeof(data)];
    memcpy(bad, data, sizeof(data));
    bad[3] = 1;
    assert(run(bad, sizeof(bad), out, sizeof(out)) != 0 && !strstr(out, "pcell"));
    memcpy(bad, data, sizeof(data));
    bad[30] = 2;  // 0x15 count contradicts the TLV length
    assert(run(bad, sizeof(bad), out, sizeof(out)) != 0 && !*out);
    memcpy(bad, data, sizeof(data));
    bad[28] = 1; // malformed 0x15 length
    assert(run(bad, sizeof(bad), out, sizeof(out)) != 0 && !*out);
    const uint8_t empty[] = {2, 4, 0, 0, 0, 0, 0};
    assert(run(empty, sizeof(empty), out, sizeof(out)) == 0);
    assert(strstr(out, "no_ca_fields"));
    puts("NAS CA replay OK");
}
