#define _GNU_SOURCE
#include <android/log.h>
#include <assert.h>
#include <stdint.h>
#include <stdio.h>
#include <stdlib.h>
#include <unistd.h>

/* Stub only the proprietary request setters. Exercise the real publisher. */
static uintptr_t stub_stash(uintptr_t object, uintptr_t name, uintptr_t value)
{
    (void)object;
    (void)name;
    *(uintptr_t *)value = 1;
    return 0;
}

static uintptr_t stub_set(uintptr_t object, uintptr_t name, uintptr_t value)
{
    assert(object && name && value);
    return 0;
}

#define FN(type, address) ((address) == 0x100bba90 ? stub_stash : stub_set)
#include "talkman_hdr_pair_worker.inc"

int main(void)
{
    assert(shared_hdr_request(1, 1) == 0);
    char path[] = "/tmp/known-hdr-contract.XXXXXX";
    assert(mkdtemp(path));
    uint32_t desc[] = {3, 23, 0, 4, 2};
    const uint8_t natural[12] = {23}, artistic[12] = {47};
    assert(shared_hdr_output(path, 1, 0, 0, desc, 4, 2, natural, sizeof(natural)) < 0);
    assert(shared_hdr_output(path, 2, 1, 0, desc, 4, 2, natural, sizeof(natural)) < 0);
    assert(shared_hdr_output(path, 2, 0, 0, desc, 4, 2, natural, sizeof(natural) - 1) < 0);
    desc[1] = 22;
    assert(shared_hdr_output(path, 2, 0, 0, desc, 4, 2, natural, sizeof(natural)) < 0);
    desc[1] = 23;
    assert(shared_hdr_output(path, 2, 0, 0, desc, 4, 2, natural, sizeof(natural)) == 0);
    assert(shared_hdr_output(path, 2, 1, 1, desc, 4, 2, artistic, sizeof(artistic)) == 0);
    for (unsigned i = 0; i < 2; ++i) {
        char file[100];
        snprintf(file, sizeof(file), "%s/hdr-%s.nv12", path, i ? "artistic" : "natural");
        FILE *in = fopen(file, "rb");
        assert(in && fgetc(in) == (i ? 47 : 23));
        fclose(in);
        assert(unlink(file) == 0);
    }
    assert(rmdir(path) == 0);
    puts("PASS paired publisher writes ordered NV12 and rejects invalid descriptors");
}
