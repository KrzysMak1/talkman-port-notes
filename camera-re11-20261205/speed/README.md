# Czas przetwarzania ARC, FnF i HDR artistic — Lumia 950, ROM v22

## Wynik

Patch `patches/01-arcfast-wait-timing.patch` usuwa polling co 20 ms przy odbiorze zakończonego workera. W v22 ustawić **`persist.camera.talkman.arcfast=1`**. Domyślna wartość w kodzie to wyłączenie. Wartość `trace` włącza ten sam pomiar etapów z pollingiem, do A/B. Kod działa w źródłowym demonie v21/v22, uruchamianym przy `sensortemp=1`. Przy starcie z `sensortemp=0` nadal uruchamia się prebuilt stock, który nie zna `arcfast`. Zmianę `arcfast` w działającym demonie stosuje się od następnego żądania. Patche nie wymagają flashowania boot/DT.

[OWN-PROVEN] ABI kamer, pliki RAW, parametry Icaros, kalibracja, GLES, kodowanie i EXIF przechodzą przez istniejące ścieżki. Zmienia się oczekiwanie rodzica po `fork`. Handler ma jednego workera i domyślną obsługę SIGCHLD. Blokuje SIGCHLD, odbiera wynik przez `wait4` i śpi w `sigtimedwait` do zdarzenia albo terminu. Awaria interfejsu oczekiwania wraca do pollingu na żyjącym dziecku z tym samym początkiem i limitem. Nie uruchamia przetwarzania ponownie. Nadal obowiązują limity 30 s dla jednej klatki i 240 s dla wieloklatkowego workera oraz dotychczasowe kody statusu.

## Ustalenia i hotspoty

