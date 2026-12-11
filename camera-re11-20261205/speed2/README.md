# Lumia 950 · drugi pomiar szybkości ARC i HDR (ROM v22)

W v22 ustawić **`persist.camera.talkman.arcfast=2`**. Aparat 9658 ogranicza konwersję UV do okna JPEG, dzieli ją między dwa wątki dla większych okien i zapisuje EXIF w pamięci. Demon zachowuje oczekiwanie zdarzeniowe z pierwszej iteracji oraz stosuje jedną decyzję temperaturową do obu renderów HDR. Domyślna wartość w kodzie to `0`. Zysk całego zdjęcia na MSM8992 pozostaje do pomiaru.

**Główny koszt HDR wciąż wymaga próby na Adreno.** Unicorn potwierdził zgodność bajtową dwóch renderów z jednego przygotowania kernela CPU. Osobny kompilat diagnostyczny sprawdza dwa wyjścia i fork po wczytaniu kalibracji na pełnym torze v22. Produkt nadal używa osobnych procesów Natural i Artistic. Nie przyjęto tolerancji dla JPEG ani NV12. Zgodność całego toru telefonu jest warunkiem zmiany tego toru.

## Ustalenia

| Status | Ustalenie i dowód |
|---|---|
| [OWN-PROVEN] | `camera-12l-20261129/smoke-v21/logcat.txt:4283,4388` pokazuje 5 099 ms Analyzer i dalsze 1 103 ms od odpowiedzi do `ARC_APPLIED`. W drugim ujęciu `:29097,29207` to 5 215 i 1 217 ms. `:23794,23796,24343–24344` pokazują 28 963 ms dwóch workerów, w tym 14 751 ms Artistic, oraz 5 990 ms od odpowiedzi do `HDR_APPLIED`. `ImageSaver` tworzy NAR po tym markerze. W `:24444` zapis archiwum kończy się 720 ms po `HDR_APPLIED`. W `all-fixes-v19-20261203/{logcat-winflash0.txt:27912–27913,logcat-noguard.txt:29362–29363}` oba przebiegi trwały 32 818 / 37 391 ms. |
| [OWN-PROVEN] | V21 dwukrotnie uruchamia pełny proces HDR z tymi samymi trzema RAW. `test_hdr_framework.c` mapuje PE i CRT, odczytuje DCC/NVM/FE9D, inicjalizuje silnik/EGL, a potem wykonuje Begin i trzy FeedImage. Ten sam bracket w `smoke-v21/logcat.txt:21140,22443` miał dwa niezależne wybory T20. `:28604` dowodzi próbki 41°C w innym ujęciu, użytej wyłącznie jako dowód działania istniejącego toru. |
| [OWN-PROVEN] | W aplikacji `inJustDecodeBounds` sprawdza rozmiar JPEG **przed** wywołaniem demona. Sama kontrola rozmiaru nie wchodzi do ogona 1,1/6,0 s. Po odpowiedzi są `pread`, zamiana UV, `YuvImage` oraz EXIF. `jpegFor` w v21 już zwraca pierwszy JPEG przy równych wymiarach. Przy różnych wymiarach JPEG→Bitmap→skalowanie→JPEG zmienia próbki względem bezpośredniego skalowania YUV. Wariant 2 zachowuje aktualny algorytm i mierzy te etapy osobno. |
| [OWN-PROVEN] | `frameworks/base/libs/hwui/jni/YuvToJpegEncoder.cpp`, `deinterleave`, czyta tylko chromę par z podanego okna. Oba warianty przekazują te same współrzędne, krok, luma i próbki VU. Analogicznie zachowana jest jakość JPEG 95 i konfiguracja `JDCT_IFAST`. `configs/media_codecs.xml` v21 nie rejestruje publicznego kodera `image/jpeg`. QCamera ma osobne sprzętowe API `mm_jpeg`/OMX, czego dowodzą `stack/mm-jpeg-interface/src/mm_jpeg.c` i biblioteki vendor `libjpegehw.so`, `libqomx_jpegenc.so`. Równoważność quantyzacji, cropu, DCT, koloru i bitstreamu tego API z koderem aplikacji pozostaje niezmierzona. |
| [OWN-PROVEN] | Własny Icaros.dll ma SHA-256 `d30b51a1827f9af6a68de03073d660fb11b75d1be0dac06966818e07afeb4a44`. Oryginalny `Process` wywołuje prepare w `0x1016149c → 0x101a6df0`, odczytuje `FrameCount` w `0x101614b2`, `Frame[i].Name/Config` w `0x101614e4/0x10161538`, a w pętli renderuje przez `0x10161636 → 0x101a6c68`. Replay wykonuje podległe funkcje CPU `0x101a6f0c/0x101a716c` z oryginalnym CRT. |
| [OWN-PROVEN] | Własne rozpakowane FE9D tyłu ma `Natural (ToneMapLength=0, Brightness=-9)` przy offsetach `0x31b, 0x304` oraz `Artistic (45,0)` przy `0x2ac, 0x295`. Są to pola typu int32 tego konkretnego profilu, użyte jedynie w replay. `hdr-framework/fe9d-extraction.json` wiąże FE9D z własnym `0AEACA05.dcc` przy offsecie 169618. Skompresowany `original-rear-fe9d-kurre.bin` jest bajtowo zgodny z `out/target/product/talkman/vendor/etc/camera/windows-factory-rear.bin` (SHA-256 `c536be9c357a0286d1daee65e5c2550db89467d264712617d43f22874a7f95cd`). |
| [INFERRED] | Przebieg na tym samym PE może współdzielić przygotowanie obrazu, lecz pętla renderów CPU nie dowodzi, że reszta produkcyjnego toru GLES wystawi oba deskryptory ani że drugi obraz będzie identyczny. Fork po imporcie FE9D jest testowany przed inicjalizacją silnika i EGL. Fork po utworzeniu wątków lub kontekstu GPU wymagałby innej granicy. Koszt importów, inicjalizacji i renderów rozstrzygną pomiary `ARC_BENCH` na telefonie. |
| [EXTERNAL-ONLY] | Arco `ParallelJpeg.kt` w lokalnej kopii giannoccarol potwierdza jedynie pomysł równoległego kodowania pasków. Brak dowodu, że jego wynik odpowiada całemu JPEG w v21. Materiały ET-dev-ops i LumiaFaceID dają kontekst dla Icaros, bez pomiarów tych ścieżek. W patchach nie ma kodu ani danych społecznościowych. |

