#!/bin/bash
# usage: review.sh [flash source dir]; default = the kernel tree
set -euo pipefail
D=$(cd "$(dirname "$0")/.." && pwd)
cd "$D/../../../.."
K=${1:-android-19/kernel/mmo/msm8994/drivers/media/platform/msm/camera_v2/sensor/flash}
E=$D/../E7-full-flash/tests
B=$D/build/review
rm -rf "$B"
mkdir -p "$B"
cp "$K"/hill_win{.c,.h,_core.h} "$K"/hill_sensor.h "$B/"
cp -r "$E/stubs/." "$B/"
python3 - "$K" "$E" "$B" <<'PY'
import sys, re
from pathlib import Path
K, E, B = map(Path, sys.argv[1:])
def sub(text, old, new):
    assert text.count(old) == 1, old
    return text.replace(old, new)
g = (E / 'hill_win_glue_test.c').read_text()
g = sub(g, 'bool talkman_hill_e6_charge(int ms) {', 'bool glue_e6_unused(int ms) {')
g = sub(g, 'void usleep_range(', 'void glue_usleep(')
g = sub(g, 'void msleep(unsigned int ms) {', 'void glue_msleep(unsigned int ms) {')
g = sub(g, 'int mod_delayed_work(', 'int glue_mod(')
g = sub(g, 'int main(void)', 'int glue_main(void)')
(B / 'glue.c').write_text(g)
h = (B / 'msm_flash_hill.h').read_text()
h = sub(h, 'struct msm_flash_ctrl_t {', '''struct msm_camera_i2c_reg_array { uint16_t reg_addr, reg_data; };
struct msm_camera_i2c_reg_setting_array { struct msm_camera_i2c_reg_array reg_setting_a[16]; uint16_t size; int addr_type, data_type; };
struct msm_flash_cfg_data_t { int cfg_type; union { struct msm_camera_i2c_reg_setting_array *settings; void *flash_init_info; } cfg; };
struct msm_flash_ctrl_t;
struct msm_flash_func_t {
    int (*camera_flash_release)(struct msm_flash_ctrl_t *);
    int (*camera_flash_off)(struct msm_flash_ctrl_t *, struct msm_flash_cfg_data_t *);
    int (*camera_flash_low)(struct msm_flash_ctrl_t *, struct msm_flash_cfg_data_t *);
    int (*camera_flash_high)(struct msm_flash_ctrl_t *, struct msm_flash_cfg_data_t *);
};
struct msm_flash_ctrl_t { struct msm_flash_func_t *func_tbl; int flash_driver_type, flash_device_type, power_info;
    int dt_powered_up, dt_setting_valid[5]; struct msm_camera_i2c_reg_setting_array dt_setting[5];''')
(B / 'msm_flash_hill.h').write_text(h)
src = (K / 'msm_flash_hill.c').read_text()
def block(text, a, b):
    i = text.index(a)
    return text[i:text.index(b, i)]
out = lambda n, t: (B / n).write_text(t)
params = ''.join(m + '\n' for m in re.findall(r'^static int flash_load_(?:budget|penalty)_ms = \d+;', src, re.M))
out('load.inc', params + block(src, 'static int flash_load_ms;', 'static struct msm_camera_i2c_reg_setting_array flash_rep_setting;'))
end = '/* L2 suspend/reboot begin */'
out('arm.inc', block(src, 'static DECLARE_WAIT_QUEUE_HEAD(hill_sof_queue)', end if end in src else 'static void msm_flash_arm_repeat'))
out('cancel.inc', block(src, 'static inline void msm_flash_wd_cancel', 'MODULE_PARM_DESC(flash_dbg'))
out('release.inc', block(src, 'static int32_t msm_flash_i2c_release(', 'static int32_t msm_flash_off('))
out('config.inc', block(src, 'static int32_t msm_flash_config(', 'static long msm_flash_subdev_ioctl('))
out('sof.inc', block(src, 'void msm_flash_capture_request(', 'static void msm_flash_sync_fallback'))
if '/* L2 suspend/reboot begin */' in src:
    out('pm.inc', block(src, '/* L2 suspend/reboot begin */', '/* L2 suspend/reboot end */'))
hill = (K / 'hill.c').read_text()
out('torch.inc', block(hill, 'static void hill_torch_brightness_set(', 'static struct led_classdev hill_torch_classdev;') +
    block(hill, '/* Keep torch I/O out of a strobe transaction. */', 'static ssize_t hill_sensor_arm_store('))
PY
have=
test -f "$B/pm.inc" && have=-DHAVE_PM
gcc -no-pie -std=gnu99 -Wall -Wextra -Wno-unused-parameter -Wno-unused-function -Wno-unused-variable -g \
 -fsanitize=address,undefined -fno-sanitize-recover=undefined $have -I"$B" "$D/tests/review.c" -o "$B/review"
ASAN_OPTIONS=detect_leaks=0 "$B/review"
