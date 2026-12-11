#include <android/log.h>
#include <cutils/properties.h>
#include <fcntl.h>
#include <pthread.h>
#include <string.h>
#include <time.h>
#include <unistd.h>
#include "native_modes.h"

#include "clark_sensor_abi.h"

void talkman_winmodes_install(struct ducati_sensor_lib *lib, uintptr_t base);
int talkman_apply_windows_geometry(struct ducati_sensor_lib *lib);

static unsigned properties;
static const unsigned char *dcc;

/* Fake /data/vendor/camera: the two guard files of native_guard.h. The Python
 * replay reads `probe_state` back out of the emulated image. */
struct probe_state {
    unsigned threads, unlink_pending, unlink_failed, pending_exists, failed_exists;
    char pending[32], failed[32];
};
struct probe_state probe_state;

static int same(const char *a, const char *b)
{
    while (*a && *a == *b) {
        ++a;
        ++b;
    }
    return *a == *b;
}

int8_t property_get_bool(const char *key, int8_t fallback)
{
    if (same(key, "persist.camera.talkman.winmodes"))
        return (properties & 1u) != 0;
    if (same(key, "persist.camera.talkman.fullraw"))
        return (properties & 2u) != 0;
    if (same(key, TALKMAN_NATIVE_MODES_PROP))
        return (properties & 8u) != 0;
    if (same(key, TALKMAN_NATIVE_PDAF_PROP) || same(key, "persist.camera.talkman.pdaf") ||
        same(key, "persist.camera.talkman.pdafrdi"))
        return (properties & 16u) != 0;
    return fallback;
}

int __android_log_print(int priority, const char *tag, const char *format, ...)
{
    (void)priority;
    (void)tag;
    (void)format;
    return 0;
}

int memcmp(const void *left, const void *right, size_t count)
{
    const unsigned char *a = left, *b = right;
    for (size_t i = 0; i < count; ++i)
        if (a[i] != b[i])
            return (int)a[i] - (int)b[i];
    return 0;
}

int strcmp(const char *left, const char *right)
{
    return !same(left, right);
}

size_t strlen(const char *text)
{
    size_t length = 0;
    while (text[length])
        ++length;
    return length;
}

void *memcpy(void *target, const void *source, size_t count)
{
    unsigned char *out = target;
    const unsigned char *in = source;
    for (size_t i = 0; i < count; ++i)
        out[i] = in[i];
    return target;
}


/* Bits 10..12 select the nativepreview value: 0 unset (default), 1..5 below. */
static const char preview_text[6][11] = { "bogus", "dpcm", "dpcm_clark", "raw10", "off", "bogus" };
static const char *preview_value(unsigned index)
{
    return preview_text[index < 6 ? index : 0];
}

int property_get(const char *key, char *value, const char *fallback)
{
    if (same(key, TALKMAN_NATIVE_PREVIEW_PROP) && ((properties >> 10) & 7u))
        fallback = preview_value((properties >> 10) & 7u);
    size_t i = 0;
    while ((value[i] = fallback[i]))
        ++i;
    return (int)i;
}

int open(const char *path, int flags, ...)
{
    if (same(path, TALKMAN_NATIVE_READY_FILE))
        return 8; /* readiness lease, see native_ready.h */
    if (same(path, TALKMAN_NATIVE_PREVIEW_PENDING)) {
        if (flags & O_CREAT) {
            probe_state.pending_exists = 1;
            probe_state.pending[0] = 0;
        }
        return probe_state.pending_exists ? 9 : -1;
    }
    if (same(path, TALKMAN_NATIVE_PREVIEW_FAILED)) {
        if (flags & O_CREAT) {
            probe_state.failed_exists = 1;
            probe_state.failed[0] = 0;
        }
        return probe_state.failed_exists ? 10 : -1;
    }
    return dcc && same(path, "/vendor/etc/camera/windows-rear.dcc") ? 7 : -1;
}

static char *probe_file(int fd)
{
    return fd == 9 ? probe_state.pending : fd == 10 ? probe_state.failed : 0;
}

ssize_t read(int fd, void *target, size_t count)
{
    char *file = probe_file(fd);
    size_t length = 0;
    if (!file)
        return -1;
    while (file[length])
        ++length;
    if (length > count)
        length = count;
    memcpy(target, file, length);
    return length;
}

ssize_t write(int fd, const void *source, size_t count)
{
    char *file = probe_file(fd);
    size_t length = 0;
    if (!file)
        return -1;
    while (file[length])
        ++length;
    for (size_t i = 0; i < count && length + 1 < sizeof(probe_state.pending); ++i)
        file[length++] = ((const char *)source)[i] == '\n' ? 0 : ((const char *)source)[i];
    file[length] = 0;
    return count;
}

int unlink(const char *path)
{
    if (same(path, TALKMAN_NATIVE_PREVIEW_PENDING)) {
        probe_state.pending_exists = 0;
        probe_state.pending[0] = 0;
        ++probe_state.unlink_pending;
        return 0;
    }
    if (same(path, TALKMAN_NATIVE_PREVIEW_FAILED)) {
        probe_state.failed_exists = 0;
        probe_state.failed[0] = 0;
        ++probe_state.unlink_failed;
        return 0;
    }
    return -1;
}

/* The grace timer is only counted: the replay never lets time pass. */
int pthread_create(pthread_t *thread, const pthread_attr_t *attr, void *(*start)(void *), void *arg)
{
    (void)thread;
    (void)attr;
    (void)start;
    (void)arg;
    ++probe_state.threads;
    return 0;
}

int pthread_detach(pthread_t thread)
{
    (void)thread;
    return 0;
}

int nanosleep(const struct timespec *request, struct timespec *remain)
{
    (void)request;
    (void)remain;
    return 0;
}

/* Bit 32 makes the readiness lock unavailable (another daemon holds it). */
int fcntl(int fd, int command, ...)
{
    (void)command;
    return fd == 8 && !(properties & 32u) ? 0 : -1;
}

ssize_t pread(int fd, void *target, size_t count, off_t offset)
{
    if (fd != 7 || offset < 0 || count > 0x1600 || (size_t)offset > 0x1600 - count)
        return -1;
    memcpy(target, dcc + offset, count);
    return count;
}

int close(int fd)
{
    return fd == 7 || fd == 8 || fd == 9 || fd == 10 ? 0 : -1;
}

void *memset(void *target, int value, size_t count)
{
    unsigned char *out = target;
    for (size_t i = 0; i < count; ++i)
        out[i] = (unsigned char)value;
    return target;
}

static void copy_text(char *target, const char *source)
{
    while ((*target++ = *source++)) {}
}

int run_picker_probe(struct ducati_sensor_lib *lib, uintptr_t base, unsigned bits, const unsigned char *file)
{
    properties = bits;
    dcc = file;
    if (bits & 128u) { /* the previous daemon died inside the guard window */
        probe_state.pending_exists = 1;
        copy_text(probe_state.pending, "dpcm");
    }
    if (bits & 256u) { /* the requested variant has failed before */
        probe_state.failed_exists = 1;
        copy_text(probe_state.failed, ((bits >> 10) & 7u) ? preview_value((bits >> 10) & 7u) : "dpcm");
    }
    if (bits & 512u) { /* another variant failed before */
        probe_state.failed_exists = 1;
        copy_text(probe_state.failed, "other");
    }
    if ((bits & 4u) && talkman_apply_windows_geometry(lib))
        return 1;
    if (bits & 64u)
        lib->slave.sensor[0] = 'x'; /* after geometry: only install_native_modes can notice */
    talkman_winmodes_install(lib, base);
    return 0;
}
