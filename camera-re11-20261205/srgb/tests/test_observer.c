#define _GNU_SOURCE
#include <assert.h>
#include <stdio.h>
#include "winsrgb_ioctl_diag.h"

enum { CMD = 64, DATA = 256, NEXT = 512 };
static uint8_t memory[1024];
static struct winsrgb_write writes[8];
static unsigned count;

static int copy(void *dst, const void *src, size_t size)
{
    uintptr_t offset = (uintptr_t)src;
    if (!offset || offset >= sizeof(memory) || size > sizeof(memory) - offset)
        return 1;
    memcpy(dst, memory + offset, size);
    return 0;
}

static void emit(const struct winsrgb_write *write, void *ctx)
{
    assert(ctx == memory && count < sizeof(writes) / sizeof(*writes));
    writes[count++] = *write;
}

int main(void)
{
    const struct vfe_list32 head = {{3, 60, DATA, CMD}, NEXT, 20};
    const struct vfe_list32 next = {{1, 60, DATA, CMD + 32}, 0, 0};
    const struct vfe_reg32 reg[] = {
        {0x584, 0, 24, 0}, {0x18, 0x00800000, 0x00800000, 3}, {0x5d0, 8, 52, 1},
    };
    uint32_t data[15];
    for (unsigned i = 0; i < 15; ++i)
        data[i] = 100 + i;
    memcpy(memory + CMD, reg, sizeof(reg));
    memcpy(memory + DATA, data, sizeof(data));
    memcpy(memory + NEXT, &next, sizeof(next));

    assert(!winsrgb_scan_config(&head.cfg, 0, copy, emit, memory));
    assert(count == 3 && writes[0].offset == 0x588 && writes[0].words == 5);
    assert(writes[0].values[0] == 101 && writes[0].values[4] == 105);
    assert(writes[1].type == 3 && writes[1].mask == 0x00800000);
    assert(writes[2].words == 13 && writes[2].values[12] == 114);

    count = 0;
    memcpy(memory + 16, &head, sizeof(head));
    assert(!winsrgb_scan_ioctl((void *)16, 1, copy, emit, memory));
    assert(count == 4 && writes[3].node == 1 && writes[3].offset == 0x5d0);
    count = 0;
    assert(!winsrgb_scan_ioctl((void *)16, 0, copy, emit, memory) && count == 3);

    struct vfe_list32 malformed = next;
    malformed.next = 16;
    malformed.next_size = 20;
    memcpy(memory + NEXT, &malformed, sizeof(malformed));
    count = 0;
    assert(winsrgb_scan_ioctl((void *)16, 1, copy, emit, memory) && count == 4);

    malformed = next;
    malformed.cfg.cmd_len = 59;
    memcpy(memory + NEXT, &malformed, sizeof(malformed));
    count = 0;
    assert(winsrgb_scan_ioctl((void *)16, 1, copy, emit, memory) && count == 3);

    malformed = head;
    malformed.cfg.commands = 0xfffffff0;
    memcpy(memory + 16, &malformed, sizeof(malformed));
    count = 0;
    assert(winsrgb_scan_ioctl((void *)16, 1, copy, emit, memory) && !count);
    assert(vfe_copy_memory(data, (void *)1, sizeof(data)) != 0);

    puts("PASS native list/single: partial, mask, repeated CC, cycles, bounds, unreadable memory");
}