Smoke v21 i regresja `android-19-port/regress-results/v21-20261204/result.md` potwierdzają działanie ARC i obecność dwóch kamer z Aparatem 9656. Smoke zawiera też nieudane ujęcie AUTO z lampą. Dla FnF bazą czasu jest potwierdzone starsze ujęcie z `camera-12l-20261129/flash-exp/logcat.txt:22273,22431` (10 648 ms demon, 12 004 ms aplikacja). W v22 należy najpierw sprawdzić, czy flash2 utworzył parę.

## Zmiany i integracja

| Patch / wartość | Działanie |
|---|---|
| `01-aparat-9658-arcfast2.patch` | `2` włącza konwersję chromy okna i zapis EXIF w pamięci. Przy błędzie serializacji powrót do zapisu plikowego. `trace` mierzy stary tor. `verify2` przetwarza **ten sam** wynik demona obiema ścieżkami i zapisuje JPEG wariantu bazowego, jeżeli porównanie wykryje różnicę. `0` i `1` używają bazowego przygotowania JPEG. |
| `02-arcfast2-daemon-replaces-speed-01.patch` | Samowystarczalny patch dla demona v21, zawiera pierwszy pass `arcfast=1`. Przy `2` pierwsze dziecko HDR zapisuje ustalone wejście temperaturowe w mapowaniu dzielonym z drugim dzieckiem tego żądania. Dla temp2 zachowuje cały wektor, łącznie z brakującymi klatkami (`-128`), lub T20 oraz wybór workera. Jedno mapowanie powstaje na żądanie z Artistic i jest zwalniane przed kolejnym. Gdy nie da się go utworzyć lub zapisać dokładnej wartości, log `ARC_HDR_TEMP_FALLBACK` i wybór per worker jak wcześniej. |
| `03-worker-replay-diagnostic.patch` | Nagłówek kompilatu testowego, poza modułem Android.mk. `tests/prepare_worker.py` używa go na kopii harnessu temp2. `TALKMAN_HDR_CONFIG=Both` zleca dwa rendery w jednej sesji, a `TALKMAN_ARC_BENCH_PREWARM=1` uruchamia dwie świeże sesje z procesu po mapowaniu i wczytaniu kalibracji. Parametry temperatury ustala jedno środowisko replay. |

