# Uwagi z recenzji W9 i W10 (Opus, 21.12.2026) — do poprawienia w W11 (najpierw, przed resztą luk)

W9 i W10 nie są jeszcze wgrane. Poprawki wchodzą do paczki W11 (albo popraw W9/W10 deploy w ich katalogach, jeśli prościej — wtedy przelicz sumy i base/prereq W10, opisz w RAPORT W11).

## Ważne
1. W9 `sepolicy/lumia_camera_app.te:28`: `allow {cameraserver hal_camera_default} talkman_arc:unix_stream_socket connectto` — nowe uprawnienie bez uzasadnienia (W7 miał cameraserver→camera tylko unix_dgram sendto). Usuń, jeśli HAL nie łączy się strumieniowo z demonem; jeśli łączy — wykaż w kodzie i opisz.
2. W9 domena `talkman_arc` ma mniej reguł niż dawna `camera` (m.in. capability sys_nice, binder_use, hal_client_domain(hal_graphics_allocator), sysfs_camera rw, video_device, debugfs_kgsl, persist_camera_file, vendor_talkman_perf_prop, camera_data_file:sock_file). Ustal, czego demon i worker EGL faktycznie używają (kod + zapisane AVC), dodaj tylko potrzebne, bez neverallow (te same 11).
3. W9 `deploy.sh:118,122-124`: przed restartem telefonu demon ma etykietę `talkman_arc_exec` nieznaną załadowanej polityce W7 → w enforcing kontrola `running` daje exit 6. Kontrolę `running` i etykiety przenieś na etap po restarcie (osobny krok `--po-restarcie` albo instrukcja), nie zatrzymuj aparatu bez potrzeby.
4. W9 `deploy.sh:104-108`: podmiana polityki (cil, precompiled_sepolicy, file_contexts, rc) nie jest atomowa. Najpierw skopiuj wszystkie pliki jako `.new` i sprawdź sumy na telefonie, potem szybka seria `mv`, na końcu `sync`; przy niepełnym zestawie przywróć całość z kopii przed jakimkolwiek restartem. Dodaj kontrolę `plat_sepolicy_and_mapping.sha256` telefon vs out (pkt 7 recenzji).
5. W10 `talkman_icarosd.c:903`: gałąź `find_hal_lsc` wymaga `q.version==TALKMAN_ARC_VERSION`, więc dla v10 jest nieosiągalna — obiecana alternatywa „LSC z HAL po czasie” nie działa. Popraw warunek (z testem) albo opis w RAPORT/LUKI.

## Drobne
6. W9 `talkman-icarosd.rc:2` restorecon przy /vendor ro nic nie robi; komentarz `file_contexts:276` („seclabel camera”) nieaktualny.
7. W10 kody statusu: check=9 → 19 i no-lsc → 23 kolidują z istniejącymi (19 = błąd ftruncate). Nadaj unikalne.
8. W10 `CameraController2.java:1099-1100`: próbka bez onCaptureStarted (timestamp==0) → zslDiscardNs=0 i późny bufor trafia do zwykłego zdjęcia. Odrzucaj bufory bez dopasowanego timestampu.
9. W10 `LumiaWindowsArc.java:140` EXIF zakłada SENSOR_TIMESTAMP w MONOTONIC; przy domenie UNKNOWN/BOOTTIME data przesunięta o czas uśpienia — sprawdź SENSOR_INFO_TIMESTAMP_SOURCE i przy BOOTTIME użyj elapsedRealtimeNanos.
10. W10 `talkmanZslAppLag()` czyta /proc/meminfo przy każdym wyniku podglądu (tylko zslapp=1) — ogranicz do np. raz na sekundę.
11. Oznaczenia „NIE 1:1 z Windows” w kodzie przy `talkmanZslAppLag` (HAL) i progach 100 ms / 1,5 s / 10 s (APK).
