# Lumia 950 RM-1104 · podział wzmocnienia i EIS

[Łata podziału gainu](patches/01-wingainsplit.patch) przenosi cyfrowe wzmocnienie tylnego IMX230 do istniejącego toru VFE. Jest domyślnie wyłączona. Dla EIS wynikiem jest projekt doświadczalny i werdykt wykonalności. Clark ma tor EIS 2.0 i drogę z żyroskopu Androida, ale na Talkmanie trzeba potwierdzić synchronizację próbek z klatką i rzeczywisty wariant skalowania oraz warpu.

## Łata i włączenie

| Przełącznik | Działanie |
| --- | --- |
| `TALKMAN_WINGAINSPLIT_LAB=true` | Wybiera istniejący wariant budowany ze źródeł `libmmcamera_mot_imx230_longexp`. Ten sam wariant wybiera istniejący `TALKMAN_PDAF_SENSOR_LAB=true`. Przy standardowych flagach moduł nadal pochodzi z przypiętego pliku ROM-u. |
| `persist.camera.talkman.wingainsplit=1` | Włącza podział w źródłowym module sensora. Brak wartości lub `0` daje drogę Clark. Właściwość jest odczytywana raz na proces przy pierwszym załadowaniu, więc do A/B trzeba wznowić `qcamerasvr`. |
| `persist.camera.talkman.wineis=1` | Właściwość przewidziana w projekcie EIS z domyślnym `0`. Bieżące artefakty jej nie odczytują. |

Łata dotyczy tylko dwóch plików pod `camera/sensors/imx230_long_exposure`. Kopie są w [src](src/). Wybór osobnej flagi kompilacji pozwala zachować przypięty moduł w domyślnym obrazie v17. Przy łączeniu z RE5 wybierz już używaną flagę PDAF. Obie kolejności nałożenia łat dały bajtowo identyczne źródła po przejściu `--fuzz=0`. [Weryfikacja](evidence/patch-check.txt)

## GAIN · PROVEN

