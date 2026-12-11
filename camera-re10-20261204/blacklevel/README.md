# Poziom czerni, BPC i CPP TNR w Lumia 950

**Decyzja dla v22.** Zachować istniejące `winlinear=1` i włączyć obserwację przez `persist.camera.talkman.winblack=1`. Zmierzona różnica dotyczy przede wszystkim profili sprzętowego BPC w słabym świetle. Dobór profilu Windows do rewizji modułu, kolejność względem przestrzennego pedestału oraz stan CPP TNR w sesjach W10M pozostają otwarte. Łaty dostarczają diagnostykę do pomiaru tych różnic.

## Czerń i pedestał

- **[OWN-PROVEN]** WinCore `qccamcore8992.sys` VA `0x478EBC` (plik `0x782BC`) woła `0x44A4FC` (plik `0x498FC`) z analogowym i cyfrowym gain w Q8, po czym `0x44A838` (plik `0x49C38`) składa po 72 B krzywej dla fizycznych R/Gr/Gb/B. Skalar pochodzi z domeny RAW10. Pierwsze kolano w ISP12 ma czterokrotnie większy kod. Porównanie całych krzywych komplementują archiwalne testy prawdziwego pakera Clark, po 36 słów DMI i 16 słów rejestrów kolan. [Replay](evidence/replay.json) · [Testy konsumenta](../../camera-lsc-20261105/actual-linearization-consumer-tests.json)

| AG × / DG × | Tył, każdy kanał RAW10 | Przód, każdy kanał RAW10 |
|---|---:|---:|
| 1/1, 2/1, 4/1 | 64 | 66 |
| 8/1, 16/1 | 65 | 65 |
| 8/2, 8/4, 8/8 | 65 | 64 |

- **[OWN-PROVEN]** W lokalnym `0AEACA05.dcc` znacznik `\|ISP_HW_QC\|` leży przy `0x2A1EE`, wewnątrz sekcji `0006` liczącej 20 086 B. Blok `0006/06` przy `0x2D13C` zawiera skalary, m.in. temperaturę 40°C → 64 i analogowe węzły Q8 256/512/1024/2048 → 64/64/64/65. Siatka przestrzenna od `0x2D2C8` ma 5×5, temperaturę 35/66°C, gain Q8 256/2048/8192, kody osi ekspozycji 1/800/1000/4000 i wartości bazowe 63/64. W tym profilu flagi siatki NVM i obrazu ciemnego są wyłączone. Wywołanie `0x459BC6 → 0x449CDC` podaje temperaturę do osobnego obliczenia pedestału. **[INFERRED]** Przeniesienie przestrzennego odejmowania wymaga ustalenia kolejności względem LSC, linearizacji i BPC. Sam pierwszy punkt krzywej nie rozróżnia ich wpływu na obraz. [Dekoder i wyniki re5](../../camera-re5-20261130/sections/obraz.md)
- **[OWN-PROVEN]** `linear_isp_bridge.c` w v21 bierze zmierzoną parę AG/DG z wrappera po rozpoznaniu odcisku chromatix, z fallbackiem m.in. dla HDR i błędu workera. Log v21, wiersze 1681 i 1699, potwierdza Q8 295/256 → 64 oraz 2048/256 → 65. W v19 `logcat-final.txt` pokazuje także DG=1024 w torze AWB, więc nominalne ISO i sam AG nie identyfikują kompletnego programu. HAL3 publikuje osobny statyczny wzór czerni przez `gCamCapability[cameraId]->black_level_pattern`. Źródła workera weryfikują odciski dostarczonych plików DCC/NVM, więc użycie tej ścieżki na innych jednostkach wymaga własnych danych oraz identyfikacji modułu. [Log v21](../../camera-12l-20261129/smoke-v21/logcat.txt) · [Most](../../android-19/device/msft/talkman/camera/windows_lsc/linear_isp_bridge.c)

## BPC i DPC

