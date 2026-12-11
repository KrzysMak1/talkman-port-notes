# Global install rule overrides: observed outputs are intentional

The first successful `m nothing` reported overlapping install rules in the full Soong/Make graph. Inspection of the actual generated `out/build-lineage_talkman.ninja` found no wrong selected producer. The final decision is to retain the author's existing behavior and document these overrides. No source, generator, extraction list, GNSS filename, RIL init contract or NFC transport was changed by this audit.

The earlier vendor-only validator checked generated COPY_FILES and known XML/libtime module destinations. It did not enumerate every source module in the full Android tree. Thus its zero-duplicate result had a narrower scope than the subsequent full graph warnings.

## Exact current producers

| Installed output | Competing rules | Actual final Ninja command |
|---|---|---|
| vendor/lib{,64}/hw/android.hardware.gnss@1.0-impl.so | Generic AOSP and authored `.talkman` implementation share the stem | Copies the authored `.talkman` object in both architectures |
| vendor/etc/init/rild.legacy.rc | Generic rild LOCAL_INIT_RC and authored device copy | Copies device/msft/talkman/rootdir/etc/rild.legacy.rc |
| vendor/lib{,64}/hw/android.hardware.nfc@1.0-impl.so | Generic source bridge and recovered local-ROM prebuilt | Copies the original local-ROM prebuilt bridge in both architectures |

The commands and merged prerequisites are saved in `duplicate-install-current-ninja.txt`. The graph is deterministic about these producers; this is based on the actual commands, not an assumption about warning order. Final installed file hashes should be compared to their producers once those targets have been built. At audit time the final installed files did not yet exist.

## GNSS

The selected object comes from the authored device module, retaining its nmeaCb and other GNSS fixes. Keeping the author's standard filename also preserves the exact existing loader path. The generic implementation remains a build prerequisite because commands from duplicate output targets are merged, but the selected copy command uses the authored file.

Additional read-only inspection confirmed that the generic GNSS service has no LOCAL_REQUIRED_MODULES or shared library dependency on the stock implementation. Its source uses defaultPassthroughServiceImplementation<IGnss>(). Make's module-overrides helper at build/make/core/main.mk:984 explicitly includes SHARED_LIBRARIES, and expand-required-modules at :1000 filters overridden modules during dependency expansion. These observations explain the intended override, but the final installed output is the stronger evidence for the currently chosen author implementation.

The HIDL loader supports extra implementation suffixes, but no filename change was made merely to silence a warning. Multiple installed matching implementations could be selected in directory enumeration order; retaining the known single standard output avoids introducing that new possibility.

## RIL init

The actual copied file is the authored RC, with disabled ril-daemon, LD_PRELOAD of libaudioclient_shim, and the talkman-rild-wait coordination. The competing generic RC does not overwrite these changes in the observed graph. The source file's SHA-256 is `bc26f399b801f9ea138811347c0bacd462c715eb99c68f56968d01f85429f04c`.

Suppressing the generic rild LOCAL_INIT_RC conditionally could remove the warning, but no wrong runtime content was established and no change was made solely for that purpose. The final RC must still be checked with the available init verifier and compared to the authored source when its output target exists.

## NFC bridge

The observed output uses the original Android 11 ROM's HIDL passthrough bridge. Its SHA-256 is `c4b333289aac1fd3bcc1dca1d3044d923666e4d8139fcc7b77d3864b8da97264` for ARM and `66bce9d90abc0e786a65b153db5daf7fe2c217b573460261df691ed5b0f2f9af` for ARM64.

Static disassembly of the actual ARM64 HIDL_FETCH_INfc at 0x31ac confirms that it calls hw_get_module with `nfc_nci`, opens the returned legacy HAL and constructs the HIDL Nfc wrapper. The binary contains no talkman, PN547, MSM8992 or /dev hardware-specific strings; its factory contract matches the generic AOSP source bridge. Evidence is saved in `nfc-local-factory-disassembly.txt`. This supports retaining the known local-ROM bridge instead of changing source merely to remove a duplicate rule warning. It does not prove that every instruction is identical to the current AOSP source or that hardware works.

The PN547-specific implementation remains in the actual nfc_nci.msm8992 library, source libpn547_fw, board configuration/init/sepolicy and kernel driver. The authored manifest declares NFC passthrough for both architectures; no new binder service or transport change was introduced.

## Verification limits

No on-device operation was performed. The graph-level question is resolved: each current winner preserves the intended author's source/blob. Hardware behavior, final output hash equality, namespace loading and complete ROM boot require their normal later checks. These warnings alone are not evidence of a runtime regression and were not treated as build blockers.
