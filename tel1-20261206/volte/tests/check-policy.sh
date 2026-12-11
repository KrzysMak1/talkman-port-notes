#!/usr/bin/env bash
# Run from the workspace. Replays the IMS socket rules against generated CIL.
set -euo pipefail

test_dir=$PWD/tel1-20261206/volte/tests
tree=$PWD/android-19
product=$tree/out/target/product/talkman
system=$product/system/etc/selinux
system_ext=$product/system/system_ext/etc/selinux
vendor=$product/vendor/etc/selinux
compiler=$tree/out/host/linux-x86/bin/secilc
version=$(cat "$vendor/plat_sepolicy_vers.txt")
inputs=(
    "$system/plat_sepolicy.cil" "$system/mapping/$version.cil"
    "$system_ext/system_ext_sepolicy.cil" "$system_ext/mapping/$version.cil"
    "$vendor/plat_pub_versioned.cil" "$vendor/vendor_sepolicy.cil"
)
flags=(-m -M true -G -c 30)
compile() {
    "$compiler" "${flags[@]}" "${inputs[@]}" "$@" \
        -o "$test_dir/ims-sepolicy" -f "$test_dir/ims-file-contexts"
}

baseline=0
patched=0
compile > "$test_dir/secilc-before.log" 2>&1 || baseline=$?
compile "$test_dir/ims-socket.cil" > "$test_dir/secilc-after.log" 2>&1 || patched=$?
test "$baseline" = "$patched"
diff -u "$test_dir/secilc-before.log" "$test_dir/secilc-after.log"
printf 'Tryb ścisły: kod %s w obu przebiegach, identyczne komunikaty.\n' "$baseline"
compile -N "$test_dir/ims-socket.cil"
printf 'Tryb aktualnego produktu (-N): kompilacja zakończona pomyślnie.\n'
