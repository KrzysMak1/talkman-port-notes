# Drobne poprawki z portu cityman do jądra 19.1 (talkman)

Gałąź `k19-poprawki` (worktree `work/k19-port/poprawki`), baza `f28c2422193`, bez pushu.
Na telefon nic nie wgrywane, bez adb i fastboot. Nic tu nie jest sprawdzone na sprzęcie.

## Stan

- [x] przeniesienia i oceny (tabela niżej)
- [x] testy na hoście (`work/k19-port/testy-poprawki/run.sh`)
- [x] build bazy (rc=0)
- [x] build gałęzi (rc=0)

## Build

`build-poprawki.sh`, gcc 4.9, `mmo_defconfig`, `TALKMAN_COMPAT_DTBS=1 TALKMAN_HILL_FLASH=1`, `Image.gz-dtb`, `-j6`, rc=0.

- Obraz: `work/k19-port/out-poprawki/arch/arm64/boot/Image.gz-dtb`, 9010689 B
- SHA-256: `7a95c073567dd9cdf4b7161017eaa8db00c2bb89e1f5bd92395f573e3c318fd1`
- DTB w obrazie (identyczne jak w buildzie bazy; układ obrazu = `Image.gz` + oba DTB, sprawdzony bajtowo):
  - `talkman-camera-hill.dtb` (wyprowadzony z `talkman-camera-duke.dtb`) `598bd41d7f31f1d21ca2b7a37de476e33fb2e1fc0d8b8a8b7bf3f10f9aa59812`
  - `cityman-preserved.dtb` `42303af184d71fa2521ffc1ad08a4426d52b6d95e93335367ba9366d0b7b7c7f`
- `sha256sum -c SHA256SUMS` dla przypiętych DTB: oba OK.
- Ostrzeżenia: baza 18, gałąź 18, nowych 0 (pełny log gałęzi plus przyrostowa przebudowa po poprawce exFAT).
- `.config` względem bazy: tylko `CONFIG_EXFAT_*` i `CONFIG_NLS_UTF8=y`.
- Źródłowe DTS (`msm8992-mmo-talkman`, `msm8994-mmo-cityman`) kompilują się osobno z nowymi progami.

`kernel/exit.c`, `icmp.c`, vidc, nq-nci i msm-poweroff mają tylko sprawdzenie kodu i kompilację, bez testu działania.

## Commity

| Źródło | Decyzja | Commit u nas | Dlaczego | Zależy od DT |
|---|---|---|---|---|
| d0248b65bcd nq-nci IRQ wake | przeniesiony | 15f7198d825 | `nqx_resume` zdejmował wake także wtedy, gdy suspend go nie ustawił. `CONFIG_NFC_NQ=y`, sterownik obsługuje nasz `nxp,pn547` | nie |
| bb7c170f870 icmp dst | przeniesiony | 7e4d7d43754 | brak `skb_dst_set(skb_in, NULL)` przed `ip_route_input` | nie |
| cb9d2429294 `__WALL` | przeniesiony | 28bb4b77926 | 19.1 ma starą `eligible_child` | nie |
| 1d3e667c46a ponowienie Venus | przeniesiony | fe4345f1243 | `ERR_PTR` z `subsystem_get` zostawał w `fw.cookie`, więc każda następna sesja kończyła się błędem do restartu | nie |
| f7b07c0a702 AICL = 0 | przeniesiony | 3d5064808b4 | `smbchg_get_aicl_level_ma` zwraca 0 przy zawieszeniu i błędzie odczytu, a 0 trafiało jako limit wejściowy | nie (ścieżka wymaga `qcom,usb-cc-controller`, który nasze DTB ma) |
| 2ad0cd2d351 ciepły restart po panice | przeniesiony | 7bc76b6449c | przy `panic_bootloader=0` panika szła w twardy reset | nie |
| 44f5b863236 JEITA | przeniesiony | 3d310ec3065 + komentarz 584292b3934 | sterownik nie ograniczał prądu w strefie chłodnej | **tak**, patrz niżej |
| dae2e0b407a exFAT | przeniesiony | 1928feaa58e + d32fb4bc0b7 (dwie nieużywane zmienne) | jądro nie miało exFAT | nie |
| fc17f3cecb8 strona zapasu IOMMU | **pominięty** | - | błędu u nas nie ma w tej postaci, a poprawka psuje mapowania secure | nie |
| 3dbec0b03d9, 3ceab455446 | pominięte | - | są na `k19-dzwiek` (zlecenie) | - |
| 302b964b4b3 pidfd poll | pominięty | - | w 19.1 nie ma pidfd | - |
| 5827d9a6f12 ext4 `i_projid` | pominięty | - | w 19.1 nie ma `i_projid` | - |
| 9a02712a347 `vfs_rename2` snapshot | pominięty | - | u nas `fsnotify_oldname_init`, typy zgodne | - |
| 85514ba37fc podwójny lookup | pominięty | - | u nas jest jeden `lookup_hash(&newnd)` | - |
| eee99137c9a kernfs `len` | pominięty | - | brak kernfs; `sysfs_write_file` ma `ssize_t len` | - |
| 4dadc1ce859 ramoops | nieprzenoszony | - | zlecenie; pstore działa pod 0x1fe00000 | - |

