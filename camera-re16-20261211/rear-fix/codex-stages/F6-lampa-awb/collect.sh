#!/system/bin/sh
# Read only. Output goes to stdout. Capture dmesg and logcat separately.
set -eu
m=/sys/module/msm_flash/parameters
h=/sys/module/hill/parameters
case "${1:-}" in
 props) getprop | grep -E '^\[persist\.(vendor\.camera\.talkman\.re16\.|camera\.talkman\.(windowsawb|flashnative)\])' ;;
 status) cat "$m/hill_win_status" ;;
 params)
  for key in hill_win_batt hill_win_therm hill_win_require_nvm hill_win_prime hill_win_ms hill_pre_ms flash_sof_sync flash_high_timeout_ms hill_torch_timeout_ms hill_win_torch_level; do
   printf '%s=' "$key"; cat "$m/$key"
  done
  for key in max_level torch_timeout_ms; do printf '%s=' "$key"; cat "$h/$key"; done ;;
 battery)
  while :; do
   read -r t rest </proc/uptime
   read -r current </sys/class/power_supply/battery/current_now
   read -r temp </sys/class/power_supply/battery/temp
   printf '%s,%s,%s\n' "$t" "$current" "$temp"
   sleep 0.2
  done ;;
 *) echo 'collect.sh props|status|params|battery' >&2; exit 2 ;;
esac
