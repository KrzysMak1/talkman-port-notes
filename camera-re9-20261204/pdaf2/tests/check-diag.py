"""Small test for the bounded diagnostic capture from a native RDI mmap."""
from pathlib import Path
import subprocess
import sys

out = Path(__file__).resolve().parents[1]
src = Path(sys.argv[1])
observer = src.read_text()
start = observer.index("enum { AF_PD_CLARK_RDI_CAPACITY")
end = observer.index("static void af_measure_pd_event(", start)
fixture = r'''
#include <assert.h>
#include <stdarg.h>
#include <stdint.h>
#include <stdio.h>
#include <string.h>
#define AF_PD_PACKED_BYTES 965
static int reports;
static void check_log(const char *fmt, ...)
{
    char line[2300];
    va_list ap;
    va_start(ap, fmt);
    vsnprintf(line, sizeof(line), fmt, ap);
    va_end(ap);
    assert(strstr(line, "id=0001000f frame=3 idx=2 used=0"));
    char expected[80];
    const unsigned offset = (unsigned)reports * AF_PD_PACKED_BYTES;
    const unsigned remaining = 21376 - offset;
    const unsigned sample = remaining < AF_PD_PACKED_BYTES ? remaining : AF_PD_PACKED_BYTES;
    snprintf(expected, sizeof(expected), "offset=%u hex=%s", offset, offset == 0 ? "5a" :
             offset == 22 * AF_PD_PACKED_BYTES ? "7c" : "00");
    assert(strstr(line, expected));
    assert(strlen(strstr(line, "hex=") + 4) == 2 * sample);
    ++reports;
}
#define LOG check_log
'''
footer = r'''
int main(void)
{
    uint8_t bytes[21376] = {0};
    bytes[0] = 0x5a;
    bytes[22 * AF_PD_PACKED_BYTES] = 0x7c;
    af_measure_pd_diagnostic(bytes, 0x1000f, 3, 2, 0);
    assert(reports == 23);
    return 0;
}
'''
test = out / 'build/check-diag.c'
test.write_text(fixture + observer[start:end] + footer)
exe = test.with_suffix('')
subprocess.run(['cc', '-std=c11', '-Wall', '-Wextra', '-Werror', str(test), '-o', str(exe)], check=True)
subprocess.run([str(exe)], check=True)
print('PASS: pełne 21376 B w 23 rekordach hex z identyfikatorami klatki i bufora')