| Status | Etap | Dowód i wniosek |
|---|---|---|
| [OWN-PROVEN] | ARC, tył 4:3 | `camera-12l-20261129/smoke-v21/logcat.txt:3735,4283,4388`: RAW o 08:11:00.625, Analyzer 5 099 ms, aplikacja 6 356 ms. Między odpowiedzią demona i `ARC_APPLIED` upłynęło 1 103 ms. W `29097,29207` odpowiednio 5 215 i 6 604 ms. |
| [OWN-PROVEN] | FnF | `camera-12l-20261129/flash-exp/logcat.txt:22273,22431`: 10 648 ms w demonie, 12 004 ms w aplikacji. To pomiar wcześniejszej sesji z 29.11. Smoke v21 nie potwierdził udanego FnF, a próba auto lampy nie zapisała zdjęcia. Nie przypisuję tym samym scenom wyniku v21. |
| [OWN-PROVEN] | HDR artistic | `smoke-v21/logcat.txt:23794,23796,24343–24344`: Natural 14 212 ms przez odjęcie, Artistic 14 751 ms, razem workery 28 963 ms, aplikacja 35 150 ms. Od odpowiedzi demona do `HDR_APPLIED` upłynęło 5 990 ms. W v19 `all-fixes-v19-20261203/{logcat-winflash0.txt:27912–27913,logcat-noguard.txt:29362–29363}` analogicznie 32 818 / 37 391 ms w demonie, w tym 17 445 / 19 849 ms Artistic. |
| [OWN-PROVEN] | Powtórzenie silnika | `talkman_icarosd.c`, obsługa `artistic`: osobne katalogi i procesy dla dwóch pełnych renderów. `hdr-framework/test_hdr_framework.c` żąda `FrameCount=1` dla `Arc.HDR_ArcSoft`. Każdy worker sam mapuje PE i CRT, wczytuje DCC/NVM/FE9D i powtórnie przekazuje całą trójkę RAW do Icaros. |
| [OWN-PROVEN] | Icaros CPU/GPU | Własny `gamma/windows-user-pipeline/Icaros.dll` SHA-256 `<SHA256>`. CPU HDR prepare `VA 0x101a6f0c → 0x1000ddd4`, render `0x101a716c → 0x1000cf74` odtworzone w Unicorn. Własny zrzut `hdr-research-20261115/README.md` i odpowiadające mu pliki `.asm` pokazują jeden prepare w `0x1016149c` oraz pętlę żądań renderu. Bieżące workery są jednak budowane przez `talkman_icaros_gpu.c` z GLES i VCOMP. `gamma/win32_posix_private.h` dostarcza liczbę aktywnych CPU. Historyczne porównania tej samej RAW w `full-plan/progress.md:327` podają 5,0 s ARC, 8,4 s FnF i 12,4 s HDR w konfiguracji GPU. |
| [OWN-PROVEN] | Temp/AE | `smoke-v21/logcat.txt:21140,22443`: oba przebiegi HDR wybrały T20 dla tych samych timestampów RAW. `28604`: próbka imx230 41°C dla ARC. W v21 start workera nie czeka na nową próbkę. Temp2 zwraca próbkę lub T20 i loguje `wait_us` dla każdej klatki. `read_3a` dotyczy ścieżki Default i ma do 20 prób z `usleep(200)` przy zapisie w toku. Oczekiwanie AE/AF i pozyskanie pary FnF należą do akwizycji, przed `ARC_REQUEST`. |
| [OWN-PROVEN] | Konwersje i I/O | `LumiaWindowsArc.java`: `inJustDecodeBounds` odczytuje rozmiar, potem odczyt NV12, jednowątkowa zamiana UV, kodowanie NV21→JPEG. Przy różnicy wymiarów `jpegFor` wykonuje też JPEG→Bitmap→skalowanie→JPEG. Pominięcie pierwszej kompresji zmieniłoby wejście drugiej. `copyExif` zapisuje plik tymczasowy, aktualizuje EXIF i wczytuje wynik. Worker zapisuje NV12 i Kurre, następnie daemon synchronicznie kopiuje NV12 do memfd. Worker dodatkowo liczy FNV pliku wyjściowego mimo przekierowania stdout w usłudze. `ImageSaver.java` pakuje i zapisuje NAR po `HDR_APPLIED`. |
| [INFERRED] | Kolejny zysk | Największy potencjał ma współdzielenie obliczeń między Natural i Artistic. Odczyt kodu CPU wskazuje możliwość wielowyjściowości, lecz osobne workery dziś mogą dostać różne próbki temperatury i potrzebne są oba pełne wyniki z konfiguracji produkcyjnej GLES. Pomiary kodu CPU nie ustalają kosztu poszczególnych shaderów Adreno. Równoległe workery konkurują o RAM, przepustowość i GPU. Historyczny pojedynczy test CPU tylnego HDR raportował ok. 303 MB szczytu alokacji kontrolowanych. Do decyzji o NEON, nowych wątkach i GLES potrzebne są pomiar na urządzeniu i porównania bajtowe. |
| [EXTERNAL-ONLY] | Materiały społeczności | `camera-community-refs-20261204/leojukic03_lumia-iris-notes/FINDINGS.md` i `andrew-lE2A_LumiaFaceID/docs/windows-iris-stack-map.md` wskazują złożony pipeline i ogólny interfejs Icaros. Brak użytecznych pomiarów problemu ARC/FnF/HDR v21. Nie przejęto kodu ani danych. |

Odczytany lokalnie FE9D tyłu w `out/target/product/talkman/vendor/etc/camera/windows-factory-rear.bin` jest bajtowo zgodny z `hdr-framework/original-rear-fe9d-kurre.bin` (SHA-256 `<SHA256>`). DCC, NVM i ich wybór bierze istniejący worker. Zmiana żadnego toru nie opiera się na ID sensora, module, wariancie RM ani wartościach kalibracji jednego telefonu. RM-1105 i RM-1118 wymagają pomiaru sprzętowego, kiedy ich istniejący tor ARC będzie dostępny.

## Odtwarzanie offline

Uruchomić z katalogu workspace. Wyniki i kompilaty powstają wyłącznie w katalogu rundy.

```bash
o=camera-re11-20261205/speed
ARC_BENCH=1 "$o/tests/native.sh" >"$o/evidence/transport.csv"
"$o/tests/compat.sh" >"$o/evidence/compat.log"
camera-parity-20261113/full-plan/hdr-research-20261115/venv/bin/python -B \
  "$o/tests/bench_hdr.py" >"$o/evidence/hdr-host.jsonl"
```

