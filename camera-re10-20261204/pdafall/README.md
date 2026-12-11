# PDAF IMX230 na Lumia 950 RM-1104, ROM v22

Włącz `persist.camera.talkman.pdafall=1` w v22. Łatka uzbraja dolną linię i flagę PDAF w **sześciu trybach Clark** z istniejącą trasą fazy. Obejmuje tryb 0, który v21 wybierał dla zdjęć 4:3, 16:9 i podglądu, oraz tryb 2 używany podczas nagrywania 1080p. Tryb 4 HFR 120 fps pozostaje kontrastowy. Weryfikacji na telefonie wymagają dostarczenie ładunku, układ bajtów po DMA i zgodność siatki z BF.

## Przyczyna i dowody

- **[OWN-PROVEN]** Własny `0AEACA05.dcc` zapisuje w init `0000` wartości `3121=01` i `3123=01` pod offsetami `0x8D8` i `0x8DE`. Każdy z 18 bloków `ff00–ff11` zapisuje `3123=01`. Wpisy obejmują `ff01` 5344×3008 (`0xB86`), `ff02` 4992×3744 (`0xC64`), `ff0A` 2672×1504 (`0x1354`) i `ff0B` 2496×1872 (`0x1432`). W sterowniku Windows `qccamrearsensor_primarySMIApp8992.sys` ścieżka `0x412186 → 0x41221A → 0x4125FC` czyta ten bajt. W Unicornie zmiana 0→1 w `ff01` dodaje jedną linię dolną i zmienia rezerwację 0→772 B. Test używa własnego DCC i sterownika. [Tabele RE9](../../camera-re9-20261204/pdaf2/evidence/dcc-and-clark-tables.txt) · [Replay RE5](../../camera-re5-20261130/evidence/sensor-registers.json)
- **[OWN-PROVEN]** Bazowy ELF Clark ma wyzerowane flagi we wszystkich trybach i nigdzie nie zapisuje `3123`. Re5, obecny w v21, ustawia flagę tylko dla 2, dopisuje `3123=1` dla 2 i `3123=0` dla 0/1/3/4/5/6. W Clark **już** jest `3121=1` oraz pozycja CID 1 / DT `0x36` / decode 2 dla 0/1/2/3/5/6. Globalny deskryptor strumienia zawiera tę trójkę pod offsetem ELF `0x56AA`. HFR 4 ma tylko RAW10 i CID 1 / DT `0x12`, `3121=00` pod `0x8390` oraz brak wpisów ROI `3150–3157` w tablicy trybu. Własne wejścia Windows nie zawierają odpowiednika 1336×752 przy 120 fps. [ELF Clark](../../camera-re3-20261130/evidence/clark-modes.json) · [Programy rejestrów](../../camera-re9-20261204/pdaf2/evidence/dcc-and-clark-tables.txt)
- **[OWN-PROVEN]** Smoke v21 dla obu proporcji zdjęć wybrał `New Res ID 0`, a wideo dało 0→2→0. W trybie 2 jest `supported 1 pdaf_ptr 0x0`, RDI CID 1 o `W=5344 H=2 stride=5344`, potem `PDAF_DIVERT type=9 used=0 capacity=21376 usable=0`. IFACE tworzy bufor z wyzerowanym `bytesused` i kopiuje deskryptor kolejki na divert, wstawiając numer klatki z ISP. Zero wyjaśnia odrzucenie przez obserwator. CSID `after CFG pkts=0` pochodzi sprzed startu obrazu. Oba zera pozostawiają stan pakietów fazy na przewodzie nierozstrzygnięty. [Logcat v21, zdjęcie 4:3](../../camera-12l-20261129/smoke-v21/logcat.txt#L1355) · [Zdjęcie 16:9](../../camera-12l-20261129/smoke-v21/logcat.txt#L13281) · [RDI i pierwszy divert](../../camera-12l-20261129/smoke-v21/logcat.txt#L45318) · [IFACE, inicjalizacja bufora](../../camera-re9-20261204/pdaf2/evidence/clark-native-buf-init.asm) · [IFACE, divert](../../camera-re9-20261204/pdaf2/evidence/clark-divert.asm)
- **[OWN-PROVEN]** Lokalny Windows ma gałąź EACA pod VA `0x4082BC–0x408326`. Zapisuje DT `0x36` na `0x408314–0x408316` i parę decode/mode `2/1` na `0x40831E`. Analogiczny rekord dla DT `0x12` to `0x4082A0–0x4082AA` w ścieżce z mode 1. Funkcja `0x41DA98–0x41DADE` z tych pól składa `(decode<<4)|2` dla mode 1, czyli `0x22`. Dla mode 3 składa dolne bity `3`. Jądro Android wpisuje `(decode<<4)|3`, a w v21 CID1/DT36 ma decode 2. Unicorn odtworzył lokalny konstruktor rekordów EACA dla wejścia RAW10 bez multipass oraz funkcję cfg. Wynik dla RAW10/top/bottom to odpowiednio `0x21/0x22/0x22`. [Replay CSID](tests/replay-csid.py) · [Lokalny disassembly Windows](evidence/windows-channel-assembly.txt) · [CSID v21](../../camera-12l-20261129/smoke-v21/dmesg.txt#L6924)
- **[EXTERNAL-ONLY]** Mapę „Windows CID 1 top, CID 2 bottom, oba VC0” traktuję jako hipotezę o stanie rejestrów po konfiguracji w docelowej sesji. Raport ET sam oznacza VC dla kanałów embedded jako hipotezę. Lokalny binarny kod Windows potwierdza deklaracje DT i sposób składania cfg. [CSI Receiver Register Spec, §5](../../camera-community-refs-20261204/ET-dev-ops_Lumia950XL-Camera/reverse-engineering/reports/CSI_RECEIVER_REGISTER_SPEC.md)
- **[INFERRED]** Jeśli pojawia się kompletna siatka przy `used=0`, trzeba udowodnić kontrakt długości, offset i pakowanie dla tej kolejki oraz mapowanie pozycji ROI per tryb. `3013` różni się między Windows a Clark 0–4, a `3150–3157` zależą od trybu. Zostawiłem istniejące wartości. Nieobecny lub zerowy ładunek przy poprawnym I²C może wynikać z braku pakietu, jego routingu, formatu lub widoczności DMA. Różnicę cfg można odizolować w trzecim przebiegu.

## Łatki i ryzyka

| Łatka | Działanie |
| --- | --- |
| [01 · Vendor](patches/01-pdafall-v22.patch) | `persist.camera.talkman.pdafall=1`, domyślnie 0. Zastosuj wariant `TALKMAN_PDAF_SENSOR_LAB=true` i pozostaw `pdaf=1`, `persist.camera.pdaf.enable=1` dla obserwacji Clarka. Wrapper waliduje strumień i LUT, kopiuje wszystkie tabele przed publikacją, ustawia końcowy `3123` i flagi. Dla HFR jawnie ustawia `3123=0`, żeby przejście z innego trybu wygasiło linię. Zachowuje `3121`, ROI, strumień obrazu, geometrię i CID każdego trybu. Na błędzie walidacji pozostaje dostępna ścieżka re5 według jej przełączników. Po włączeniu PDAFALL własny tor okien fazowych do silnika AF jest zablokowany przy inicjalizacji, także gdy v22 ma `pdafmotor=1`. Zmiany właściwości wymagają restartu demona. |
| [02 · Jądro, osobny boot](patches/02-kernel-pdafall-csi-rdi-lab.patch) | Sysfs `talkman_pdaf_csid_trace=1` dodaje odczyt cfg CID1 i licznika całkowitego przed ponowną CFG oraz przed RELEASE. `talkman_pdaf_rdi_trace=1` loguje ograniczoną liczbę ukończonych divertów VFE z RDI, z CID, sesją, strumieniem, ramką i geometrią płaszczyzny. `talkman_pdaf_csid_cfg22=1` zmienia **tylko** CSID0/CID1/DT36 z decode 2 przy kolejnej konfiguracji. Wszystkie trzy parametry są domyślnie 0. Do pierwszego A/B cfg22 zostaje 0. |
| [PDAF2 · istniejące łatki](../../camera-re9-20261204/pdaf2/README.md#łatki-v22-i-ryzyko) | Załóż obie do pełnej próby. `pdafdiag=1` daje `PDAF2_TABLE` i ograniczony zrzut RDI, a `talkman_pdaf_trace=1` daje `PDAF2_I2C`. Pozytywne `bytesused` może dojść przez dotychczasową ścieżkę fazy do `PDAF_SHADOW` dla dopasowanego BF. Przy zerze zrzut jest analizowany offline, bez przekazywania próbnej fazy do AF. |

[OWN-PROVEN] W v21 wszystko było włączone, ale kluczowy smoke nie mierzył treści pakietu. W dmesg v21 jest dziewięć wpisów CAMIF `0xa28`, skupionych w oknie przedniego aparatu, i jeden `0x80c8079e` po wideo. Opis prób v19 też odnotował ten wzorzec. Porównuj przyrost i czas błędów w tej samej scenie, nadaną sesję oraz rzeczywisty tryb. Regresja v21 oznacza `camera_props` i `camera_ab` jako niezgodne z oczekiwanym profilem właściwości, więc przy A/B zapisz pełne `getprop`. [Dmesg v21](../../camera-12l-20261129/smoke-v21/dmesg.txt#L6603) · [v19](../../camera-12l-20261129/all-fixes-v19-20261203/README.md) · [Regresja v21](../../android-19-port/regress-results/v21-20261204/result.md)

[INFERRED] Osobny RDI powinien uchronić wymiary PIX przed dolną linią, o ile sensor i CSID dostarczą właściwe DT i długość. W razie złego routingu grozi `0xa28`, utrata BF i narastający zapis VFE poza właściwy zakres IOVA. Sam rozmiar dodatkowego strumienia jest mały. Poniżej szacunek payloadu przy linii długości `W×5/4` (MB/s dziesiętne, bez narzutu CSI) oraz DMA przy maksymalnie jednym mapowaniu 21376 B na klatkę. To założenia do pomiaru, ponieważ faktyczny rozmiar pakietu z Clarka może się różnić.

| Clark | Geometria v22 przy fullraw=1 | Maks. fps z ELF | Szacunek CSI / DMA | Kontrola |
| --- | --- | ---: | ---: | --- |
| 0 | 5344×3744, JPEG 4:3 lub wycinek 16:9 | 23,95 | 0,160 / 0,512 | Podgląd, zapis JPEG i DNG. Szukać zaniku BF lub zatrzymania przechwytywania. |
| 1 | 4992×3744 | 14,95 | 0,093 / 0,320 | Oddzielna kolejka i geometria. Wybór 1 trzeba wykazać w logu. |
| 2 | 5344×3008 | 30,10 | 0,201 / 0,643 | Kontrola wideo i przejść 0→2→0. |
| 3 | 4664×2624 | 30,06 | 0,175 / 0,643 | Zmieniony ROI Clark. Sprawdzić rozmiar i indeks RDI. |
| 4 | 1336×752 HFR | 120,00 | 0 / 0 dodatkowe | Kontrola braku fazy. Hipotetyczny bufor 21376 B/kl. dałby 2,57 MB/s, lecz brak dowodu na zgodność strumienia i ROI. |
| 5 | 5344×3008 | 30,10 | 0,201 / 0,643 | Sprawdzić współbieżność z profilem HDR sensora. DT12 jest w CID2. |
| 6 | 4664×2624 | 30,10 | 0,175 / 0,643 | Sprawdzić typ RDI przy innym ROI i profilu HDR. DT12 jest w CID2. |

## Próba A/B dla Claude

Obraz v22 z obiema powyższymi łatkami i `pdaf2`. Telefon na statywie, zadbaj o światło pozwalające utrzymać czas poniżej 1/30 s poza HFR. Ustaw **DCIM/LumiaCameraTest** w aplikacji, bez SAF, Camera2, 1×, lampa i doświetlanie AF wyłączone. Pierwszą serię wykonaj z ukośną krawędzią i drobnym kontrastowym drukiem na środku w 0,30 m. Dla kontroli ładunku powtórz z celem w 5 m. W próbach pakietu można ustawić tę samą odległość ostrzenia w trybie ręcznym przed zamknięciem aplikacji i zachować wartość między uruchomieniami. Sprawdź kontrastowy AF w osobnym przebiegu z dotknięciem celu blisko i daleko. Wybór do zdjęcia i wideo ustaw w UI przed wywołaniem `start_pass`, żeby zrzut pierwszych klatek odpowiadał właściwej scenie.

```bash
adb root
adb wait-for-device
D=camera-re10-20261204/pdafall/phone
mkdir -p "$D"
P=org.lineageos.lumiacamera
C="$P/net.sourceforge.opencamera.MainActivity"
CS=/sys/module/msm_csid/parameters
AX=/sys/module/msm_isp_axi_util/parameters
SN=/sys/module/msm_sensor/parameters
adb shell getprop > "$D/props-before.txt"
adb shell 'sha256sum /vendor/lib/libmmcamera_mot_imx230_longexp.so /vendor/lib/libmmcamera2_iface_modules.so /vendor/lib/libtalkman_windows_af.so' > "$D/vendor-sha256.txt"
adb shell "mkdir -p /sdcard/DCIM/LumiaCameraTest &&
  test ! -L /sdcard/DCIM/LumiaCameraTest &&
  echo 1 > '$CS/talkman_pdaf_csid_trace' &&
  echo 1 > '$AX/talkman_pdaf_rdi_trace' &&
  echo 1 > '$SN/talkman_pdaf_trace' &&
  cat '$SN/talkman_sensor_temp'"
# Ostatnia wartość ma być N albo 0 zgodnie z temp2/03. W razie Y ustaw
# echo 0 do tego parametru przed próbą i zapisz odchylenie w raporcie.

start_pass() {
  local name=$1 all=$2 cfg22=$3 native=${4:-1}
  adb shell am force-stop "$P"
  adb shell dmesg > "$D/$name.dmesg-before.txt"
  adb logcat -b main -b system -b crash -v threadtime -T 1 > "$D/$name.logcat.txt" &
  CAPTURE_PID=$!
  adb shell "log -t PDAFALL_TEST START_$name
    setprop persist.camera.talkman.pdafall $all
    setprop persist.camera.talkman.pdafprobe 1
    setprop persist.camera.talkman.pdafbottom 1
    setprop persist.camera.talkman.pdaf 1
    setprop persist.camera.talkman.pdafdiag 1
    setprop persist.camera.talkman.pdafmotor 0
    setprop persist.camera.pdaf.enable $native
    stop cameraserver
    stop qcamerasvr
    echo $cfg22 > '$CS/talkman_pdaf_csid_cfg22'
    cat '$CS/talkman_pdaf_csid_cfg22'
    sleep 1
    start qcamerasvr
    sleep 2
    start cameraserver"
  adb shell getprop > "$D/$name.props.txt"
  adb shell 'pidof mm-qcamera-daemon; date +%s; cat /proc/uptime' > "$D/$name.clock.txt"
  adb shell input keyevent KEYCODE_WAKEUP
  adb shell wm dismiss-keyguard
  adb shell am start -W --ei android.intent.extras.CAMERA_FACING 0 -n "$C"
}

end_pass() {
  local name=$1
  adb shell am force-stop "$P"
  sleep 2
  adb shell log -t PDAFALL_TEST "END_$name"
  adb shell dmesg > "$D/$name.dmesg.txt"
  adb shell 'ls -lt /sdcard/DCIM/LumiaCameraTest' > "$D/$name.files.txt"
  kill "$CAPTURE_PID"
  wait "$CAPTURE_PID" 2>/dev/null || true
  rg -n -i 'PDAFALL|PDAF2_|PDAF_PROBE|PDAF_BOTTOM_LINE|PDAF_DIVERT|PDAF_SHADOW|PDAF_NIPS|PDAF_MOTOR|New Res ID|pdaf_ptr|sensor meta RDI|rdi_cid|missing configuration|Fatal signal' \
    "$D/$name.logcat.txt" > "$D/$name.markers.txt"
  rg -n -i 'PDAFALL|PDAF2_I2C|camif error|iommu.*(fault|abort)|page fault|frame id mismatch|overflow|CSID0.*(cid|after CFG)' \
    "$D/$name.dmesg.txt" > "$D/$name.kernel-markers.txt"
}
```

Dla każdego wiersza wykonaj `start_pass A-<scena> 0 0`, akcję, `end_pass A-<scena>`, po czym identyczną próbę `start_pass B-<scena> 1 0` i `end_pass B-<scena>`. Zrób też pary z sufiksem `-far` przy drugim celu. W B oczekuj `PDAFALL_TABLE rc=0 phase_mask=0x6f` i zgodnych `PDAF2_TABLE`. Nazwa sceny opisuje żądanie aplikacji. Pole `New Res ID` rozstrzyga tryb sensora.

| Scena | Akcja i oczekiwana różnica A → B |
| --- | --- |
| `preview` | Wizjer zdjęciowy przez 10 s bez migawki. Oczekiwany 0. W A `supported=0 reg3123=0`. W B `supported=1 reg3121=1 reg3123=1`, I²C `rc=0`, RDI CID 1 i divert w aktywnym wizjerze. |
| `photo43` | Zdjęcie JPEG 4:3, maks. rozmiar, 5 s podglądu, dotknij celu i zrób JPEG, odczekaj 5 s. Oczekiwany 0 i JPEG 4992×3744. Sprawdź efekt na wizjerze przed migawką, sesję przechwytywania i powrót. Powtórz JPEG+DNG jako `raw43`. |
| `photo169` | JPEG 16:9, maks. rozmiar, ta sama kolejność. W v21 0 → JPEG 5344×3008. Jeżeli wybierze 2, oczekuj w A i B dodatniego zapisu linii. Zapisz oba rzeczywiste tryby i nie łącz prób o różnych trybach. |
| `video` | 1080p, domyślne FPS jak w smoke. 5 s wizjera, nagraj 10 s, zatrzymaj i poczekaj 5 s. Oczekiwane 0→2→0. W A tylko 2 uzbrojony, w B oba. Po 2 sprawdź przyrost RDI i poprawność podglądu po zatrzymaniu. Gdy nie wybrano 2, powtórz obie strony dla 4K30. |
| `hdr`, `video4k`, `hfr` | Osobne pary dla HDR zdjęcia, 4K i najwyższych dostępnych FPS w UI. Przy trybie 4 oczekuj `reg3121=0 reg3123=0 supported=0` i CID1/DT12. Zapisz również działanie kontrastowego AF. Jeżeli UI nie wybiera 1/3/4/5/6, oznacz odpowiednie indeksy jako nieosiągnięte i zachowaj żądania aplikacji. Do pokrycia tych indeksów potrzeba profilu HAL, który rzeczywiście wybierze dany indeks. |

Można odtworzyć znane sceny przez lokalny `windows-ref-tools/android_ab_series.py --series smoke` i skorzystać z planu `python3 -B camera-re7-20261203/abkit/ab_kit.py plan pdaf-bottom`. Przy próbie `cfg22` liczy się ta sama ścieżka i ten sam program sensora. Po stabilnym B powtórz `start_pass C-preview 1 1` oraz `start_pass C-video 1 1`, po każdym właściwe `end_pass`. Oczekuj `PDAFALL_CSID ... wanted=0x22 cfg=0x22` zamiast `0x23`. Rozszerz C na pary zdjęciowe, jeśli B i C utrzymały obraz. Wróć do B z cfg 0, potwierdź odtwarzalność różnicy. Jeśli jest I²C, lecz brak trasy RDI, wykonaj też kontrolę `start_pass D-preview 1 0 0` i `start_pass D-video 1 0 0` dla wpływu flagi stock PDAF.

### Kryteria i odczyt danych

1. **Sensor i odbiornik.** `PDAF2_I2C reg3121=1 reg3123=1 rc=0` w faktycznie wybranym trybie B oraz `PDAFALL_CSID cfg=0x23` (B) lub `0x22` (C). W `PDAFALL before CFG/RELEASE` oczekuj dodatniego `pkts` po streamie z porównywalnymi `ecc/crc`. Policz unikalne ukończone `PDAFALL_RDI` dla CID 1 i tej samej sesji oraz DT `0x36` z LUT. Liczba zdarzeń ma być większa od zera. To dolne ograniczenie liczby **buforów** RDI z powodu ograniczenia logów. Sterownik nie ma zweryfikowanego osobnego licznika MIPI `pkts` per CID. Same ukończenia DMA nadal wymagają sprawdzenia treści.
2. **Ładunek.** `PDAF_DIVERT used>0 usable=1` i `PDAF_SHADOW` z tą samą klatką i sesją BF są wynikiem gotowego toru. Przy `used=0` zachowaj `PDAF2_DIVERT mapped=1` i wszystkie rekordy `PDAF2_RDI`. Porównaj near/far w tej samej geometrii, zawartość obu indeksów, powtarzalność nagłówka i mapy faza/confidence. Przy ręcznie stałym DAC i wyraźnie przesuniętym celu szukaj powtarzalnego rozkładu fazy zależnego od defokusu. Same zera, zgodność pojedynczego hasha bez reakcji na scenę i losowe wysokie confidence są za słabe. Jeżeli `mapped=0`, zapisz długość, typ, flags i geometrię z obu logów. Dopiero ten wynik określi, jaki zakres mapowania zbadać w IFACE.
3. **Przypisanie przyczyny.** Brak zapisu I²C po prawidłowej tablicy kieruje do wyboru/programowania trybu. Brak RDI mimo udanego I²C kieruje do deklaracji, CFGu i routingu. Zależność od `cfg22` przy niezmienionych ustawieniach rozstrzyga wpływ tego bitu w torze Android. Znaleziony poprawny payload przy `used=0` rozstrzyga błąd kryterium długości w kolejce. Jeśli I²C i RDI są, lecz oba ustawienia cfg dają zerowe lub niepowtarzalne mapy, potrzeba pomiaru nagłówka DT36 i długości na CSI w trakcie streamu (sprzętowy analizator lub zweryfikowany filtr rejestru capture dla tej rewizji). Taki pomiar rozdzieli brak pakietu sensora od problemu DMA i parsowania. W HFR taki pomiar i potwierdzony program ROI są przesłankami do zaprojektowania nowej trasy. W obecnym teście HFR pozostaje kontrolą kontrastową.
4. **Stabilność.** Brak nowych CAMIF `0xa28`, przepełnień, faultów IOMMU i restartów demona w porównaniu z parą A. Sprawdź płynność wizjera i odtwarzanie pliku, ostrość przy dotknięciu bliskiego/dalekiego celu oraz brak `PDAF_MOTOR/PDAF_NIPS` w próbach. Przerwij B lub C po pierwszej serii nowych błędów i zachowaj logi przed restartem.

Dekodowanie zrzutu używa istniejącego kodu RE3. Skrypt wypisuje osobno kandydatów 965 i 772 B. `--offset` można podać wielokrotnie, np. dla zmierzonego offsetu wiersza. Wynik zawiera nagłówek, FNV, liczbę komórek o wysokim confidence oraz mapę faza/confidence.

```bash
W=camera-re10-20261204/pdafall
mkdir -p "$W/build"
cc -std=c11 -O2 -Wall -Wextra -Werror \
  -Iandroid-19/device/msft/talkman/camera/windows_af \
  "$W/tests/decode-rdi.c" -o "$W/build/decode-rdi"
python3 -B "$W/tests/read-rdi.py" "$D/B-preview.logcat.txt" > "$D/B-preview.phase.txt"
```

Po próbie przywróć bazowy profil diagnostyczny z kontrastowym AF. Gdy cofnięcie dotyczy stabilności wideo, ustaw również `pdafprobe=0`, `pdafbottom=0` i `persist.camera.pdaf.enable=0` przed restartem.

```bash
adb shell am force-stop "$P"
adb shell "stop cameraserver
  stop qcamerasvr
  setprop persist.camera.talkman.pdafall 0
  setprop persist.camera.talkman.pdafmotor 0
  setprop persist.camera.talkman.pdafdiag 0
  echo 0 > '$CS/talkman_pdaf_csid_cfg22'
  echo 0 > '$CS/talkman_pdaf_csid_trace'
  echo 0 > '$AX/talkman_pdaf_rdi_trace'
  echo 0 > '$SN/talkman_pdaf_trace'
  sleep 1
  start qcamerasvr
  sleep 2
  start cameraserver"
```

## Weryfikacja offline i integracja

- Obie łatki mają `patch -p1 --dry-run --fuzz=0` na v21. Re5 jest już w v21. Sprawdziłem dwie kolejności `pdaf2 + gainstats → pdafall` i `pdafall → gainstats + pdaf2` na kopiach, ze sprawdzeniem identycznych plików po nałożeniu. Współdzielony plik to wrapper. Wśród pozostałych wymienionych łatek re8/re9 brak przecięcia ścieżek z PDAFALL. Temp2/03 wyłącza sampler. Ślad I²C z pdaf2 jest w `msm_sensor.c`, osobno od naszej zmiany w CSID/VFE. Hill pozostaje osobną propozycją. Dodatkowa próba całego stosu w kolejności re8 → re9 → PDAFALL ujawniła konflikt `flash2/03` z drugim hunkiem `toneidx2/01` w `windows_aec/aec_live.c`. Obie łatki PDAFALL nadal weszły bez fuzz. [Zapis próby stosu v22](evidence/v22-stack.txt)
- Kompilacje pojedynczych jednostek wrappera i AF dla ARM32 przeszły osobno i ze stosem oczekujących zmian. Osobna kompilacja GCC AArch64 `msm_csid.c` i `msm_isp_axi_util.c` korzysta z istniejących komend w KERNEL_OBJ i zapisuje obiekty w tym katalogu wynikowym. 
- Harness RE5/Unicorn na własnym ELF pokrywa indeksy 0–6, wycofanie do profilu re5, odrzucenie uszkodzenia późnego wpisu LUT i tablicy bez częściowej publikacji oraz współpracę z geometrią Windows przy fullraw. Replay DCC i pakowania/ROI Windows zgadza się bajtowo z zachowanymi wynikami. Test RE3 sprawdził 1024 fazy, granice pakietu i kalibrację. Próby sprzętowe i rozstrzygnięcie układu DMA są po stronie Claude.
  
Całość testów offline można powtórzyć przez `bash camera-re10-20261204/pdafall/tests/offline.sh`.

[Wyniki weryfikacji](evidence/offline-verification.txt) · [Test ARM32 na ELF Clark](tests/replay-wrapper.py) · [Test integracji i kompilacji](tests/verify.py)
