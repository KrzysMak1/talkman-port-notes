/* Private mathematical conformance test. No camera or sensor I/O. */
#define main saved_lsc_worker_main
#include "native_lsc_worker.c"
#undef main

typedef uintptr_t (*gamma_f2)(uintptr_t, uintptr_t);
static unsigned fixture_index, fixture_calls;
static int get_fixture_index(uintptr_t service, uintptr_t out)
{
    (void)service;
    *(uint32_t *)out = fixture_index;
    ++fixture_calls;
    return 0;
}

int main(int argc, char **argv)
{
    if (argc != 3) return 64;
    if (!load_image("/vendor/etc/camera/windows-iq-mapped.bin")) return 65;
    uint8_t *chroma = read_file(argv[1], 0xe854);
    if (!chroma || *(uint16_t *)chroma != 0x304) return 66;
    uint8_t *object = calloc(1, 0x30000), *state = calloc(1, 0x5000);
    uint8_t *common = calloc(1, 0x8010);
    if (!object || !state || !common) return 67;
    uint32_t status = ~0u;
    if (FN(f4,0x439c98)((uintptr_t)object,0,0,(uintptr_t)&status) != (uintptr_t)object || status) return 68;
    memcpy(object+0x1c,chroma,0xe854);
    uintptr_t raw = 0;
    if (FN(gamma_f2,0x43b2c0)((uintptr_t)object+8,(uintptr_t)&raw) || raw != (uintptr_t)object+0x28) return 69;
    if (memcmp((void *)raw,chroma+12,0x6600) || *(uint8_t *)(raw+0x4204)) return 70;
    uintptr_t vtable[40] = {0}, service[2] = {(uintptr_t)vtable,0};
    vtable[0x9c/4] = (uintptr_t)get_fixture_index;
    *(uint32_t *)(common+0x8000) = 0x4002000a;
    *(uintptr_t *)(state+0xd8c) = (uintptr_t)common;
    *(uintptr_t *)(state+0xd90) = (uintptr_t)service;
    uintptr_t wrapper[2] = {0,(uintptr_t)state};
    unsigned indexes[] = {0,100,117,118,119,137,156,157,200,353,354,355,374,393,394,395,500};
    uint32_t guarded[2+0x600/4];
    FILE *out = fopen(argv[2],"wb");
    if (!out) return 71;
    for (unsigned c=0; c<sizeof(indexes)/sizeof(indexes[0]); ++c) {
        fixture_index=indexes[c]; fixture_calls=0;
        memset(guarded,0xa5,sizeof(guarded));
        if (FN(f3,0x52c4e0)((uintptr_t)state,raw,(uintptr_t)(guarded+1)) || fixture_calls != 1) return 72;
        if (guarded[0] != 0xa5a5a5a5u || guarded[1+0x600/4] != 0xa5a5a5a5u) return 73;
        FN(gamma_f2,0x52c77c)((uintptr_t)wrapper,(uintptr_t)(guarded+1));
        if (fwrite(guarded+1,1,0x600,out) != 0x600) return 74;
        const unsigned offsets[] = {0x1e18,0x1618,0x1a18};
        for (unsigned channel=0; channel<3; ++channel)
            if (fwrite(state+offsets[channel],1,1024,out) != 1024) return 75;
    }
    if (fclose(out)) return 76;
    puts("PASS_STOCK_GAMMA_NATIVE 17 fixture indices; original ctor/getter/selector/packer; no camera I/O");
    free(common); free(state); free(object); free(chroma);
    return 0;
}
