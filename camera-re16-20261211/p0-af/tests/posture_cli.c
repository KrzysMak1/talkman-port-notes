#define _GNU_SOURCE
/* Prints af_posture_convert() of an Android accelerometer sample (m/s^2). */
#include <stdio.h>
#include <stdlib.h>
#include "af_posture.h"

int main(int argc, char **argv)
{
    float a[3], xyz[3];
    if (argc != 4)
        return 2;
    for (int i = 0; i < 3; ++i)
        a[i] = strtof(argv[i + 1], NULL);
    if (!af_posture_convert(a, xyz))
        return 1;
    printf("%.9g %.9g %.9g\n", (double)xyz[0], (double)xyz[1], (double)xyz[2]);
    return 0;
}