- **Nadzorca i transfer.** Test C wykorzystuje produkcyjne `arc_wait` i `copy_out`, prawdziwy `fork`, memfd i te same offsety Natural/Artistic. Fixture to pełne wyjścia NV12 Analyzer i HDR z archiwum oraz DNG v21. Nominalne 2–17 ms uśpienia dziecka rozkłada zakończenia wewnątrz kwantu pollingu. Test porównuje każdy bajt z plikiem źródłowym i sprawdza pierwszą połówkę po zapisaniu drugiej. 72 transfery na metodę. Osobny test sprawdza kod wyjścia, SIGKILL po terminie, odbiór dziecka, maskę sygnałów i fallback ENOSYS.
- **Oryginalny kernel CPU HDR.** Test Python używa istniejącego `Icaros` i oryginalnego CRT. Weryfikuje bajtowo oryginalny wzorzec, potem dwa uruchomienia kernela na wycinkach NV12 128×128 z wcześniejszych RAW. Dwa wycinki Analyzer okazały się identyczne. Trzeci pochodzi z archiwalnego wyniku HDR. To obciążenie do pomiaru kernela. Prawdziwy bracket i konfiguracje Artistic weryfikuje oddzielny replay produkcyjny. Typowo na hoście około 188 ms na setup CRT/stan/bufory, 238 ms na prepare i 350 ms na render. Porównanie powtórzenia wykazało zgodność wszystkich 24 576 bajtów. Wzorzec `da09f5cd…`, zapisany pomiar w `evidence/hdr-host.jsonl`.
- **ARM32.** `native.sh` buduje demona dla v21+arcfast, a `compat.sh` dla obu kolejności z temp2, używając lokalnego NDK. `build_worker.sh` linkuje wariant pomiarowy istniejącego workera temp2 i klienta replay. Worker drukuje `ARC_BENCH stage=… frame=… wall_us=… cpu_us=…` dla mapowania PE/CRT, DCC/NVM/FE9D, inicjalizacji, wczytania i skopiowania pakietów, Begin/FeedImage, zapisu i hasha NV12, metadanych i kończenia. Tryb Analyzer/FnF/HDR wybiera nazwa symlinku, a `TALKMAN_HDR_CONFIG=Artistic` wybiera drugi render. To kompilat laboratoryjny. Host nie ma działającego ARM Android z Adreno, więc całego toru GLES nie uruchomiono offline. Hostowy test IPC `test_replay.py` próbuje rzeczywistego AF_UNIX i na tym sandboxie został zablokowany przy `bind` (EPERM). Klient został skompilowany i zlinkowany dla ARM32.
- **Przeliczenie na MSM8992.** Nie stosować mnożnika zegarów do Unicorn. Emulacja CPU Cortex-A15 i hooki narzucają własny koszt. MSM8992 ma 4×A53 i 2×A57 (`msm8992.dtsi:77–179`), a VCOMP i wątek GLES dzielą planistę i pamięć. Z próby x86 przenosi się model kwantu 20 ms, z emulacji liczba wywołań i zgodność wyników. Proporcje kosztu CPU, I/O i Adreno zmierzyć na telefonie. `user_us+sys_us` to sumy dla wielowątkowego workera i mogą przekroczyć `worker_ms×1000`.

### Oczekiwany zysk przy stałych wejściach

| Tryb | Odczyt historyczny aplikacji | Przebiegi | [INFERRED] zysk z usunięcia pollingu |
|---|---:|---:|---:|
| ARC | ok. 6,6 s | 1 | typowo ~10 ms (~0,15%), do ok. 20 ms narzutu samego kwantu |
| FnF | ok. 11–12 s | 1 | typowo ~10 ms (~0,09%), do ok. 20 ms narzutu samego kwantu |
| HDR Natural | 14,21 s sam worker w parze v21 | 1 | typowo ~10 ms, do ok. 20 ms narzutu samego kwantu |
| HDR Natural + Artistic | ok. 33–37 s | 2 | typowo ~20 ms (~0,06%), do ok. 40 ms narzutu samych kwantów |

[OWN-PROVEN] Host z zapisanymi wejściami. Mediana od końca dziecka do powrotu wait wyniosła 10,97 ms (poll) i 0,083 ms (event), maksima 17,97 i 0,168 ms. Mediany kopiowania na hoście 6,65 i 6,57 ms przy rozgrzanej pamięci. Oczekiwanie jest oddzielne od transferu. Zysk całościowy pozostaje prognozą. Zmiany DVFS, planowania i temperatury na żywo mogą go zakryć.

## Integracja i ryzyko