Wbudowany JPEG pozostaje weryfikowalny z tą samą implementacją Androida. Koder Qualcomm ani bezpośrednie skalowanie YUV nie weszły do wydania, ponieważ brakuje porównania ich obrazów na telefonie. Odczyt bounds pozostał źródłem rozmiaru zakodowanej klatki, również przy obrocie. In-memory EXIF używa tego samego prywatnego serializatora co `saveAttributes()` w przypiętej bibliotece AndroidX 1.4.2 (zob. `evidence/exif-1.4.2.javap`). Zmiana wersji biblioteki lub minifikacji wymaga powtórzenia replay. W razie niemożności wywołania metody zostaje stary zapis oraz `ARC_APP_EXIF_FALLBACK`. Dostęp aplikacji do właściwości sprawdzić przez `ARC_APP_STAGE` po ustawieniu 2. Baza v21 pracowała z SELinux permissive według raportu regresji.

Patche przeszły `patch -p1 --dry-run --fuzz=0` na aktualnym v21. W v22 z flash2 należy zastosować najpierw aktualizację 9657 i użyć hunku manifestu 9657/.41→9658/.42 (dokładne przekształcenie w `tests/java_offline.sh`). Reszta hunków przechodzi bez zmian. Z temp2 stosować temp2 i **pierwszy** patch szybkości, a potem zmiany poziomu 2 z `tests/prepare_daemon.py` oraz nagłówek `talkman_arc_hdr_temperature.h`. `tests/native.sh` odtwarza tę kolejność offline, kompiluje ją i zapisuje gotowy `build/talkman_icarosd-v22-temp2.c` oraz `build/talkman_arc_wait-v22-temp2.h`. Te dwa pliki i nowy nagłówek są gotową nakładką na demona z temp2. Nie nakładać ponownie pełnego patcha 02 na takie źródło.

Spis ścieżek (`evidence/patch-overlap.txt`) w patchach oczekujących detail2, eiswarp, toneidx, colour3, gainstats, pdaf2, flash2, toneidx2, pdafall, frontcol, modes, hill, blacklevel i hill2 wykazał wyłącznie wspólny manifest aplikacji z flash2. Z temp2 wspólny jest daemon w 01. Temp2 02/03 pozostają według decyzji właściciela, sampler jądra ma pozostać `0`. Brak zmian jądra, DT, selekcji modułu, lampy lub kalibracji. Test korzysta z istniejących ścieżek i własnych danych telefonu, więc wynik RM-1104 nie rozstrzyga wydajności RM-1105 i RM-1118. Przy produkcyjnej parze obie gałęzie mają otrzymać identyczne dane kalibracji i temperatury danego telefonu.

## Replay i pomiar offline

Z katalogu workspace:

```bash
o=camera-re11-20261205/speed2
bash "$o/tests/java_offline.sh" >"$o/evidence/java.log" 2>&1
bash "$o/tests/replay_app.sh" >"$o/evidence/app-replay.log" 2>&1
bash "$o/tests/native.sh" >"$o/evidence/native.log" 2>&1
bash "$o/tests/build_worker.sh" >"$o/evidence/worker-build.log" 2>&1
camera-parity-20261113/full-plan/hdr-research-20261115/venv/bin/python -B \
  "$o/tests/replay_hdr.py" >"$o/evidence/hdr-host.jsonl"
for p in "$o"/patches/*.patch; do patch -p1 --dry-run --fuzz=0 <"$p" || break; done
```

