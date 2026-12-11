#include <assert.h>
#include <stdio.h>
#include "af_bf_hpf.h"

int main(void)
{
    uint8_t config[0xf8];
    memset(config, 0xa5, sizeof(config));
    config[4] = 1;
    af_bf_windows_hpf(config);
    assert(config[0x0f] == 0xa5);
    for (unsigned i = 0x68; i < sizeof(config); ++i)
        assert(config[i] == 0xa5);

    config[4] = 3;
    af_bf_windows_hpf(config);
    assert(!memcmp(config + 0x10, config + 0x80, 88));
    for (unsigned i = 0x68; i < 0x80; ++i)
        assert(config[i] == 0xa5);
    for (unsigned i = 0xd8; i < sizeof(config); ++i)
        assert(config[i] == 0xa5);
    assert(fwrite(config + 0x10, 88, 1, stdout) == 1);
    return 0;
}
