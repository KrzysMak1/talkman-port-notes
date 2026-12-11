# Lumia 950 · audyt offline modemst

**STOP po fazie 1.** Kopia z 7 grudnia 2026 przechodzi kontrolę SHA-256 dla 4/4 partycji i zgadza się z zapisanymi sumami odczytu telefonu. Oba obrazy `modemst` zawierają kontenery IMGEFS, których superbloki RMTS wymagają uwierzytelnionego odszyfrowania. Z dostępnych plików nie uzyskano zweryfikowanego dekodera tej warstwy. Bieżące wartości EFS2 oraz wybór aktualnej kopii pozostają nieustalone. Bramka porównania z DIAG nie przeszła, więc edycja obrazu nie jest bezpieczna.

| Ścieżka w EFS2 | Zapisany odczyt DIAG, `160000`, 1 B | `modemst1` offline | `modemst2` offline | Zatwierdzony cel |
| --- | ---: | --- | --- | ---: |
| `/nv/item_files/ims/IMS_enable` | `00` | nieustalone | nieustalone | `01` |
| `/nv/item_files/modem/mmode/voice_domain_pref` | `00` | nieustalone | nieustalone | `03` |
| `/nv/item_files/modem/mmode/sms_domain_pref` | `00` | nieustalone | nieustalone | `01` |
| `/nv/item_files/ims/ims_operation_mode` | `02` | nieustalone | nieustalone | `05` tylko z `--with-opmode` |

Źródło wartości to odczyt DIAG podany w zadaniu. Dane służą wyłącznie jako wzorzec przyszłego testu. [Czytnik DIAG](../../tel2-20261206/modem/src/), [tabela odczytów i zakresu zapisu](../../tel3-20261206/efswrite3/README.md).

## Dowody z obrazu i firmware

