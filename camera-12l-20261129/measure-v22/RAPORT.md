# Pomiary v22 bez udziału właściciela (6.12.2026)

Narzędzie: `android-19-port/v22-integracja/measure_v22.py`. To seria smoke z `android_ab_series` plus zdjęcie z lampą ON, z logcat, dmesg i śledzeniem w jądrze w każdym przebiegu. Scena była zwykła i jasna, bez statywu. Zdjęcia zapisywano tylko w `DCIM/LumiaCameraTest`. Po pomiarach telefon wrócił do ustawień v22: właściwości są identyczne z `properties-after-flash.txt`, a wszystkie parametry śledzenia i `cfg22` mają wartość N.

| Przebieg | Konfiguracja | Zapisane | Uwagi |
|---|---|---|---|
| A | `pdafall=0` (baza) | 9/9 | |
| B (`smoke-v22-trace`) | `pdafall=1`, cfg 0x23 | 8/8 | bez ujęcia z lampą ON |
| C | `pdafall=1`, `cfg22=Y` (cfg 0x22 jak w Windows) | 9/9 | |
| D | `arcfast=verify2` (obie ścieżki aplikacji) | 7/9 | HDR i lampa ON bez pliku; tryb diagnostyczny przetwarza dwa razy |
| E | `arcfast=trace` (stara ścieżka z pomiarem) | 8/9 | HDR bez pliku |

## PDAF
- **A (pdafall=0):** `reg3123=0` w 5 z 6 programowań; tylko tryb wideo ma 1. RDI z PDAF: 18 klatek.
- **B i C (pdafall=1):** `PDAF2_I2C reg3121=1 reg3123=1 rc=0` we wszystkich programowaniach. RDI CID1 (DT 0x36) kończy **232–242 klatki** o wymiarach 5344×2.
- **cfg 0x22 i 0x23:** brak różnic w błędach. ECC i CRC wynoszą 0 we wszystkich przebiegach, IOMMU 0, a CAMIF 0xa28 to 8–9, tak jak w v21. **pdafall jest bezpieczny w każdym trybie.**
- Aplikacja i AF nadal widzą `PDAF_DIVERT used=0`, bo IFACE nie wypełnia `bytesused`. Dane fazy fizycznie trafiają do bufora RDI (zrzuty `PDAF2_RDI` w logcat). **Do napisania zostaje odczyt z RDI z pominięciem `bytesused` oraz dekodowanie, które pdaf2 już przygotował.**

## Lampa
- **Lampa ON (A, C, E): zdjęcie zapisuje się, a sekwencja przebiega jak w Windows:**
  1. `WINFLASH_PRECAPTURE_START`;
  2. AIS przedbłysk (`preflash=1`);
  3. `LUMIA_FLASH_PRECAPTURE_READY` po około 0,9 s (w v21 timeout po 10 s);
  4. `strobe=1`;
  5. `LUMIA_FLASH_STILL flash=4`.
- Zdjęcie ma ISO 200–250 zamiast 640, co wskazuje na rzeczywisty błysk.
- **Błąd:** EXIF zapisuje `Flash=16` (nie błysnęła), mimo że still miał stan lampy 4 i `strobe=1`. Znacznik EXIF lampy jest zły w ścieżce ARC.
- Lampa auto przy jasnej scenie zapisuje zdjęcie bez błysku, co jest poprawne.

## Szybkość (Aparat 9658, czas aplikacji `ARC_APPLIED`)
| Tryb | ARC tylne, ms | HDR, ms |
|---|---|---|
| `arcfast=2` (A, B, C) | 4637–6442, mediana około 5450 | 33947 / 36017 / 38093 |
| `trace`: stara ścieżka z pomiarem (E) | 6232–8533 | brak pliku |
| `verify2` (D) | 6518–8031 (obie ścieżki) | brak pliku |
| v21 (smoke-v21) | 6356–6604 | 35150 |

- `verify2`: **5/5 ujęć ARC dało JPEG identyczny co do bajtu** (`ARC_APP_VERIFY same=true`). Szybsza ścieżka nie zmienia obrazu.
- HDR zostaje na poziomie około 34–38 s, bo wspólny render Natural i Artistic nie jest jeszcze w wydaniu.
- W D i E HDR nie zdążył zapisać pliku w czasie serii. Te tryby diagnostyczne wykonują dodatkową pracę.

## Pozostałe
- **Temperatura:** 9–13 próbek na przebieg, wszystkie z IMX230 (v21: 1/6).
- **Tryby:** `WINMODES_ID sensor=mot_imx230 dcc=0AEACA05` (DCC dobrany według modułu). `WINMODES_PICK` wybiera tryb 0, bo sesja żąda pełnego RAW.
- **CPP TNR:** `tnr=0` w każdej klatce.
- **sRGB:** `WIN_SRGB_IOCTL_INCOMPLETE` = 0 we wszystkich przebiegach; diagnostyka kompletna.
- Brak awarii (FATAL, Fatal signal) we wszystkich przebiegach.

## Czego nie dało się zmierzyć bez właściciela
- ColorChecker i szara karta (kolor tyłu i przodu, sRGB, kontrast).
- Twarz (przód).
- Ciemna scena z lampą auto.
- Zasłonięty obiektyw (czerń, BPC, gorące piksele).
- Statyw, ostrość z bliska i z daleka (PDAF optycznie).
- Ruch (EIS).

## Wnioski do pracy nad kodem
1. Odczyt danych PDAF z RDI mimo `bytesused=0`; dane i zrzuty są w B i C.
2. Znacznik EXIF Flash w ścieżce ARC przy lampie ON.
3. Brakujący `/vendor/bin/talkman-icaros-dng` dla `arc_dng=1` (fallback działa).
4. Tryby Windows przy żądaniu RAW: konfiguracja strumieni.
5. Wspólny render HDR Natural i Artistic (speed2 przygotował dowód w Unicorn).
