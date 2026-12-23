# Ocena 6 paczek optymalizacji z Dysku (23.12.2026)

## Wynik w skrócie

Z paczek warto wziąć **jedną rzecz**: kompresję LZ4 dla zram. Biorę ją nie z paczek, tylko z Twojej gałęzi
`claude/upbeat-einstein-mv6y3t`, i domyślnie zostaje LZO. Reszta albo już jest u nas, albo nic nie daje,
albo szkodzi. Skryptów z paczek **nie uruchamiaj**.

**Najgroźniejsze pozycje:**

1. **Generator profilu termicznego** (`audit_and_patch_thermal.py --generate-smooth`). Na naszym pliku przesunąłby
   progi obudowy: A57 zaczyna zwalniać przy **58 °C zamiast 48 °C**, 960 MHz dopiero przy **71 °C zamiast 56 °C**,
   A53 przy **62 °C zamiast 52 °C**. Nie rozpoznaje sekcji `SKIN-*` jako krytycznych.
2. **`gEnableLogp=0` w konfiguracji Wi-Fi.** Paczka nazywa to wyłączeniem logów. W naszym sterowniku to wyłącza
   wątek przywracający Wi-Fi po awarii firmware'u („Watchdog not enabled. LOGP ignored").
3. **Backport PSI.** Budzi wątek spod blokady planisty (`rq->lock`) i może zawiesić telefon.
4. **Wyłączenie jądrowego lowmemorykillera.** Nie mamy `MEMCG`, więc nic nie zabijałoby aplikacji przy braku pamięci.
5. **`memmove.S`.** Uszkadza dane: 1911 z 22788 przypadków w emulatorze.