- Oba obrazy mają po 2 MiB. Nagłówek z sygnaturą `IMGEFS1` lub `IMGEFS2` pod `0x28` zajmuje sektor `[0x0, 0x200)`. Pola MBN v3 pod `0x08`, `0x10` i `0x14` wyznaczają początek `0x200` i przedział danych `[0x200, 0x180000)`. Zewnętrzny nagłówek potwierdza przypisanie pliku do partycji. Aktualność zależy od metadanych i walidacji przez MPSS. [Pola i identyfikatory MBN v3](https://github.com/openpst/libopenpst/blob/master/include/qualcomm/mbn.h).
- W `modem.b10` (adres bazowy `0xc06d5000` z `modem.mdt`) kod pod `0xc0bec600` konstruuje nagłówek IMGEFS. Kod pod `0xc0be5cc8` oblicza adresy pierwszego sektora danych jako baza kopii + `0x200`. Wywołania przy `0xc0be5da4` i `0xc0be5db8` prowadzą do `0xc0be7d90`, które przekazuje `0x1c0` bajtów oraz przyległą końcówkę `0x40` do funkcji odczytu `0xc0be8860 → 0xc0b79330`. Kontrole pól superbloku następują po pomyślnym powrocie funkcji.
- Kod odczytu pod `0xc0b793a4` pobiera 16 B z końcówki + `0x21`. Pod `0xc0b79524` wywołuje funkcję wyprowadzania klucza z etykietami `HW Crypto Derived key` i `HW Crypto key derived from QC Key` z `modem.b14` (offsety pliku `0x1885e0` i `0x1885f8`). Pod `0xc0b79570` porównuje 32 B przeliczonego znacznika z końcówką. W ścieżce zapisu kod przy `0xc0b79298` ustawia bajt formatu `01` na końcówce + `0x20`. Ten układ zgadza się z oboma obrazami pod `[0x3c0, 0x400)`. Zgodność układu potwierdza format końcówki. Jej uwierzytelnienie i interpretacja odszyfrowanych pól pozostają niewykonane. [Lokalne segmenty MPSS](../../local-resources/extracted/modem-firmware/image/).
- W obu obrazach brak jawnej sygnatury `EFSSuper` i nazw czterech pozycji. Wszystkie 383 wyrównane strony pomiarowe po 4 KiB w zadeklarowanym obszarze mają entropię ≥7,8 bitu na bajt. Publiczny `dumpefs2` szuka jawnego superbloku i obsługuje dzienniki NAND/NOR. Do tego obrazu potrzebny jest jeszcze dekoder RMTS. Dziennik, mapa alokacji, reguła wyboru kopii oraz CRC i sekwencje plików pozostały nierozpoznane. [Kod skanowania i odtwarzania dziennika](https://github.com/Crawlerop/dumpefs2/blob/main/efs2/efs2.py), [sygnatura superbloku](https://github.com/Crawlerop/dumpefs2/blob/main/efs2/super.py).
- [Raport](DIFF.txt) zawiera porównanie kopii z 6 i 7 grudnia w sektorach 512 B. Każdy z 3072 sektorów od `0x0` do `0x180000` (koniec wyłączny) zmienił się w obu `modemst`. Obrazy `fsg` i `fsc` są w tych dwóch kopiach bajtowo identyczne. Raport nie zawiera zawartości EFS, kluczy, identyfikatorów ani sum całych obrazów.

## Powtórzenie audytu

Z katalogu roboczego uruchomić:

```bash
T=tel5-20261207/efsoffline
B=flash-12l-20261126
python3 -I "$T/test_audit.py"
python3 -I "$T/audit.py" "$B/modem-efs-20261207" --older "$B/modem-efs-20261206"
```

Audyt zwraca `2` dla rozpoznanego IMGEFS z zamkniętą bramką fazy 1 oraz `1` przy błędzie danych wejściowych. Testy obejmują syntetyczny nagłówek jawnego EFS2 z nazwami i wartościami wzorcowymi, syntetyczny kontener i końcówkę RMTS, uszkodzone wejścia oraz obie rzeczywiste kopie. Syntetyczny nagłówek stanowi test odrzucenia próby identyfikacji na podstawie samych sygnatur. Pełny syntetyczny system plików wymaga potwierdzonego formatu warstwy wewnętrznej.

## Decyzja dla Claude'a

**Żadnej partycji do wgrania w tym zadaniu.** Nie powstały pliki `modemst1.img.new` ani `modemst2.img.new`, więc raport zmian kandydata i komendy jego wgrania są niedostępne. Dane dotyczą partycji modemu, więc do ROM v22 nie dochodzi kod ani właściwość Androida. Ewentualna przyszła próba wymaga zweryfikowanego odszyfrowania obu obrazów, pełnego odczytu aktualnych rekordów, zgodności wszystkich czterech bajtów z DIAG oraz ponownego parsowania obu wyników.

Uszkodzenie uwierzytelnienia, alokacji lub spójności kopii może spowodować odrzucenie obrazu, powrót do starszego stanu albo awarię rejestracji sieci, połączeń, SMS i danych. Uszkodzenie danych kalibracji lub konfiguracji może uniemożliwić start modemu. Po tym audycie przywracanie jest zbędne. Poniższe polecenia są procedurą awaryjną na wypadek osobnej operacji, która zmieniła wyłącznie parę `modemst`.

## Awaryjne odtworzenie pary w TWRP

Użyć jedynie na tym egzemplarzu Lumii, po ustaleniu, że kopia z 7 grudnia jest właściwym punktem powrotu. Uruchomić ręcznie TWRP, ustawić prywatnie zmienną `LUMIA_ADB_SERIAL` na selektor tego urządzenia i wykonać z katalogu roboczego. Polecenia odtwarzają kolejno `modemst1`, `modemst2` w jednej sesji recovery i sprawdzają oba urządzenia blokowe przed restartem. Kolejność służy powtarzalności procedury, a skuteczność odtworzenia zależy od zapisania i zweryfikowania całej pary. Mapa z kopii wskazuje `mmcblk0p50` i `mmcblk0p51`. [Mapa partycji](../../flash-12l-20261126/efs-backup-20261127/partitions.txt), [lokalna procedura kopii w recovery](../../tel1-20261206/volte/MODEM-PLAN.md).

```bash
(
set -euo pipefail
umask 077
: "${LUMIA_ADB_SERIAL:?Ustaw prywatnie selektor adb właściwej Lumii w TWRP}"
A=(adb -s "$LUMIA_ADB_SERIAL")
B=flash-12l-20261126/modem-efs-20261207
(cd "$B" && sha256sum --check SHA256SUMS)
"${A[@]}" shell 'test "$(id -u)" = 0 && test -n "$(getprop ro.twrp.version)"'

target() {
    printf '/dev/block/bootdevice/by-name/%s\n' "$1"
}

expected_hash() {
    awk -v file="$1.img" '$2 == file { print $1 }' "$B/SHA256SUMS"
}

device_hash() {
    "${A[@]}" shell "sha256sum '$1'" | tr -d '\r' | awk 'NR == 1 { print $1 }'
}

for p in modemst1 modemst2; do
    case "$p" in
        modemst1) node=/dev/block/mmcblk0p50 ;;
        modemst2) node=/dev/block/mmcblk0p51 ;;
    esac
    part=$(target "$p")
    test "$("${A[@]}" shell "readlink -f '$part'" | tr -d '\r')" = "$node"
    local_size=$(wc -c < "$B/$p.img")
    remote_size=$("${A[@]}" shell "blockdev --getsize64 '$part'" | tr -d '\r')
    test "$local_size" -eq 2097152
    test "$remote_size" -eq "$local_size"
done

stage=$("${A[@]}" shell 'umask 077; mktemp -d /tmp/efs-restore.XXXXXX' | tr -d '\r')
[[ "$stage" =~ ^/tmp/efs-restore\.[[:alnum:]]+$ ]]
trap '"${A[@]}" shell "rm -f \"$stage/modemst1.img\" \"$stage/modemst2.img\" && rmdir \"$stage\""' EXIT
for p in modemst1 modemst2; do
    "${A[@]}" push "$B/$p.img" "$stage/$p.img"
    test "$(device_hash "$stage/$p.img")" = "$(expected_hash "$p")"
done

for p in modemst1 modemst2; do
    part=$(target "$p")
    "${A[@]}" shell "dd if='$stage/$p.img' of='$part' bs=1048576 count=2 && sync"
done
for p in modemst1 modemst2; do
    test "$(device_hash "$(target "$p")")" = "$(expected_hash "$p")"
    printf '%s: odczyt kontrolny zgodny z kopią\n' "$p"
done
)
```

Po błędzie pozostać w TWRP i ustalić przyczynę. Jeśli zapis którejkolwiek partycji się rozpoczął, przed restartem powtórzyć odtwarzanie obu i uzyskać dwa zgodne odczyty kontrolne. Po obu zgodnych odczytach ręcznie wybrać `Reboot → System`, a po starcie sprawdzić rejestrację SIM, połączenia, SMS i dane. Jeśli podejrzenie dotyczy również `fsg` lub `fsc`, stan pary `modemst` nie wystarcza do ustalenia zakresu przywracania.
