#define _GNU_SOURCE
#include <assert.h>
#include <stdio.h>
#include <string.h>
#include <sys/ioctl.h>
#include <sys/stat.h>
#include <unistd.h>
#include "sensors/imx230_long_exposure/native_roi_profile.h"

#define PROP_VALUE_MAX 92
#define SENSOR_ACK_MODEL_TEST
#define TALKMAN_TEMP_TEST
#undef TALKMAN_ROI_PROFILE_PATH
#define TALKMAN_ROI_PROFILE_PATH "roi-profile"

static int mock_ioctl(int fd, unsigned long request, void *argument);
static int mock_fstat(int fd, struct stat *info);
static int mock_close(int fd);
static int mock_property(const char *name, char *value);
#define ioctl mock_ioctl
#define fstat mock_fstat
#define __system_property_get mock_property
#include "sensor_ack/sensor_ack.c"
#undef fstat

enum { rear_fd = 100, front_fd = 101 };
static int ioctl_result;

static int mock_ioctl(int fd, unsigned long request, void *argument)
{
    assert(fd == rear_fd || fd == front_fd);
    assert((uint32_t)request == ACK_IOCTL_TEST && !is_temp_ioctl(argument));
    return ioctl_result;
}

static int mock_fstat(int fd, struct stat *info)
{
    assert(fd == rear_fd || fd == front_fd);
    *info = (struct stat){.st_mode = S_IFCHR, .st_rdev = fd, .st_ino = fd};
    return 0;
}

static int mock_close(int fd)
{
    assert(fd == rear_fd || fd == front_fd);
    return 0;
}

static int mock_property(const char *name, char *value)
{
    assert(!strcmp(name, TALKMAN_TEMP_PROP));
    value[0] = '\0';
    return 0; // Temperature observation is disabled.
}

static void write_table(int fd, struct ack_reg *regs, int rc)
{
    struct ack_setting setting = {.regs = regs, .size = 1, .addr_type = 2, .data_type = 1};
    struct ack_cfg cfg = {.type = 2, .value.setting = &setting};
    ioctl_result = rc;
    assert(tlit0(fd, ACK_IOCTL_TEST, &cfg) == rc);
}

static uint64_t expect_profile(unsigned slot)
{
    int fd = open(TALKMAN_ROI_PROFILE_PATH, O_RDONLY);
    if (!slot) {
        assert(fd == -1 && errno == ENOENT);
        return 0;
    }
    assert(fd >= 0);
    struct talkman_roi_profile profile;
    assert(read(fd, &profile, sizeof(profile)) == sizeof(profile));
    close(fd);
    assert(profile.daemon_pid == getpid() && profile.slot == slot && profile.generation);
    return profile.generation;
}

int main(void)
{
    struct ack_reg wide = {0x034c, 0x0a, 0};
    struct ack_reg full = {0x034c, 0x09, 0};
    struct ack_reg clark = {0x034c, 0x13, 0};
    struct ack_reg start = {0x0100, 1, 0};
    struct ack_reg stop = {0x0100, 0, 0};
    struct ack_reg ae = {0x0202, 0x02, 0};
    const struct talkman_roi_tables tables = {&wide, &full, &start, &stop};
    struct ack_cfg rear_info = {.type = 8, .value.name = "mot_imx230"};
    struct ack_cfg front_info = {.type = 8, .value.name = "ducati"};
    assert(!tlit0(rear_fd, ACK_IOCTL_TEST, &rear_info));
    assert(!tlit0(front_fd, ACK_IOCTL_TEST, &front_info));

    write_table(rear_fd, &full, 0);
    write_table(rear_fd, &start, 0);
    expect_profile(0); // No tables registered with the option disabled.
    talkman_sensor_roi_tables_v1(&tables);

    write_table(front_fd, &full, 0);
    write_table(front_fd, &start, 0);
    expect_profile(0);
    write_table(rear_fd, &full, -1);
    write_table(rear_fd, &start, 0);
    expect_profile(0); // A rejected table cannot confirm DCC12.

    write_table(rear_fd, &full, 0);
    write_table(rear_fd, &ae, 0);
    expect_profile(0); // Wait for successful stream-on.
    write_table(rear_fd, &start, 0);
    uint64_t first = expect_profile(8);
    write_table(rear_fd, &stop, 0);
    expect_profile(0);
    write_table(rear_fd, &start, 0);
    assert(expect_profile(8) > first); // Same sensor mode, fresh flush generation.

    write_table(rear_fd, &stop, 0);
    write_table(rear_fd, &clark, 0);
    write_table(rear_fd, &start, 0);
    expect_profile(0);
    write_table(rear_fd, &wide, 0);
    write_table(rear_fd, &start, 0);
    expect_profile(7);
    assert(!tlcl0(rear_fd));
    expect_profile(0);
    write_table(rear_fd, &start, 0);
    expect_profile(0); // FD reused without a new resolution program.
    puts("PASS sensor observer: disabled, front, failed write, DCC12, flush, Clark, DCC11, close");
}
