# Pierwszy start 12L v11 na telefonie (26.11.2026): przyczyny i poprawki

Wszystkie poprawki są w drzewie `work/android-19`. Na telefonie są wgrane ręcznie (adb/TWRP), więc **następna paczka (v12) musi je zawierać**. Kopie plików sprzed zmian: `android-19-port/klog/*.before-*`, `systemui-xphone-android11-layouts/`.

## Kolejność objawów i przyczyn

| # | Objaw | Przyczyna (dowód) | Poprawka | Plik |
| --- | --- | --- | --- | --- |
| 1 | Czarny ekran, brak USB, dane niezamontowane | Restart z kablem (PMIC hard reset: SID0 0x21, SID2 0x31) brany za włożenie ładowarki, jądro dopisywało `androidboot.mode=charger` (czarna skrzynka: `init: processing action (charger)`) | Odrzucenie bitu HARD_RESET; prawdziwe włożenie kabla to SID0 0x20, SID2 0x10 | `kernel/mmo/msm8994/drivers/platform/msm/qpnp-power-on.c` |
| 2 | Czarny ekran, USB co 10–20 s | `hwcomposer.msm8992.so` abort: `FORTIFY: poll: 3-element pollfd array too small for 24 fds` (`vsync_loop`, tombstone) | Płaska tablica `pfd_all[displays*events]` | `hardware/qcom/display/msm8994/libhwcomposer/hwc_vsync.cpp` |
| 3 | Brak adb, USB miga | adbd 12 wymaga AIO na FunctionFS; jądro 3.10 go nie ma | Tryb blokujący jak w Androidzie 11 przy `ro.adb.nonblocking_ffs=0` (`LegacyFfsConnection`), pakiety zerowej długości pomijane | `packages/modules/adb/daemon/usb.cpp` |
| 4 | SystemUI w pętli: `getLockIconView` null | Nakładki X-phone z Androida 11 zastępują układy bez widoków wymaganych w 12L | 3 układy odłożone (`status_bar_expanded`, `status_bar_notification_row`, `navigation_bar`), nazwy klas nawigacji poprawione (`navigationbar.*`), `ongoing_call_chip` dodany do `status_bar.xml` | `device/msft/talkman/systemui-xphone/`, `systemui-xphone-android11-layouts/README.md` |
| 5 | Aparat: 0 kamer | `mm-qcamera-daemon`: brak `SensorManager::createEventQueue(String8,int)` (`libmot_sensorlistener.so`) | `libtalkman_sensor_compat` także 32-bit + wpis w `TARGET_LD_SHIM_LIBS` (wymaga nowego linkera) | `device/msft/talkman/libshims/libsensor/Android.bp`, `BoardConfig.mk` |
| 6 | Aparat: SIGBUS w linkerze | `libmmcamera_isp_linearization40.so` i `libmmcamera_isp_mesh_rolloff44.so` (przerobione 5.11) mają DT_REL pod nieparzystym adresem; `ldrd` w 32-bit linkerze 12 → BUS_ADRALN (arm64 3.10 nie poprawia) | Wpisy `Elf32_Rel` czytane pojedynczymi `ldr` | `bionic/linker/linker_relocate.cpp` |
| 7 | `com.android.phone` pada | Stary `ims.apk` woła prywatne w 12 `System.arraycopy(byte[],…)` (`IllegalAccessError`) | Reguła w porcie: wywołania na `arraycopy(Object,…)` (4 miejsca) | `device/msft/talkman/ims/port_ims_apk.py`, `ims/prebuilt/ims.apk` |

## Diagnostyka dodana

- **Czarna skrzynka jądra** `drivers/misc/talkman_klog.c` (`CONFIG_TALKMAN_KLOG=y`): działa tylko z `talkman_klog=1` w linii poleceń; co 2 s przez 15 min zapisuje dziennik jądra (z `init`) na surową partycję GPT `metadata` (2 MiB, 12L jej nie montuje). Odczyt w TWRP: `android-19-port/klog/read_klog.py OUT`. Obraz z parametrem: `klog/make_klog_boot.py IN OUT`.
- Wgrany teraz boot: `klog/boot-v11-ponfix-klog.img` (jądro z poprawką 1 i czarną skrzynką włączoną). Do v12: bez `talkman_klog=1` albo świadomie z nim.

## Stan po poprawkach (20:41)