Konfliktów przy `cherry-pick -x` nie było. Próbne scalenie (`git merge-tree`) z `k19-usbc` (4cb72b979f7), `k19-dzwiek` (cfc5785eb6b) i `k19-fm` (336a74f3f2c) przechodzi czysto. Z `k19-usbc` wspólne są `qpnp-smbcharger.c` i `charger.dtsi`, w innych miejscach; `k19-usbc` nie zawiera f7b07c0a702 ani 44f5b863236.

Trailer w naszym commicie to `Claude Opus 5.6` (zlecenie i zwyczaj gałęzi), choć tę część wykonał Sonnet 5.6.

## fc17f3cecb8: dlaczego pominięty

- U nas błędy VFE IOMMU miały inną przyczynę: master statystyk RS dopisywał 8 KiB na klatkę przez złą geometrię sensora (`camera-parity-20261113/full-plan/rear-video-iommu-20261118/STATUS.md`). Naprawione w przestrzeni użytkownika, wtedy 10/10 nagrań bez błędu. Jedna strona zapasu takiego przepełnienia nie zatrzyma. Błędu z commitu (stała strona tuż za statystykami) nie widziałem w tych notatkach.
- `msm_iommu_map_extra` mapuje stronę zapasu **tylko do odczytu**, jako alias pierwszej strony bufora. Zapis za bufor nadal kończy się błędem uprawnień. Dlaczego u autora to pomogło, nie ustaliłem.
- Nasze DTB ma konteksty secure (`venus_sec_bitstream`, `venus_sec_pixel`, `venus_sec_non_pixel`). Ścieżka secure wymaga wyrównania 1 MB, więc strona 4 KB daje `-EINVAL` (test: `rc=-22`).
- Ścieżki błędów zwalniają `size` zamiast `mapped_size`: każda nieudana próba gubi stronę IOVA (test: 8 prób, 8 stron).
- `pad_pages` ma prawa 0644; zmiana w locie daje `-EINVAL` przy drugim mapowaniu tego samego bufora (test).
- Przy udanym mapowaniu unmap zdejmuje tę samą długość (`mapped_size`), tu wycieku nie ma.

## 44f5b863236: JEITA na talkmanie

Obowiązujące dziś wartości z `talkman-camera-duke.dtb`: zimno -10 °C, chłodno -5 °C, ciepło 45 °C, gorąco 55 °C, prąd 2600 mA, prąd ograniczony 500 mA (`fastchg-current-comp`), `customized-jeita`.

Progi autora pochodzą z konfiguracji baterii Windows dla cityman. Sprawdziłem rejestr Windows talkmana (`w10m-emulator-20261214/inputs/SYSTEM`, usługa `qcbattmngr`, bateria BV-T5E):

- `Jeita`: strefy od 16 i 48 °C, 500 mA, 4,1 V;
- `BatteryChargingTable1`: strefy od 16 i 48 °C, 950 mA, 4,3 V / 4,25 V, `SafeMinTemp` 0, `SafeMaxTemp` 60.

Progi 15/0 °C i 500 mA są więc zgodne z talkmanem (Windows: 16 °C).

**Skutek bez zmiany DTB:** prąd 500 mA tylko w zakresie od -10 do -5 °C (dziś pełne 2600 mA). Progi 15 °C i 0 °C **nie działają**.

**Potrzebna zmiana DT** (nie zrobiona): węzeł `/soc/qcom,spmi@fc4c0000/qcom,pmi8994@2/qcom,fg`
`qcom,cool-bat-decidegc = <150>` (lub `<160>` jak Windows), `qcom,cold-bat-decidegc = <0>`.
Obraz bierze `talkman-camera-hill.dtb` wyprowadzany przy buildzie z przypiętego DTB, więc najprościej dopisać te dwie właściwości w `compat/make-talkman-hill-dtb.py`. Przypięte pliki zostają bez zmian.

