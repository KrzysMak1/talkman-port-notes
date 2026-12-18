# Przechwyt tylnego stilla ARC do porównania z Windows

Procedura na późniejszą sesję telefonu. W etapie E1 wykonano wyłącznie testy offline. Przed próbą użyć modułów i polityki z raportu. APK bazowy jest wystarczający do próby siatki LSC. Wersja z łatką E1 jest potrzebna do testu EXIF i do przełączenia świeżego stilla, gdy AUTO potwierdzi, że lampa jest zbędna.

## Ustawienie sceny

- Tylny aparat, pełne zdjęcie 4:3, 1×, EV 0, timer 0, statyw. Wyłączyć Living Images i tryby wieloklatkowe (Rich Capture, HDR, LLF). Pierwsza seria z lampą OFF. Użyć kalendarza na zielonej ścianie (R00) oraz scen A, B i C opisanych w [SCENA-TESTOWA.md](../../../SCENA-TESTOWA.md).
- W każdej scenie zachować tę samą odległość, kadr, światło i ustawienia JPEG. Wykonać co najmniej trzy zdjęcia w wariancie. Przy pomiarze naroży użyć płaskiej, jednolitej matowej powierzchni. Przy ocenie AWB i krzywej użyć neutralnych pól o kilku jasności.
- Dla odniesienia Windows zrobić JPEG+DNG w tej samej scenie bez lampy. Zachować oryginalne JPEG, DNG i makernote, także jeśli ekspozycja różni się od Androida. Odczytać oba EXIF. Do oceny przetwarzania użyć osobnej serii z możliwie bliską fizyczną ekspozycją i sygnałem RAW.

## Warianty

Nazwy w tabeli mają prefiks `persist.vendor.camera.talkman.re16.`. Po zmianie zestawu zamknąć aplikację, uruchomić ponownie usługę ARC i otworzyć aplikację. Przy próbie `arcstill` właściwość `persist.camera.talkman.windowsae` ma wartość `2`. Podczas całej próby usługa `persist.camera.talkman.windowsarc=1` ma używać Analyzera (brak `arcpipe=default`).

| Cel | A | B | Sprawdzenie |
|---|---|---|---|
| Siatka HAL, najlepiej na bazowym APK | `archallsc=0` | `archallsc=1` | `arclsc=0`, `arcwin3a=0`, `arcstill=0`, to samo `arcgain`. Log `RE16_ARC_HAL_LSC … sent=1`, następnie `grid=matched` i `RE16_ARC_LSC`. |
| Ekspozycja | `arcstill=0` | `arcstill=1` | OFF w scenach A i B, następnie AUTO osobno przy CONVERGED i FLASH_REQUIRED. Log `RE16_REAR_STILL_SOLVER` i `RE16_REAR_STILL_REQUEST`. Porównać polecenie z CaptureResult, RAW i EXIF. |
| AWB/CCM i ton | `arcwin3a=0` | `arcwin3a=1` | `archallsc=1`, `arcgain=1` w obu wariantach, stałe EV i ekspozycja. Log `RE16_ARC_WIN_3A`. Zebrać scenę A i C. |
| EXIF | Bazowy APK | APK z łatką E1 | Porównać JPEG z metadanymi RAW tego samego renderu. Wartości referencyjne Androida są w skali ISO Camera2. |

## Zrzut jednego zdjęcia

Przykład dla userdebug z działającym `adb root`. Stosować po instalacji modułów, w osobnej próbie diagnostycznej poza pomiarem czasu zdjęcia.

```sh
adb root
adb wait-for-device
adb shell setprop persist.camera.talkman.arcdump 1
adb shell setprop persist.vendor.camera.talkman.re16.arcdiag 1
adb shell setprop ctl.restart talkman-icarosd
adb shell getprop init.svc.talkman-icarosd
```

W osobnym terminalu rozpocząć zbieranie świeżych logów. Dla każdej pojedynczej migawki ustawić nowy katalog, przed naciśnięciem usunąć tylko poprzednie pliki diagnostyczne i zapisać podgląd.

```sh
sample=e1-A-hal-lsc-on-01
mkdir -p "$sample"
adb shell rm -f /data/vendor/camera/arc-dump-rear.packet \
  /data/vendor/camera/arc-dump-rear-metadata.kurre \
  /data/vendor/camera/arc-dump-rear-lsc.f32
adb shell getprop | rg 'camera\.talkman|persist\.debug\.lumia' > "$sample/props.txt"
adb exec-out screencap -p > "$sample/preview.png"
adb logcat -v threadtime -T 1 > "$sample/logcat.txt"
```