- **Aparat z flash2.** Javac i 163 testy istniejącego zestawu przeszły. Skrypt testowy dodatkowo wykonał testy wyboru ostrości. Host porównał próbki luma/VU czytane przez koder dla czterech okien (pełne 4:3, 16:9, crop 2×, przednia kamera). 24/24 porównań zgodnych. Porównanie całego JPEG po EXIF z prawdziwym JAR AndroidX na sześciu JPG v21 i czterech obrotach dało 24/24 identyczne wyniki. Mediany hosta wyniosły 3,13→0,80 ms dla zamiany UV oraz 14,70→1,27 ms dla EXIF (dodatkowo 0,10 ms odczytu EXIF źródła, współdzielonego dla pary). To czasy OpenJDK x86 z lokalnym cache dysku. Androidową kompresję i skalowanie mierzą markery aplikacji na telefonie.
- **Unicorn, CPU HDR.** Kontrola odtworzyła istniejący wzorzec z parametrami 20/−10. Dla parametrów z FE9D samodzielny Natural i samodzielny Artistic były bajtowo identyczne z odpowiadającymi im połówkami pary ze wspólnym prepare, także po odwróceniu kolejności. Każdy obraz miał 24 576 B. Dwa zbiory to fixture 128×128 i wycinki z archiwalnych NV12. Te ostatnie stanowią obciążenie do pomiaru kernela, a nie prawdziwy bracket. Hash każdego wyniku zapisano w `hdr-host.jsonl`.
- **Czas CPU HDR.** W pomiarze archiwalnych wycinków oddzielnie: setup 185/183 ms, prepare 234/237 ms, render 331/389 ms. Wspólnie: setup 185 ms, prepare 238 ms, render 341+385 ms, czyli około 1 149 ms zamiast 1 559 ms (−26%). Ten wynik nie skaluje się wprost do MSM8992 ani do kosztu pełnej sesji Windows ARC.
- **Demon.** Test C z prawdziwym fork i odczekaniem sprawdza przekazanie skalaru, wektora i T20 oraz brak wycieku środowiska do następnego żądania. Przeszedł dotychczasowy test timeoutu, maski sygnałów i fallbacku oczekiwania. Oba demony (wariant v21 i temp2) skompilowano dla ARM32. Kompilat laboratoryjny GLES i klient replay zostały zlinkowane, z plikami zależności odczytanymi z istniejącego out. Zgodność bajtowa pełnego wyjścia demona z poziomami 0/1/2 wymaga urządzenia.

## Próba A/B na telefonie — dla właściciela

Uruchomić na v22, z temp2 i jednym Aparatem 9658. W Aparacie wybrać katalog wewnętrzny `LumiaCameraTest` (wynikowa ścieżka `/sdcard/DCIM/LumiaCameraTest`), bez SAF i bez Żywych obrazów. Sprawdzić lokalizację pierwszego zdjęcia przed serią. Używać tej samej wersji ROM, tej samej sceny, statywu, zasilania i oświetlenia. Rozgrzać po jednym ujęciu w każdym trybie. Nie czyścić logcat ani zdjęć. W poniższych komendach logi trafiają wyłącznie na hosta.

```bash
o=camera-re11-20261205/speed2
mkdir -p "$o/phone/timing"
a=(adb -s <SERIAL>)
pkg=org.lineageos.lumiacamera
photo=/sdcard/DCIM/LumiaCameraTest
prop=persist.camera.talkman.arcfast
"${a[@]}" root
"${a[@]}" wait-for-device
old=$("${a[@]}" shell getprop "$prop" | tr -d '\r')
oldhdr=$("${a[@]}" shell getprop persist.debug.lumia.hdr_artistic | tr -d '\r')
"${a[@]}" shell "test ! -L '$photo' && mkdir -p '$photo'"
"${a[@]}" shell dumpsys package "$pkg" | rg 'versionCode=|versionName='
"${a[@]}" shell "cat /data/data/$pkg/shared_prefs/${pkg}_preferences.xml" \
  | rg 'preference_save_location|preference_using_saf'
"${a[@]}" shell getprop >"$o/phone/timing/props.txt"
"${a[@]}" shell dmesg >"$o/phone/timing/before.dmesg"
"${a[@]}" shell 'pidof talkman-icarosd; cat /sys/module/msm_sensor/parameters/talkman_sensor_temp'
"${a[@]}" shell am start -W -n "$pkg/net.sourceforge.opencamera.MainActivity"
"${a[@]}" logcat -b all -v threadtime -T 1 >"$o/phone/timing/full.log" &
logpid=$!
```

Oczekiwane `versionCode=9658`, `sensortemp=1`, `windowsarc=1`, `arc_inputs=1`, `arcdump=0`, `hdr_artistic=1`, parametr samplera jądra `0`. Zmierzyć bloki A–B–B–A po 5 ujęć na scenę i blok, A=`trace`, B=`2`. C=`1` po 2 ujęcia pokazuje punkt odniesienia pierwszego passu z tym samym oczekiwaniem zdarzeniowym. Po 1–2 dodatkowe ujęcia na scenę zrobić w `verify2`, poza pomiarem czasu. Jeżeli `input keyevent` nie wyzwala migawki, użyć przycisku fizycznego natychmiast po markerze.