**[OWN-PROVEN]** Fabryczny tylny SMIApp `qccamrearsensor_primarySMIApp8992.sys` ma dane BPC w bloku chromatix `0x0304`, baza pliku `0x502F8`, rekord `+0x3C98`. WinCore `0x52B4DC` (plik `0x12A8DC`) serializuje progi oraz osiem offsetów. Lokalny WinISP `0x419C70` (plik `0x19070`) pakuje progi ośmiobitowe i offsety dziesięciobitowe do rejestrów VFE `0x444/448/44C/450`. Clark `libmmcamera_isp_bpc44.so+0x1D7E` bierze deskryptor `0x444,0,16,0` z `+0x1F10`. W replayu WinISP normal daje `00006020/00205002/01405002/00005002`, a low light zmienia pierwsze słowo na `00004020`. Zgodna przestrzeń rejestrów oddziela ten blok od programowej korekcji gorących pikseli NIPA. Podane offsety to kody pól VFE. Umiejscowienie operacji w fizycznej domenie Bayer względem linearizacji i LSC wymaga osobnego dowodu. [Instrukcje WinISP](evidence/windows-bpc-mmio.asm) · [Replay](evidence/replay.json)

| Profil | Fmin/Fmax normal | Fmin/Fmax low light | Pary offsetów low light | Oś w rekordzie |
|---|---:|---:|---|---|
| Windows, tylny SMIApp | 32/96 | 32/64 | 20/2 ×4 | control=1, gain 4/4,2, indeks 354/394 |
| Clark snapshot | 32/96 | 64/64 | 0/0 ×4 | control=1, gain 12/14, indeks 355/395 |
| Clark default video i 4K | 32/96 | 54/64 | 10/1 ×4 | control=0, gain 22,8/24, indeks 360/370 |
| Clark HFR120 | 32/96 | 54/64 | 10/1 ×4 | control=0, indeks 320/330 |

**[OWN-PROVEN]** Osiem offsetów normal to 20/2 ×4 w zbadanych profilach. Zrzuty obrazu pamięci z re5 porównały 40 B serializacji WinCore i 144 B loadera Clark. W v21 log `bpc44_run_abcc_algo:212 No defective pixels set by sensor event` w wierszu 1537 dotyczy listy wad ABCC. Przesłanych czterech słów BPC ani 16 słów kolan LINEAR40 smoke v21 nie rejestruje. `01` zapisuje cztery słowa BPC, a dla LINEAR40 po pierwszym słowie każdej grupy kolan i FNV 144 B DMI. Pakiet LINEAR40 ma sześć poleceń, z zapisem od `0x37C`, w tym kolana od `0x380`. Replay natywnego pakera Clark `+0x1DD4` z defaultową krzywą mot_imx230 od pliku `0x3BC8` daje pierwsze słowo każdej grupy `0x010002DF`, z kolanami 256 i 735. Dla krzywych Windows replay tego samego pakera daje pierwsze kolana 256 i 260 dla AG Q8 256 i 2048. Dowód z telefonu będzie dotyczył przesłania listy ioctl i wyniku zbiorczego. Właściwe przyjęcie przez hardware wymaga obserwacji readback albo powiązania z właściwym zdarzeniem aktualizacji. [Kod diagnostyki](patches/01-winblack-vfe-diagnostic.patch)

**[OWN-PROVEN]** DCC `0006/09`, plik `0x2D497`, dostarcza oddzielne progi programowego DPC. WinCore `0x45F684` (plik `0x5EA84`) serializuje progi 10–100 dla still przy `0x2D5A3/0x2D645`, progi 5–100 dla live przy `0x2D6E7/0x2D789` oraz limit sąsiedztwa 0/1 przy `0x2D82B`. Płaszczyzny 20/40/60°C tej wersji DCC są bajtowo identyczne. Oś gain Q8 ma węzły 256/512/1024/2048/2560/3072/4096/6144/10240. Lokalny replay re4 przypisuje zbadane sekcje `06002000.dfc` i `FE000700.dfc` do toru lampy, w tym sekcję 7 do impulsów. Kalibrację czerni i BPC w tej analizie wiążą DCC i SMIApp. [Wyniki re5](../../camera-re5-20261130/sections/obraz.md) · [Replay DFC re4](../../camera-re4-20261130/flashhdr/README.md)