- Windows S1 z ręcznym ISO i stałą bazą EXIF 50 ma dla ISO 400/1600/3200 odpowiednio `(AG, DG sensora, DG ISP) = (8,1,1)/(8,1,4)/(8,1,8)` w makernote. `qccamcore8992.sys` VA `0x53997A/0x539984/0x53998E`, plik `0x138D7A/0x138D84/0x138D8E`, odczytuje osobne pola Q8 `+0x14/+0x18/+0x1C` jako AG, DG i `DigitalGainISPPreStats`. Linie embedded w tych zdjęciach dotyczą innej klatki. Dane S1 potwierdzają podział raportowany dla zdjęcia. Nie przypisuję ich kodów rejestrów do klatek S1. [Makernote S1](../../../outputs/windows-ref-session/analysis/R08-R02-wzmocnienie-nr.md) · [WinCore](../../camera-re4-20261130/flashhdr/evidence/core-flash.asm)
- Clark `libmmcamera_mot_imx230.so` plik i VA `0x10E8` oblicza AG z kwantyzacją `floor(512 - 512/min(g,8))` dla `g≥1`, maksymalnie kod 448. Standardowy wynik dla 32×/64× to `(8,4,1)/(8,8,1)`. Kandydat uruchamia ten sam kalkulator. Dla obsługiwanego wejścia 1–126,78125× zostawia kod AG i liczbę linii, ustawia DG sensora w Q8 na `0x0100` i oddaje `g/AG_rzeczywiste` w polu float `digital_gain`. Dotyczy też reszty po kwantyzacji poniżej 8×. Wejścia poza tym zakresem przekazują wynik Clark. [Replay kalkulatora](evidence/gain-replay.json)
- `libmmcamera2_sensor_modules.so` VA/plik `0x1A204` wywołuje kalkulator, a `0x1A2C0–0x1A2C8` zachowuje pole ISP z wyniku `+0x14` w stanie `+0x50`. Rozdział rejestrów odbywa się w oryginalnym `fill` sensora `0x125C`, który zapisuje FLL `0340/0341`, coarse `0202/0203`, AG `0204/0205`, cztery pary DG `020E–0215`. Porównanie całych list rejestrów OFF/ON wykazało różnice ograniczone do tych czterech par, także przy długiej integracji i przejściu na oryginalny `fill` z `longexp=0`. Clark może pominąć ponowny zapis na I²C przy identycznym AG/DG/coarse (`0x1B568–0x1B578`). Drogę ISP wywołuje osobno, m.in. `0x11E40/0x14C8A` → `sensor_util_set_digital_gain_to_isp` (`0x69FC`, operacja odczytu submodułu i wysyłka zdarzenia modułowego `0x20` przy `0x6A74–0x6ACC`). Zmiana samego ISP DG powinna być widoczna w VFE przy stałych rejestrach sensora. [ABI sensora](../../camera-feature-restore/long-exposure-audit.md) · [Kompilacja i replay](evidence/gain-build.txt)
- **VFE.** `libmmcamera_isp_demux40.so` plik/VA `0x2118` pobiera float z payloadu zdarzenia, ogranicza od dołu do 1 i zapisuje wewnętrzny gain przy `0x2172`. `0x22F0` na triggerze mnoży go przez globalny gain chromatix i cztery współczynniki kanałów. Limit najwyższego kanału to 31,9 (double spod `0x2720`). Przy przekroczeniu funkcja rozdziela mnożnik na gain efektywny i resztę przechowywaną w stanie `+0x6C`. Pola zapisu VFE od `0x424` mają cztery 12-bitowe współczynniki Q7. Replay oryginalnego kodu z globalnym 1,1 i balansem 1/1/1/1, na granicy kolejki VFE, dał 141/563/1126/2231 na kanał przy total 8×/32×/64×/126,78125×. Próba 40× na samym wejściu ISP wymusiła limit (4083 Q7) i resztę >1. `demux40_fetch_demux_gain` przy `0x21E8` oddaje cztery rzeczywiste mnożniki kanałów ze stanu `+0x40`. Dalsze wykorzystanie reszty `+0x6C` do mnożenia pikseli lub kompensacji statystyk pozostaje niepotwierdzone. Historyczny obserwator widział globalny 1,1 i efektywny DG 1 w istniejących sesjach. [Replay VFE](evidence/vfe-replay.json) · [Obserwator i logi](../../camera-parity-20261113/full-plan/isp-prestats-20261116/)
- **CPP.** `libmmcamera2_cpp_module.so` plik/VA `0x900C` kopiuje `AEC.real_gain` z payloadu `+4` do triggera `+4` przed rozdziałem sensora. Lux jest kopiowany osobno przy `0x9014`. Ręczne AE ma osobne wejście `0x8D98–0x8DA4`. ASF `0x157F0` i WNR `0x17F34` przy selektorze gain sterowane są wartością triggera. Przeniesienie 4×/8× do Demux40 nie dodaje mnożnika w CPP ani nie sprowadza triggera 32×/64× do 8× dla tego samego zdarzenia AEC. Dobór progu zależy od chromatix i ostatniej aktualizacji przyjętej przez strumień. [RE4 CPP](../../camera-re4-20261130/detail/README.md)
- **AEC i statystyki.** Dotychczasowy `windows_aec/aec_live.c` używa oryginalnych odpowiedzi AEC i publikuje `real_gain = ag*dg/65536` z wyniku Windows, osobno linie i czas ekspozycji. W wejściu dla oryginalnego silnika przesyła bieżący PROGRAM i fizyczne AG/DG z niego oraz kopie BG/BHIST. `original_awb_engine.h` przetwarza BG/BHIST przez oryginalne `0x493368/0x493A2C`, podaje czas i fizyczne składowe gainu w `statistics+0x48/4C/50`; `gain_cap_q8=256` to osobne wejście istniejącego mostu. Kod portu w tym miejscu nie przeskalowuje koszyków o DG VFE. Łata nie podmienia workerów, parametrów LED, zwrotnego stanu AE, capów sensora, LL/VT/FLL ani przeliczenia czasu. [Tor AEC](../../android-19/device/msft/talkman/camera/windows_aec/README.md) · [Kod wejścia statystyk](../../android-19/device/msft/talkman/camera/windows_awb/original_awb_engine.h)

## GAIN · INFERRED i ryzyko

