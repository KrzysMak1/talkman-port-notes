/* Private owner-calibrated target-chain test. No camera/sensor I/O. */
#define main saved_lsc_worker_main
#include "native_lsc_worker.c"
#undef main
#include "../windows_awb/original_awb_engine.h"

int main(int argc, char **argv)
{
    if (argc != 3) return 64;
    front_mode = !strcmp(argv[1],"front");
    if (!front_mode && strcmp(argv[1],"rear")) return 64;
    if (!load_image("/vendor/etc/camera/windows-iq-mapped.bin")) return 65;
    struct original_awb_engine engine = {0};
    if (original_awb_construct(&engine)) return 66;
    (void)original_awb_frame;
    (void)original_awb_reset;
    uintptr_t core_gamma=FN(f0,0x4b6930)();
    if (!core_gamma) return 67;
    uint8_t *result=calloc(1,0xc10), *context=calloc(1,0xb8), *state=calloc(1,0x5000);
    if (!result || !context || !state) return 68;
    uint8_t raw[256];
    uint32_t native_description[12]={0,256,8,(uintptr_t)raw};
    uint32_t config[64]={1,0,0x1040001a,0x1050000e,0xc00};
    uint8_t block[0xc00]; uint16_t contiguous[768];
    config[0x80/4]=(uintptr_t)block;
    *(uintptr_t *)(context+0x48)=(uintptr_t)(result+0x60);
    uintptr_t wrapper[2]={0,(uintptr_t)state};
    unsigned gains[][2]={{256,256},{512,256},{1024,256},{2048,256},{2048,512},{2048,1024},{2048,2048},{1024,512}};
    FILE *out=fopen(argv[2],"wb"); if (!out) return 69;
    for (unsigned i=0; i<sizeof(gains)/sizeof(gains[0]); ++i) {
        uintptr_t t=engine.tuning+0x500;
        unsigned analog=gains[i][0], digital=gains[i][1];
        unsigned offset=digital>256?0x4c:0x1c;
        unsigned count=*(uint8_t *)(t+offset);
        uintptr_t steps=*(uintptr_t *)(t+offset+4);
        uintptr_t values=*(uintptr_t *)(t+(digital>256?0x68:0x64));
        unsigned gamma=FN(f4,0x4b699c)(count,steps,values,digital>256?digital:analog);
        if (gamma<20) gamma=20;
        FN(f6,0x4b6ac4)(core_gamma,(uintptr_t)raw,256,8,gamma,255);
        FN(f3,0x48f41c)(0,(uintptr_t)native_description,(uintptr_t)result);
        memset(block,0,sizeof(block));
        if (FN(f4,0x4810f0)(0,(uintptr_t)config,0,(uintptr_t)context)) return 70;
        for (unsigned c=0; c<3; ++c) memcpy(contiguous+c*256,block+c*0x400,512);
        FN(f3,0x52c77c)((uintptr_t)wrapper,(uintptr_t)contiguous,0);
        if (fwrite(raw,1,sizeof(raw),out)!=sizeof(raw) ||
            fwrite(result+0x27e,1,512,out)!=512 ||
            fwrite(block,1,sizeof(block),out)!=sizeof(block)) return 71;
        const unsigned offsets[]={0x1e18,0x1618,0x1a18};
        for (unsigned c=0; c<3; ++c)
            if (fwrite(state+offsets[c],1,1024,out)!=1024) return 72;
    }
    if (fclose(out)) return 73;
    puts("PASS_OWNER_GAMMA_NATIVE 8 gain cases; original target-to-VFE chain; no live ISP changes");
    return 0;
}