- `patch -p1 --dry-run --fuzz=0 < camera-re11-20261205/speed/patches/01-arcfast-wait-timing.patch` przeszedł na bieżącym v21.
- Temp2 `01-temp-periodic-arc.patch` dotyka również `talkman_icarosd.c`. Przeszły obie kolejności, z przesunięciem hunków i fuzz=0, oraz kompilacja ARM32 każdej kombinacji. Temp2 02/03 dotykają jądra/init i zachowują decyzję o wyłączonym samplerze jądra. Brak wspólnych plików z dostępnymi patchami detail2, eiswarp, toneidx, colour3, gainstats, pdaf2, flash2, toneidx2, pdafall, frontcol, modes, hill, blacklevel i hill2. Aktualizacja 9657 z flash2 może zmienić, czy i kiedy powstaje para FnF, dlatego oba ramiona A/B muszą mieć tę samą aplikację i ustawienia lampy.
- Główne ryzyko to odmienna obsługa sygnałów lub ograniczenie syscall na konkretnym obrazie ROM. Wartość `wait=poll-fallback wait_errno=…` diagnozuje powrót do starej pętli. Kod nie zmienia kolejności HDR. Wcześniejszy start drugiego procesu może przekroczyć lub ominąć granicę wieku próbki temp2. Sprawdzić generację, temperaturę i timestamp próbki w pomiarze live. Porównanie identycznych wejść przeprowadzić także z archiwalnymi pakietami, dla których obie próby przewidywalnie użyją T20. Jakakolwiek różnica dla deterministycznego fixture to wynik negatywny. Nie przyjęto tolerancji dla JPEG/NV12 bez dowodu niedeterminizmu na tym samym wejściu.

## Próba A/B na telefonie — dla właściciela

Uruchomić na v22 z patchem i temp2, z jedną wersją Aparatu. W menu zapisu wybrać katalog wewnętrzny `DCIM/LumiaCameraTest` i wyłączyć SAF na czas pomiarów, zgodnie z `TEST_STORAGE` w istniejącym `windows-ref-tools/android_ab_series.py`. Wyłączyć Living Images w aplikacji na czas izolowanego testu. Zachować wcześniejsze właściwości, nie czyścić logcat ani katalogu zdjęć. W poniższych komendach logi trafiają do katalogu rundy.

```bash
o=camera-re11-20261205/speed
mkdir -p "$o/phone"
adb -s <SERIAL> root
adb -s <SERIAL> wait-for-device
a=(adb -s <SERIAL>)
pkg=org.lineageos.lumiacamera
photo=/sdcard/DCIM/LumiaCameraTest
prop=persist.camera.talkman.arcfast
old=$("${a[@]}" shell getprop "$prop" | tr -d '\r')
"${a[@]}" shell "test ! -L '$photo' && mkdir -p '$photo'"
"${a[@]}" shell "cat /data/data/$pkg/shared_prefs/${pkg}_preferences.xml" \
  | rg 'preference_save_location|preference_using_saf'
"${a[@]}" shell getprop >"$o/phone/properties.txt"
"${a[@]}" shell dmesg >"$o/phone/before.dmesg"
"${a[@]}" shell 'pidof talkman-icarosd; cat /sys/devices/system/cpu/online; cat /sys/module/msm_sensor/parameters/talkman_sensor_temp'
"${a[@]}" shell am start -W -n "$pkg/net.sourceforge.opencamera.MainActivity"
"${a[@]}" logcat -b all -v threadtime -T 1 >"$o/phone/arcfast.log" &
logpid=$!
```

Sprawdzić `windowsarc=1`, `sensortemp=1`, `hdr_artistic=1`, `fnf_order=1`, `arcdump=0`, parametr jądra temp `0`. Zrobić jedno ujęcie rozgrzewkowe per tryb i sprawdzić, czy plik jest w `$photo`. Użyć statywu, zasilania i oświetlenia o stałych ustawieniach. Między ujęciami czekać na zapis, wykonać bloki A–B–B–A po 5 ujęć na scenę i blok, potem 2 ujęcia kontrolne z `arcfast=0`. Rejestrować odrzucone ujęcia i ich powody. Jeśli FnF nie wchodzi przez znany problem precapture, odnotować i nie zaliczać pojedynczego ARC jako FnF.

Dla każdego ujęcia ustawić `v=trace` lub `v=1` zgodnie z planem oraz `label` według sceny i numeru. Migawkę można też nacisnąć fizycznie od razu po markerze.