- Podział zachowuje iloczyn wzmocnień **przed** fabrycznym mnożnikiem VFE, kwantyzacją, klipowaniem i zmianą krzywych. Przy stałym czasie RAW powyżej 8× ma korzystać z większego zapasu świateł względem DG sensora, a cyfrowa jasność obrazu wraca później. Oczekuję różnic w rozkładzie szumu, klipowaniu, poziomie czerni i reakcji WNR/ASF. Sam transfer cyfrowego mnożnika nie poprawia SNR sensora. Wartość progowa CPP może pozostać ta sama przy innym sygnale wejściowym. Klatki z bardzo szybkim przejściem gainu mogą mieć osobne opóźnienie DG VFE i fizycznego AG. Test wyjścia nie powinien opierać się na samym ISO EXIF ani standardowym `POST_RAW_SENSITIVITY_BOOST`.
- **Kompensacja statystyk pozostaje do rozstrzygnięcia.** Replay udowadnia wielkość programu Demux, bez pomiaru tapu BG/BHIST i ekspozycji przypisanej do tych statystyk. Jeśli statystyki są za cyfrowym wzmocnieniem i odpowiadają tej samej klatce, wzrost DG wpływa na ich poziom i liczbę nasyconych próbek mimo AG×DG sensora = 8. Jeśli są przed wzmocnieniem, oryginalny AEC może dostać ciemniejszy histogram z zachowanym celem całkowitego gainu. Najpierw porównaj BG/BHIST przy identycznym czasie i świetle, przy 8→32→64× i z DG VFE sparowanym przez identyfikator sesji i klatki. Dopiero wtedy można określać domenę wejścia Windows. Odwrócenie cyfrowego gainu wymaga uwzględnienia offsetu czerni i rebinu BHIST. Nie odzyska obciętych pikseli ani próbek odrzuconych przez próg statystyk. Łata przekazuje statystyki w domenie dostarczonej przez Clark. Przy oscylacjach AE, zmianie AWB lub zapętleniu na capie próba pozostaje laboratoryjna. Osobne ścieżki krótkiej ekspozycji iHDR, przedbłysku i reprocess/ZSL wymagają pomiaru sprzętowego, nawet gdy ABI kalkulatora działa w trybach zwykłych.
- **ARC to osobny potok.** Domyślne `windowsarc=1` oznacza, że udany JPEG ARC nie korzysta z gainu Demux. `talkman_icarosd.c:derive_gains()` otwiera bezpośrednio Clark i wyprowadza składowe z ISO/50 albo przyjmuje dwie składowe od wywołującego z DG ISP równym 1. `arc_inputs=1` samo nie zmienia źródła tych gainów. Po włączeniu podziału używaj natywnego JPEG do testu jasności. JPEG ARC przy ISO >400 może być za ciemny albo wzmacniany niewłaściwą drogą. Integracja wymaga transportu trzech składowych z danego RAW do ARC. Przy identycznym AG/DG/coarse wiele kolejnych żądań może mieć różny DG ISP, więc `requested_q8` z PROGRAM lub ostatni log VFE nie są dowodem przypisania do RAW. [Przepływ ARC](../../android-19/device/msft/talkman/camera/windows_arc/talkman_icarosd.c)

## EIS · PROVEN