```bash
v=trace                        # albo 2, 1, verify2, 0
label=rear43-A1-01             # unikalny dla każdego ujęcia
"${a[@]}" shell setprop "$prop" "$v"
"${a[@]}" shell getprop "$prop"
"${a[@]}" shell log -t ARC_AB "BEGIN-${v}-${label}"
"${a[@]}" shell input keyevent KEYCODE_CAMERA
# Po zakończeniu zapisu:
"${a[@]}" shell "ls -lt '$photo' | head -8"
"${a[@]}" shell log -t ARC_AB "END-${v}-${label}"
```

| Scena | Ustawienia i markery powodzenia |
|---|---|
| ARC 4:3 tył | Pełna rozdzielczość, 1×, JPEG, lampa i Rich wyłączone. Nieruchoma szara karta i drobny druk. `ARC_RAW_QUEUED`, `ARC_REQUEST pipe=Analyzer frames=1 status=0`, `ARC_APPLIED`. |
| ARC 16:9 i przód | Tył 16:9 8 MP przy 2×, z `arc_window=1` i `arc_zoom=1`. Oczekiwane `ARC_ZOOM status=0` i okno w `ARC_APPLIED`. Dodatkowo przód 4:3 oraz obrócony aparat, po 2 komplety A/B i `verify2`. |
| FnF | Tył 4:3, 1×, wymuszona lampa i Dynamic Flash, ciemne tło, nieruchoma tablica 1 m od aparatu. `FNF_NOFLASH_QUEUED`, `ARC_RAW_QUEUED … flash=true`, `pipe=MultiFrame_FnF frames=2 status=0`, `FNF_APPLIED`. Jeśli nie powstaje para, odnotować `FNF_FALLBACK` lub odpowiedni marker flash2 i brak pomiaru FnF. |
| HDR | Jasne okno, ciemna tekstura we wnętrzu, klin szarości, wymuszony HDR, lampa wyłączona, tył 16:9 przy 1×. Trzy RAW, `HDR_PLAN_WINDOWS` lub `RICH_CAPTURE_HDR`, dwa `ARC_STAGE` workera, `ARC_ARTISTIC status=0`, `ARC_REQUEST pipe=MultiFrame_HDR frames=3 status=0`, `HDR_ARTISTIC … bytes=…`, `HDR_APPLIED`, zapis JPG i `RICH_NAR_SAVED`. Aparat przechowuje NAR jako archiwum aplikacji (`Android/data/…/files/rich`), a JPG zapisuje w `DCIM/LumiaCameraTest`. Do kontroli jednowyjściowej ustawić `persist.debug.lumia.hdr_artistic=0` na jeden blok w każdym ramieniu, potem przywrócić 1. |

Porównać medianę oraz p90 czasu od markera żądania do odpowiedzi, od odpowiedzi do `*_APPLIED`, następnie do zapisu JPG/NAR. Raportować liczbę prawidłowych ujęć, fallbacki i ich powody. Korelować `ARC_STAGE worker=PID` z wyjściem danego workera, a żądania przez PID handlera i `seq`; aplikacja podaje `capture`. Rozdzielić `packet_us`, `child_inputs_us`, `worker_ms`, `copy_us`, `request_us` i aplikacyjne `bounds`, `pread`, `uv_swap`, `yuv_jpeg`, `decode_scale`, `bitmap_jpeg`, `exif_source`, `exif_memory/exif_file`. Dwa markery skalowania występują tylko przy zmianie wymiarów. A ma `wait=poll` i `exif_file`; B ma `wait=event wait_errno=0` i `exif_memory`. C zachowuje oczekiwanie zdarzeniowe, a `0` zachowuje bazowy tor. Przy `verify2` wymagać `ARC_APP_VERIFY … same=true` dla każdej gałęzi w tym Artistic, i `exif_memory` bez `ARC_APP_EXIF_FALLBACK`.

