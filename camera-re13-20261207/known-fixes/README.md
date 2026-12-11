# Lumia 950 · cztery poprawki aparatu ROM 12L v22

Każda łatka odpowiada jednemu problemowi i daje się zastosować samodzielnie. DNG i HDR korzystają z dwóch osobnych helperów. Zmiany aplikacji są przygotowane dla źródeł Aparatu 9658. Wyniki z telefonu uzupełnia Claude po wgraniu wydania.

| Łatka | Wartość dla testowego v22 | Efekt |
|---|---|---|
| `01-dng-worker.patch` | `persist.camera.talkman.arc_dng=1` i `persist.debug.lumia.arc_dng=1` | Instaluje `/vendor/bin/talkman-icaros-dng`. Protokół v5 zapisuje tylny RAW16 jako DNG 1.4 z kalibracją właściciela. |
| `02-arc-exif-flash.patch` | `persist.debug.lumia.arc_exif_flash=1` | Zapis EXIF ARC używa wyniku lampy z tej samej ekspozycji RAW. Wymuszony i automatyczny błysk dają 25 (0x19), potwierdzone AUTO bez błysku daje 24 (0x18). |
| `03-winmodes-streams.patch` | `persist.camera.talkman.winmodes=1`, `persist.camera.talkman.winmodes_stream=1`, `persist.debug.lumia.winmodes_stream=1`, `persist.camera.talkman.winmodes_binned=1` | Oddziela sesję wizjera od sesji zdjęcia na tylnym aparacie. W sesji zdjęcia ARC/DNG nadal otrzymuje pełny RAW. Strumienie w obrębie limitów mogą użyć DCC 11/12 i 1080p30 HQ z DCC 13. Wartość `winmodes_binned=2` ładuje DCC 10 w slocie wideo do próby 1080p60. |
| `04-hdr-shared-render.patch` | `persist.camera.talkman.hdr_pair=1` i istniejące `persist.debug.lumia.hdr_artistic=1` | Jeden worker mapuje silnik i kalibrację, przekazuje trzy RAW tylko raz i żąda dwóch renderów. Przy błędzie lub brakującym obrazie demon odtwarza dotychczasowe dwa przebiegi. |

Przy pustej wartości lub `0` nowe ścieżki A/B są wyłączone. W obrazie testowym i w `after-flash-props.sh` wpisz wartości włączające z tabeli. Zachowaj dla trybów `persist.camera.talkman.longexp=1`, `persist.camera.talkman.windowsgeometry=1` i `persist.camera.talkman.fullraw=1`. Zachowaj też `persist.camera.talkman.sensortemp=1` z v22, ponieważ przy `0` usługa uruchamia archiwalny demon. Do HDR zachowaj też `persist.camera.talkman.arcfast=2` i `persist.camera.talkman.arc_inputs=1` jak w pomiarze v22.

### Integracja

Archiwum `android-19-port/fixes-20261129-orig/v22/android-19` zawiera kopie sprzed zastosowania części stosu v22. Zawarte tam pliki są bazą hunków Androida. Brakujący `windows_arc/Android.mk` pochodzi z drzewa produktu, kod selektora z integracji `modes`, a źródła Aparatu z kopii po flash2 i speed2 w `camera-re11-20261205/speed2/build/app.oitXqM`. `tests/stage-v22.sh` dokładnie wskazuje pliki wejściowe.

W katalogu obejmującym już zintegrowane `android-19/` i `lumia-camera-app/` zastosuj łatki z `-p1`. Zmiany w `talkman_icarosd.c` nakładaj po podmianie demona przez speed2. `04` przechodzi także na wersji z archiwum. Potwierdź wszystkie cztery `--dry-run --fuzz=0` przed zastosowaniem.

```bash
o=camera-re13-20261207/known-fixes
for p in "$o"/*.patch; do
    patch -p1 --dry-run --fuzz=0 --forward --batch < "$p" || break
done
# Po przejściu wszystkich prób
for p in "$o"/*.patch; do
    patch -p1 --fuzz=0 --forward --batch < "$p" || break
done
# Przy 04 skopiuj gotowy helper ARM32 do modułu prebuilt.
install -m755 "$o/arm32/talkman-icaros-hdr-pair" \
    android-19/device/msft/talkman/camera/windows_arc/rom/talkman-icaros-hdr-pair
# To samo można odtworzyć z przypiętych źródeł i już dostępnych prebuiltów.
bash "$o/tests/build-hdr-worker.sh" android-19 /tmp/talkman-icaros-hdr-pair
```

DNG buduje się z C jako moduł `talkman-icaros-dng` w `PRODUCT_PACKAGES`. Kopia w `arm32/` pochodzi z kompilacji kontrolnej. Przy `02` i `03` zbuduj i podpisz Aparat z tych samych źródeł, następnie podmień prebuilt `device/msft/talkman/apps/lumiacamera/AparatLumia.apk` w obrazie. `03` wymaga również przebudowy `camera.msm8992` i `libmmcamera_mot_imx230_longexp`. `04` wymaga podmiany demona i zainstalowania dodatkowego workera.

