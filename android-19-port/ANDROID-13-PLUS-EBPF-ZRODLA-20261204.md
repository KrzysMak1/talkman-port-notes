# Android 13+ na jądrze 3.10: eBPF i gotowe źródła (stan 4.12.2026)

**Wniosek:** przy przejściu ROM-u talkman na Androida 13 lub nowszego nie trzeba samemu przenosić eBPF do jądra. Gotowe przeniesienia istnieją w tej samej rodzinie jądra co nasze (`kernel/mmo/msm8994`, Linux 3.10.108). Jest też gotowa, uruchamiana warstwa po stronie Androida.

Decyzja właściciela z 4.12.2026: na razie nie wchodzimy w Androida 13+. Najpierw aparat i ROM 12L. Ten plik służy na przyszłość.

## Stan naszego jądra

- `android-19/kernel/mmo/msm8994`: wersja 3.10.108, bez katalogu `kernel/bpf`, bez cgroup2.
- Android 12L działa dzięki łatkom „bez eBPF” po stronie Androida (netd i bpfloader); zob. pamięć `talkman-lineage19-no-ebpf`.
- Android 13+ przeniósł sieć do modułu Connectivity, który wymaga eBPF. Same łatki netd tam nie wystarczą.

## Jądra 3.10 z przeniesionym eBPF (do wykorzystania)

| Źródło | Co zawiera | Uwagi |
|---|---|---|
| `Android4Lumia950/android_kernel_mmo_msm8994`, gałąź `lineage-21.0` (j0sh1x; przeniesienia: Yaroslav Zviezda/acroreiser, Derek, mukul2259) | eBPF, cgroup2, memcg, cpusets, PSI, pidfd, fscrypt, fałszowanie wersji jądra dla programów w przestrzeni użytkownika | Ta sama linia jądra co nasze; najbliższa baza |
| `giannoccarol/android_kernel_mmo_msm8994`, gałąź `lineage-23-cityman` | `lineage-21.0` plus 228 kolejnych zmian. `kernel/bpf` obejmuje btf, ringbuf, lpm_trie, devmap, lru_hash. Zmiana z 28.10.2026: „bpf: support the networking objects selected by Android 17” | „Commonized kernel for the 950 and xl”. Ma `msm8992-mmo-talkman.dts` i `msm8994-mmo-cityman.dts`. Działa z LineageOS 23.2 (Android 16) na 950 XL |
| `samsungexynos7420/android_kernel_samsung_universal7420` (gałęzie `lineage-20`, `lineage-21`, `cgroup-v2`) | eBPF i cgroup2 na 3.10.108 (Samsung) | Niezależne potwierdzenie, że to działa na 3.10 |
| `Haldexx/android_kernel_samsung_universal7420` (`lineage-23.2`) | jądro 3.10.108 dla Note 5 z Androidem 16 | |

## Strona Androida (też gotowa)

- **LineageOS-UL** (`LineageOS-UL/android`, `lineage-20.0`): Android 13 z łatkami „bez eBPF”, zamrażarką cgroup v1 i poprawkami dla starych jąder. Na nim działa LineageOS 20 dla 950 XL:
  - `shrimpapplepro/android_device_msft_cityman`, gałąź `lineage-20.0`;
  - `giannoccarol`, gałąź `lineage-20-cityman`; pierwszy start z `ro.kernel.ebpf.supported=false`.
- **Android 16 dla 950 XL:** `giannoccarol/android_device_msft_cityman`, gałąź `lineage-23-cityman`, plus instalator `giannoccarol/installer-cityman-a16`. Jego `README-cityman.md` wymienia źródła i poprawki, np. `vfs_rename2` i ext4 `i_extra_isize`.
- **Android 16 dla Note 5 (Exynos 7420):** `Haldexx/Note-5-Exynos7420-LineageOS`. Patrz `patches/connectivity/*` („legacy capability bpf mode”, „legacy clat”) i `patches/bionic/*` (epoll_pwait2, arc4random na starych jądrach).

## Znane pułapki

- `CONFIG_BPF_UNPRIV_DEFAULT_OFF=y` sprawia, że system_server pada co około 16 s (BpfMapRO wywołuje abort). Opis: `yaxiaiyuting/zerofltectc-los20-fix`, `docs/BPF-abort根因与修复.md`.
- Na jądrze 3.10 nie ma szyfrowania plikowego. Android 13 usunął szyfrowanie całej partycji, więc 950 XL działa z niezaszyfrowanym `/data`. `lineage-21.0` ma przeniesione fscrypt, co wymaga sprawdzenia.
- Program instalujący Androida 16 wymaga `MADV_WIPEONFORK` w jądrze TWRP (`installer-cityman-a16`).
- Oficjalny LineageOS 20+ nie ma żadnego jądra starszego niż 4.4. Sprawdziłem 567 repozytoriów 4.12.2026, więc 3.10 jest tylko w portach nieoficjalnych.

## Sugerowana kolejność (gdy właściciel wróci do tematu)

1. Porównać nasze jądro z `Android4Lumia950 lineage-21.0` i `giannoccarol lineage-23-cityman`. Na jakim commicie się rozeszliśmy i co z naszych łatek aparatu (OIS, temperatura, CCI) trzeba przenieść?
2. Zbudować nasze jądro z ich eBPF i cgroup2 i przetestować je na obecnym 12L. Sieć musi działać, a aparat bez regresji.
3. Dopiero potem budowa LineageOS 20 lub 23 według ich manifestów.
