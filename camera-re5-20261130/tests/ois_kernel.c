#include <assert.h>
#include <errno.h>
#include <stdbool.h>
#include <stdint.h>
#include <stdio.h>
#include <string.h>

typedef uint16_t u16;
#define MSM_CAMERA_I2C_BYTE_DATA 1U
#define TALKMAN_EACA_DCC_VF 4U
#define TALKMAN_EACA_DCC_VIDEO 5U
#define TALKMAN_EACA_DCC_STILL 6U
#define pr_info(...) ((void)0)

struct msm_camera_i2c_client;
struct bus {
    int (*i2c_write)(struct msm_camera_i2c_client *, u16, u16, unsigned);
    int (*i2c_read)(struct msm_camera_i2c_client *, u16, u16 *, unsigned);
};
struct msm_camera_i2c_client { const struct bus *i2c_func_tbl; };
struct msm_actuator_ctrl_t {
    struct msm_camera_i2c_client i2c_client;
    bool talkman_eaca_verified;
};
static unsigned talkman_eaca_ois_mode = 1;
static unsigned command;
static u16 fail_register;
static u16 registers[0x530];
static struct operation { char op; u16 reg, value; } events[32];
static unsigned count;

static unsigned talkman_eaca_effective_ois_mode(void) { return command; }
static int wr(struct msm_camera_i2c_client *client, u16 reg, u16 value, unsigned type)
{
    (void)client;
    assert(type == MSM_CAMERA_I2C_BYTE_DATA && reg < 0x530 && count < 32);
    events[count++] = (struct operation){'w', reg, value};
    if (reg == fail_register)
        return -EIO;
    registers[reg] = value;
    return 0;
}
static int rd(struct msm_camera_i2c_client *client, u16 reg, u16 *value, unsigned type)
{
    (void)client;
    assert(type == MSM_CAMERA_I2C_BYTE_DATA && reg < 0x530 && count < 32);
    *value = registers[reg];
    events[count++] = (struct operation){'r', reg, *value};
    return 0;
}
static int talkman_eaca_poll(struct msm_camera_i2c_client *client, u16 reg,
                            unsigned mask, bool set, unsigned tries, unsigned delay)
{
    u16 status;
    assert(reg == 0x524 && mask == 0xff && set && tries == 100 && delay == 1000);
    return rd(client, reg, &status, MSM_CAMERA_I2C_BYTE_DATA);
}

#include "ois_configure.inc"

int main(void)
{
    const struct bus ops = {wr, rd};
    struct msm_actuator_ctrl_t ctrl = {{&ops}, true};
    registers[0x524] = 1;
    for (command = 0; command <= 6; ++command) {
        if (command == 3)
            continue;
        count = 0;
        assert(talkman_eaca_configure_ois(&ctrl) == 0);
        printf("%u", command);
        for (unsigned i = 0; i < count; ++i)
            printf(" %c:%04x:%02x", events[i].op, events[i].reg, events[i].value);
        putchar('\n');
    }
    count = 0;
    command = TALKMAN_EACA_DCC_VIDEO;
    fail_register = 0x521;
    assert(talkman_eaca_configure_ois(&ctrl) == -EIO && registers[0x520] == 1);
    assert(events[count - 1].op == 'w' && events[count - 1].reg == 0x520);
    return 0;
}