### Weryfikacja offline

```bash
o=camera-re13-20261207/known-fixes
t=$(mktemp -d /tmp/known-v22.XXXXXX)
bash "$o/tests/check-patches.sh" "$t"
bash "$o/tests/test-native.sh" "$t/snapshot/android-19" "$t/integrated/android-19" "$t/bin"
bash "$o/tests/test-java.sh" "$t/integrated" "$t/java"
camera-parity-20261113/full-plan/hdr-research-20261115/venv/bin/python -B \
    camera-re11-20261205/speed2/tests/replay_hdr.py
```

- `patch --dry-run --fuzz=0` zaliczony oddzielnie dla czterech łatek na archiwum oraz na kopii z HAL3 po integracji i demonem speed2. W obu kopiach zastosowano też komplet łatek.
- Clang skompilował i zlinkował oba helpery i dwa warianty demona jako ELF32 ARM. Adapter trybów skompilował się jako obiekt ARM32. Javac skompilował wszystkie zmienione klasy Aparatu 9658. [Log kompilacji ARM i testów hosta](evidence/native.log) · [Log Javy i EXIF](evidence/java.log)
- LibRaw odczytał DNG 5344×3744 z archiwalnego pakietu RAW i 5344×3008 z dodanym w teście paddingiem wierszy. Stripy miały 40 015 872 i 32 149 504 B, identyczne z wejściem piksel po pikselu. Test odczytał CFA RGGB, wersję, poziomy oraz macierze i neutral. Zły fingerprint NVM i ucięty RAW zwracają błąd bez pliku.
- Replay EXIF odczytał `Flash=16` z prawdziwego JPG v22. W siedmiu przypadkach zapis AndroidX do pliku i do pamięci dał identyczne JPEG i oczekiwany znacznik.
- Test selektora użył prawdziwych bloków DCC. Sprawdził ochronę RAW i dużych strumieni, wybór DCC 10–13, dekodowanie 0x0A08 i FLL 3293 lub 1646. Rejestry CSID DT 0x30 i decode 5 są próbą przeniesienia konwencji z istniejącego przedniego DPCM. Ich działanie z tylnym sensorem i VFE wymaga telefonu.
- Replay speed2 w Unicorn wykazał bajtową zgodność osobnych renderów z jednym przygotowaniem dla dwóch zbiorów wejść CPU. Test hosta sprawdził publikację pary NV12 i odrzucanie złych deskryptorów. Kolor, kolejność wyjść i czas pełnego toru GLES pozostają do sprawdzenia na Adreno. [Wynik Unicorn](evidence/hdr-unicorn.log)

## Próba na telefonie dla Claude

Użyj obrazu v22 z właściwą łatką i Aparatem z odpowiadającymi mu źródłami. Wybierz Camera2, zapis do `DCIM/LumiaCameraTest` i tylny aparat przy 1×. Przed każdą parą zachowaj wartości zmienianych właściwości, wykonaj A z `0`, potem B z wartościami z tabeli. Przy zmianach konfiguracji aplikacji wykonaj jej `force-stop` i otwórz ją ponownie. Przy zmianie właściwości sensora zrestartuj dostawcę aparatu i `qcamerasvr` lub uruchom ponownie telefon. Zachowaj scenę, ekspozycję, proporcje, wersję APK i temperaturę dla obu ramion.

```bash
a=(adb -s "${SERIAL:-<SERIAL>}")
"${a[@]}" root
"${a[@]}" wait-for-device
p=org.lineageos.lumiacamera
"${a[@]}" shell getprop > props-before-known-fixes.txt
"${a[@]}" shell 'ls -l /vendor/bin/talkman-icaros-dng /vendor/bin/talkman-icaros-hdr-pair'
# Przed każdym ramieniem podstaw nazwę A albo B oraz nazwę próby.
"${a[@]}" logcat -b all -v threadtime -T 1 > known-B-dng.log &
logpid=$!
"${a[@]}" shell am force-stop "$p"
"${a[@]}" shell am start -W -n "$p/net.sourceforge.opencamera.MainActivity"
# Po próbie
kill "$logpid"
"${a[@]}" shell dmesg > known-B-dng.dmesg
```

### 1. DNG Windows