| Etap | Dowód |
| --- | --- |
| LumiaDeviceMFT → sterownik | `LumiaDeviceMFT.dll` VA `0x10006636/0x10006672`, plik `0x5A36/0x5A72`, odrębne kontrolki KS dla stabilizacji wideo i OIS. Parser `DefaultCrop` VA `0x100282BC–0x10028310`, plik `0x276BC–0x27710`, czyta `Width/Height/X/Y`. Z tego parsera nie wynika domyślna wartość na sesję. [RE5](../../camera-re5-20261130/sections/stabilizacja.md#proven--eis-geometria-i-metadane) |
| AVStream | `qccamavs8992.sys` VA `0x4A8244`, plik `0x8C844`, zaczyna od wyłączenia EIS i DIS. Dla bitu `0x08` przechodzi przez tabelę VA `0x4410D8`, plik `0x404D8`, i wywołuje EIS dla 1408×792→1280×720 oraz 2112×1188→1920×1080. Replay dla wejścia 3840×2160 wywołał tylko wyłączenia. Tabela nie ma 4K. `0x04` przy 2112×1188 uruchomił DIS, czyli osobną gałąź. [Replay](evidence/eis-replay.json) |
| Margines WinCore | `qccamcore8992.sys` VA `0x5574B8`, plik `0x1568B8`, liczy połówki różnic wymiarów i skalę `(p+virtual)/p`, gdzie `p=min(dx/W,dy/H)`. Dla 1080p wejście daje po 96 i 54 px fizycznego zapasu na stronę. Przy `virtual=0` w strukturze zwraca 48 i 27, czyli pola wewnętrzne algorytmu, nie położenie krawędzi wyjściowego nagrania. [Replay i disassembly](evidence/eis-replay.json) · [WinCore](../../camera-re5-20261130/evidence/ois-core-margin.asm) |
| Okna żyroskopu | Ten sam kod pyta o granice RS i 3DR dla tego samego frame ID przez sloty `+0x220/+0x224`, odpowiednio VA `0x557692/0x557798` i plik `0x156A92/0x156B98`. Przekazuje start i koniec jako osobne 64-bitowe znaczniki do pobrania przez `+0x654` przy VA `0x5576F6/0x5577F8`, plik `0x156AF6/0x156BF8`. Rekord ma 24 B, X/Y/Z i timestamp na `+0x10`. Bufory są osobne, po `0x168` B. Świeży replay oryginału z syntetycznym dostawcą wykazał przekazanie obu różnych okien bez zmiany bitów i jeden rekord w każdym buforze. Emulacja kończy się przed wyliczeniem macierzy. [Replay](evidence/eis-replay.json) |
| Źródło i wydanie macierzy | WinCore wiąże `GyroService` z ADSP. Ślady kodu otwierania, startu i żądania timestamp to VA/plik `0x424FE4/0x243E4`, `0x4250B2/0x244B2`, `0x4250B8/0x244B8`. Przy braku próbek WinCore ma osobną gałąź błędu. Kod VA `0x4381F0–0x438236`, plik `0x375F0–0x37636`, sprawdza numer klatki w buforze i kopiuje dziewięć słów macierzy. Sama obecność serializacji nie daje per-tryb macierzy optycznej. [Odwołania](../../camera-re5-20261130/evidence/ois-core-xrefs.txt) · [Odczyt macierzy](../../camera-re5-20261130/evidence/ois-core-4381f0.asm) |

### Android · wykonalność i blokady

1. **Transport żyroskopu jest dostępny po stronie AP.** `sensors/sensors_hal.c` czyta ICM przez I²C i wystawia `TYPE_GYROSCOPE` w rad/s, z minimum deklarowanym 5 ms, bez FIFO. Stempel `CLOCK_BOOTTIME` pochodzi z hosta po odczycie I²C. Clark ma `sensor_native_init` VA/plik `0xC1A4`, import ścieżki SensorManager i odczyt właściwości `persist.camera.gyro.android` (VA/plik `0x93E6–0x93F6`, ciąg `0x2F898`, domyślne `0`). Funkcja `dsps_open` VA/plik `0x9D28` zwraca stale −1, więc bezpośrednia droga przez tę funkcję w tym blobie nie zapewnia próbek ADSP. `libsensor1.so` eksportuje GYROBUF/GYROINT, ale same eksporty nie potwierdzają urządzenia, usługi QMI, zegara ani routingu IMU w obrazie v17. Pierwszeństwo ma mierzalne źródło Androida. [HAL sensorów](../../android-19/device/msft/talkman/sensors/README.md) · [Shim SensorManager](../../android-19/device/msft/talkman/libshims/libsensor/SensorManagerCompat.cpp)
2. **Czas jest blokadą dla RS.** HAL3 pobiera `CAM_INTF_META_SENSOR_TIMESTAMP`, przekazuje ekspozycję i warunkowo `CAM_INTF_META_SENSOR_ROLLING_SHUTTER_SKEW`, a źródło czasu deklaruje `UNKNOWN`. W kernelu `msm_isp_get_timestamp` zapisuje zegar monotoniczny dla bufora oraz czas ścienny dla zdarzenia. To nie dowodzi, którego pola używa Clark do tej klatki, ani czy stempel wskazuje pierwszy wiersz ekspozycji. Do diagnozy trzeba zapisać SOF/bufor/result oraz czas BOOTTIME i MONOTONIC, wyznaczyć przesunięcie i odczyt wierszy z ruchomego celu, sprawdzić bias i osie względem sensora/obrotu 90°. Zbadać opóźnienie i jitter I²C, brakujące próbki oraz reset po suspend/flush. [Metadane HAL3](../../android-19/device/msft/talkman/camera/QCamera2/HAL3/QCamera3HWI.cpp#L1850) · [Czas jądra](../../android-19/kernel/mmo/msm8994/drivers/media/platform/msm/camera_v2/isp/msm_isp_util.c#L335)
3. **Tor Clark to pierwszy kandydat.** `libmmcamera2_stats_modules.so:eis2_process` VA/plik `0x29718` oraz `libmmcamera2_is.so:eis2_stabilize_frame` `0x42E8` dają istniejący silnik. Stats ma osobne logi offsetów RS i 3D (`0x37AC1/0x37AFE`). Biblioteki C2D i CPP mają odbiorców `DIS_UPDATE` przy VA `0x4EF4/0x94C0`. HAL3 wybiera EIS 2.0 przy obecnej deklaracji możliwości i braku deklarowanego OIS. `persist.camera.eis.enable` ma fallback 0 w kodzie i startową wartość 1 w bieżącym `system.prop`. Wyłączenie fizycznego OIS nie usuwa automatycznie jego deklaracji z możliwości. Obecny Camera2 result deklaruje `VIDEO_STABILIZATION_MODE=OFF` niezależnie od przekazania `DIS_ENABLE`. Samo wymuszenie `camera.is_type=4` również nie potwierdza włączonego warpu. [Bramka i konfiguracja](../../android-19/device/msft/talkman/camera/QCamera2/HAL3/QCamera3HWI.cpp#L1008) · [Wartości v17](../../android-19/device/msft/talkman/system.prop#L41)
4. **Projekt następnej próby.** Bramkować `wineis` na tylnym IMX230, wideo 1920×1080 przy maks. 30 fps i cyfrowym zoomie 1×. Najpierw obserwacja kontrolki, strumienia, zegarów i źródła gyro. Zmierzyć rzeczywistą negocjację overscan 2112×1188, przekazanie macierzy dla frame ID oraz rozmiar i chwile prezentacji wyjścia 1920×1080. Na czas tej próby odizolować OIS przez istniejący standby. Stan szablonu Camera2 jest pomocniczy. Parametry RS/3DR z Windows należy odczytać z providerów `+0x220/+0x224` z danymi trybu 1080p, odzyskać osie, bias i układ współrzędnych macierzy, a następnie porównać macierze i piksele na sparowanych klatkach. Dopiero po tym wyznaczyć spójny kontrakt oznaczania stabilizacji w metadanych wyniku. 720p jest drugą potwierdzoną geometrią Windows, z osobną kalibracją. 4K i HFR zostają poza bramką.
5. **Warp zapasowy.** Jeżeli Clark nie negocjuje overscan lub nie udostępnia właściwej transformacji, HAL3 potrzebuje prywatnych buforów YUV 2112×1188 przed docelowym Surface enkodera. Alternatywny prototyp aplikacji wymagałby oddzielnego Surface wejściowego Camera2 i przekazania wyniku z EGL do Surface MediaCodec z oryginalnym PTS. Strumień 1080p już przycięty do kadru nie zawiera potrzebnego marginesu. Buforuj rotacje próbek w monotonicznym pierścieniu. Interpoluj granice dwóch okien, całkuj prędkość w kwaternion, wygładź tor 3D i dla RS użyj orientacji w połowie integracji każdego wiersza. Jeśli stempel oznacza początek ekspozycji pierwszego wiersza, środek dla wiersza `y` to `t0+ET/2+y·skew/(H−1)`. Mapuj współrzędne przez skalibrowane `K·R·K⁻¹`, z transformacją zmienną per wiersz lub pas obrazu, ograniczoną do marginesu, bez powielania krawędzi. GPU korzysta z EGLImage/Surface tylko po udanym imporcie właściwego formatu i obsłudze fence. Próba CPU/NEON wymaga pomiaru stride i kosztu kopiowania. Same dwa ścisłe NV12 to około 206 MB/s odczytu/zapisu przy 30 fps przed filtracją i bez dodatkowych kopii. Kolejka musi być ograniczona, zwolnić bufory na flush i dla utraty okna użyć centralnego cropu z zachowaniem PTS. Bez ustalonego routingu zegara, kalibracji, rzeczywistego bufora zapasu i pomiaru 30 fps nie ma podstaw do włączenia `wineis`. Ten wariant daje projekt podobnego EIS. Równoważność z Windowsem wymaga porównania macierzy i obrazu.

## Weryfikacja offline

Z katalogu `work`:

```bash
o=camera-re6-20261203/gain-eis
bash "$o/tests/check_patch.sh"
bash "$o/tests/native.sh" > "$o/build/gain-check.json"
cmp "$o/build/gain-check.json" "$o/evidence/gain-replay.json"
bash "$o/tests/native.sh" --pdaf > "$o/build/gain-pdaf-check.json"
cmp "$o/build/gain-pdaf-check.json" "$o/evidence/gain-replay.json"
python3 -B "$o/tests/replay_vfe.py" > "$o/build/vfe-check.json"
cmp "$o/build/vfe-check.json" "$o/evidence/vfe-replay.json"
python3 -B "$o/tests/replay_eis.py" > "$o/build/eis-check.json"
cmp "$o/build/eis-check.json" "$o/evidence/eis-replay.json"
```

Dwie jednostki ARM32 skompilowano osobno i połączono z lokalnymi bibliotekami ROM-u z `--no-undefined`. Replay z ładowarką RE4 porównał standardowy Clark i podział w 36 wektorach z trzema długościami, także z opcjonalną łatą PDAF. OFF pokrywa całą strukturę kalkulatora i bloki zapisów, a ON wszystkie bajty rejestrów poza DG sensora. Test niezależnego `longexp=0` pokrywa wyłącznie akceptowane krótkie integracje. Bazowe źródło bez łaty oblało test wymaganego iloczynu gain na pierwszym niecałkowitym wejściu. Oryginalny replay negocjacji i marginesu RE5 daje identyczne dane. Nowa próba okien kończy się przed wyliczeniem macierzy Windows. Żaden test nie mierzył obrazu na telefonie. [Build](evidence/gain-build.txt) · [Bazowy błąd testu](evidence/gain-red.txt) · [Łączenie z PDAF](evidence/gain-with-pdaf.txt)

## Plan prób na telefonie po wgraniu wariantu laboratoryjnego

Polecenia poniżej są przeznaczone do osobnej sesji właściciela na userdebug. W Aparacie 9653 wybierz Camera2, wyłącz zapisy źródeł i Living Images. Wybierz **`DCIM/LumiaCameraTest`** jako jedyny folder zapisu JPEG, DNG i wideo. Przy SAF wskaż ten katalog pod DCIM. Przed każdą serią potwierdź ścieżkę w ustawieniach i na liście plików. Ustaw statyw, stałą ostrość i WB, bez lampy, HDR, Rich Capture i zoomu. Nie zmieniaj geometrii sensora, ustawień gammy, LSC, WNR/ASF i PDAF między A/B.

```bash
o=camera-re6-20261203/gain-eis
pkg=org.lineageos.lumiacamera
mkdir -p "$o/phone"
adb root
adb wait-for-device
adb shell getprop ro.product.device
adb shell mkdir -p /sdcard/DCIM/LumiaCameraTest
adb shell ls -ld /sdcard/DCIM/LumiaCameraTest
adb shell ls -lt /sdcard/DCIM/LumiaCameraTest > "$o/phone/files-before.txt"
adb shell getprop > "$o/phone/properties-before.txt"
adb shell dumpsys media.camera > "$o/phone/camera-before.txt"

keys=(persist.camera.talkman.wingainsplit persist.camera.talkman.longexp
      persist.camera.talkman.windowsarc persist.camera.talkman.windowsae
      persist.camera.talkman.ackdiag persist.camera.talkman.ispgaincap
      persist.camera.talkman.aecprobe
      persist.camera.talkman.ois persist.camera.eis.enable
      camera.is_type persist.camera.gyro.android
      persist.camera.stats.debug persist.camera.hal.debug)
: > "$o/phone/restore.tsv"
for k in "${keys[@]}"; do
    value=$(adb shell getprop "$k" | tr -d '\r')
    printf '%s\t%s\n' "$k" "$value" >> "$o/phone/restore.tsv"
done

close_camera() { adb shell am force-stop "$pkg"; }
open_camera() { adb shell am start -a android.media.action.STILL_IMAGE_CAMERA -p "$pkg"; }
restart_camera() {
    local old now state
    old=$(adb shell pidof mm-qcamera-daemon | tr -d '\r')
    adb shell setprop ctl.restart qcamerasvr || return
    for attempt in {1..15}; do
        now=$(adb shell pidof mm-qcamera-daemon | tr -d '\r')
        state=$(adb shell getprop init.svc.qcamerasvr | tr -d '\r')
        if [[ -n "$now" && "$now" != "$old" && "$state" == running ]]; then return 0; fi
        sleep 1
    done
    return 1
}
gain_phase() {
    close_camera || return
    adb shell setprop persist.camera.talkman.wingainsplit "$1" || return
    adb shell setprop persist.camera.talkman.windowsae "$2" || return
    restart_camera && open_camera
}

close_camera
adb shell setprop persist.camera.talkman.longexp 1
adb shell setprop persist.camera.talkman.windowsarc 0
adb shell setprop persist.camera.talkman.ackdiag 1
adb shell setprop persist.camera.talkman.ispgaincap 1
```

W drugim terminalu uruchom przechwytywanie przed każdą fazą i zmień `FAZA`. Brak opcjonalnego markera z blobu nie wystarcza do rozpoznania aktywnego trybu.

```bash
o=camera-re6-20261203/gain-eis
FAZA=GA
adb logcat -b main -b system -b crash -v threadtime -T 1 |
    tee "$o/phone/log-$FAZA.txt" |
    grep --line-buffered -Ei 'WIN_GAIN_SPLIT|gain from aec:|KERNEL_WRITE_SUCCESS|ISP_(CONTEXT|EVENT|PROGRAM)|ORIGINAL_AEC_(ROUTE|APPLIED|CONTROL)|NATIVE_AEC_SOF|ARC_(GAIN_DERIVED|APPLIED|FALLBACK)|WINOIS_HAL|WINDOWS_OIS_RUNMODE|eis2|Gyro Sensor:|Gyro not found|[Gg]yro (sample|rs interval|s3d interval|is ready|not ready)|Post for gyro interval|frame.*drop|avc: denied|CSID|CAMIF|IOMMU|Fatal signal'
```

### Gain

1. **GA `gain_phase 0 2` i GB `gain_phase 1 2`.** Na statywie fotografuj szarą kartę, klin tonalny, czarną łatę, drobny druk i krawędź ukośną ok. 5°. Zbierz w obu fazach po pięć RAW+JPEG w 4:3 i 16:9 dla ISO 50, 200, 400, 800, 1600 i 3200 przy stałym czasie, np. 1/120 s. Dobierz światło tak, by szara karta mieściła się w zakresie nawet przy ISO 3200. Jeśli menu ogranicza ISO, zanotuj faktyczny `requested` i użyj dostępnego ręcznego ISO lub kroku automatycznego. W torze GB dla gainu 8/32/64 oczekuj `WIN_GAIN_SPLIT` z AG = 8, `analog_reg=0x1c0`, `sensor_dg_reg=0x0100`, `isp_dg=1/4/8`. `KERNEL_WRITE_SUCCESS` podaje fizyczne kody i coarse/FLL/shift dla transakcji przyjętej przez kernel. Dla tej samej ekspozycji GA przy 32/64 powinno programować DG 1024/2048, a GB 256. Zmieniaj czas o jeden krok i wracaj na stałą wartość, jeśli sensor pominie powtórzenie identycznej tabeli.
2. **Przejście 8→32→64→8× przy stałym czasie.** Obserwuj `ISP_PROGRAM` z `requested=3f800000/40800000/41000000/3f800000` i `residual=3f800000` w GB przy typowym profilu. Pola logu są bitami float32, a `flags` odróżnia nowy program od poprzedniego. Jeśli profil lub fingerprint blokuje obserwator, odnotuj brak pomiaru programu VFE. Oczekuj podobnej jasności natywnego JPEG i zbliżonej rampy wideo GA/GB przy tym samym czasie i ISO. Po odjęciu czerni RAW z GB powinien mieć zbliżony poziom dla ISO 400/1600/3200, podczas gdy RAW w GA powinien wzrosnąć do nasycenia. Zmierz odchylenie i medianę per CFA w RAW, Y/Cb/Cr w wideo, poziom świateł, MTF50 i halo w JPEG. Powtórz skok na nieruchomym wizjerze i ruchomej tablicy w 1080p30. Wyznacz liczbę klatek przejściowych oraz FLL/FPS.
3. **Auto i sprzężenie zwrotne.** W GA/GB przejdź w Auto, zmniejszaj światło w skokach co 5 s aż do osiągnięcia co najmniej 32×, podnieś ponownie, wykonaj blokadę/odblokowanie AE i ±1 EV. `ORIGINAL_AEC_ROUTE route=original` oraz `ORIGINAL_AEC_APPLIED` powinny wracać po rozruchu. Zapisz czas zbieżności, RMS luma w ciągu ostatnich 2 s każdego kroku i relację źródłowej klatki do ISP PROGRAM. Osobno GC `gain_phase 1 0` daje GB z natywną automatyką. W przypadku rozbieżności GA/GB powtórz parametry manualnie i użyj istniejącego zapisu AEC `persist.camera.talkman.aecprobe=6` tylko w odrębnej diagnostyce, jeśli właściciel chce zarejestrować techniczne pakiety BG/BHIST. Ten przełącznik tworzy pakiety w `/data/vendor/camera`. Przywróć jego zapisaną wartość zaraz po przechwyceniu, przed dalszymi ujęciami. Brak zgodności identyfikatorów klatki dyskwalifikuje przypisanie do zarejestrowanej ekspozycji.
4. **Regresje.** Powtórz z przodem, przy 1× i najwyższym dostępnym ISO. Przód nie powinien emitować `WIN_GAIN_SPLIT`. Z tyłu zrób przejście 1/120 s→2 s→1/120 s przy ISO 400 oraz osobny krótki film 4K. Porównaj `fill requested_lines`, shift/coarse/FLL w ACK oraz odstępy klatek. Po zebraniu podstawowego A/B, przy `wingainsplit=0`, przywróć ARC i sprawdź po jednym RAW+JPEG z obowiązującymi ustawieniami bazowymi. Przy błędach CAMIF/IOMMU, braku obrazu, trwałym niedoświetleniu natywnego JPEG lub oscylacjach AE wróć do GA z restartem demona.

### EIS · pomiar bazowy i kryterium dalszej implementacji

Użyj nieruchomej planszy z kratką aż do krawędzi kadru i pionowych linii na sztywnej tablicy. Nagraj na statywie 10 s bez ruchu, 10 s powtarzalnej panoramy ±3° w poziomie i pionie w rytmie 1 Hz, a potem 20 s marszu po tej samej trasie. Powtórz przy tej samej ogniskowej i krótkiej ekspozycji w 720p30, 1080p30, 4K30 i na przedniej kamerze 1080p. Użyj tego samego kadrowania w każdej fazie. Zarejestruj światło, orientację i ustawienie stabilizacji w aplikacji. Polecenia ustawiają istniejące właściwości v17 do diagnostyki, bez aktywowania projektu `wineis`.

```bash
eis_phase() {
    close_camera || return
    adb shell setprop persist.camera.talkman.wingainsplit 0 || return
    adb shell setprop persist.camera.talkman.ois "$1" || return
    adb shell setprop persist.camera.eis.enable "$2" || return
    adb shell setprop persist.camera.gyro.android "$3" || return
    adb shell setprop camera.is_type 0 || return
    adb shell setprop persist.camera.stats.debug 1 || return
    adb shell setprop persist.camera.hal.debug 2 || return
    restart_camera && open_camera
}
eis_phase 0 0 0   # EA: odniesienie z OIS standby
# Po zakończeniu klipów EA
eis_phase 1 0 0   # EB: tylko OIS, podgląd → wideo → stop
# Po zakończeniu klipów EB
eis_phase 0 1 1   # EC: istniejąca próba polityki EIS i wejścia Android gyro
```

Podczas każdego nagrania z drugiego terminala:

```bash
FAZA=EC
adb shell dumpsys sensorservice > "$o/phone/sensors-$FAZA.txt"
adb shell dumpsys media.camera > "$o/phone/camera-$FAZA.txt"
adb shell dmesg > "$o/phone/dmesg-$FAZA.txt"
```

W EB zbierz `WINDOWS_OIS_RUNMODE` i odczyt gotowości BU24210 z logu jądra. W EC sprawdź żyroskop i aktywnego klienta kamery w `dumpsys sensorservice`, obecność próbek, interwałów RS/3D i wyboru DIS. `WINOIS_HAL` jest dostępny tylko z odpowiednią próbą RE5. Przy braku wyboru EIS 2.0 na tylnym OIS EC pozostaje pomiarem bramki. Dla przyszłego instrumentowanego probera wymagane markery to `WINEIS_CONFIG` (tryb/wejście/wyjście/format), `WINEIS_SYNC` (frame ID/SOF/ET/skew/oba zegary), `WINEIS_WARP` (frame ID/liczba próbek RS/3D/opóźnienie/decyzja fallback). Warunki do przejścia dalej w 1080p to rzeczywiste 2112×1188 przed cropem, monotoniczne PTS, dostarczone oba okna na co najmniej 99% klatek w trzyminutowej serii, rozrzut dopasowania osi czasu poniżej 2 ms p95 i brak dodatkowych dropów wobec EA. To progi robocze próby. Zmierz też opóźnienie względem rytmu ruchu, RMS położenia stałego punktu, odchylenie pionów i crop z planszy. Front, 4K i HFR są kontrolami geometrii i routingu. Gdy w EC pojawią się błędy inicjalizacji, czarny obraz lub dropy, przerwij próbę i przywróć ustawienia.

Po każdej fazie zapisz listę plików i skopiuj katalog pod osobną etykietą. Zachowaj istniejące zdjęcia. Po ostatniej fazie przywróć wartości zapisane na początku, dla nowych pustych właściwości użyj wartości 0 tylko dla `wingainsplit`. Pusta zastana wartość pozostałych właściwości wraca jako pusta. Przywróć własne ustawienia aplikacji po zakończeniu potwierdzenia zapisu.

```bash
adb shell ls -lt /sdcard/DCIM/LumiaCameraTest > "$o/phone/files-$FAZA.txt"
mkdir -p "$o/phone/$FAZA"
adb pull /sdcard/DCIM/LumiaCameraTest "$o/phone/$FAZA/"
close_camera
while IFS=$'\t' read -r k saved; do
    if [[ $k == persist.camera.talkman.wingainsplit && -z $saved ]]; then saved=0; fi
    adb shell "setprop '$k' '$saved'" || break
done < "$o/phone/restore.tsv"
restart_camera && open_camera
adb shell getprop > "$o/phone/properties-after.txt"
adb shell dumpsys media.camera > "$o/phone/camera-after.txt"
```