W B oba procesy produkcyjnego HDR powinny dać odpowiednio `hdr_temperature=selected` i `hdr_temperature=reused`. Temp2 może zwrócić skalar zastępczy T20 dla brakujących próbek. Jeżeli wybrano wektor, porównać `ARC_SENSOR_TEMP_STASH frame=… c=…` dla PID obu workerów i skorelować z pierwszym `ARC_SENSOR_TEMP … sample_us=… generation=…` z selektora. Dla pary z ustalonym T20 nie oczekiwać wpisu STASH od aktualnego workera. Odróżnić przypadek `wait=poll-fallback` przez `wait_errno`.

```bash
"${a[@]}" shell dmesg >"$o/phone/timing/after.dmesg"
"${a[@]}" shell setprop "$prop" "${old:-0}"
"${a[@]}" shell setprop persist.debug.lumia.hdr_artistic "${oldhdr:-0}"
kill "$logpid"
rg 'ARC_AB|ARC_STAGE|ARC_APP_|ARC_REQUEST|ARC_ARTISTIC|ARC_SENSOR_TEMP|ARC_APPLIED|FNF_APPLIED|HDR_APPLIED|HDR_ARTISTIC|FALLBACK|Fatal signal' "$o/phone/timing/full.log"
rg -i 'avc: denied|camif|csid|smmu|iommu|kgsl|gpu fault|out of memory|i2c' "$o/phone/timing/after.dmesg"
```

### Identyczne wejście, dwa wyjścia i prewarm

Po serii użytkowej, z root adb już aktywnym, uruchomić kompilat laboratoryjny. Skrypt nie otwiera aparatu. Wgrywa istniejące trzy archiwalne RAW i zachowuje wszystkie wyniki pod `DCIM/LumiaCameraTest/arcfast2-<id>`. Dopiero po bazowych próbach i przy znanym zapasie RAM uruchomić ramię równoległe. Próg 900 000 KiB jest ograniczeniem pomiaru, a nie progiem produkcyjnym. Dwie maski `taskset 10/20` oznaczają CPU 4/5 na tym MSM8992; pominąć próbę, jeśli oba są offline. Nie przestawiać CPU ani trybu SELinux.

```bash
bash "$o/tests/build_worker.sh"
bash "$o/tests/phone_worker.sh"
PARALLEL=1 bash "$o/tests/phone_worker.sh"
```

Skrypt zapisuje `workers.sha256`, `service.sha256`, `service.log`, logcat, dmesg i stdout poszczególnych workerów. Interpretacja:

1. **Demon.** W `service.log` wszystkie statusy 0 dla ARC, FnF, HDR oraz Artistic w `trace,1,2`. Oczekiwane trzy identyczne SHA-256 per tryb i 60 023 808 bajtów pary na tylnym fixture. Archiwalne timestampy to 2016–2030 s od startu. Skrypt pomija replay gniazda przy uptime 1900–2340 s, żeby nie pomylić ich z próbką z bieżącego startu; poza tym zakresem oczekiwane T20 na wszystkich poziomach. Test FnF w tym bloku sprawdza tor dla zadanej pary RAW, a rzeczywisty błysk sprawdza scena użytkowa. Jeżeli dostęp root do gniazda plikowego jest zablokowany, zachować błąd i wyniki standalone.
2. **Dwa wyjścia w jednym workerze.** Najpierw wymagać `ORIGINAL_ENGINE_INIT status=00000000 gpu=1` oraz jednego wyjścia każdego przypadku Natural i Artistic. `Both.log` ma pokazać `ARC_HDR_CONFIG Both`, jeden BEGIN, trzy FEED, dwa obrazy i `TASK_COMPLETE value=1 written_outputs=2`. Zbiór SHA-256 dwóch NV12 ma odpowiadać dokładnie kontrolom Natural + Artistic, także wielkości obu plików. Indeks deskryptora zapisać osobno wraz z odpowiadającym mu hashem. Jeśli kompilat zwróci tylko jeden obraz, zachować wszystkie pliki Kurre i wiersze RESERVE. To rozróżnia problem publikacji deskryptorów od braku drugiego renderu, bez przypisywania nazwy na podstawie indeksu.
3. **Prewarm i równoległość.** W `Warm.log` oczekiwać jednego `pe_crt_map` i `dcc_nvm_factory` oraz dwóch `fork_child` i dwóch `ARC_BENCH_PREWARM … status=0`. Każdy świeży proces potomny ma zainicjalizować własny silnik oraz zakończyć własną sesję. Porównać oba NV12 z odpowiednimi zimnymi kontrolami. Analogicznie porównać dwa obrazy niezależnych procesów w `Parallel.log`. Dla wszystkich prób zanotować czas całkowity, etapy, `maxrss_kib`, `MemAvailable`, błędy zasobów i GPU. Numeryczny wektor 41/−128/42 jest wspólnym wejściem testowym standalone, różnym od T20 używanego w teście gniazda. Hashy tych dwóch grup nie zestawiać ze sobą.
4. Powtórzyć próby z identycznymi wejściami trzy razy i porównać czasy osobno dla zimnego startu oraz z ciepłym cache. W razie niestabilności najpierw sprawdzić powtarzalność osobnych renderów. Przy rozbieżności dwóch pełnych wyników zachować pierwszy różny offset (`cmp -l bazowy.nv12 kandydat.nv12 | head -1` na kopiach lokalnych), metadane Kurre i linie `ORIGINAL_WHOLE_HDR_* / ARC_BENCH`. Doraźny wynik na pojedynczym RM-1104 nie jest dowodem bezpieczeństwa zygoty pracującej między różnymi modułami. Taka zygota wymagałaby unieważnienia po zmianie DCC/NVM, rozdziału kontekstu front/tył i dalszej próby kolejnych sesji.