1. W A ustaw obie właściwości `arc_dng` na `0`. W B ustaw `persist.camera.talkman.arc_dng=1`, `persist.debug.lumia.arc_dng=1` i sprawdź `persist.camera.talkman.sensortemp=1`. Po zmianie `sensortemp` wykonaj `adb shell stop talkman-icarosd` i `adb shell start talkman-icarosd` lub restart telefonu.
2. W Aparacie wybierz standardowe zdjęcie tylne, 4:3, RAW+JPEG, obróć telefon poziomo, wyłącz HDR i lampę. Zrób po trzy zdjęcia w A i B. Ściągnij nowe pary JPG/DNG odnotowując czas.
3. A zapisuje Android DNG. W B oczekuj `DNG_WRITTEN size=5344x3744 profile=owner raw=RAW16`, `ARC_DNG ... status=0 ... bytes=40016896` i `DNG_APPLIED`. Dawne `status=227` oraz `DNG_FALLBACK` oznaczają nieudaną próbę. Przy `DNG_PROFILE_MISMATCH` zachowaj log i porównaj SHA-256 `/vendor/etc/camera/windows-rear.dcc` i `/data/vendor/camera/windows-owner-parsed-nvm.bin` z identyfikatorami w `talkman_dng_profile.h`.
4. Lokalnie wykonaj `raw-identify -v B.dng`, `unprocessed_raw B.dng` oraz `exiftool -n -DNGVersion -ImageWidth -ImageHeight -CFAPattern2 -BlackLevel -WhiteLevel -ColorMatrix1 -ColorMatrix2 -AsShotNeutral B.dng`. Oczekuj 1.4.0.0, RGGB, 64/1023 oraz macierzy właściciela. Otwórz obraz w edytorze RAW i obejrzyj szarą kartę oraz krawędzie. Protokół v5 przesyła RAW i podstawowe dane ekspozycji, więc ten minimalny zapis przyjmuje orientację 1 oraz neutral z próbki fabrycznej (0,7619 / 1 / 0,5192). Przedni aparat i inne kalibracje korzystają z fallbacku Androida.

### 2. EXIF lampy

1. Ustaw `persist.debug.lumia.flash_trace=1`, `persist.camera.talkman.winflash=1` i `persist.camera.talkman.arcfast=2`. W A ustaw `persist.debug.lumia.arc_exif_flash=0`, w B `=1`. Włącz przetwarzanie Windows ARC, wybierz standardowy JPEG i wyłącz Dynamic Flash na czas kontroli pojedynczej ekspozycji.
2. Zrób zdjęcia w czterech warunkach, po trzy w każdym. Lampa ON w ciemnym pomieszczeniu, AUTO w tym samym ciemnym pomieszczeniu, AUTO przy jasnym świetle, OFF w ciemnym pomieszczeniu. Przy faktach o błysku koreluj `WINFLASH_PRECAPTURE_START`, `LUMIA_FLASH_PRECAPTURE_READY`, `strobe=1` i `LUMIA_FLASH_STILL ... flash=3/4`. Przypisz do pliku `ARC_APPLIED capture=…`. W B `ARC_EXIF_FLASH ... value=25` powinno towarzyszyć błyskowi i `value=24` potwierdzonemu AUTO bez błysku.
3. Uruchom `exiftool -n -Flash -Software -Orientation -ISO zdjęcie.jpg`. Oczekuj 25 przy fizycznym błysku w ON i AUTO, 24 dla jasnego AUTO, 16 dla OFF. Stan 4 fotografii z żądaniem błysku oznacza w Clark ekspozycję częściowo obejmującą błysk. Gdy strobe i wynik HAL się rozjadą, zachowaj całą parę logów do ustalenia, który sygnał się spóźnia.
4. Powtórz B z `arcfast=0` i `arcfast=verify2`. W `verify2` oczekuj `ARC_APP_VERIFY ... same=true`. Dodatkowo włącz Dynamic Flash i sprawdź poprawkę na ujęciu `FNF_APPLIED`, jeśli powstanie para. EXIF FnF pochodzi z klatki z lampą.

### 3. Sesje wizjera, wideo i pełnego RAW

