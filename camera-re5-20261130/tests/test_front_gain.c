/* Host fixture for the actual sensor callbacks. The production ARM32 build
 * checks the binary layout separately. */
#define _POSIX_C_SOURCE 200809L
#include <stdio.h>
#define _Static_assert(...)
#include "ducati_lib.c"
#undef _Static_assert

static bool front_gain_property;

int property_get(const char *key, char *value, const char *fallback)
{
    (void)key;
    strcpy(value, fallback);
    return (int)strlen(value);
}

bool property_get_bool(const char *key, bool fallback)
{
    if (strcmp(key, "persist.camera.talkman.winfrontgain") == 0)
        return front_gain_property;
    return fallback;
}

int front_test_log(const char *format, ...)
{
    (void)format;
    return 0;
}

int main(int argc, char **argv)
{
    if (argc != 2 || (strcmp(argv[1], "1") && strcmp(argv[1], "0")))
        return 2;
    front_gain_property = argv[1][0] == '1';
    const struct ducati_sensor_lib *lib = sensor_open_lib();
    float requested;
    unsigned line_count;
    while (scanf("%f %u", &requested, &line_count) == 2) {
        struct ducati_exposure exposure;
        struct ducati_reg regs[16];
        struct ducati_setting program = {.regs = regs};
        if (lib->exposure.calculate(requested, line_count, &exposure) ||
            lib->exposure.fill(exposure.register_gain, exposure.sensor_digital_gain,
                               exposure.line_count, 0, 0, 0, &program) ||
            program.size != 16 || program.regs[5].address != 0x0204 ||
            program.regs[5].value != 0 || program.regs[6].address != 0x0205 ||
            program.regs[6].value != exposure.register_gain)
            return 3;
        for (unsigned i = 7; i <= 13; i += 2) {
            if (program.regs[i].address != 0x020e + (i - 7) ||
                program.regs[i + 1].address != program.regs[i].address + 1 ||
                program.regs[i].value * 256U + program.regs[i + 1].value !=
                    exposure.sensor_digital_gain)
                return 4;
        }
        printf("%u %u %u %a %a %a\n", exposure.register_gain,
               exposure.sensor_digital_gain, exposure.line_count,
               exposure.sensor_real_gain, exposure.sensor_real_digital_gain,
               exposure.digital_gain);
    }
    return 0;
}
