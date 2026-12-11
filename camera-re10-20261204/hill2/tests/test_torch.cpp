/* Compile the real HAL path with property and sysfs boundaries replaced. */
#include <cassert>
#include <cerrno>
#include <cstring>
#include <fcntl.h>
#include <string>
#include <unistd.h>

static const char *prop = "0";
static int ready = -1;
static int legacy_level, hill_level;
static bool gpio_present = true, hill_writable = true;

static int property_get(const char *key, char *out, const char *fallback)
{
    assert(std::strcmp(key, "persist.camera.talkman.hillflash") == 0);
    return std::strlen(std::strcpy(out, prop ? prop : fallback));
}

enum { GPIO = 3, MAX, READY, HILL };

static int sysfs_fd(const char *path)
{
    const char *name = std::strrchr(path, '/') + 1;
    if (std::strcmp(name, "brightness") == 0 && gpio_present)
        return GPIO;
    if (std::strcmp(name, "max_brightness") == 0 && gpio_present)
        return MAX;
    if (std::strcmp(name, "hill_ready") == 0 && ready >= 0)
        return READY;
    if (std::strcmp(name, "hill_torch") == 0 && hill_writable)
        return HILL;
    errno = ENOENT;
    return -1;
}

static int sysfs_access(const char *path, int mode)
{
    assert(mode == W_OK);
    return sysfs_fd(path) < 0 ? -1 : 0;
}

static int sysfs_open(const char *path, int flags)
{
    assert(flags & O_CLOEXEC);
    return sysfs_fd(path);
}

static ssize_t sysfs_read(int fd, void *out, size_t count)
{
    int level = fd == GPIO ? legacy_level : fd == MAX ? 255 :
            fd == READY ? ready : hill_level;
    std::string bytes = std::to_string(level) + "\n";
    assert(count >= bytes.size());
    std::memcpy(out, bytes.data(), bytes.size());
    return bytes.size();
}

static ssize_t sysfs_write(int fd, const void *buf, size_t count)
{
    assert(fd == GPIO || fd == HILL);
    int level = std::stoi(std::string(static_cast<const char *>(buf), count));
    (fd == GPIO ? legacy_level : hill_level) = level;
    return count;
}

static int sysfs_close(int fd)
{
    assert(fd >= GPIO && fd <= HILL);
    return 0;
}

#define access sysfs_access
#define open sysfs_open
#define read sysfs_read
#define write sysfs_write
#define close sysfs_close
#include "QCameraTorch.cpp"

int main()
{
    using qcamera::QCameraTorch;

    const char *off_values[] = {"0", "", nullptr};
    for (const char *off : off_values) {
        prop = off;
        ready = 1;
        assert(QCameraTorch::hasTorch() && !QCameraTorch::isTorchOn());
        assert(QCameraTorch::setTorch(true) == 0 && legacy_level == 255 && !hill_level);
        assert(QCameraTorch::setTorch(false) == 0 && !legacy_level);
    }
    prop = "1";
    for (int unavailable : {-1, 0}) {
        ready = unavailable;
        assert(QCameraTorch::hasTorch());
        assert(QCameraTorch::setTorch(true) == 0 && legacy_level == 255 && !hill_level);
        assert(QCameraTorch::setTorch(false) == 0 && !legacy_level);
    }

    ready = 1;
    assert(QCameraTorch::hasTorch());
    assert(QCameraTorch::setTorch(true) == 0 && hill_level == 1 && !legacy_level);
    assert(QCameraTorch::isTorchOn());
    assert(QCameraTorch::setTorch(false) == 0 && !hill_level);
    hill_writable = false;
    assert(!QCameraTorch::hasTorch() && QCameraTorch::setTorch(true) == -ENOENT);
    assert(!legacy_level);
    puts("PASS QCameraTorch property off, unavailable hardware, Hill on/off and errors");
}
