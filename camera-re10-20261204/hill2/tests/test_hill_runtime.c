/* Host test of the actual Hill transport, watchdog and load accounting.
 * CCI, GPIO, time and kernel scheduling are the hardware boundary.
 */
#include <assert.h>
#include <errno.h>
#include <stdlib.h>
#include <sys/types.h>
#include <stdbool.h>
#include <stddef.h>
#include <stdint.h>
#include <stdio.h>
#include <string.h>

typedef uint8_t u8;
typedef uint16_t u16;
typedef uint64_t u64;
typedef int64_t s64;
typedef int64_t ktime_t;
typedef int spinlock_t;
struct led_classdev { int unused; };
struct hrtimer { int unused; };
struct work_struct { int unused; };
struct msm_camera_cci_client { unsigned int sid; };
struct msm_camera_i2c_client;
struct i2c_ops {
	int (*i2c_read)(struct msm_camera_i2c_client *, int, u16 *, int);
	int (*i2c_write)(struct msm_camera_i2c_client *, int, int, int);
	int (*i2c_util)(struct msm_camera_i2c_client *, int);
};
struct msm_camera_i2c_client {
	struct msm_camera_cci_client *cci_client;
	const struct i2c_ops *i2c_func_tbl;
};
struct talkman_hill;
struct msm_flash_ctrl_t;
struct msm_flash_func_t { int (*camera_flash_release)(struct msm_flash_ctrl_t *); };
struct msm_flash_ctrl_t {
	struct msm_camera_i2c_client flash_i2c_client;
	void *flash_mutex;
	struct talkman_hill *hill;
	int flash_state;
	struct msm_flash_func_t *func_tbl;
};
struct device { struct msm_flash_ctrl_t *ctrl; };
struct device_attribute { int unused; };
struct msm_flash_init_info_t {
	unsigned int flash_driver_type, slave_addr;
	const void *settings, *power_setting_array;
};
struct msm_flash_cfg_data_t {
	int cfg_type, flash_duration[3];
	union {
		struct msm_flash_init_info_t *flash_init_info;
		const void *settings;
	} cfg;
};
enum { FLASH_DRIVER_I2C = 1, FLASH_DRIVER_DEFAULT = 3 };
enum { CFG_FLASH_INIT, CFG_FLASH_RELEASE, CFG_FLASH_OFF, CFG_FLASH_LOW, CFG_FLASH_HIGH };
enum { MSM_CAMERA_FLASH_RELEASE, MSM_CAMERA_FLASH_INIT };
#define PAGE_SIZE 4096
#define scnprintf snprintf
#define DEVICE_ATTR(name, mode, show, store) int dev_attr_##name __attribute__((unused))
#define dev_get_drvdata(dev) ((dev)->ctrl)
#define is_compat_task() 1
#define copy_from_user(dst, src, n) (memcpy(dst, src, n), 0)

static int kstrtouint(const char *buf, int base, unsigned int *value)
{
	char *end;

	*value = strtoul(buf, &end, base);
	return end == buf || (*end && strcmp(end, "\n")) ? -EINVAL : 0;
}
enum hrtimer_restart { HRTIMER_NORESTART };
enum led_brightness { LED_OFF, LED_FULL = 255 };
enum { MSM_CAMERA_I2C_BYTE_DATA, MSM_CCI_INIT, MSM_CCI_RELEASE };
#define NSEC_PER_MSEC 1000000
#define HRTIMER_MODE_ABS_PINNED 0
#define ARRAY_SIZE(x) (sizeof(x) / sizeof((x)[0]))
#define ACCESS_ONCE(x) (x)
#define container_of(p, t, member) ((t *)((char *)(p) - offsetof(t, member)))
#define pr_info(...) do { if (0) printf(__VA_ARGS__); } while (0)
#define pr_err(...) pr_info(__VA_ARGS__)
#define local_irq_save(flags) ((flags) = 0)
#define local_irq_restore(flags) ((void)(flags))
#define spin_lock_irqsave(lock, flags) ((void)(lock), (flags) = 0)
#define spin_unlock_irqrestore(lock, flags) ((void)(lock), (void)(flags))
#define ktime_add(a, b) ((a) + (b))
#define ktime_compare(a, b) (((a) > (b)) - ((a) < (b)))
#define ktime_to_ms(t) ((t) / NSEC_PER_MSEC)
#define ktime_set(s, n) ((ktime_t)(s) * 1000000000 + (n))
#define min_t(t, a, b) ((t)(a) < (t)(b) ? (t)(a) : (t)(b))
#define mutex_lock(p) ((void)(p))
#define mutex_unlock(p) ((void)(p))