Zrobić jedno zdjęcie. Poczekać na zapis pliku i `RE16_ARC_META … status=0`, zakończyć zbieranie logów i zgrać pliki. Jako nazwę JPEG podać rzeczywistą ścieżkę nowego pliku wybraną po zdjęciu, np. z DCIM/Camera.

```sh
adb pull /data/vendor/camera/arc-dump-rear.packet "$sample/"
adb pull /data/vendor/camera/arc-dump-rear-metadata.kurre "$sample/output-metadata.kurre"
# Tylko gdy worker otrzymał LSC w tej próbie.
adb pull /data/vendor/camera/arc-dump-rear-lsc.f32 "$sample/"
adb pull '<ścieżka nowego JPEG na telefonie>' "$sample/final.jpg"
exiftool -G1 -a -s -ExposureTime -ShutterSpeedValue -ISO -ExposureCompensation \
  "$sample/final.jpg" > "$sample/exif.txt"
```

Pakiet to 56-bajtowy nagłówek i pełny RAW16 LE 5344×3744 z kodami 10-bitowymi. Do szybkiego odczytu nagłówka i sprawdzenia pary:

```sh
python3 - "$sample/arc-dump-rear.packet" <<'PY'
import os
import struct
import sys
with open(sys.argv[1], "rb") as packet:
    magic, version, w, h, stride, depth, bayer, et_us, packed, size, ts, ag, dg = struct.unpack(
        "<10IQ2I", packet.read(56))
    assert magic == 0x5741524c and version == 2 and size == stride * h
    assert os.fstat(packet.fileno()).st_size == 56 + size
preset = packed >> 24 == 0xe5 and (packed >> 12 & 15) >= 2
iso = packed & (0xfff if preset else 0xffff)
print(f"{w}x{h} stride={stride} depth={depth} Bayer={bayer}",
      f"raw_ns={ts} et_us={et_us} iso_camera2={iso} AG_Q8={ag} DG_Q8={dg}")
PY
rg 'RE16_ARC_META|RE16_ARC_HAL_LSC|RE16_ARC_LSC|RE16_ARC_WIN_3A|RE16_REAR_STILL|ARC_RAW_|ARC_APPLIED|ARC_GAIN' \
   "$sample/logcat.txt"
```

`raw_ns` musi się zgadzać z `RE16_ARC_META` i w wariancie siatki z `RE16_ARC_HAL_LSC`. Dopasowanie w bazowym APK dotyczy znacznika z wyniku w pakiecie. Łatka dodatkowo sprawdza jego zgodność ze znacznikiem Image. Przy `grid=missing` albo braku logu workera zachować próbkę i oznaczyć brak siatki. Surowe `f32` to 884 wartości LE przeplatane R/Gb/Gr/B (GBRG); worker zgłasza użycie dopiero po ich walidacji. Jeżeli jest tylko log wyboru AEC, porównać go z rzeczywistym `ARC_RAW_SIGNAL` i skutkiem w RAW. Samo ustawienie czasu w żądaniu nie dowodzi jego użycia przez sensor.

Po ostatnim zdjęciu wyłączyć zrzuty i przywrócić propy zmienione na potrzeby serii.

```sh
adb shell setprop persist.camera.talkman.arcdump 0
adb shell setprop persist.vendor.camera.talkman.re16.arcdiag 0
```

## Porównanie offline

- Dla portu zdekodować `output-metadata.kurre` przez istniejący `camera-parity-20261113/full-plan/hdr-framework/inspect_output_metadata.py` na kopii katalogu. Jego wejście zakłada plik `verification.json` z polem `actual_RAW: true` dla fizycznej klatki. Zestawić AEC, AWB (gainy, CCT), CCM, Gamma, LSC i Statistics. `UseAdaptiveRIControl` może być dostępne tylko w pełnym makernote, więc brak pola w Kurre nie oznacza wartości false.
- Dla Windows zachować źródłowy makernote. Porównać poziom główny ARC, zwłaszcza `003_Run3AAndLSCA`/ `004_Run3AAndLSCA`, `LinAwbGainsDgLsc.Gamma` i `YuvContrastEnhance`. Zagnieżdżone `DNG/MakerNote::` opisuje inny punkt toru. Przykład odczytu i źródła w [raporcie poprzedniej rundy](../../scene-fixes/RAPORT.md).
- Porównać najpierw średni RAW po odjęciu pedestału oraz czas i gain. Następnie dla tego samego wycinka obliczyć JPEG luma, cztery stosunki naroży do środka, B/G i R/G białej/szarej powierzchni oraz poziomy pól w scenie C. Kroki izolujące wynik ISP od decyzji Analyzera to próba z tą samą ekspozycją i siatką, a docelowo ponowny render tego samego pakietu RAW przez workera.