**[INFERRED]** Za różnicę w liczbie gorących pikseli po obróbce może odpowiadać zarówno ten profil BPC, jak i równoległy DPC, ARC lub CPP. Uniwersalna zmiana progu wymaga wyboru profilu po ID/rev faktycznego modułu oraz znajomości osi i etapu przetwarzania dla każdego trybu. Wobec tych luk tryb `winblack=1` służy wyłącznie do pomiaru. Rozpoznaje ABI pakietu po deskryptorach i nie korzysta z kalibracji zapisanej dla konkretnej sztuki.

## CPP TNR

- **[OWN-PROVEN]** Nasz ARM32 WinCore w `0x50D398` (plik `0x10C798`) wysyła zapytanie `0x131` i pobiera pierwszy bajt trzybajtowej odpowiedzi. W `0x50C5B8` wynik bramkuje konfigurację, a w `0x50D3B4` dochodzą dalsze warunki bypass. WinISP `0x4128B4` zawiera gałąź możliwości dla 0x50010000 z odpowiedzią `01 01` potwierdzoną w Unicorn (zapis `0x4128F8/0x412912`). `0x410AB2` (plik `0xFEB2`) czyta stan Temporal BF z `+0x768`, `0x410AAE` czyta Spatial BF z `+0x7E4`. Błąd TNR bez wymaganych buforów jest przy `0x410BA4` (plik `0xFFA4`). To rozdziela możliwości sprzętu, decyzję konfiguratora i stan polecenia CPP. [Konfigurator](evidence/windows-tnr-core.asm) · [Możliwości](evidence/windows-tnr-capability.asm) · [Deskryptor](evidence/windows-tnr-descriptor.asm)
- **[EXTERNAL-ONLY]** ET-dev-ops opisuje brak TNR w praktyce W10M na podstawie własnej analizy i testów WOA. W naszych danych brak śladu wykonania W10M z wartością `temporal BF enable` dla poszczególnych trybów. Teza „nigdy” pozostaje otwarta. [Materiał ET](../../camera-community-refs-20261204/ET-dev-ops_Lumia950XL-Camera/reverse-engineering/reports/CPP_TNR_FIX_OPTIONS.md)
- **[OWN-PROVEN]** Android v21 uruchamia HW CPP 0x50010000 i firmware 0x10080021 (dmesg, wiersze 2534 i 2548). Właściwości `persist.camera.tnr.preview` i `persist.camera.tnr.video` są 0. Ich odczyt w HAL1 jest w `QCameraParameters.cpp`, a wyszukiwanie w HAL3 nie daje odpowiednika. Ani te wartości, ani nieobecność komunikatów o buforach nie rozstrzygają rzeczywistego stanu HAL3/CPP. `detail2` zapisuje wyłącznie dane ASF oraz przestrzennego WNR w istniejących wierszach. Poziom `2` sam nie zapisuje bitu TNR. W kernelu stan wyznacza bit 6 przynajmniej jednej z trzech płaszczyzn komunikatu firmware. Oddzielna łata `02` loguje ten wynik przed wysłaniem klatki do CPP. Nowy przełącznik wyłączający filtr wymagałby dowodu aktywności i kontroli źródła rezerwacji buforów w Clark. [CPP v21](../../camera-12l-20261129/smoke-v21/dmesg.txt) · [detail2](../../camera-re8-20261203/detail2/patches/01-cpp-fit-v21.patch) · [Łata boot](patches/02-boot-cpp-tnr-diagnostic.patch)

**[EXTERNAL-ONLY]** Pomiar per-channel i dekoder CCM/black hraj9258 dotyczą chromatix z dawcą imx377. Nasz profil EACA05 daje równe cztery skalary w powyższym replayu. **[EXTERNAL-ONLY]** Punkty ISO 20/50/100/300/1000 z materiału społeczności pozostają wskazówką. Lokalny skalar BLC jest indeksowany przez AG/DG Q8, więc nie przypisuję tym ISO wartości czerni na podstawie samego znacznika DCC. [Notatka źródeł](../../camera-parity-20261113/full-plan/ZRODLA-ZEWNETRZNE-APARAT-20261204.md)

## Integracja i ryzyko

