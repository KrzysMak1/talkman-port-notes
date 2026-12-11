Offline task (reports in Polish). LineageOS 19.1 / Android 12L port for Lumia 950 "talkman". Prepare small ROM cleanup patches for the next version. A full ROM build is running right now in $WORK/android-19 — do NOT run any build there and do NOT modify anything in android-19.

HARD CONSTRAINTS
- No adb/fastboot/phone, no network, no git commit/reset/push/branch changes.
- WRITE ONLY under $WORK/small-20261129/rom/ (create it). Read anything else. Deliver unified patches with paths relative to $WORK (e.g. a/android-19/device/msft/talkman/...), verified with `patch -p1 --dry-run` from that directory, plus copies of the modified files under rom/src/.
- Nothing may change how the phone looks (stock Lineage look must stay).

TASKS
1. SELinux round 2. Input: $WORK/small-20261129/inputs/regress-v15-result.json (check "selinux" → value.by_source.{dmesg,logcat}: groups "scontext tcontext tclass" with counts) and getprop-Z-v15.txt. Earlier round: android-19-port/selinux/props-20261129/README.md and avc-report-v13.md. Device policy: android-19/device/msft/talkman/sepolicy/. Write correct labels/rules (file_contexts, genfs, property_contexts, .te) so the remaining denials disappear, following the earlier rules: fix labels instead of allowing access to default/generic types; no rules that break AOSP neverallows; vendor properties only with vendor types; do NOT relabel init.svc.* properties. List every group you leave and why. If possible validate with checkpolicy/secilc offline against the built policy inputs in android-19/out (read-only) without running the Android build; otherwise say so.
2. Remove vendor.configstore-hal from the image instead of stopping it at runtime (it is not in the device VINTF manifest and aborts at register). Find where it comes from (base_vendor.mk / PRODUCT_PACKAGES) and remove it cleanly (e.g. PRODUCT_PACKAGES removal mechanism available in 12L, or an override), keep the init.talkman.rc stop-on-restart trigger as a safety net. Make sure checkvintf would still be COMPATIBLE (reason about the framework compatibility matrix: configstore is optional).
3. init-talkman-bootlog-sh needs capability dac_override (avc-report-v13.md). Look at rootdir/etc/init.talkman.bootlog.sh and its rc service; fix ownership/modes or the script so dac_override is not needed.
4. cnd (/vendor/bin/cnd) aborts once at boot (stack protector in libcne) now that the modem is ONLINE. Investigate from the blob (strings, imports) and the logs available offline why; propose either a fix (missing prop/socket/permission) or disabling the service cleanly. No blob binary patching unless trivially justified.

DELIVER small-20261129/rom/README.md (Polish): per task what changed, evidence, risk, how to verify on the phone after flashing. Reply with a short summary.