```bash
"${a[@]}" shell setprop "$prop" "$v"
"${a[@]}" shell getprop "$prop"
"${a[@]}" shell log -t ARC_AB "BEGIN-${v}-${label}"
"${a[@]}" shell 'input keyevent KEYCODE_CAMERA'
# Gdy zapis się skończy:
"${a[@]}" shell "ls -lt '$photo' | head -8"
"${a[@]}" shell log -t ARC_AB "END-${v}-${label}"
```

| Scena | Ustawienia i markery powodzenia |
|---|---|
| ARC tył | 4:3 pełna rozdzielczość, 1×, JPEG, bez lampy/Rich, jednolicie oświetlona szara karta i drobny druk. `ARC_RAW_QUEUED`, `pipe=Analyzer status=0`, `ARC_APPLIED`. Dodatkowo 16:9 8 MP przy 2× oraz przód 4:3, po dwie próby na wariant dla okna, zoom i przodu. |
| FnF | 4:3, 1×, tył, ciemne tło i nieruchoma tablica 1 m od aparatu, lampa wymuszona i Dynamic Flash. `FNF_NOFLASH_QUEUED`, `ARC_RAW_QUEUED … flash=true`, `pipe=MultiFrame_FnF frames=2 status=0`, `FNF_APPLIED`. |
| HDR | Jasne okno, ciemna tekstura we wnętrzu, klin szarości, wymuszony HDR, lampa off, tył 16:9 1×. `HDR_PLAN_WINDOWS` lub `RICH_CAPTURE_HDR`, trzy RAW, dwa `ARC_STAGE` workera, `ARC_ARTISTIC status=0`, `ARC_REQUEST pipe=MultiFrame_HDR status=0`, `HDR_ARTISTIC … bytes=…`, `HDR_APPLIED`, zapis JPG i NAR z dwoma renderami. Dodatkowy blok Natural z `persist.debug.lumia.hdr_artistic=0`, potem przywrócić 1. |

Uwaga na format logu. W `ARC_REQUEST` pole `frames` występuje pomiędzy `pipe` i `status`. Ślady nadzorcy przypisać do `ARC_REQUEST` przez PID handlera oraz `seq`, a wiersz z przygotowaniem wejść do `ARC_STAGE worker=PID` przez PID workera. Porównać `packet_us`, `child_inputs_us`, `worker_ms`, `user_us`, `sys_us`, `copy_us`, `request_us`, a resztę do `*_APPLIED` i zapis JPG/NAR osobno. `elapsed_ms` liczy czas workerów, bez kopiowania. `ARC_FALLBACK … no same-frame RAW` z HAL występował już w v21. Osobno liczyć faktyczne niepowodzenia toru aplikacji i brak pliku. W A oczekiwane `wait=poll`, w B `wait=event wait_errno=0`, w kontrolnym 0 brak `ARC_STAGE`. Przyrosty błędów `avc: denied`, CSID/CAMIF, IOMMU, GPU fault, SELinux, OOM, I²C lub timeout workerów wyjaśnić z PID i markerem ujęcia.

```bash
"${a[@]}" shell dmesg >"$o/phone/after.dmesg"
"${a[@]}" shell setprop "$prop" "${old:-0}"
kill "$logpid"
rg 'ARC_AB|ARC_STAGE|ARC_REQUEST|ARC_ARTISTIC|ARC_SENSOR_TEMP|ARC_APPLIED|FNF_APPLIED|HDR_APPLIED|HDR_ARTISTIC|FALLBACK|Fatal signal' "$o/phone/arcfast.log"
rg -i 'avc: denied|camif|csid|smmu|iommu|kgsl|gpu fault|out of memory|i2c' "$o/phone/after.dmesg"
```

### Identyczne wejście na urządzeniu i podział czasu workera

Użyć gotowych pakietów RAW. To test przetwarzania, ze stałą temperaturą wejścia T20 dla archiwalnych timestampów. Pakiety przenoszone do telefonu i wszystkie wyjścia obrazu tylko pod `DCIM/LumiaCameraTest`. Klient używa gniazda filesystemowego dla UID 0. Jeżeli ROM odrzuci dostęp SELinux, zachować komunikat i kontynuować próby aplikacji. Nie zmieniać polityki na potrzeby testu.