| Łata | Włączenie | Zakres |
|---|---|---|
| [01-winblack-vfe-diagnostic](patches/01-winblack-vfe-diagnostic.patch) | `persist.camera.talkman.winblack=1`, domyślnie 0 | `libtalkman_windows_gamma`. Bounded scan, do 100 węzłów listy i maksymalnie 256 rekordów na blok na proces. Odczyt kopii w pamięci, jeden dotychczasowy ioctl, zachowany errno. |
| [02-boot-cpp-tnr-diagnostic](patches/02-boot-cpp-tnr-diagnostic.patch) | `talkman_cpp_tnr_trace=1` przez sysfs, domyślnie 0 | Osobny boot. Log z ograniczeniem częstotliwości, tuż przed próbą przekazania deskryptora. |

`colour3` edytuje ten sam `isp_ioctl_observer.c` przy własnym logowaniu. Obie kolejności składania dają identyczny plik. `detail2` zmienia dostawcę chromatix CPP. `gainstats` zmienia wejście AEC i wrapper, więc zmieniać je wyłącznie w osobnej serii Auto. Pozostałe sprawdzone łaty re8/re9 mają rozłączne pliki względem tych dwóch łat. Dla tej serii zachować decyzje v22 o wyłączonym samplerze kernelowym i osobnej propozycji Hill. Narzut skanowania list oraz limit logów mogą wpłynąć na czas obserwacji. Restart `qcamerasvr` przed kolejną serią zeruje limity VFE. Rozpoznawanie pakietu zależy od zgodności ABI Clark i może wymagać nowego dopasowania w innym stosie ISP. [Sprawdzenie złożenia](evidence/colour3-combination.txt) · [Przegląd nakładek](evidence/pending-hunks.txt)

## Próba telefonu dla właściciela

1. Użyj v22 z obiema łatami. Zapisuj wszystkie zdjęcia, DNG i wideo tylko do `DCIM/LumiaCameraTest`. W ustawieniach Lumia Camera potwierdź Camera2, folder i wyłączony SAF. Zacznij od tylnego sensora 4:3, manualnej ekspozycji, nieruchomego telefonu i WB 4000 K lub zablokowanego WB, bez lampy, HDR, Rich Capture i trybu nocnego. Zapisuj DNG+JPEG, gdy aplikacja oraz tryb je udostępniają. Sprawdź wartości ISO i czasu w metadanych. Dokumentuj wariant sprzętu, ID/rev oraz wybrany profil z logów startu, o ile zostaną zgłoszone.

2. Na hoście przygotuj zapis. Zmień serial tylko dla innej jednostki. Po każdym `phase` zaczekaj na inny PID i ponownie uruchom aplikację. Wartości zapisane na początku przywróć na końcu.

   ```bash
   a() { adb -s <SERIAL> "$@"; }
   a root
   a wait-for-device
   a shell getprop ro.product.device
   a shell 'test ! -L /sdcard/DCIM && test ! -L /sdcard/DCIM/LumiaCameraTest &&
     mkdir -p /sdcard/DCIM/LumiaCameraTest'
   pkg=org.lineageos.lumiacamera
   result=camera-re10-20261204/blacklevel/phone
   mkdir -p "$result"
   a shell getprop > "$result/properties-before.txt"
   trace=/sys/module/msm_cpp/parameters/talkman_cpp_tnr_trace
   a shell "test -w $trace && cat $trace"
   a shell "echo 1 > $trace"
   a logcat -b all -v threadtime > "$result/logcat.txt" & logpid=$!
   phase() {
     a shell am force-stop "$pkg"
     old=$(a shell pidof mm-qcamera-daemon)
     a shell setprop persist.camera.talkman.winblack "$1"
     a shell setprop persist.camera.talkman.winlinear "$2"
     a shell setprop persist.camera.talkman.winasf "$3"
     a shell setprop persist.camera.talkman.winwnr "$3"
     a shell log -t WINBLACK_TEST "phase=$4 black=$1 linear=$2 asf_wnr=$3"
     a shell setprop ctl.restart qcamerasvr
     for i in {1..20}; do
       now=$(a shell pidof mm-qcamera-daemon)
       if [[ -n "$now" && "$now" != "$old" ]] &&
          [[ "$(a shell getprop init.svc.qcamerasvr)" == running ]]; then
         a shell am start -n "$pkg/net.sourceforge.opencamera.MainActivity"
         return
       fi
       sleep 1
     done
     return 1
   }
   phase 0 1 1 A-off
   # Po wykonaniu próby A-off:
   phase 1 1 1 A
   # Po wykonaniu pełnej serii A:
   phase 1 0 1 B
   # Po wykonaniu pełnej serii B:
   phase 1 1 2 C
   # Gdy potrzebny jest punkt bez ASF/WNR Windows:
   phase 1 1 0 D
   ```