## Pochodzenie i licencje

| Plik | Pochodzenie / licencja |
|---|---|
| `src/…/LumiaWindowsArc.java` | Fork Aparat Lumia/Open Camera, licencja repozytorium GPL-3.0, zachowany kod v21 i lokalne dopiski. |
| `src/…/LumiaArcJpeg.java` | Nowy kod w forku Aparat Lumia GPL-3.0. Kopiowanie listy tagów przeniesione z własnego `LumiaWindowsArc.java`; AndroidX ExifInterface wywoływany jako zależność Apache-2.0. |
| `src/…/AndroidManifest.xml` | Manifest forka Aparat Lumia, GPL-3.0 repozytorium; aktualizacja wersji. |
| `src/…/talkman_icarosd.c` | Własne drzewo Lumia i pierwszy pass, zachowany istniejący nagłówek; plik bazowy bez jawnej noty licencyjnej. |
| `src/…/talkman_arc_wait.h` | Pierwszy pass tej rundy, lokalne rozszerzenie poziomu właściwości, bez importu kodu społecznościowego. |
| `src/…/talkman_arc_hdr_temperature.h` | Nowy kod lokalny, format wektora zgodny z temp2. |
| `src/…/talkman_arc_bench.h` | Nowy kod lokalny do prywatnego replay. |
| `patches/01-*.patch`, `02-*.patch`, `03-*.patch` | Unified diff powyższych źródeł. |
| `tests/prepare_worker.py`, `tests/build_worker.sh` | Adaptacja własnych narzędzi pierwszego passu; kompilat oparty na temp2 i oryginalnym własnym harnessie ARC. |
| `tests/native.sh`, `tests/prepare_daemon.py`, `tests/test_temperature_snapshot.c` | Nowy test i integracja według lokalnych re3/temp2/speed; używa istniejących testów nadzorcy. |
| `tests/replay_hdr.py` | Nowy replay z użyciem własnego `bench_hdr.py` i dekodera Unicorn Icaros. |
| `tests/java_offline.sh`, `tests/replay_app.sh`, `tests/jvm/ArcJpegReplay.java` | Adaptacja własnego testu flash2 i nowy replay. |
| `tests/jvm/android/os/Build.java`, `tests/jvm/android/util/{Log,Pair}.java` | Nowe minimalne deklaracje testowe hosta. |
| `tests/phone_worker.sh` | Nowe polecenia replay dla właściciela, kompilującego wynik istniejącym harnessiem. |
| `evidence/*` | Pomiar i logi narzędzi. Zdjęcia oraz prywatne binaria Windows pozostają w źródłowych lokalizacjach. |

Kredyty lokalne: autorzy R02, R14, R15, temp2, flash2 i pierwszej iteracji pomiaru. Z klonów giannoccarol/Arco, ET-dev-ops i LumiaFaceID wykorzystano opis kontekstu.
