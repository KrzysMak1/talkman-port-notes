# Uwagi z recenzji W11 (Opus, 21.12.2026) — popraw w W12 przy okazji (paczka W12 i tak bazuje na W11)

Łańcuch W9+W10+W11 oceniony jako nadający się do wgrania (permissive). Poniższe wchodzą do paczki W12 (pliki zmieniane też przez W12 buduj raz, na wspólnej bazie).

1. SELinux `talkman_arc` (sepolicy/lumia_camera_app.te:28-47): brak reguł dla memfd tworzonych przez HAL w cameraserver (`talkman-arc-raw`, `-nv12`, `-scale`, talkman_arc_hal.cpp:177,1056,1062) — dodaj minimalnie `cameraserver_tmpfs` (lub właściwy typ, ustal z kodu) {read write map getattr} dla talkman_arc; bez rozszerzania innych domen; neverallow te same 11.
2. Brak wpisu file_contexts dla `/data/vendor/camera/windows-arc.sock` → `restorecon -R` zmieni typ na vendor_camera_data_file. Dodaj wpis `talkman_arc_socket`.
3. W11 `deploy/deploy.sh:134-156` nietransakcyjny: zrób jak W9 (kopie `.new` ze sprawdzonymi sumami, jedna powłoka, cofnięcie po błędzie) oraz na starcie sprawdź, że W9 jest po restarcie (`--po-restarcie` zakończone, etykieta demona `talkman_arc_exec`); przy braku — kod błędu bez zmian na telefonie. Dotyczy też paczki W12.
4. ZSL (zslapp=1) CameraController2.java:1242-1250,1366,1526: (a) zgubiony bufor przy wyniku na czele `capture_results` blokuje kolejne RAW jako `unmatched-raw` — usuwaj osierocony wynik po timeout; (b) `zslNext` zostaje na Long.MAX_VALUE po utraconej próbce do końca sesji, a FnF odrzuca klatkę z `lumia_fnf_ts==-1` — przywróć próbkowanie/obsłuż bufor przed onCaptureStarted. Testy kontrolera z atrapami.
5. Oznaczenie „NIE 1:1 z Windows” przy progu 10 s w `zslPress` (~1137).
