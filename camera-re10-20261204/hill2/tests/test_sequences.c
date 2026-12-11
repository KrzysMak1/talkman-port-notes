#include <assert.h>
#include <stdio.h>
#include <string.h>
#include "talkman_hill_regs.h"

struct hill_reg { unsigned char addr, val; };
#include "hill_flash.c"

static void check(const struct flash_setting *actual, const struct hill_reg *kernel,
                  const unsigned char *expected, size_t count)
{
    assert(actual->count == count);
    assert(actual->address_type == BYTE_ADDRESS && actual->data_type == BYTE_DATA);
    assert(actual->delay == 0);
    for (size_t i = 0; i < count; ++i) {
        assert(kernel[i].addr == expected[2 * i]);
        assert(kernel[i].val == expected[2 * i + 1]);
        assert(actual->regs[i].address == kernel[i].addr);
        assert(actual->regs[i].value == kernel[i].val);
        assert(actual->regs[i].delay == 0);
    }
}

int main(void)
{
    struct flash_library *lib = flash_driver_open_lib();
    const struct hill_reg init[] = { HILL_WINDOWS_INIT_REGS }, off[] = { HILL_OFF_REGS };
    const struct hill_reg safe_init[] = { HILL_SAFE_INIT_REGS };
    const struct hill_reg low[] = { HILL_LEVEL_REGS(HILL_PREFLASH) };
    const struct hill_reg high[] = { HILL_LEVEL_REGS(HILL_MAIN) };
    const struct hill_reg torch[] = { HILL_LEVEL_REGS(HILL_TORCH) };
    const unsigned char init_bytes[] = {2,192,3,192,4,192,5,25,6,0,7,0,8,6};
    const unsigned char off_bytes[] = {8,3};
    const unsigned char safe_init_bytes[] = {8,3,2,0,3,0,4,0,5,25,6,0,7,0};
    const unsigned char low_bytes[] = {2,0x40,3,0x40,4,0x40,5,25,6,0,7,0,8,6};
    const unsigned char high_bytes[] = {2,0xe0,3,0xe0,4,0xe0,5,25,6,0,7,0,8,6};
    const unsigned char torch_bytes[] = {2,0x20,3,0x20,4,0x20,5,25,6,0,7,0,8,6};

    check(&lib->init, init, init_bytes, sizeof(init) / sizeof(init[0]));
    check(&lib->off, off, off_bytes, sizeof(off) / sizeof(off[0]));
    check(&lib->low, low, low_bytes, sizeof(low) / sizeof(low[0]));
    check(&lib->high, high, high_bytes, sizeof(high) / sizeof(high[0]));
    assert(sizeof(safe_init) == sizeof(safe_init_bytes));
    assert(memcmp(safe_init, safe_init_bytes, sizeof(safe_init)) == 0);
    assert(sizeof(torch) == sizeof(torch_bytes));
    assert(memcmp(torch, torch_bytes, sizeof(torch)) == 0);
    assert(lib->slave_address == HILL_ADDRESS && HILL_ALT_ADDRESS == 0x50 && HILL_ID == 0x16);
    assert(lib->driver_type == HILL_I2C && lib->duration[0] == HILL_HIGH_MS);
    assert(HILL_STANDBY_MS == 20 && HILL_TORCH_MS == 200 && HILL_LOW_MS == 500);
    puts("PASS Windows INIT, safe kernel INIT, OFF/TORCH/LOW/HIGH, ABI and limits");
}
