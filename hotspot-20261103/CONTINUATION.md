# COMPLETED — 2026-11-03

Kernel #28 SHA1df13cf36e9cdeec44db399ce9af09a0d1d2a57ff35eb5e24118e4f2e43b805f installed and full boot readback verified. Final new-kernel client tests: 2.4 GHz2472MHz (channel13) and5 GHz5220MHz(channel44), both real HTTPS204/200 with Infinix cellular data OFF. Final5result also network VALIDATED. Ordinary Lumia STA Wi-Fi after hotspot: real association5180MHz, DHCP, gatewayping, HTTPS204/200 THROUGH WIFI PASS. Initial STA screen-off 25s wait was inconclusive; wake+scan connected successfully. No speculative con_mode reset patch was applied or needed; final source remains original two-hunk AP initialization patch.

Final hotspot active AndroidAP_8972 on5GHz5220, LTE rmnet_data0 upstream, client connected and still WIFI HTTPS204/200 AFTER original cellular-data preference and screen policy restored. WiFi verbose logging disabled. No additional APKs or runtime hooks installed for hotspot; CLI JARs only /data/local/tmp. Temporary phone password JSON files removed, host originals private0700 retained.

Vendor raw hash changed f52e..->7462..during ordinary boot; kernel log explicitly records fs_mgr read-write check of unclean nonjournaled vendor. Independently dumped and compared993 files/links against saved stablevendor5ec...: EXACTLY3 known preexisting charger files differ, each matches candidate source; ALL OTHER CONTENT IDENTICAL. Current full vendor backup private/vendor-current.img SHA7462fa152c1d02c6c69d60bb8a3102c16ce06d65ab0dd35329655d1dc758a213. MainRIL, optionalNVspeedlibrary, aboot unchanged. Same boot ad04a6ab-3c58-46c2-bb70-9703f4cc9d7c throughout final tests. No full ROM ZIP rebuilt.

Authoritative deliverables $PROJECT/archiwum/telefonia/wyniki/hotspot-checkpoint-20261103/RAPORT.md, validation-summary.json, SHA256SUMS; outputs/CURRENT-PHONE-STATE.json updated. Charging remains incomplete; its checkpoint separate. All text below is HISTORICAL task-progress detail, not pending instructions.

---

# ACTIVE TASK — hotspot 2.4 GHz + 5 GHz, real client internet

User switched priority on 2026-11-03 to enabling Lumia hotspot; attached second phone must actually access internet on EACH band. Continue this task to completion. No subagents unless explicitly requested. Charging is incomplete and set aside; its accurate checkpoint is `$PROJECT/archiwum/sprzet/offmode-charge-20261102/standard-charger/CONTINUATION.md`. Do not resume failed Microsoft offmode bridge.

## Phones / tools

