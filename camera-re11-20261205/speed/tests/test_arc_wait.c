/* Exercise the daemon wait code with real Linux child processes. */
#define _GNU_SOURCE
#include <errno.h>
#include <signal.h>
#include <time.h>

static int force_wait_error;

static int test_timedwait(const sigset_t *mask, siginfo_t *info,
                          const struct timespec *timeout)
{
    if (force_wait_error) {
        errno = ENOSYS;
        return -1;
    }
    return sigtimedwait(mask, info, timeout);
}

#define sigtimedwait test_timedwait
#include "talkman_arc_wait.h"
#undef sigtimedwait
#include <assert.h>
#include <stdio.h>

int main(void)
{
    assert(arcfast_mode("") == ARCFAST_OFF);
    assert(arcfast_mode("trace") == ARCFAST_TRACE);
    assert(arcfast_mode("1") == ARCFAST_ON);
    assert(arcfast_mode("true") == ARCFAST_OFF);
    
    for (int mode = ARCFAST_OFF; mode <= ARCFAST_ON; mode++) {
        struct arc_wait_stats stats = {0};
        uint64_t start = now_ms();
        pid_t pid = fork();
        assert(pid >= 0);
        if (!pid) _exit(7);
        int status = 0;
        assert(arc_wait(pid, start, 1000, &status, mode, &stats) == 0);
        assert(WIFEXITED(status) && WEXITSTATUS(status) == 7);

        start = now_ms();
        pid = fork();
        assert(pid >= 0);
        if (!pid) {
            for (;;) pause();
        }
        assert(arc_wait(pid, start, 25, &status, mode, &stats) == 22);
        assert(now_ms() - start >= 25);
        assert(WIFSIGNALED(status) && WTERMSIG(status) == SIGKILL);
        assert(waitpid(pid, &status, WNOHANG) == -1 && errno == ECHILD);
        sigset_t mask;
        assert(sigprocmask(SIG_SETMASK, NULL, &mask) == 0);
        assert(sigismember(&mask, SIGCHLD) == 0);
    }
    force_wait_error = 1;
    int barrier[2];
    assert(pipe(barrier) == 0);
    uint64_t start = now_ms();
    pid_t pid = fork();
    assert(pid >= 0);
    if (!pid) {
        close(barrier[1]);
        char b;
        if (read(barrier[0], &b, 1) != 0) _exit(8);
        _exit(9);
    }
    close(barrier[0]);
    // With the writer held open, the child cannot finish before sigtimedwait.
    struct arc_wait_stats stats = {0};
    int status;
    assert(arc_wait(pid, start, 25, &status, ARCFAST_ON, &stats) == 22);
    assert(stats.fast_error == ENOSYS);
    assert(WIFSIGNALED(status) && WTERMSIG(status) == SIGKILL);
    close(barrier[1]);
    sigset_t mask;
    assert(sigprocmask(SIG_SETMASK, NULL, &mask) == 0);
    assert(sigismember(&mask, SIGCHLD) == 0);
    puts("PASS property, status, deadline, reap, signal mask, ENOSYS fallback");
}