3. **A-off** i początek **A**. Zakryć obiektyw nieprzepuszczającą osłoną i wykonać po trzy pary przy ISO 400 i 1/30 s. W `A-off` oczekiwane zero nowych `ISP_BLACK_WRITE`. Przy włączonej diagnostyce szukaj `block=BPC44` oraz `block=LINEAR40`. Niezmienność rozkładów i zbieżna liczba odstających pikseli pomiędzy tymi fazami to kontrola samej instrumentacji.

4. **A i B**. Dla ISO 50, 100, 200, 400, 800, 1600 i 3200 wykonaj po pięć par DNG/JPEG z zasłoniętym obiektywem przy 1/30 s. Powtórz ISO 100, 800 i 3200 przy 1/4 s, aby rozdzielić hot-pixele narastające z czasem. Dodaj po pięć par w nieruchomej scenie z matową szarą kartą, czarną tkaniną i niskim jednolitym oświetleniem przy ISO 100/800/1600. Zachowaj dokładnie ten sam czas dla odpowiadających sobie ujęć A/B. Jeżeli ISO 50 albo 3200 jest poza zakresem trybu, zapisz odrzuconą wartość i najbliższy dostępny krok. Każdą komórkę oznacz przed ujęciami, np. `a shell log -t WINBLACK_TEST 'A dark ISO800 1/30 rear'`. Wykonaj dodatkowe ujęcia przednią kamerą przy ISO 100 i 800, aby sprawdzić rozpoznanie drugiego profilu i bezpieczny fallback. Po każdej fazie zachowaj zrzut `a shell dmesg > "$result/dmesg-A.txt"`, z etykietą fazy w nazwie.

5. **A, C, D dla CPP**. W każdej fazie nagraj podgląd w logu przez 12 s, następnie zrób JPEG przy ISO 800 i dwa filmy po 12 s w 1080p30. Przy drugim filmie powtórz szybki przesuw jasnego przedmiotu na ciemnym tle. Rozpoczynaj operacje w odstępach co najmniej 6 s, żeby odnowić limit logów CPP. Osobno powtórz dla każdej fazy tryb 4K, jeżeli dostępny. Dodatkowy test ASF/WNR można przeprowadzić przez zestaw `camera-re8-20261203/detail2/tools/phone_ab.py` z `BOTH`, `BOTH2` i `A1`, z tą samą trasą Camera2. [Zestaw A/B](../../camera-re8-20261203/detail2/README.md)

6. **Kryterium pomiaru**. Dla tyłu przy `CONSUMED_STOCK_LINEAR` oczekuj kolan 256 lub 260 w bitach 16–27 pierwszych słów `LINEAR40` zgodnie z parą Q8. Porównuj zapis `BPC44` przy ustabilizowanym AG/DG i przy przejściu między trybami. Dwa najniższe bajty słowa `0x444` to kolejno Fmin i Fmax. Porównaj BPC z [replayem MMIO Windows](evidence/replay.json). Znaczniki `EXACT_SENSOR_PROGRAM`, `ISP_FRAME_EVENT`, `WIN_GAIN_SPLIT` i `WIN_GAIN_STATS` pomagają korelować zdarzenia w trybach, w których występują. Sam wspólny czas logów nie identyfikuje fizycznej klatki. Zmierz w DNG medianę, MAD i przestrzenną mapę 5×5 dla każdego z czterech kanałów CFA z aktywnego pola, najpierw przed odjęciem tagu BlackLevel. Licz też piksele powtarzalne w ≥4/5 ciemnych klatek, odległe o >8 MAD i co najmniej 8 natywnych kodów od mediany lokalnego sąsiedztwa tej samej barwy po ustaleniu skali RAW. Dla JPEG porównaj mediany R−G i B−G szarych pól oraz odsetek świateł punktowych w ciemnym materiale. Jeśli różnica A/B występuje w JPEG i kolanach, a rozkład DNG jest stabilny, wynik przypisuje ją przetworzonemu torowi liniaryzacji. Jeżeli zmienia się DNG, sprawdź także RAW pack, tag BlackLevel i realny program sensora. Przy identycznej ekspozycji zróżnicowanie między polami obrazu wskazuje dalszy test przestrzennego pedestału i LSC.

