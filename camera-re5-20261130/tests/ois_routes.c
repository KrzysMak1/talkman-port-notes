#include <assert.h>
#include <errno.h>
#include <stdio.h>
#include <string.h>
#include "talkman_ois_mode.h"

static char calls[8];
static unsigned count;
static int kernel_error;

static int send_mode(char command)
{
    calls[count++] = command;
    if (command > '2' && kernel_error)
        return -kernel_error;
    return 0;
}

static void check(unsigned mode, int error, const char *expected, int rc)
{
    count = 0;
    memset(calls, 0, sizeof(calls));
    kernel_error = error;
    assert(talkman_ois_request(mode, send_mode) == rc);
    assert(strcmp(calls, expected) == 0);
}

int main(void)
{
    check(0, 0, "", -EINVAL);
    check(1, 0, "4", 0);
    check(2, 0, "5", 0);
    check(3, 0, "6", 0);
    check(4, 0, "", -EINVAL);
    check(1, EINVAL, "41", 0);
    check(2, EINVAL, "52", 0);
    check(3, EINVAL, "61", 0);
    check(2, EIO, "5", -EIO);
    puts("PASS Windows OIS request modes and current-kernel compatibility");
}