Po zmianie DT trzeba wiedzieć o dwóch rzeczach:
- po zejściu poniżej 0 °C ładowanie wraca dopiero powyżej progu chłodnego (15 °C), tak działa `batt_cold_handler` + `batt_cool_handler`;
- napięcia w strefie chłodnej sterownik nie obniża (Windows obniża do 4,1-4,3 V).

Test na hoście (340 000 stanów, funkcje wycięte ze źródeł): przy samych zdarzeniach temperatury prąd gałęzi nigdy nie jest wyższy niż w bazie; w strefie ciepłej i chłodnej nigdy nie przekracza 500 mA; przy zapisach użytkownika i impulsach ESR nie przekracza max(ustawiony limit, wartość bazy).

## f7b07c0a702

Test na hoście: 594 przypadki (typ USB × cel × wartość AICL). Baza zapisuje `iusb=0` w 9, gałąź w żadnym; dla poprawnych odczytów wynik identyczny.

## 2ad0cd2d351

Na obecnym obrazie cmdline ma `msm_poweroff.panic_bootloader=1`, który już wymusza ciepły reset przy każdym restarcie, więc zachowanie się nie zmienia. Poprawka działa dopiero bez tego parametru. Ciepły reset na tym telefonie jest już w użyciu (właśnie przez ten parametr). Wyłącznik: `msm_poweroff.warm_reset_on_panic`.

## exFAT

- Pochodzenie: sterownik sdFAT Samsunga w wersji arter97/exfat-linux 2.2.0-3. Wszystkie `.c`/`.h` mają `SPDX: GPL-2.0-or-later`, jest `fs/exfat/LICENSE`.
- Samo jądro wystarczy: w zbudowanym ROM-ie są `/system/bin/fsck.exfat`, `mkfs.exfat`, `blkid`; vold Androida 12 włącza exFAT, gdy są oba narzędzia i wpis w `/proc/filesystems`; polityka platformy ma `genfscon exfat`.
- Zmiana zachowania: formatowanie „auto” karty powyżej ~32 GB da teraz exFAT zamiast FAT32.
- Ryzyko: ok. 13 tys. linii kodu nieprzejrzanych przeze mnie, przyjmują dane z obcej karty.

## Ryzyka poza exFAT

- f7b07c0a702 i 44f5b863236 zmieniają `qpnp-smbcharger.c`, który rusza też `k19-usbc`. Scalenie tekstowo czyste, razem nie były budowane.
- `__WALL` i icmp to backporty z mainline, sprawdzone tylko kompilacją.
- Kopię źródeł bazy (`baza-poprawki`) usunąłem po porównaniu; zostały `out-poprawki-baza` i logi.

## Do sprawdzenia na telefonie

1. Start, `dmesg` bez nowych ostrzeżeń.
2. Karta microSD exFAT: montuje się, zapis/odczyt dużego pliku, odmontowanie, ponowne włożenie; `grep exfat /proc/filesystems`. Na kopii danych.
3. Ładowanie z portu komputera od zimnego startu (z podłączonym kablem) i z ładowarki; `iusb` > 0.
4. Ładowanie w temperaturze pokojowej: prąd jak dotąd.
5. NFC włączone i wyłączone przez kilka uśpień: brak „Unbalanced IRQ wake disable”.
6. Nagrywanie i odtwarzanie wideo (Venus).
7. Po wymuszonej panice (tylko za zgodą właściciela): zapis w `/sys/fs/pstore`.
8. `strace -f` / debugger na procesie wielowątkowym działa jak dotąd.

## Aktualizacja: progi ładowania w DTB (zgoda właściciela 22.12)
Commit 47e0e6846ba: `make-talkman-hill-dtb.py` ustawia cool 15 °C, cold 0 °C. Różnica DTB: tylko te dwie właściwości. Build rc=0, obraz 80bf4448a9c1…, DTB hill e2ece75377aa…. Zastępuje sumy podane wyżej. Niewgrane.
UWAGA przy scalaniu z k19-usbc: tam `make-talkman-usbc-dtb.py` robi własny DTB; końcowy DTB musi mieć obie zmiany.

## Aktualizacja 2 (22.12): powrót ładowania po mrozie
7d3514828c3: po zejściu poniżej 0 °C ładowanie wraca od razu powyżej 0 °C (500 mA), a nie dopiero od 15 °C. Uwaga niezależnej recenzji. Test cold_main.c: stary kod OFF przy 8 °C, nowy on. Zastępuje opis „ładowanie wróci dopiero powyżej 15 °C”. Zachowanie Windows przy powrocie z zimna nieustalone: NIE potwierdzone jako 1:1.
