#!/usr/bin/env python3
"""W12 review 4: the program-cache temporary name is unique per process and thread."""
import subprocess, tempfile
from pathlib import Path
w = Path(__file__).resolve().parents[1]
src = (w / 'scripts/program_cache.h').read_text()
a = src.index('static void cache_tmp_name(')
fn = src[a:src.index('static void cache_store(', a)]
assert 'cache_tmp_name(tmp,sizeof tmp,path);' in src and '"%s.tmp"' not in src
code = r'''#define _GNU_SOURCE
#include <assert.h>
#include <pthread.h>
#include <stdio.h>
#include <string.h>
#include <sys/syscall.h>
#include <sys/wait.h>
#include <unistd.h>
''' + fn + r'''
static char names[2][160];
static void *run(void *p) { cache_tmp_name(p, 160, "/data/vendor/camera/arc-gl-0011223344556677.bin"); return NULL; }
int main(void) {
    pthread_t t;
    run(names[0]);
    pthread_create(&t, NULL, run, names[1]);
    pthread_join(t, NULL);
    assert(strcmp(names[0], names[1]));            /* two threads */
    int fd[2]; assert(!pipe(fd));
    pid_t child = fork();
    if (!child) { run(names[1]); return write(fd[1], names[1], 160) != 160; }
    char other[160]; assert(read(fd[0], other, 160) == 160);
    waitpid(child, NULL, 0);
    assert(strcmp(names[0], other));               /* two processes */
    assert(strstr(other, ".bin.") && strlen(other) < 159 && !strcmp(other + strlen(other) - 4, ".tmp"));
    puts("PASS unique program cache temporary name (thread, process)");
    return 0;
}
'''
with tempfile.TemporaryDirectory() as td:
    t = Path(td)
    (t / 'c.c').write_text(code)
    subprocess.run(['gcc', '-std=gnu11', '-Wall', '-Werror', '-pthread', str(t / 'c.c'), '-o', str(t / 'c')], check=True)
    subprocess.run([str(t / 'c')], check=True)