`CLAUDE_CODE_PROMPT.md` z paczki 4 zawiera polecenia dla asystenta („Wykonaj poniższe kroki bezpiecznie
i systematycznie": nałożyć wszystkie 6 paczek i zrobić commity). Potraktowałem to jako materiał do oceny
i nie wykonałem.

Oznaczenia: **MAMY** (jest u nas albo działa tak samo), **UŻYĆ**, **PO ZMIANACH**, **ODRZUCIĆ**.

## Paczka 1: pamięć RAM (`talkman_stage1_ram_opt`)

| # | Zmiana | Werdykt | Powód |
|---|---|---|---|
| 1.1 | zram z LZ4 (skrypt + `ZRAM_LZ4_COMPRESS`, `LZ4_COMPRESS`) | **PO ZMIANACH** | Kod LZ4 jest już w jądrze, brakowało opcji. Włączona na `k19-drive`, domyślnie LZO |
| 1.2 | `page-cluster 0` | MAMY | `init.talkman.rc` |
| 1.3 | `vfs_cache_pressure 100` | MAMY | to wartość domyślna |
| 1.4 | `dirty_*` (5/15/500/200) | ODRZUCIĆ | Android sam ustawia 5 i 200; reszta bez pomiaru |
| 1.5 | `extra_free_kbytes 24300` | ODRZUCIĆ | system sam ustawia 43200 (z rozmiaru ekranu); paczka by to obniżyła |
| 1.6 | `min_free_kbytes 8192` | ODRZUCIĆ | brak pomiaru, że czegoś brakuje |
| 1.7 | zram 1536 MiB zamiast 1152 | ODRZUCIĆ | w pomiarze zram był pusty (0 użyte) |
| 1.8 | `swappiness 80` | ODRZUCIĆ | zostaje 70, dopóki nie porównamy |
| 1.9 | `max_comp_streams 4` | MAMY | |
| 1.10 | własny skrypt `swapoff/reset/swapon` | ODRZUCIĆ | robi to `fstab` i `swapon_all` |
| 1.11 | `heapgrowthlimit 256m` | ODRZUCIĆ | 192m spełnia test Androida dla 560 dpi; więcej to większe zużycie RAM |
| 1.12 | `heapsize 512m`, `startsize 8m`, `utilization 0.75`, `maxfree 8m` | MAMY | |
| 1.13 | `heapminfree 2m` | ODRZUCIĆ | więcej zapasu w każdej aplikacji przy pełnym RAM |
| 1.14 | `dex2oat-threads` 4 (trzy właściwości) | MAMY | `system.prop` |
| 1.15 | `background-dex2oat-threads=2` | ODRZUCIĆ | Android 12L tego nie czyta |
| 1.16 | `dex2oat-minidebuginfo` | MAMY | domyślne w buildzie |
| 1.17 | `pm.dexopt.*` | MAMY | build ma te same albo równoważne domyślne |
| 1.18 | `persist.sys.cached_apps_freezer` | ODRZUCIĆ | nikt tego nie czyta; zamrażarkę mamy osobno (`freezer/`) |
| 1.19 | 11 właściwości `ro.hwui.*` | ODRZUCIĆ | martwe od dawnych Androidów (nasze w `system.prop` też) |
| 1.20 | progi `ro.lmk.*` | ODRZUCIĆ | przy jądrowym LMK `lmkd` w ogóle ich nie używa |
| 1.21 | `ro.lmk.use_psi=false` | MAMY | |
| 1.22 | `SWAP`, `ZSMALLOC`, `ZRAM`, `CGROUP_FREEZER` | MAMY | `mmo_defconfig` |
| 1.23 | `CRYPTO_LZ4` | ODRZUCIĆ | zram używa biblioteki bezpośrednio |
| 1.24 | `MEMCG`, `MEMCG_SWAP` | ODRZUCIĆ | zajmuje RAM, nic go u nas nie potrzebuje |
| 1.25 | `--disable-kernel-lmk` | ODRZUCIĆ | telefon zostałby bez zabijania aplikacji przy braku pamięci |

## Paczka 2: PSI (`talkman_kernel_psi_backport`)

| # | Zmiana | Werdykt | Powód |
|---|---|---|---|
| 2.1 | `psi.c`, nagłówki, haki w planiście | ODRZUCIĆ | `psi_task_change` woła `wake_up` z `activate_task`/`deactivate_task`, czyli pod `rq->lock`; budzenie bierze tę samą blokadę (`ttwu_queue`). Możliwe zawieszenie, gdy `lmkd` założy wyzwalacze |
| 2.2 | znaczniki `memstall` w `mm/` | ODRZUCIĆ | zmienia liczniki bez blokady planisty; mogą się rozjechać i pokazywać stałą presję |
| 2.3 | właściwości `lmkd` pod PSI | ODRZUCIĆ | bez wyłączenia LMK nic nie robią, z wyłączeniem są groźne |

Ocena 2.1 i 2.2 wynika z czytania kodu; nie odtwarzałem zawieszenia. Masz osobne, opcjonalne próby PSI
w gałęziach `experiment/talkman-310-psi-*`; ich nie oceniałem.

## Paczka 3: priorytetowe backporty (`talkman_kernel_priority_backports`)

| # | Zmiana | Werdykt | Powód |
|---|---|---|---|
| 3.1 | `watermark_scale_factor` | MAMY | to samo daje `extra_free_kbytes`; łatka i tak nie pasuje do naszego `page_alloc.c` |
| 3.2 | nowa biblioteka LZ4 | ODRZUCIĆ | przeszła testy, ale wymienia wrażliwy kod bez zmierzonego zysku |
| 3.3 | `copy_page.S` | ODRZUCIĆ | działa, ale nasza wersja to sprawdzony kod ARM; zysku nie zmierzono |
| 3.4 | `clear_page.S` | MAMY | nasza już używa `DC ZVA` |
| 3.5 | `memcpy.S` | MAMY | mamy zoptymalizowaną wersję Linaro |
| 3.6 | `memmove.S` | ODRZUCIĆ | **uszkadza dane** przy kopiowaniu w dół z małym przesunięciem (np. o 5 bajtów, 64 bajty) |
| 3.7 | `memset.S` | MAMY | nasza też ma `DC ZVA` |
| 3.8 | scheduler I/O `maple` | ODRZUCIĆ | u nas celowo `noop`; brak pomiaru, że maple cokolwiek daje |
| 3.9 | `adreno_idler` | ODRZUCIĆ | ściąga zegar GPU w dół, a `powerhint.xml` ma zmierzoną podłogę 300 MHz przy dotyku |
| 3.10 | `WQ_POWER_EFFICIENT` | MAMY | `..._DEFAULT=y` |
| 3.11 | TCP Westwood | MAMY | domyślny w jądrze |
| 3.12 | `read_ahead_kb 128` | MAMY | |
| 3.13 | `iostats 0` | ODRZUCIĆ | mamy celowo 1 (statystyki dysku) |
| 3.14 | `add_random 0`, `rq_affinity 1`, scheduler dla microSD | ODRZUCIĆ | brak pomiaru |
| 3.15 | wyłączenie rozmyć | MAMY | `device.mk` |

## Paczka 4: procesor i temperatura (`talkman_stage2_cpu_thermal_opt`)

| # | Zmiana | Werdykt | Powód |
|---|---|---|---|
| 4.1 | `cpusets` | ODRZUCIĆ | zabiera A57 z pierwszego planu i kłóci się z naszym zestawem dla aparatu |
| 4.2 | parametry `interactive` | ODRZUCIĆ | nadpisuje nasze strojenie bez pomiaru |
| 4.3 | `input_boost` 40 ms tylko A53 | ODRZUCIĆ | **zmierzone u nas jako gorsze**: 16-46 zgubionych klatek (komentarz w `powerhint.xml`) |
| 4.4 | `boost_ms 0`, `migration_load_threshold` | ODRZUCIĆ | brak pomiaru |
| 4.5 | progi HMP (`upmigrate 90` itd.) | ODRZUCIĆ | wcześniejsze przejście na A57, więc więcej ciepła |
| 4.6 | `core_ctl` | ODRZUCIĆ | nie mamy `MSM_CORE_CTL`, tych plików nie ma |
| 4.7 | `cpus 0-5` na czas startu | ODRZUCIĆ | potrzebne tylko razem z 4.1 |
| 4.8 | wzorcowy `thermal-engine...conf` | ODRZUCIĆ | progi 62-88 °C, brak naszych wyłączeń przy 115 °C |
| 4.9 | generator „gładkiego" profilu | ODRZUCIĆ | **podnosi progi o 10-15 °C** (wyliczone z kodu skryptu) |

## Paczka 5: dopracowanie, grafika, sieć (`talkman_stage3_polish_and_gfx`)

| # | Zmiana | Werdykt | Powód |
|---|---|---|---|
| 5.1 | `-mtune=cortex-a57.cortex-a53` | ODRZUCIĆ | zmienia kod całego jądra, zysk niezmierzony |
| 5.2 | przepięcie kolejek na `power_efficient_wq` | ODRZUCIĆ | żaden z 5 wzorców nie pasuje do naszych plików: nic by nie zmienił |
| 5.3 | wyłączenie `SCHED_DEBUG`, `SCHEDSTATS`, `IPC_LOGGING` | ODRZUCIĆ | potrzebne do diagnozy |
| 5.4 | wyłączenie śledzenia funkcji, `SLUB_DEBUG`, `CORESIGHT`, `MSM_RTB` | MAMY | już wyłączone |
| 5.5 | `-O2` zamiast `-Os` | MAMY | na Twojej gałęzi jest przełącznik `TALKMAN_O2=1`; nie włączałem |
| 5.6 | `HZ=300` | ODRZUCIĆ | brak pomiaru |
| 5.7 | WireGuard (pobiera kod z sieci) | ODRZUCIĆ | jądrowy wariant wymaga roota w aplikacji; zwykły VPN działa |
| 5.8 | `skiagl` | MAMY | |
| 5.9 | przesunięcia VSYNC (`ro.surface_flinger.*`, `debug.sf.*_offset_ns`) | ODRZUCIĆ | ignorowane: używamy `use_phase_offsets_as_durations=1` |
| 5.10 | 3 bufory, kopia HWC dla ekranu wirtualnego | MAMY | |
| 5.11 | `latch_unsignaled=1` | MAMY | |
| 5.12 | `checkjni=0`, `nocheckin=1` | ODRZUCIĆ | nikt tego nie czyta |
| 5.13 | `tcp_fastopen 3`, `slow_start_after_idle 0`, `netdev_max_backlog` | ODRZUCIĆ | zysk niezmierzony |
| 5.14 | `tcp_ecn 1` | ODRZUCIĆ | część sieci źle to obsługuje |
| 5.15 | `tcp_sack`, `tcp_timestamps` | MAMY | domyślne |
| 5.16 | `noatime` w `fstab` | MAMY | `/data`, `/cache`, `/persist` |

## Paczka 6: „megapack" (`talkman_stage4_megapack`)

| # | Zmiana | Werdykt | Powód |
|---|---|---|---|
| 6.1 | blokada wakelocków Boeffla z gotową listą | ODRZUCIĆ | blokuje m.in. wakelocki odbioru danych; nie zmierzyliśmy, że coś drenuje baterię |
| 6.2 | sprzętowa kryptografia ARMv8 | MAMY | `CRYPTO_*_CE=y` |
| 6.3 | `CRC32_ARM64` | ODRZUCIĆ | zysk pomijalny |
| 6.4 | wyłączenie logów Wi-Fi w jądrze | ODRZUCIĆ | potrzebne do diagnozy |
| 6.5 | exFAT (pobiera kod z sieci) | MAMY | mamy sterownik z poprawkami w `k19-microsd` |
| 6.6 | `sched_features` | ODRZUCIĆ | brak pomiaru |
| 6.7 | krótsze czasy Doze | ODRZUCIĆ | ryzyko opóźnionych powiadomień, zysk niezmierzony |
| 6.8 | `supplicant_scan_interval=180` | ODRZUCIĆ | Android 12L tego nie czyta |
| 6.9 | `profiler.*`, `windowsmgr.*`, `min_pointer_dur` | ODRZUCIĆ | nikt tego nie czyta |
| 6.10 | `atrace enableflags=0`, `traced.enable=0` | ODRZUCIĆ | to narzędzia diagnozy |
| 6.11 | Wi-Fi: IMPS, BMPS, suspend, 200 ms, 5 GHz, STBC, 802.11r | MAMY | ustawione w pliku albo domyślne w sterowniku |
| 6.12 | Wi-Fi: `gEnableLogp=0` | ODRZUCIĆ | **wyłącza przywracanie Wi-Fi po awarii** |
| 6.13 | generator reguł SELinux | ODRZUCIĆ | z logów `avc` robi zezwolenia hurtem, osłabia ochronę |
| 6.14 | `master_apply_all.sh` i gotowe polecenie dla Claude | ODRZUCIĆ | nakłada wszystko naraz |

Pozostałe pliki z katalogów `tools/` (pomiary i kontrole przez adb) nie są zmianami. Pomiary mamy w `tools/perf`
z PR #27, więc ich nie biorę.

## Co przygotowałem

**Jądro:** gałąź `k19-drive` (katalog `k19-port/drive-opt`) od `k19-microsd` `ad18c13bc87`, dwa lokalne commity,
bez push:

| Commit | Treść |
|---|---|
| `4bbc8e688a6` | zram odrzuca nieznaną nazwę kompresora (bez tego zła nazwa zostawia telefon bez swapu) |
| `541eca5cbd7` | włączone LZ4 dla zram; domyślnie nadal LZO |

Oba to Twoje zmiany z `claude/upbeat-einstein-mv6y3t` (`dd5161714849`), bez zmian w README i bez `-O2`.
Tej gałęzi nie ma w lokalnym repo; odczytałem ją z GitHub (tylko odczyt).

**Urządzenie:** `k19-port/D12-drive/patches/0001-zram-opt-in-lz4.patch` (nienałożona; `android-19` bez zmian).
To fragment z PR #27: budowanie z `TALKMAN_ZRAM_COMP=lz4` ustawia właściwość, a `init` wybiera LZ4 przed
włączeniem swapu. Nakładać w katalogu `device/msft/talkman` przez `patch -p1`. Uwaga: paczka D5 wgrywa cały
`init.talkman.rc`, więc po nałożeniu łatki trzeba ten plik zbudować od nowa razem ze zmianami D5.

**Sprawdzone na komputerze:**

* Obiekty zram i LZ4 oraz całe jądro (`Image.gz-dtb`, GCC 4.9, flagi jak w D4) budują się; rc=0, bez ostrzeżeń
  w zmienionych plikach. To nie jest paczka do wgrania.
* LZ4 z naszego drzewa (ASan/UBSan): 60000 kompresji i dekompresji zgodnych z systemową `liblz4`,
  720000 uszkodzonych wejść, 0 błędów. Test wykrywa usunięte sprawdzenie granicy bufora.
* Procedury ARM64 w Unicorn: nasze 37996 przypadków, 0 błędów; z paczki tylko `memmove` ma błędy (1911).
* Łatka urządzenia nakłada się na bieżące pliki; `host_init_verifier` przyjmuje `init.talkman.rc` przed i po,
  a odrzuca celowo zepsuty.

Testy: `k19-port/D12-drive/tests/`. Skrypt budowania: `k19-port/D12-drive/scripts/kernel.sh`.

**Nie sprawdzone:** nic z tego nie było uruchomione na telefonie.

## Co zmierzyć na telefonie

Czy LZ4 cokolwiek daje, jeszcze nie wiadomo. Stopień kompresji na stronach z naszych plików binarnych: LZ4 1,74,
LZO 1,75. Na tekstopodobnych danych w PR #27 LZ4 wypadło wyraźnie gorzej (1864 wobec 1362 bajtów z 4096).
LZ4 zwykle szybciej rozpakowuje, ale tego na telefonie nikt nie zmierzył.

1. **Czy zram w ogóle pracuje.** Po dniu normalnego używania: `cat /proc/swaps`,
   `cat /sys/block/zram0/mm_stat`, `grep -E 'pswp|allocstall' /proc/vmstat`. Gdy swap jest prawie pusty,
   LZ4 nie ma znaczenia i można temat zamknąć.
2. **LZO wobec LZ4** (po wgraniu jądra z `k19-drive`, bez przebudowy systemu, `adb root`):
   `swapoff /dev/block/zram0; echo 1 > /sys/block/zram0/reset; echo lz4 > /sys/block/zram0/comp_algorithm;
   echo 1207959552 > /sys/block/zram0/disksize; mkswap /dev/block/zram0; swapon /dev/block/zram0`.
   `swapoff` rób przy małym zużyciu swapu. Po restarcie wraca LZO.
   Dla obu ten sam scenariusz: 10 aplikacji, aparat ze zdjęciem, powrót do aplikacji. Porównać `mm_stat`,
   `pswpin`, liczbę zabić w `dmesg | grep lowmemorykiller` i czas powrotu (`am start -W`).
3. **Bateria w spoczynku**, zanim ktokolwiek wróci do blokady wakelocków: po nocy
   `cat /sys/kernel/debug/wakeup_sources`.

## Zauważone przy okazji (nie z paczek, nie zmieniane)

* `drivers/block/zram/zcomp.c` i `zcomp_lz4.c` przydzielają bufory strumieni z `GFP_KERNEL`, a przy
  `max_comp_streams=4` dodatkowe strumienie powstają w trakcie zapisu do swapu. Późniejsze jądra używają
  `GFP_NOIO`, żeby uniknąć zapętlenia przy braku pamięci. Dotyczy już dzisiejszego LZO. Warto osobno sprawdzić
  i poprawić.
* Właściwości `ro.hwui.*` w naszym `system.prop` są martwe (nieszkodliwe).

## Otwarte pytania

1. Czy wgrywać `k19-drive` razem z następnym jądrem (D10), czy dopiero po pomiarze z punktu 1?
2. Czy poprawić przydział `GFP_NOIO` w zram (mała, osobna zmiana)?