```bash
"${a[@]}" shell am force-stop "$pkg"
r=/data/local/tmp/lumia-arc-speed
id=$(date +%Y%m%d-%H%M%S)
frames="$photo/replay-$id"
"${a[@]}" shell "umask 077; mkdir -p '$r'; mkdir '$frames'"
h=camera-parity-20261113/full-plan/raw-captures
for us in 12000 6000 24000; do
  "${a[@]}" push "$h/real-HDR-rear-20261115-$us/input.arc-raw16" "$frames/$us.packet"
done
"${a[@]}" push "$o/build/worker/arc_replay" "$r/arc_replay"
"${a[@]}" push "$o/build/worker/talkman-icaros-bench" "$r/talkman-icaros-bench"
"${a[@]}" shell "chmod 755 '$r/arc_replay' '$r/talkman-icaros-bench'; \
  cd '$r' && for mode in analyzer fnf hdr; do ln -sf talkman-icaros-bench talkman-icaros-bench-\$mode; done"
for t in trace 1 trace2; do
  v=$t
  if [[ $t == trace2 ]]; then v=trace; fi
  "${a[@]}" shell setprop "$prop" "$v"
  "${a[@]}" shell "$r/arc_replay arc '$frames/arc-$t.nv12' '$frames/12000.packet'"
  "${a[@]}" shell "$r/arc_replay fnf '$frames/fnf-$t.nv12' '$frames/6000.packet' '$frames/12000.packet'"
  "${a[@]}" shell "$r/arc_replay hdr '$frames/hdr-$t.nv12' '$frames/12000.packet' '$frames/6000.packet' '$frames/24000.packet'"
  "${a[@]}" shell "$r/arc_replay artistic '$frames/artistic-$t.nv12' '$frames/12000.packet' '$frames/6000.packet' '$frames/24000.packet'"
done
"${a[@]}" shell "sha256sum '$frames'/*.nv12" | tee "$o/phone/replay-$id.sha256"
"${a[@]}" shell setprop "$prop" "${old:-0}"
```

Wymagane dla każdego trybu trzy identyczne SHA-256 i status 0. Para FnF w replay to dwie wcześniejsze ekspozycje bez błysku. Ten test sprawdza identyczność transportu i przeliczenia dla zadanej pary. Scena z lampą sprawdza tor na rzeczywistej parze. Artistic wymaga 60 023 808 bajtów, klient odrzuca cichy fallback do samego Natural. W razie różnicy najpierw porównać `trace` i `trace2`; określić, czy powtarzalność różni się już bez optymalizacji. W kolejnej próbie podzielić Artistic po 30 011 904 bajtów i wskazać pierwszy różny offset. Zdjęcia z dwóch fizycznych naciśnięć migawki nie stanowią testu zgodności bajtowej.

Do pomiaru miejsc wewnątrz workera uruchomić skompilowaną kopię pomiarową. Używa DCC/FE9D/NVM z telefonu, wejścia z poprzedniego bloku. Poniżej przykład dla każdego trybu. `TALKMAN_SENSOR_TEMP` pozostaje bez ustawienia dla archiwalnego T20, `256` to wartości domyślne ISP Q8 podawane przez demona przy gotowych zyskach w pakiecie.

```bash
vdir=/vendor/etc/camera
args="$vdir/windows-icaros-mapped.bin $vdir/windows-crt-mapped.bin $vdir/windows-rear.dcc /data/vendor/camera/windows-owner-parsed-nvm.bin"
for t in analyzer fnf hdr artistic; do
  case "$t" in
    analyzer) exe=analyzer; cfg=Natural; inputs="$frames/12000.packet";;
    fnf) exe=fnf; cfg=Natural; inputs="$frames/6000.packet $frames/12000.packet";;
    hdr) exe=hdr; cfg=Natural; inputs="$frames/12000.packet $frames/6000.packet $frames/24000.packet";;
    artistic) exe=hdr; cfg=Artistic; inputs="$frames/12000.packet $frames/6000.packet $frames/24000.packet";;
  esac
  "${a[@]}" shell "mkdir '$frames/bench-$t' && unset TALKMAN_SENSOR_TEMP TALKMAN_SENSOR_TEMP_FRAMES; \
    TALKMAN_ARC_INPUTS=1 TALKMAN_ISP_DG_Q8=256,256,256 TALKMAN_HDR_CONFIG=$cfg \
    $r/talkman-icaros-bench-$exe $args '$frames/bench-$t' $vdir/windows-factory-rear.bin $inputs" \
    >"$o/phone/worker-$id-$t.log" 2>&1
done
rg 'ARC_BENCH|ARC_HDR_CONFIG|ORIGINAL_ENGINE_INIT|TASK_COMPLETE' "$o/phone"/worker-"$id"-*.log
"${a[@]}" shell "sha256sum '$frames/bench-analyzer/frame0-output0.bin' '$frames/arc-trace.nv12' \
  '$frames/bench-fnf/frame1-output0.bin' '$frames/fnf-trace.nv12' \
  '$frames/bench-hdr/frame2-output0.bin' '$frames/hdr-trace.nv12'"
"${a[@]}" shell "sha256sum '$frames/bench-artistic/frame2-output0.bin'; \
  dd if='$frames/artistic-trace.nv12' bs=512 skip=58617 count=58617 2>/dev/null | sha256sum"
```

