#!/usr/bin/env bash
set -euo pipefail
source_file=$1
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
# Compile the production prop selection in isolation from the Android service.
{
    printf '#include <assert.h>\n#include <stdint.h>\n#include <string.h>\n'
    sed -n '/^#define ARC_WIN_3A_PROP /p; /^#define ARC_FRONT_COLOR_PROP /p' "$source_file"
    cat <<'C'
static int rear_prop, front_prop;
static int prop_on(const char *name)
{
    if (!strcmp(name, ARC_WIN_3A_PROP)) return rear_prop;
    assert(!strcmp(name, ARC_FRONT_COLOR_PROP));
    return front_prop;
}
C
    sed -n '/^static int arc_win_3a_enabled(/,/^}/p' "$source_file"
    cat <<'C'
int main(void)
{
    for (rear_prop = 0; rear_prop <= 1; ++rear_prop)
        for (front_prop = 0; front_prop <= 1; ++front_prop) {
            assert(arc_win_3a_enabled(0) == rear_prop);
            assert(arc_win_3a_enabled(1) == front_prop);
        }
}
C
} > "$tmp/route.c"
gcc -std=c11 -Wall -Wextra -Werror "$tmp/route.c" -o "$tmp/route"
"$tmp/route"
printf '%s\n' 'Front/Rear Analyzer property isolation PASS'
