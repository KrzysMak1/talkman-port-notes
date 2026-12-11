# Wszystkie poprawki aparatu włączone na v19 (3.12.2026, 17:00–17:22)

Telefon: v19 (Aparat 9655). Stan przed zmianą: `properties-before.txt`; po zmianie: `properties-final.txt`.
Powrót: `adb -s <SERIAL> shell sh /data/local/tmp/restore-before.sh`, potem restart `qcamerasvr` i `cameraserver` (kopia skryptu: `restore-before.sh`).

## Włączone (30)
- AF: `windowscaf=1 afhpf=1 afframe=1 afregions=1 afvideocaf=1`, aplikacja `af_wait=1 face3a=1`
- Wyostrzanie i odszumianie Windows w CPP: `winasf=1 winwnr=1`
- Ton i kolor: `wingammaauto=1 winltm=1 winltmalgo=1 winsat=1`, `arc_awbmode=1`
- LSC i wzmocnienie: `winlscgain=1 winfrontgain=1 wingainsplit=1 arc_inputs=1`
- Stabilizacja: `winois=1 ois=1` (obecne jądro odrzuca tryby 4/5/6, most wraca do 1/2/1)
- Lampa i HDR/Rich Capture: `fnf_order=1 hdrsel=1 autohdr_v2=1 llf=1`
- ARC: `arc_window=1 arc_zoom=1 arc_dng=1`; UI: `ui3=1`
- Wideo: `debug.stagefright.talkmanavc=1`. Ta właściwość **nie przetrwa restartu telefonu** (`debug.*`). Po restarcie: `adb -s <SERIAL> shell setprop debug.stagefright.talkmanavc 1`.
- `afposture=shadow`: tylko log, bez korekty (osie i znak akcelerometru to hipoteza; `=1` dopiero po próbie shadow).

## Celowo niewłączone
- `flash_guard`, `winflash` (=0): zdjęcie z lampą auto nie powstawało. HAL nie potwierdza PRECAPTURE (`LUMIA_FLASH_PRECAPTURE_UNCONFIRMED` → `abortLumiaPrecapture`), a AE przełączał trasę co klatkę (`ORIGINAL_AEC_ROUTE reason=4` ×375–753). Seria `smoke` i `smoke-winflash0`: FAIL; seria `smoke-noguard`: zdjęcie jest.
- `hdr_artistic` (=0): drugi przebieg artystyczny wydłuża HDR do 33–37 s (`ARC_ARTISTIC elapsed_ms=17445/19849`).
- `detail`, `sharpeniso`: alternatywne próby wyostrzania, wykluczają się z `winasf`.
- PDAF (`pdaf`, `pdafprobe`, `pdafbottom`, `pdafmotor`, `persist.camera.pdaf.enable`): potrzebny osobny obraz `TALKMAN_PDAF_SENSOR_LAB`; w zwykłym v19 sensor nie wysyła fazy.
- `cppreproc` (zawiesza każdy JPEG HAL3), diagnostyka i zrzuty (`*diag`, `*cap`, `arcdump`, `aecprobe`).
- Tylko w v20 (nie ma ich na telefonie): `sensortemp`, `wineis`, `winfrontface`.

## Wynik serii kontrolnej (`smoke-final/`)
Wszystkie 8 ujęć zapisanych: tył JPEG, JPEG+DNG, 16:9, HDR, lampa wył., lampa auto, przód, film 1080p. Każde ostrzeżenie (WARN) to `ARC_FALLBACK no same-frame RAW`, obecne też w v15/v16/v19 bez poprawek. DNG bez ISO/czasu w EXIF tak samo jak w v19.
Film: AVC **Main**, B-frames, 17,4 Mb/s (v19 bez poprawki: Baseline, 16,7 Mb/s). Poziom 5.2 (Windows: 4.0).
Błędy CAMIF `0xa28` przy przednim aparacie i wideo występowały już 18.11.
**Brak dowodu optycznego**: seria sprawdza tylko, czy zdjęcia powstają, a nie czy są lepsze. A/B ze scenami: `camera-re7-20261203/abkit/ab_kit.py`.