- Start do ekranu blokady ok. 1 min, `sys.boot_completed=1`, SystemUI, launcher, Wi-Fi.
- Aparat: 2 kamery, podgląd 1440×1080 daje klatki (`Frames produced`).
- `com.android.phone` stabilny; IMS bez gniazda `rild_ims0` (oczekiwane bez zapisu IMS do modemu, osobna zgoda). Karta SIM: brak (tak samo w 18.1 po powrocie 26.11).
- Jeden start po `adb reboot` (ok. 20:25) zawisł przed `late_initcall` (czarna skrzynka nic nie zapisała). Kolejny start z TWRP przeszedł. Do obserwacji.

## Zostało do v12

1. Zbudować `bacon` z powyższymi zmianami, spakować TWRP, audyty (checkvintf, init verifier, ELF, domeny).
2. Podpisy kompilacji system/vendor: jeden build (okno „problem wewnętrzny” znika).
3. Przenieść 3 układy X-phone na wersje 12L.
4. Audyt ELF: rozszerzyć o wyrównanie DT_REL/DT_JMPREL i o dostęp (public) do metod frameworka w APK.

## Wydajność animacji (26.11, wieczór)

**Przyczyna:** efekt szkła X-phone (`TalkmanGlassView`, `GLSurfaceView`, pełny ekran 1440×2560) rysował się 60 razy/s bez przerwy. GPU Adreno 418 stało na 600 MHz i ~99% zajętości nawet przy nieruchomym panelu; z wyłączonym szkłem (przełącznik diagnostyczny) 23% przy 180 MHz.

**Poprawki (bez zmiany obrazu):**

| Zmiana | Plik | Dowód, że obraz ten sam |
| --- | --- | --- |
| Przy czarnym „pustym” tle (nikt w SystemUI nie podaje tła) każda klatka jest identyczna: rysowanie na żądanie zamiast ciągłego; ciągłe wraca, gdy pojawi się prawdziwe tło | `glass/core/src/.../TalkmanGlassView.java` | wszystkie próbki tła = czerń → wynik nie zależy od `uTime` |
| `GlassFastPath`: stała część shadera (geometria, normalna, Fresnel, odblask) liczona raz do RGBA16F; szum przepływu na siatce 1/8 z interpolacją | `glass/core/src/.../GlassFastPath.java`, `GlassRenderer.java` | porównanie na telefonie (`debug.talkman.glass.compare=1`): maks. różnica 2/255 w 9 kanałach na 14,7 mln |

**Wynik:** GPU przy otwartym panelu 99% @600 MHz → 12% @300 MHz; spóźnione klatki SystemUI (cmd) 100% → 29%; przy gestach ~50% (metryka gfxinfo liczy termin z faz vsync 15,5+5,5 ms, a przy `PresentFenceIsNotReliable` nie ma rzeczywistych czasów wyświetlenia).

**Sprawdzone i odrzucone:** podłoga GPU 450/600 MHz przy dotyku (bez zmiany), przeniesienie macierzy nasycenia do PCC (kompozycja DEVICE dała więcej spóźnień: 76% vs 57%).

Diagnostyka zostaje w kodzie: `debug.talkman.glass.compare=1`, `debug.talkman.glass.skip=1` (tylko do pomiaru, ukrywa szkło).

## v12 wgrany (27.11.2026, 10:46)

- Kopia stanu v11 przed wgraniem: `flash-12l-20261126/backup3` (wszystkie partycje, 9,3 GB). Instalacja `flash_12l.py`: podpis zweryfikowany, `script succeeded`.
- Odczyt `readback-v12`: boot i vendor PASS; system 9 bloków różnych, wszystkie wyjaśnione w `readback-v12/verify-12l-review.json` (backuptool Lineage odtworzył `etc/hosts` i `addon.d/50-lineage.sh` z v11, ta sama zawartość i etykiety; przy v11 nie działał, bo poprzedni system był 18.1). e2fsck czysty.
- Tapeta: `wallpaper_info.xml` (kolory tapety X-phone) zapisany w `flash-12l-20261126/wallpaper-before-reset/` i usunięty; teraz stockowa tapeta Lineage.
- Start: `sys.boot_completed` po ok. 40 s, bez okna „problem wewnętrzny” (system = vendor = odm `builder11270724`), launcher i SystemUI stockowe, aparat 2 kamery z klatkami podglądu, brak awarii i ANR.
- Do poprawy w v13 (kosmetyka): `/system/build.prop` ma stare `ro.build.version.incremental`/`ro.build.date.utc` (25.11), tak samo `system_ext`, `vendor_dlkm` i ramdisk (`ro.bootimage.build.fingerprint` 11250833). Widać to tylko w „Informacjach o telefonie”; Android 12 porównuje tylko system z vendor.