- Lumia root ADB `<SERIAL>`, LOS18.1 Android11, original kernel #27. Baseline boot `64e5c870-1a02-43dc-a003-4e715d221e55`, LTE/LOADED, mobile data ON, Wi-Fi initially OFF, Orange country PL. LTE real HTTPS204+200 PASS.
- Client Infinix X6731 Android13, stock shell ADB `<SERIAL>`. User unlocked it on request; currently in Wi-Fi settings. Do not bypass secure lock/PIN; ask user if it relocks and UI is required.
- Work `work/hotspot-20261103`. Logs/credentials in `private/` (0700), do not print secrets, ICCID, or unrelated phone logs. Original SSID `AndroidAP_8972`, password kept unchanged in `private/ap-before.json` and its Parcelable backup. Do not print password.
- Temporary `HotspotTool.java` -> `hotspot-tool.jar` installed ONLY `/data/local/tmp/hotspot-tool.jar` on both phones, no APK/startup service. Shell invocation `CLASSPATH=/data/local/tmp/hotspot-tool.jar app_process /system/bin HotspotTool COMMAND`.
- Commands: `probe` real network-bound HTTPS to connectivitycheck.gstatic.com/generate_204 and cloudflare.com/cdn-cgi/trace; JSON includes actual active network transport/interface, response status, trace public IP. `ap-info /data/local/tmp/file.json` backs up config incl password to file plus `.parcel`, stdout REDACTED. `ap-config /data/local/tmp/config.json` sets existing WPA2 config with desired ssid/password/band (1=2.4,2=5), optional channel>0. `start`/`stop` use real TetheringManager, NOT local-only `cmd wifi start-softap`. Start callback only accepts request, not proof AP actually enabled.
- Stock client `cmd wifi connect-network` is restricted to root: SecurityException. Use Settings UI through ADB uiautomator/input. Do NOT rely on stale bounds; dump and parse clickable node containing exact SSID immediately before tapping. Password was entered through UI using saved original config; network is now saved, should reconnect without re-entering password.
- Client probe identity fixed with ContextWrapper getOpPackageName/getPackageName com.android.shell + directly constructed ConnectivityManager. It works on both Android11/root and Android13/shell. JAR contains all classes including HotspotTool$1.class dex! Rebuild uses javac --release8, SDK android-36/android.jar, D8 minapi23, jar `-C dex .`.
- Client DATA CURRENTLY OFF via `svc data disable`. `private/client-settings-before-mutation.json` has original prefs (mobile_data=1). Global mobile_data still misleadingly1; actual per-sub mobile_data1/2=0 and telephony mUserMobileDataState=false confirm no cellular. Restore `svc data enable` after all tests (original data ON). Client Wi-Fi initially unconnected, then autojoined home MAKNET-5G during testing; always VERIFY exact hotspot SSID/BSSID before counting internet test.
- Temporary Lumia verbose WiFi logging enabled from original0; restore `cmd wifi set-verbose-logging disabled` at end. NEVER enable QC RIL payload logging (must remain0).

## Root cause / established baseline

Regular framework hotspot failed: hostapd `nl80211: Could not configure driver mode`, driver unloads when hostapd lowers last wlan0 to change STA -> AP. QCA6174 built-in static driver creates wlan0 as INFRA_STATION even after HAL requests fwpath `ap`; `hdd_stop` schedules whole-driver exit before nl80211 change finishes. Not a DHCP/NAT/carrier fault.

Transient real proof WORKED:
1. Framework stop.
2. `printf ap > /sys/module/wlan/parameters/fwpath` (NO NEWLINE! `echo ap` leaves newline; next HAL ap write then reloads driver and destroys setup).
3. `/data/local/tmp/iw dev wlan0 set type __ap` while newly initialized wlan0 is DOWN.
4. Framework start. Native hostapd running, wlan0 AP UP, real 2412 MHz, WPA2, tether address192.168.255.41/24, upstream rmnet_data0.

Client connected through normal UI. Two real tests: `private/client-24-internet.json` and `...-repeat.json`: WIFI true, CELLULAR false; HTTPS204 and200. Repeat also validated=true. Client exact SSID and frequency2412 confirmed; actual telephony data disabled. This proves 2.4 radio/DHCP/DNS/NAT/LTE INTERNET under manual preparation; not final automatic fixed-kernel verification yet. 5 GHz NOT tested yet.

`iw` binary pushed from built system/bin to Lumia `/data/local/tmp/iw`. Use `iw dev` / `iw list` (phy numbers change, do not hardcode phy0). Device supports AP; country PL. Current firmware QCA6174 4.4.1.309 unchanged.

## New kernel fix BUILT; INSTALL IN PROGRESS when this note written

READ `install-journal.json` AND resume exec session **95447** (if still alive) BEFORE any additional phone mutation. It stops hotspot, verifies old boot SHA, reboots fastboot, flashes ONLY boot, normal `fastboot reboot`, polls ADB. No fastboot boot.

Original boot full35.6MB backup `kernel-before/boot-stable.img`, SHA `5ed0e6e0d550fae9fb6660d6c8ccfa1ca7c6b6cb5f68feaa0d63f0835a290caf`. Source kernel base0e1474a9 with all existing dirty camera/modem/SD changes preserved. Original build output gzip EXACT MATCHED installed boot kernel before edit (ffd2b31406c449802bceb8aaba869d5997b9d1c418eb3076930aa3ad5af6f317).