1. W A ustaw oba `winmodes_stream=0` i `winmodes_binned=0`, pozostaw `persist.camera.talkman.winmodes=1`. Zmierz bezczynny wizjer, JPEG+RAW ze standardowego trybu oraz 15 s 1080p30 z próbą klatki JPEG w czasie nagrywania.
2. W B ustaw oba `winmodes_stream=1` i `persist.camera.talkman.winmodes_binned=0`. Powtórz. W bezczynnym wizjerze oczekuj `WINMODES_SESSION role=preview raw=false`, `WINMODES_HAL video=0 jpeg=0 raw_explicit=0 raw_internal=0` i żądania sensora bez maski RAW. Spust ma wywołać `role=still raw=true`, pełne RAW 5344×3744 i zapis DNG, po czym ma wrócić `role=preview`. Dotknij AF przed spustem, sprawdź serię i powrót z uśpienia. W wideo ma być `video=1 ... raw_explicit=0 raw_internal=0`. Klatka JPEG nagrania korzysta z największej pasującej rozdzielczości do 1920×1080, jeżeli istnieje na liście Camera2.
3. W C ustaw `persist.camera.talkman.winmodes_binned=1` i zrestartuj usługi aparatu. Sprawdź `WINMODES_DPCM_INIT video_dcc=13`. W szerokim i 4:3 wizjerze szukaj odpowiednio `WINMODES_DPCM_PICK dcc=11 slot=7` lub `dcc=12 slot=8` dla pasującego rozmiaru. Dla 1080p30 o żądaniu do 2672×1504 oczekuj `dcc=13 slot=9`. Zapisz krótki film i sprawdź `ffprobe -v error -show_streams -show_format film.mp4`, ciągłość ruchu, proporcje, wymiary, ostrość i brak pasów. Ujęcie RAW nadal powinno uruchomić tryb pełny. Duże strumienie, w tym 4K, pozostają przy selekcji Clark.
4. W D ustaw `winmodes_binned=2`, zrestartuj usługi i wybierz 1080p60, jeśli Camera2 i Aparat udostępniają tę konfigurację. Oczekuj `WINMODES_DPCM_INIT video_dcc=10`, a dla rzeczywistego żądania 60 fps `dcc=10 slot=9` z descriptor_fll 1646. Jeśli profil 60 fps jest niedostępny, zachowaj `dumpsys media.camera` oraz listę ustawień aplikacji. Łata nie dodaje profilu kodera ani wpisu HFR do publicznych możliwości Camera2.
5. Zapisz `WINMODES_PICK`, `WINMODES_DPCM_PICK`, `WINMODES_I2C`, logcat i dmesg na starcie oraz na końcu. Jeżeli plik `/sys/module/msm_sensor/parameters/talkman_winmodes_trace` jest dostępny, można włączyć na czas pomiaru, a potem przywrócić poprzednią wartość. Sprawdź 0x0112/0x0113 = 0x0A08 w C/D i 0x0340 = 3293 albo 1646 jako nominalny FLL. Porównaj liczniki CSID, CAMIF i IOMMU z A. Czarny obraz, pasy, blokada lub błędy synchronizacji wymagają zachowania logu i powrotu do B przez `winmodes_binned=0` oraz restart usług.

### 4. HDR Natural i Artistic

1. Najpierw wykonaj porównanie na identycznych archiwalnych RAW z ADB root. Skrypt nie otwiera kamery. Wysyła trzy lokalne pakiety i klienta, robi po trzy przebiegi z `hdr_pair=0` i `1`, zapisuje oba NV12 i przywraca właściwość. Uruchom z katalogu workspace przez `bash "$o/tests/phone-hdr.sh"`. Używa `/data/local/tmp/lumia-known-hdr-<id>` i zapisuje lokalne logi pod `known-fixes/phone/`. Próbę uruchom po schłodzeniu i poza oknem uptime 1900–2340 s, w którym archiwalne timestampy mogłyby dobrać żywą próbkę temperatury.
2. W B oczekuj `HDR_PAIR_OUTPUT index=0 render=natural`, `index=1 render=artistic`, `HDR_PAIR_COMPLETE feeds=3 outputs=2`, `ARC_HDR_PAIR ... status=0 ... fallback=0` i `ARC_ARTISTIC ... shared=1`. Dla 5344×3744 każda połówka ma 30 011 904 B. SHA-256 **osobno dla każdej połówki** mają być identyczne między A i B. Mierz medianę odpowiedzi usługi po odrzuceniu ujęć o innych danych temperaturowych. `fallback=1` oznacza powrót do dwóch przebiegów, nawet gdy JPEG i NAR są poprawne.
3. W UI wybierz wymuszony HDR, lampa OFF, tył 1× i nieruchome jasne okno z ciemnym wnętrzem. Zrób po trzy ujęcia z `hdr_pair=0` i `1`. Oczekuj potwierdzenia trzyklatkowego żądania, `HDR_ARTISTIC`, `HDR_APPLIED` i `RICH_NAR_SAVED`. Porównaj czasy aplikacji i demona osobno. Bazą całego ujęcia jest około 34–38 s. Sprawdź też jedno ujęcie z `persist.debug.lumia.hdr_artistic=0`, które powinno dać jeden Natural bez `ARC_HDR_PAIR`.
4. Jeżeli porównanie NV12 wykryje różnicę lub pomocnik zwróci fallback, przywróć `hdr_pair=0` do codziennego użycia i zachowaj wyniki dla obu ścieżek jako materiał do diagnozy. Przy dwóch prawidłowych i równoważnych obrazach za wynik poprawki uznaj krótszy czas demona i poprawny plik dla obu renderów.

Po próbach przywróć wartości zapisane przed A/B i zachowaj listę plików z odpowiadającymi im markerami czasu. W paczce nie ma wyników z telefonu.
