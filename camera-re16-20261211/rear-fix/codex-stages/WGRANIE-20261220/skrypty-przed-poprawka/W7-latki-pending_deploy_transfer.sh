# Codex (W7) • W2 → W3 → W6 → W4 → W7
set -euo pipefail
umask 077
action=$1
case "$action" in deploy|rollback) ;; *) exit 2 ;; esac
A=(adb -s "${LUMIA:-<SERIAL>}")
pkg=org.lineageos.lumiacamera
apk=Aparat-Lumia-9665-w7.apk
B=phone-backup
part=/dev/block/mmcblk0p37
partsize=35651584
w1size=10375168
w1=06efe136da1c3cf8136c0078f16e9ddb6c3b95e67a70fdb9474751b3b801fa47
apk1=b691dc4ad17085e483bf91bd2a6bf3ca8a57d3e644c5f8bf6829d5d723965a47
image=/data/local/tmp/w7-boot.img
die() { echo "W7: $*" >&2; exit 2; }
remote() { "${A[@]}" shell -n "$1" | tr -d '\r'; }
hash() { sha256sum "$1" | cut -d' ' -f1; }
rh() { remote "sha256sum '$1'" | cut -d' ' -f1; }
app_path() {
    local line
    line=$(remote "pm path $pkg")
    [[ "$line" == package:/data/app/*/base.apk && "$line" != *"'"* && "$line" != *$'\n'* ]] || die "Nieznana ścieżka APK"
    echo "${line#package:}"
}
guard() {
    [[ "$(remote 'readlink -f /dev/block/bootdevice/by-name/boot')" == "$part" ]] || die "Błędna partycja boot"
}
read_boot() {
    guard
    "${A[@]}" exec-out "dd if=$part bs=1M 2>/dev/null" >"$1"
    [[ $(stat -c%s "$1") == "$partsize" ]] || die "Niepełny odczyt boot"
}
check_w1() {
    [[ $(stat -c%s "$1") == "$partsize" ]] || die "Rozmiar kopii boot"
    [[ $(head -c "$w1size" "$1" | sha256sum | cut -d' ' -f1) == "$w1" ]] || die "Boot różny od W1"
}
# Exact file set, including backup manifest completeness. Never trust a subset.
v=vendor/etc/selinux
files=("$v/vendor_mac_permissions.xml" "$v/vendor_seapp_contexts" "$v/vendor_sepolicy.cil" "$v/precompiled_sepolicy")
diff -u <(printf '%s\n' "${files[@]}") <(sed '/^$/d' files.txt)
diff -u <(printf '%s\n' "${files[@]}") <(awk '{print $2}' base.sha256)
diff -u <(printf '%s\n' "${files[@]}" boot.img "$apk" | sort) <(awk '{print $2}' new.sha256 | sort)
[[ $(wc -l <prereq.sha256) == 5 ]] || die "Brak wymagań W6/W4"
if [[ $action == deploy ]]; then
    (cd new && sha256sum -c ../new.sha256)
    [[ ! -e $B ]] || die "Zachowaj istniejący phone-backup. Sprawdź stan przed ponownym wdrożeniem."
fi
scratch=$(mktemp -d)
cleanup() {
    rc=$?
    trap - EXIT
    if (( rc != 0 )) && [[ -f $B/pending ]]; then
        echo 'W7 przerwane. Bez restartu usług i rebootu. Uruchom rollback.sh z oryginalną kopią.' >&2
    fi
    rm -rf "$scratch"
    exit "$rc"
}
trap cleanup EXIT
trap 'exit 130' INT
trap 'exit 143' TERM
"${A[@]}" wait-for-device
if [[ $(remote 'id -u') != 0 ]];then
    "${A[@]}" root
    "${A[@]}" wait-for-device
    [[ $(remote 'id -u') == 0 ]] || die "Brak roota"
fi
serial=$(remote 'getprop ro.serialno')
[[ -n $serial ]] || die "Brak numeru seryjnego"
read_boot "$scratch/current"
oldapk=$(app_path)
current_apk=$(rh "$oldapk")
if [[ $action == deploy ]]; then
    check_w1 "$scratch/current"
    [[ $current_apk == "$apk1" ]] || die "APK różne od W1"
    while read -r expected f;do
        [ -n "$f" ] || continue
        [[ $(rh "/$f") == "$expected" ]] || die "Brak W6/W4: $f"
    done <prereq.sha256
    mkdir "$B"
    mv "$scratch/current" "$B/boot.img"
    printf '%s\n' "$serial" >"$B/serial"
    remote getprop >"$B/props.txt"
    "${A[@]}" pull "$oldapk" "$B/app-before.apk"
    mkdir -p "$B/$v"
    while read -r expected f; do
        [ -n "$f" ] || continue
        [[ $(rh "/$f") == "$expected" ]] || die "Nieznana baza $f"
        "${A[@]}" pull "/$f" "$B/$f"
    done <base.sha256
    (cd "$B"; sha256sum "${files[@]}" boot.img app-before.apk serial >backup.sha256)
fi
(cd "$B"; sha256sum "${files[@]}" boot.img app-before.apk serial | cmp - backup.sha256
 sha256sum -c ../base.sha256)
[[ $serial == "$(cat "$B/serial")" && $(hash "$B/app-before.apk") == "$apk1" ]] || die "Kopia z innego urządzenia lub APK"
check_w1 "$B/boot.img"
# Compare the entire expected partition, including the tail left untouched by dd.
if [[ $action == deploy ]];then
    src=new
    install_flags=(-r)
    install_apk=new/$apk
    bytes=$(stat -c%s new/boot.img)
    (( bytes == w1size && bytes <= partsize )) || die "Rozmiar boot"
    { cat new/boot.img; tail -c +$((bytes+1)) "$B/boot.img"; } >"$scratch/expected"
    hash "$scratch/expected" >"$B/w7-boot.sha256"
    : >"$B/pending"
else
    src=$B
    install_flags=(-r -d)
    install_apk=$B/app-before.apk
    [[ $current_apk == "$apk1" || $current_apk == "$(awk -v n="$apk" '$2==n{print $1}' new.sha256)" ]] || die "Obca wersja APK"
    current_boot=$(hash "$scratch/current")
    target_boot=$(cat "$B/w7-boot.sha256")
    if [[ -f $B/pending ]];then
        # A failed mv alone cannot account for an unknown kernel. A torn dd can,
        # but even then W1 and W7 share the entire tail of the partition.
        if [[ $current_boot != "$target_boot" ]] && ! cmp -s "$scratch/current" "$B/boot.img";then
            [[ -f $B/writing-boot ]] || die "Obcy boot przed dd"
            cmp -s -i "$w1size" "$scratch/current" "$B/boot.img" || die "Obcy koniec partycji boot"
            [[ $(hash new/boot.img) == "$(awk '$2=="boot.img"{print $1}' new.sha256)" ]] || die "Uszkodzony wzorzec W7"
            python3 - "$scratch/current" "$B/boot.img" new/boot.img "$w1size" <<'BOOT'
import sys
# dd writes in 4 KiB blocks. A retry in the opposite direction can leave
# W1/W7/W1 runs. Permit at most one damaged block from an interrupted write.
with open(sys.argv[1], 'rb') as current, open(sys.argv[2], 'rb') as old, open(sys.argv[3], 'rb') as new:
    damaged = 0
    for offset in range(0, int(sys.argv[4]), 4096):
        if current.read(4096) not in (old.read(4096), new.read(4096)):
            damaged += 1
            if damaged > 1:
                sys.exit("Obcy lub uszkodzony obraz boot. Przerwano automatyczny rollback.")
BOOT
        fi
    else
        [[ $current_boot == "$target_boot" ]] || die "Obcy boot"
    fi
    for f in "${files[@]}";do
        [ -n "$f" ] || continue
        actual=$(rh "/$f")
        [[ $actual == "$(awk -v n="$f" '$2==n{print $1}' new.sha256)" ]] && continue
        if [[ -f $B/pending ]];then
            [[ $actual == "$(hash "$B/$f")" || -f $B/$f.moving ]] && continue
        fi
        die "Obca wersja $f"
    done
    cp "$B/boot.img" "$scratch/expected"
    : >"$B/pending"
fi
remote 'mount -o rw,remount /vendor' || "${A[@]}" remount
for f in "${files[@]}";do
    [ -n "$f" ] || continue
    "${A[@]}" push "$src/$f" "/$f.w7tmp"
    [[ $(rh "/$f.w7tmp") == "$(hash "$src/$f")" ]] || die "SHA tmp $f"
    remote "chown 0:0 '/$f.w7tmp' && chmod 0644 '/$f.w7tmp'"
done
"${A[@]}" push "$src/boot.img" "$image"
[[ $(rh "$image") == "$(hash "$src/boot.img")" ]] || die "SHA tmp boot"
remote "am force-stop $pkg"
remote 'stop cameraserver; stop camera-provider-2-4; stop qcamerasvr; stop talkman-icarosd' || true
for f in "${files[@]}";do
    [ -n "$f" ] || continue
    : >"$B/$f.moving"
    remote "mv -f '/$f.w7tmp' '/$f'"
    [[ $(rh "/$f") == "$(hash "$src/$f")" ]] || die "SHA po mv $f"
    rm "$B/$f.moving"
done
remote 'restorecon -R /vendor/etc/selinux && sync'
read_boot "$scratch/prewrite"
if [[ $action == deploy ]];then
    cmp "$scratch/prewrite" "$B/boot.img"
    check_w1 "$scratch/prewrite"
else
    cmp "$scratch/prewrite" "$scratch/current" || die "Boot zmienił się podczas rollbacku"
fi
if ! cmp -s "$scratch/prewrite" "$scratch/expected";then
    guard
    : >"$B/writing-boot"
    remote "dd if=$image of=$part bs=4096 conv=fsync && sync"
fi
# Opus 20.12 (recenzja W7): odczyt kontrolny z nośnika, nie z page cache
remote "sync; blockdev --flushbufs $part 2>/dev/null; echo 3 > /proc/sys/vm/drop_caches"
read_boot "$scratch/readback"
cmp "$scratch/readback" "$scratch/expected" || die "Weryfikacja boot"
rm -f "$B/writing-boot"
remote "rm -f '$image'"
if [[ $current_apk != "$(hash "$install_apk")" ]];then
    "${A[@]}" install "${install_flags[@]}" "$install_apk"
fi
installed=$(app_path)
[[ $(rh "$installed") == "$(hash "$install_apk")" ]] || die "SHA zainstalowanego APK"
remote sync
rm "$B/pending"
echo "W7 $action OK. Po restarcie otwórz aparat i sprawdź domenę według PROCEDURA-TESTU.md."
"${A[@]}" reboot
