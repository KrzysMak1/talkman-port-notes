Task: NAPRAWA POZOSTAŁYCH ZNANYCH PROBLEMÓW APARATU v22 (bez PDAF — ten jest w v24). Output: <out>. Baza łatek: drzewo v22 (android-19-port/fixes-20261129-orig/v22/android-19). Każdy problem OSOBNA łatka. Praca offline; weryfikację na telefonie robi Claude.

Kontekst/pomiary: rom-current-20261124/ROM-12L-v22/README.md (sekcja "Problemy znalezione w v22"), camera-12l-20261129/measure-v22/RAPORT.md, plan camera-parity-20261113/full-plan/PLAN-PELNY-APARAT-20261205.md. Źródła aparatu: android-19-port/fixes-20261129-orig/v22/android-19/device/msft/talkman/camera/ (windows_arc/talkman_icarosd.c orkiestruje helpery /vendor/bin/talkman-icaros-{arc,hdr,dng,fnf,llf,analyzer}; QCamera2/HAL3/talkman_dng_profile.h; windows_arc/Android.mk; device/msft/talkman/device.mk instaluje binarki).

PROBLEM 1 — DNG Windows nie spakowany (priorytet):
- `persist.camera.talkman.arc_dng=1` woła `/vendor/bin/talkman-icaros-dng` (DNG_EXE w talkman_icarosd.c), ale ta binarka NIE JEST budowana (brak źródła talkman_icaros_dng.c, brak wpisu w Android.mk, nie ma jej w vendor/bin — są arc/hdr/fnf/analyzer/gpu/stock). Efekt: status 227, DNG_FALLBACK (zapis starą drogą).
- Napraw: utwórz helper `talkman-icaros-dng` (source w windows_arc/, wpis w Android.mk, instalacja w device.mk), który zapisuje poprawny plik DNG z RAW używając profilu z QCamera2/HAL3/talkman_dng_profile.h (DNG 1.4, tagi CFA/ColorMatrix/AsShotNeutral jak w profilu). Minimalnie: ma produkować walidowalny DNG tak, żeby arc_dng=1 nie spadał do fallbacku.

PROBLEM 2 — EXIF Flash=16 przy lampie ON:
- Zdjęcia z lampą w ścieżce ARC mają EXIF Flash=16 ("flash nie błysnął"), mimo że strobe=1 (lampa błysnęła). Patrz measure-v22 (lampa ON z przedbłyskiem, EXIF źle Flash=16).
- Napraw: w ścieżce zapisu EXIF ARC ustaw bajt Flash zgodnie z faktycznym strobe (błysk → 0x19 = flash fired, auto+fired odpowiednio), żeby EXIF zgadzał się ze stanem lampy.

PROBLEM 3 — tryby Windows zablokowane pełnym RAW:
- Przy zdjęciu sesja zawsze żąda pełnego RAW 5344×3744, więc WINMODES_PICK wybiera tryb 0; tryby binned/DPCM nie są używane (plan pkt 2.1: binned DPCM DCC 11/12, 1080p30 HQ DCC 13, 1080p60 DCC 10).
- Napraw konfigurację strumieni (QCamera2/HAL3), żeby podgląd/wideo mogły używać trybów binned zamiast wymuszać pełny RAW; zdjęcie RAW zostaje dostępne gdy realnie żądane. Zachowaj zgodność, za przełącznikiem do A/B.

PROBLEM 4 — wspólny render HDR (Natural+Artistic):
- HDR 35 s, drugie przejście speed nie zmieniło renderu HDR. Cel: wspólny render HDR Natural+Artistic (jeden przebieg dla obu wariantów), speed2 ma dowód w Unicorn. Zredukuj czas/podwójną pracę renderu HDR w talkman-icaros-hdr/icarosd.

Dla KAŻDEGO problemu: osobna łatka na drzewo v22, testy offline jakie się da (walidacja DNG, parsowanie EXIF, test wyboru trybu/HDR na danych), kompilacja helperów ARM, patch --dry-run. README po polsku z DOKŁADNĄ procedurą testu na telefonie dla Claude (jakie propy, co w logach/EXIF/pliku ma się zmienić) i oczekiwanym efektem. Wszystko za przełącznikami, domyślnie bezpiecznie. Nie ruszać IMEI/modemu. Tylko aparat.