Only new source edit: `kernel/mmo/msm8994/drivers/staging/qcacld-2.0/CORE/HDD/src/wlan_hdd_main.c`: in driver startup, under !MODULE choose existing native WLAN_HDD_SOFTAP when fwpath role is `ap`, so AP exists before HAL opens wlan0; skip separate P2P-device creation for this AP-only request. STA and module paths preserved. Existing real AP initialization, no forged states or fake hardware. Original source saved `kernel-before/wlan_hdd_main.c`, patch `wlan-static-ap.patch`.

Incremental kernel build PASS, now #28 (Nov3), exact kernel .config unchanged. Built in Ubuntu runner using existing KERNEL_OBJ and GCC4.9. `kernel-build.log`.

Repacked by guarded `repack-kernel.py`; candidate `boot-hotspot.img`, SHA **`<SHA256>`**,35,651,584B. Kernel gzip5de52a795d8eee70a6f1e49030bb91bd7feb07b5d414224d397ec05d10dc876e. EXACT old ramdisk50a637d783fdd495ad983950db7396604a99a034eb8441c766166122a97b173e; exact both DTBs <SHA256> and42303af184d71fa2521ffc1ad08a4426d52b6d95e93335367ba9366d0b7b7c7f. Cmdline unchanged, ID recomputed using four-blob old format and independently guarded. Camera markers, modem MBA marker present. No vendor/system/NV/GPT writes for hotspot fix. Preserve RIL/NV fix SHA78d27e3fdbc42f4c3be68377cec7b7fabed6cb9c18905be721e4f64aff176dd7, originalQC RIL and aboot. Guards in private/pre-install-protected-hashes.txt.

IMPORTANT boot behavior: `fastboot boot` even EXACT original unchanged kernel produces broken display due MDSS `handoff_pending` (bootloader displayON + current DTB contsplashOFF), fb0 EPERM and repeated SF abort. Ordinary reset to boot partition recovers normally (user confirmed). Therefore install uses **flash boot + normal fastboot reboot**, NOT RAM boot. No display/kernel DTB fix from charging work was applied. Do not confuse known RAM-boot display fault with hotspot kernel regression.

## Next required work

1. Finish installation, verify boot partition candidate SHA, normal bootcomplete/SF/LTE and protected other hashes. Capture dmesg + new boot ID. Do not claim fix until tests.
2. Configure desired band with ap-config (copy private/ap-before.json; band2=5GHz, channel0 initially or supported36 if necessary); framework start WITHOUT manual iw/parameter preparation. Inspect real AP frequency, hostapd state, tether upstream.
3. Client reconnect saved SSID. If it autojoins home, use fresh Wi-Fi UI dump/tap hotspot. Actual mobile data still OFF. Verify exact SSID+BSSID+frequency and real HTTPS responses on client; ensure default Wi-Fi network is Lumia. Repeat on EACH band with final kernel. 2.4 band1 -> measured2412..2484; 5 band2 -> measured>=5000 (do not accept fallback2.4 as5).
4. If driver-native startup fix fails, capture real hostapd/kernel error and correct. Do not settle for manual preparation as final solution. Existing manual no-newline method useful to isolate firmware/band tests.
5. Verify hotspot OFF -> ordinary Lumia Wi-Fi STA works (saved home network) and ON again; ensure driver returns to normal mode and no regression. New kernel changes AP lifecycle; meaningful regression check required. Data/screen normal, no unintended reboot. User didn't request calls/SMS/MMS, do not send any.
6. Restore temporary verbose logging/client data preference, leave useful hotspot config/connection, clear test-only helpers if desired (not required to delete source). Save checkpoint + concise report, update CURRENT-PHONE-STATE accurately (don't copy old vendor hash; charging-only files changed vendor). No new PDF requested in this task; MD report sufficient.

Current user expects ACTION, no needless confirmations. Broad prior authorization to change ROM persists; don't wipe/format/repartition anything. No external messaging.
