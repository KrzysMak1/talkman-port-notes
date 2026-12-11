#include <assert.h>
#include <stdio.h>
#include <stdlib.h>
#include "windows_base_gamma.h"

int main(int argc, char **argv)
{
    assert(windows_base_gamma_index("") == -1);
    assert(windows_base_gamma_index("-1") == -1);
    assert(windows_base_gamma_index("1x") == -1);
    assert(windows_base_gamma_index("1001") == -1);
    assert(windows_base_gamma_index("1000") == 1000);
    assert(windows_base_gamma_index("0") == 0);
    assert(argc == 3);
    unsigned sensor = (unsigned)atoi(argv[1]);
    int index = windows_base_gamma_index(argv[2]);
    assert(sensor < 2 && index >= 0);
    uint16_t out[768];
    windows_base_gamma_select(sensor, index, out);
    assert(fwrite(out, sizeof(out), 1, stdout) == 1);
    return 0;
}