7. W `TALKMAN_CPP_TNR` powiąż `identity`, `type`, `frame` z odcinkiem podglądu, JPEG i wideo. Szukaj co najmniej 10 deskryptorów dla każdej aktywnej tożsamości wideo/podglądu i co najmniej jednego dla każdego udanego zdjęcia w oddzielonej próbie. `tnr=1` potwierdza włączony bit firmware dla tej komendy, `tnr=0` potwierdza jego brak. Brak rekordów wymaga powtórzenia z odnowionym limitem lub sprawdzenia ścieżki bez CPP. Zapisz błędy `scratch`, `CAMIF`, `IOMMU` i `Fatal signal`. Do zamknięcia tezy Windows potrzebny jest odpowiadający ślad W10M dla tego samego modułu z `CPP Drv config process frame temporal BF enable … spatial BF enable …` z pliku WinISP `0x2E1A8`, oddzielnie dla preview, still i wideo, plus identyfikacja aktywnego profilu BPC. Porównanie DNG/JPEG samo nie dowodzi stanu TNR na W10M.

   ```bash
   a shell 'ls -1 /sdcard/DCIM/LumiaCameraTest' > "$result/files.txt"
   a pull /sdcard/DCIM/LumiaCameraTest "$result/"
   a shell "echo 0 > $trace"
   kill "$logpid"
   grep -E 'WINBLACK_TEST|ISP_BLACK_WRITE|CONSUMED_STOCK_LINEAR|WIN_GAIN_SPLIT|WIN_GAIN_STATS|EXACT_SENSOR_PROGRAM|ABCC|bpc44|Fatal signal' "$result/logcat.txt"
   grep -Ei 'TALKMAN_CPP_TNR|scratch|CAMIF|IOMMU' "$result"/dmesg-*.txt
   # Przywróć cztery wartości właściwości z properties-before.txt
   # i uruchom ponownie qcamerasvr.
   ```

## Weryfikacja offline i pochodzenie

```bash
D=camera-re10-20261204/blacklevel
bash "$D/tests/native.sh"
python3 -B "$D/tests/replay.py"
for p in "$D"/patches/*.patch; do patch -p1 --dry-run --fuzz=0 < "$p" || break; done
```

Kompilacja pojedynczej jednostki ARM32 obserwatora i ARM64 CPP, test parsera z deskryptorami pobranymi z własnych ELF oraz przypadki błędnego pakietu, błędu odczytu i przerwanego łańcucha. Replay wykorzystuje rzeczywiste funkcje z lokalnych PE/ELF oraz zachowane wcześniej wzorce. [Kompilacja i test](evidence/native.txt) · [Weryfikacja łat](evidence/patch-check.txt)

| Plik źródłowy | Pochodzenie / licencja |
|---|---|
| `blacklevel_ioctl_observer.h` | Nowy kod dla projektu, ABI z lokalnych binariów Clark. Bez skopiowanych tablic kalibracyjnych. |
| `isp_ioctl_observer.c` | Istniejący prywatny adapter Talkman z zachowanym nagłówkiem. Nowe logowanie wykorzystuje dotychczasowy odczyt pamięci i licznik. |
| `msm_cpp.c` | Istniejący sterownik Qualcomm/Linux, GPL-2.0 zgodnie z nagłówkiem pliku. Dodane wyłącznie parametr i log. |
| `tests/native.sh`, `tests/test_observer.c` | Testy projektu, struktura kompilacji ARM32 z re8 colour3. |
| `tests/kernel.py` | Adaptacja lokalnego kompilatora pojedynczego pliku z re9 temp2. |
| `tests/replay.py`, `tests/windows_xrefs.py` | Kod projektu, adaptery do lokalnych harnessów. Dane i pliki binarne Windows są prywatne. |

Źródła wskazówek i uznanie autorstwa dla hraj9258 oraz ET-dev-ops. Łaty powstały z własnych źródeł i plików binarnych.