static ktime_t fake_now;
static int gpio_value, rises, pending, cci_refs, reads, writes, enable_writes;
static int id_primary, id_alt, fail_off, fail_on;
static int release_error;
static u8 regs[256];
static unsigned int seen[4];

static ktime_t ktime_get(void) { return fake_now; }
static void gpio_set_value(int gpio, int value)
{
	assert(gpio == 12);
	rises += value && !gpio_value;
	gpio_value = value;
}
static int gpio_get_value(int gpio)
{
	assert(gpio == 12);
	return gpio_value;
}
#define hrtimer_cancel(timer) ((void)(timer))
#define hrtimer_start(timer, deadline, mode) ((void)(timer), (void)(deadline), (void)(mode))
#define schedule_work(work) ((void)(work), ++pending)
#define queue_work(queue, work) schedule_work(work)
#define usleep_range(a, b) ((void)(a), (void)(b))

static int read_reg(struct msm_camera_i2c_client *bus, int reg, u16 *v, int type)
{
	int id = bus->cci_client->sid == 0x30 ? id_primary : id_alt;
	assert(type == MSM_CAMERA_I2C_BYTE_DATA && cci_refs == 1);
	if (!reg) {
		assert(!gpio_value);
		assert(reads < (int)ARRAY_SIZE(seen));
		seen[reads++] = bus->cci_client->sid;
		if (id < 0)
			return id;
		*v = id;
	} else {
		*v = regs[reg];
	}
	return 0;
}

static int write_reg(struct msm_camera_i2c_client *bus, int reg, int value,
		     int type)
{
	int id = bus->cci_client->sid == 0x30 ? id_primary : id_alt;
	assert(type == MSM_CAMERA_I2C_BYTE_DATA && cci_refs == 1);
	assert(id == 0x16 && reads > 0);
	writes++;
	if (reg == 8 && value == 6) {
		assert(gpio_value);
		enable_writes++;
		if (fail_on)
			return -EIO;
	}
	if (reg == 8 && value == 3 && fail_off && !gpio_value)
		return -EIO;
	regs[reg] = value;
	return 0;
}

static int cci_util(struct msm_camera_i2c_client *bus, int cmd)
{
	assert(bus->cci_client);
	if (cmd == MSM_CCI_INIT) {
		assert(!cci_refs);
		cci_refs++;
		return 0;
	}
	assert(cmd == MSM_CCI_RELEASE && cci_refs == 1);
	cci_refs--;
	return release_error;
}

#include "hill_runtime.inc"

static struct msm_camera_cci_client cci;
static const struct i2c_ops ops = { read_reg, write_reg, cci_util };
static struct msm_flash_ctrl_t ctrl = { .flash_i2c_client = { &cci, &ops } };

static void reset(struct talkman_hill *hill, int primary, int alt)
{
	memset(hill, 0, sizeof(*hill));
	memset(regs, 0, sizeof(regs));
	hill->gpio = 12;
	hill->ctrl = &ctrl;
	ctrl.hill = hill;
	hill->stage = 1;
	hill->low_current = 2;
	hill->high_current = 7;
	fake_now = 0;
	gpio_value = rises = pending = cci_refs = reads = writes = 0;
	enable_writes = fail_off = fail_on = release_error = 0;
	id_primary = primary;
	id_alt = alt;
}