Porównać pary. Zgodność potwierdzi, że dodatkowe znaczniki workera dają reprezentatywne dane dla tych wejść. Przy rozbieżności najpierw sprawdzić konfigurację workera i powtarzalność. W `FeedImage` skupia się wiele etapów Windows, więc wysoki `wall_us` przy niskim `cpu_us` wymaga próby profilującej z innym ujęciem. Zebrać od chwili przed migawką dla HDR artistic: `adb -s <SERIAL> shell simpleperf record -a -e cpu-clock -f 200 --duration 60 -o /data/local/tmp/lumia-arc-speed/hdr.perf`, równolegle logcat; potem `adb -s <SERIAL> shell simpleperf report -i /data/local/tmp/lumia-arc-speed/hdr.perf --sort comm,dso,symbol`. Zestawić próbki `talkman-icaros*` / biblioteki EGL i wątki aplikacji z markerami. Brak symbolu dla mapowania PE wymaga odniesienia adresu do własnych adresów Icaros. Kontrolnie odczytać `/sys/class/kgsl/kgsl-3d0/gpuclk` i `gpubusy` przed i w trakcie, jeżeli istnieją na obrazie. Dane rozstrzygną, czy dalej profilować CPU/CRT, zsynchronizowane wywołania GPU, czy dodatkowe konwersje i zapis po stronie aplikacji.

## Pochodzenie i licencje

| Plik | Pochodzenie / licencja |
|---|---|
| `src/…/talkman_icarosd.c` | Własne drzewo Lumia, kopia v21 i dopisany pomiar, zachowany nagłówek. Plik bazowy bez jawnej noty licencyjnej. |
| `src/…/talkman_arc_wait.h` | Nowy kod dla tego zadania, bez importu kodu obcego. |
| `patches/01-arcfast-wait-timing.patch` | Te same dwie pozycje w formacie unified diff. |
| `tests/test_arc_wait.c`, `tests/bench_transport.c`, `tests/include/{android/log.h,sys/system_properties.h}` | Nowy kod testowy i minimalne deklaracje hosta. |
| `tests/arc_replay.c` | Adaptacja zasady działania `camera-parity-20261113/full-plan/r02-arc-20261118/arc_client_test.c`, własny projekt, brak jawnej noty licencyjnej w punkcie wyjścia. |
| `tests/test_replay.py`, `tests/native.sh`, `tests/compat.sh` | Nowe testy i uruchamiacze, kompilacja według lokalnych wzorców re3/temp2. |
| `tests/bench_hdr.py` | Adaptacja lokalnego `hdr-research-20261115/probe_hdr_pixels.py`, używa istniejącego dekodera i Unicorn. Żaden prywatny plik PE/CRT nie jest częścią patcha. |
| `tests/prepare_worker.py`, `tests/build_worker.sh` | Nowy pomiar, lokalna adaptacja harnessu `hdr-framework` i kompilacji temp2. Pochodzenie kodu generowanego w `build/worker` zgodne ze źródłami właściciela. |
| `evidence/*` | Własne wyniki testów i narzędzi. Próbki zdjęciowe i oryginalne binaria pozostają w źródłowych katalogach. |

Źródła i kredyty lokalne: autorzy wcześniejszych rund R02/R14/R15, temp2 i harnessów Lumia. Materiały ET-dev-ops, leojukic03 i LumiaFaceID potraktowano jako kontekst. Żadne fragmenty z klonów społeczności nie weszły do kodu.
