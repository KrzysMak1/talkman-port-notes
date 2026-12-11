#define _POSIX_C_SOURCE 200809L
#include <assert.h>
#include <stdint.h>
#include <stdlib.h>
#include <string.h>

static int seen;
static int32_t value;

static int set_i32(uintptr_t image, uintptr_t key, uintptr_t input)
{
    assert(image == 42 && !strcmp((const char *)key, "NIPA.SensorTemperature"));
    ++seen;
    value = (int32_t)input;
    return 0;
}

#define FN(type, address) ((void)sizeof(char[(address) == 0x100bfe0c ? 1 : -1]), set_i32)
static int worker_input(int real_raw, unsigned n)
{
    uintptr_t image = 42;
#include "sensor_temperature_worker.inc"
    return temp;
}

int main(void)
{
    unsetenv("TALKMAN_ARC_INPUTS");
    unsetenv("TALKMAN_SENSOR_TEMP");
    assert(worker_input(1, 0) == 20 && seen == 0);
    setenv("TALKMAN_SENSOR_TEMP", "-128", 1);
    assert(worker_input(1, 0) == 20 && seen == 0);
    setenv("TALKMAN_SENSOR_TEMP", "40junk", 1);
    assert(worker_input(1, 0) == 20 && seen == 0);
    setenv("TALKMAN_SENSOR_TEMP", "-1", 1);
    assert(worker_input(1, 0) == -1 && seen == 1 && value == -1);
    setenv("TALKMAN_SENSOR_TEMP", "20", 1);
    assert(worker_input(1, 0) == 20 && seen == 2 && value == 20);
    assert(worker_input(0, 0) == 20 && seen == 2);
    setenv("TALKMAN_SENSOR_TEMP_FRAMES", "41,-128,-2", 1);
    assert(worker_input(1, 0) == 41 && value == 41 && seen == 3);
    assert(worker_input(1, 1) == 20 && seen == 3);
    assert(worker_input(1, 2) == -2 && value == -2 && seen == 4);
    assert(worker_input(1, 3) == 20 && seen == 4);
    assert(worker_input(0, 0) == 20 && seen == 4);
    return 0;
}