int main(void)
{
	struct talkman_hill hill;
	struct device dev = { &ctrl };
	char result[PAGE_SIZE];
	struct msm_flash_init_info_t decl = { FLASH_DRIVER_I2C, 0x60, &ctrl, NULL };
	struct msm_flash_cfg_data_t cfg = { .cfg_type = CFG_FLASH_INIT,
					    .cfg.flash_init_info = &decl };

	reset(&hill, 0, 0);
	hill_legacy_gate(&hill, true);
	hill_legacy_set(&hill.legacy_led, LED_FULL);
	assert(gpio_value && !writes && hill_legacy_get(&hill.legacy_led) == LED_FULL);
	hill_legacy_gate(&hill, false);
	hill_legacy_set(&hill.legacy_led, LED_FULL);
	assert(!gpio_value && !writes);

	reset(&hill, -ENXIO, 0x16);
	assert(hill_run(&hill, 0) == 0);
	assert(reads == 2 && seen[0] == 0x30 && seen[1] == 0x28);
	assert(!writes && !rises && !cci_refs);

	reset(&hill, 0x44, 0x16);
	assert(hill_run(&hill, HILL_TORCH) == 0);
	assert(reads == 2 && seen[1] == 0x28 && enable_writes == 1);
	hill_cutoff(&hill.cutoff);
	assert(!gpio_value && pending == 1);
	hill_cleanup(&hill.cleanup);
	assert(regs[8] == 3 && !cci_refs);

	reset(&hill, 0x44, -ENXIO);
	assert(hill_run(&hill, HILL_TORCH) == -ENODEV);
	assert(reads == 2 && !writes && !rises && !cci_refs);

	reset(&hill, 0x16, 0);
	assert(!hill_run(&hill, HILL_TORCH));
	fail_off = 1;
	assert(hill_off(&hill, "test") == -EIO);
	assert(hill.off_mismatch && !gpio_value && !cci_refs);
	assert(hill_run(&hill, HILL_TORCH) == -EIO && rises == 1);

	reset(&hill, 0x16, 0);
	fail_on = 1;
	assert(hill_run(&hill, HILL_TORCH) == -EIO);
	assert(regs[8] == 3 && !cci_refs && !gpio_value);

	reset(&hill, 0x16, 0);
	release_error = -EIO;
	assert(hill_run(&hill, 0) == -EIO && !gpio_value);
	assert(hill.off_mismatch);

	reset(&hill, 0x16, 0);
	assert(!hill_run(&hill, HILL_PREFLASH));
	assert(hill_run(&hill, HILL_PREFLASH) == -EAGAIN);
	assert(!gpio_value && !cci_refs && rises == 1);
	fake_now = ktime_set(2, 0);
	assert(hill_run(&hill, HILL_TORCH) == -EAGAIN && rises == 1);
	fake_now = ktime_set(3, 0);
	assert(!hill_run(&hill, HILL_TORCH) && rises == 2);

	reset(&hill, 0x16, 0);
	assert(!hill_run(&hill, HILL_MAIN));
	assert(hill_run(&hill, HILL_MAIN) == -EAGAIN && rises == 1);
	fake_now = ktime_set(11, 0);
	assert(!hill_run(&hill, HILL_MAIN) && rises == 2);

	reset(&hill, 0x16, 0);
	hill.stage = 0;
	hill.low_current = hill.high_current = 0;
	assert(hill_stage_store(&dev, NULL, "1", 1) == -EPERM);
	assert(hill_enable_show(&dev, NULL, result) == 2 && !strcmp(result, "0\n"));
	assert(hill_enable_store(&dev, NULL, "1", 1) == 1);
	assert(hill_stage_store(&dev, NULL, "1", 1) == -ENODEV);
	assert(hill_run(&hill, 0) == 0);
	assert(hill_levels_store(&dev, NULL, "24", 2) == -EINVAL);
	assert(hill_levels_store(&dev, NULL, "7 2", 3) == -EINVAL);
	assert(hill_stage_store(&dev, NULL, "1", 1) == 1);
	assert(hill_stage_store(&dev, NULL, "2", 1) == -EINVAL);
	assert(hill_ready_show(&dev, NULL, result) == 2 && !strcmp(result, "1\n"));
	assert(hill_stage_store(&dev, NULL, "0", 1) == 1);
	assert(hill_ready_show(&dev, NULL, result) == 2 && !strcmp(result, "0\n"));
	assert(hill_levels_store(&dev, NULL, "3 6\n", 4) == 4);
	assert(hill_stage_store(&dev, NULL, "1", 1) == 1);
	assert(hill_stage_store(&dev, NULL, "3", 1) == -EINVAL);
	assert(hill_stage_store(&dev, NULL, "2", 1) == 1);
	assert(hill_stage_show(&dev, NULL, result) == 2 && !strcmp(result, "2\n"));
	assert(hill_levels_store(&dev, NULL, "2 4", 3) == -EBUSY);
	assert(hill_config(&ctrl, &cfg) == 0 && hill.camera_session);
	cfg.cfg_type = CFG_FLASH_LOW;
	cfg.cfg.settings = &ctrl;
	assert(hill_config(&ctrl, &cfg) == 0);
	assert(regs[2] == 0x60 && regs[3] == 0x60 && regs[4] == 0x60);
	cfg.cfg_type = CFG_FLASH_HIGH;
	assert(hill_config(&ctrl, &cfg) == -EPERM && !gpio_value);
	cfg.cfg_type = CFG_FLASH_INIT;
	cfg.cfg.flash_init_info = &decl;
	decl.slave_addr = 0x6e;
	assert(hill_config(&ctrl, &cfg) == 0 && !hill.initialized);
	assert(!gpio_value && !cci_refs);
	assert(hill_enable_store(&dev, NULL, "0", 1) == 1);
	assert(hill.stage == 0 && !hill.enabled && hill.legacy_allowed);

	puts("PASS Hill dual-address ID, legacy GPIO, watchdog, error cleanup, cooldown, stages and Clark config");
	return 0;
}
