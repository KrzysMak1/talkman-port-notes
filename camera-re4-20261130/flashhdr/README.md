# Lumia 950 RM-1104 · lampa, Rich Capture i Low Light Fusion

Baza to ROM v18 i Aparat 9654. Poprawki są w kopiach pod [src](src/) i w dwóch łatach względem `work`. Cztery nowe właściwości wymagają wartości `1`. Zestaw testowy zawiera aplikację z łaty oraz dwa osobno skompilowane programy ARM32. Bieżące źródła obrazu i działający telefon pozostały poza wykonaniem tej pracy.

## PROVEN · Windows

Adresy kodu poniżej to VA. Mapę VA na offsety plikowe podaje [wykaz PE](evidence/pe-offsets.txt).

**DFC.** `local-resources/extracted/windows-camera-flash/06002000.dfc` ma 1346 B i dziewięć sekcji. `FE000700.dfc` ma 499 B i sześć sekcji. Oba mają nagłówek LE `u8 wersja, u16 rozmiar, u8 liczba`, a rekordy `u8 tag, u16 rozmiar łącznie z nagłówkiem, u8 rewizja`. Dekoder odtworzył wszystkie bajty obu plików z rozłożonych pól. Sekcja 5 ma dwie identyczne tablice po 100 słów U16 i dwa słowa ogona. Sekcja 7 ma nagłówek `(0,2)` lub `(0,1)`, dwa rekordy `u32,u16,u16,u32` i pięć słów ogona. Bajty z obu sekcji 7 wyglądają następująco. [Dekoder i wyniki](evidence/flash-replay.json)

| Plik | Offset sekcji 7 | Rekord 0 | Rekord 1 |
|---|---:|---|---|
| `06002000.dfc` | `0x4EE` | `(1,10,100,80000)` | `(2,14,100,40000)` |
| `FE000700.dfc` | `0x1B5` | `(1,10,100,70000)` | `(0,14,0,0)` |

**ABI lampy.** `qccamcore8992.sys` `0x5399BA–0x539A1C` przekazuje pod slotem `0x6E8` blok od obiektu `+0x31C`. Stan i czas to 32-bitowe słowa pod `+0x31C/+0x324`. Moc, tryb wysokiej mocy, asysta i indeks przedbłysku to bajty pod `+0x320/+0x328/+0x329/+0x32A`. Unicorn przechwycił cztery 16-bajtowe pakiety i porównał je z LE bajt w bajt. W `qccamflash8992.sys` `0x40756C` moc ma domenę nominalną 0–100. Próba odrzuca 101. `PulseUs` ma jednostkę µs, a `-1` jest wartością specjalną. W badanym stanie 0 i trybie 2 walidator zwrócił dla niej 80 000 µs, w stanie 2 i trybie 3 ograniczył 70 000 do 40 000 µs. `HighPower` jest flagą trybu. `PreFlashIndex` przechodzi z AEC jako indeks U8. [Przeniesienie pól](evidence/core-flash.asm) · [Walidator](evidence/flash-config.asm)

**Prąd i ograniczenia termiczne.** Oryginalny formatter `0x40B9CC` dla identyfikatora projektu 7 wybiera nazwę `FE000700`. W `0x40BDFC` ścieżka tego projektu daje kody 42 i 79 dla trybów 2 i 3, przy obu testowanych wartościach mocy 10 i 100. Przechwycono argument do `0x40BCE0`. To kody sterownika. `0x406B1C` aktualizuje obciążenie i odejmuje upływ czasu. W replayu kod logowania `0x406C5A` widział 1 320 000, 2 140 000 i 1 320 000 w skali ticków 100 ns dla zadanych czasów i wagi. [Prąd](evidence/flash-pmic-current.asm) · [Termika i wektory](evidence/flash-replay.json)

**Przedbłysk i ekspozycja.** `qccamavs8992.sys` `0x4A7630` aktualizuje flagi `+0x1F0/+0x1F1`. Replay z `in-progress=1` ustawił complete, wyczyścił in-progress i zasygnalizował zdarzenie `+0x6C4`. Bez in-progress pominął sygnał. `CPin::CompleteFrame` od `0x41DB2E` odrzuca klatki właściwego pinu podczas aktywnego przedbłysku. `0x4024C2` sprawdza flagę zakończenia przed wznowieniem. W replayu `0x4A98F0` wyczyścił complete i wznowił pojedynczy still przez slot `0x80`. Osobne ścieżki AVS wstrzymują i wznawiają potok przy konfiguracji zdjęcia. Trzy lokalne JPEG z R16 mają `FlashState=3`, moc 100, `PulseUs=-1`, `HighPower=false` i integrację 3515, 4666 oraz 3346 µs. Makernote opisuje ekspozycję sensora. Fizyczną szerokość impulsu trzeba zmierzyć osobno. [AVS](evidence/avs-preflash.asm) · [Wznowienie](evidence/avs-resume.asm) · [Makernote](evidence/arc-task-replay.json)

**FnF.** WinCore `0x4BF604–0x4BF888` buduje dwa odrębne wpisy serii. FE9D daje `FlashFrameIndex=1`. Kolejność planu to 0 światło zastane, 1 lampa. Replay `Icaros.dll:0x101E13BC` potwierdza nazwę zadania `MultiFrame_FnF` i liczbę 2. Trzy zdjęcia R16 z lampą mają `Analyzer_Gpu` i jedną klatkę. Fizycznej pary Windows w tym materiale brak. [Konfiguracja](../../camera-parity-20261113/full-plan/r14-auto-hdr-re-20261123/core-brackets.asm) · [Replay](evidence/arc-task-replay.json)

**Rich Capture.** `Icaros.dll:0x1005EB0C` odpowiada `qccamcore8992.sys:0x499D00`. Tylny FE9D `0x29692` w DCC dostarcza konfigurację. Histereza włącza lub wyłącza warunki na różnych progach. Czas to drugi czas w wyniku AEC (`tAlt`). Jasność i udziały świateł/cieni są w domenach statystyk Windows. Stan lampy ma pierwszeństwo. Wynik może pozostać z poprzedniej klatki przy niektórych stanach AEC i etapie przechwycenia. Wykonano 23 próby tylne i 2 przednie w oryginalnym kodzie Icaros. Zbadana pętla świateł `0,091 → 0,07 → 0,049` wybrała `HDR → HDR → OFF`. Konfiguracja oryginalnej procedury dała pary tryb/liczba 2/2, 3/3 i 9/2. [Replay selektora](evidence/selector-replay.json) · [Wejścia i kod](../../camera-parity-20261113/full-plan/r14-auto-hdr-re-20261123/README.md)

| Warunek w tylnym FE9D | Wejście w stan | Wyjście ze stanu |
|---|---:|---:|
| Za ciemno dla krótkiej ścieżki HDR | lux < 20 | lux > 40 |
| Krótka ekspozycja | tAlt < 19 400 µs | tAlt > 19 600 µs |
| Prześwietlony obszar | > 0,09 | < 0,05 |
| Niedoświetlony obszar | > 0,62 | < 0,58 |
| Za jasno dla LLF | lux > 10 010 | lux < 9990 |

**Plan ekspozycji.** Genericzny rezultat WinCore ma rekordy `0x58` B. Kod `0x4BEAA4` aktualizuje parametry na podstawie EV i skali gain, a `0x4BEC06` zapisuje EV pod `+0x40`. W tabeli `+4` to czas w µs, `+0x3C` to ISO, `+0x24` to stan lampy. `LumiaDeviceMFT.dll:0x10021A38` pobiera licznik gotowej serii, a `0x1001FC58` przekazuje do `Write_Task` liczbę, indeks i wyniki. HDR ma trzy wpisy, referencja, ciemny, jasny. Tylny FE9D podaje granice strojenia od −1,18 do −1,66 EV oraz od +1,0 do +1,5 EV. Konkretne wartości zależą od bieżącego wyniku AEC. Trzyklatkowy potok potwierdzają JPEG/NAR. Replay selektora potwierdza decyzję i licznik na syntetycznych wejściach. Zależność konkretnych czasów i EV od rzeczywistych klatek Androida pozostaje do sprawdzenia. [WinCore](../../camera-parity-20261113/full-plan/r14-auto-hdr-re-20261123/core-results.asm) · [MFT](../../camera-parity-20261113/full-plan/r14-auto-hdr-re-20261123/mft-routing.asm) · [Strojenie](../../camera-parity-20261113/full-plan/hdr-framework/bracketing-rear.json) · [JPEG/NAR](../../camera-parity-20261113/full-plan/r14-auto-hdr-re-20261123/photo-evidence.json)

**LLF.** WinCore `0x49A84C–0x49A918` wymaga m.in. dostępnego stosunku gain co najmniej 1,75 dla tyłu z docelowym czasem 10 000 µs i limitem fabrycznego ISO 1800. Dwie flagi AEC mogą zablokować tryb. Konfiguracja `0x4C0BDC` i modyfikacja per klatka `0x4BEFA8` przetwarzają plan 9/2. Oryginalny `Write_Task` wystawia `LowLightFusion` w obu klatkach. Dwa lokalne zdjęcia `Rich_LI` mają `LowLightFusion_Gpu`, 2 klatki i `FlashState=0`. Makernote pokazuje AG 921 i 2048 Q8 oraz DG ISP 256 i 257 Q8. Z odrębnych prób ISO dla tyłu pochodzą punkty AG 8× i DG ISP 4×/8× przy ISO 1600/3200. Te punkty opisują gain w zbadanym torze zdjęcia. Rozkład gain dla obu klatek konkretnej pary LLF wymaga ich metadanych. [Replay i zdjęcia](evidence/arc-task-replay.json) · [Punkty gain](../../camera-parity-20261113/full-plan/STAN-APARATU-20261129.md)

## INFERRED · przełożenie na ROM v18

| Właściwość | Implementacja i granice |
|---|---|
| `persist.camera.talkman.winflash=1` | Usługa ARC wystawia stan właściwości przez protokół v6. Tylny pojedynczy still Camera2 czeka na wynik jawnego START, PRECAPTURE i trzy kolejne poprawne wyniki AE. Następnie żąda świeżego still bez ZSL. Po 10 s lub błędzie raportowania kończy przez CANCEL. Trzy klatki to ustawienie portu dla stabilności AIS. Sterowanie GPIO i ekspozycję główną wykonuje natywna sekwencja Clark/AIS. |
| `persist.debug.lumia.fnf_order=1` | Z aktywną funkcją Dynamic Flash Android pobiera ambient RAW przy wyłączonej lampie przed START, sprawdza zgodność znacznika czasu RAW i wyniku Camera2, dopiero potem uruchamia precapture. Para trafia do ARC jako ambient, flash, gdy główny wynik raportuje FIRED. Brak ambient w 4 s lub niespójny znacznik czasu kończy żądanie. Przy braku FIRED po gotowym still pozostaje pojedyncze zdjęcie. |
| `persist.debug.lumia.hdrsel=1` | Auto Rich Capture korzysta z istniejącego workera Nips3A i oryginalnego selektora. Aplikacja weryfikuje profil, tryb, gotowość, liczbę i wiek planu (do 500 ms, po potwierdzeniu ustawienia trybu). Żąda czasu i ISO z tabeli, a EV rejestruje w logu. Camera2 wysyła fizycznie ciemna, referencja, jasna, zgodnie z kontraktem istniejącego bracketingu. ARC dostaje referencja, ciemna, jasna. Auto obsługuje HDR, single oraz osobne gałęzie lampy i LLF. Jawne HDR zachowuje tryb 3 ustawiany przez UI. Przy braku planu Auto wraca do single, a ręcznie wybrane HDR używa istniejącego bracketingu. |
| `persist.debug.lumia.llf=1` | W tylnym Auto Rich Capture plan 9/2 uruchamia oddzielną serię RAW i potok `LowLightFusion`. Aplikacja sprawdza czasy, ISO i chronologię znaczników czasu przed przekazaniem pary. Żąda do ISO 400 w domenie Clark (baza 50 × 8). Natywny kalkulator Clark wyznacza AG/DG sensora z raportowanego ISO. Reszta gain w Q8, obliczona z relacji ISO celu do ISO RAW, trafia do ARC jako `DigitalGainISPPreStats`. To translacja programowa podziału, bez zmiany gain ISP dla klatki JPEG. Przy błędzie pozostaje JPEG pierwszej klatki. |

Fizyczna lampa w bieżącym torze Clark/Talkman jest binarna. `msm_flash.c` steruje `TORCH_EN` przez GPIO 12 w LOW i HIGH i zeruje je w OFF/RELEASE. Generyczne `flash_current[]` dotyczą innych wyjść triggerów, a kamera Clark opisuje układ SKY81296. Programowanie kodów PMIC Windows na tych wyjściach pozostaje bez udokumentowanej drogi do diody fotograficznej Talkmana. Wartości sekcji 7 są zgodne z interpretacją indeksu, mocy i czasu przedbłysku. Powiązanie wszystkich pól DFC z aktuacją i kalibracja kodu na mA pozostają otwarte. `winflash` obejmuje sterowanie sekwencją Camera2 w granicach tego toru. [Sterownik fizyczny](../../android-19/kernel/mmo/msm8994/drivers/media/platform/msm/camera_v2/sensor/flash/msm_flash.c) · [Ślad DT](../../camera-parity-20261113/full-plan/r15-fnf-20261119/boot/repack_boot.py)

AEC/ARC w porcie ma współdzielone żądanie trybu i publikację z numerem klatki oraz czasem monotonicznym. Dopasowanie histogramu, cropu i stanów lampy między Camera2 a oryginalnym workerem wymaga pomiaru. Sprawdzenie świeżości ogranicza ryzyko odczytu poprzedniej sceny. Brakuje wspólnego identyfikatora klatki AEC i migawki. W ruchu możliwe są duchy, a LLF wymaga pamięci na dwa pełne RAW oraz pracy Icaros/GPU. Własny potok LLF ma zbadany deskryptor zadania i zweryfikowaną kompilację. Wynik pikselowy na telefonie, moc lampy i optyczne czasy sekwencji pozostają niezweryfikowane.

## Łaty i weryfikacja offline

- [01-lumia-camera-app.patch](patches/01-lumia-camera-app.patch) zawiera integrację Camera2, obsługę planu i zapis LLF.
- [02-android-19.patch](patches/02-android-19.patch) rozszerza protokół ARC i dodaje program `talkman-icaros-llf`. `windows_arc/Android.mk` korzysta z przypiętych plików w `rom/`. Do obrazu testowego trzeba włączyć dwa pliki z [build](build/), pod nazwami `/vendor/bin/talkman-icarosd` i `/vendor/bin/talkman-icaros-llf`, oba z trybem 0755 i kontekstem `u:object_r:vendor_file:s0`. Pierwszy zastępuje testową kopię dotychczasowej usługi, drugi jest dzieckiem uruchamianym tylko dla LLF. Wykorzystują już obecne w obrazie lokalne Icaros, CRT, DCC, FE9D i NVM. Standardowy wybór prebuilt w drzewie v18 pozostaje taki sam.
- Każda łata przeszła `patch -p1 --dry-run --fuzz=0` względem aktualnego `work`, a zastosowanie na kopii dało zgodność bajtową z `src`. Dwa osobne programy ARM32 skompilowano i zlinkowano bez pełnego obrazu Androida. Kompilacja Javy, JUnit i osobna próba metryki ostrości przeszły lokalnie. Trzy replaye powtórzono i porównano bajtowo z zachowanymi wynikami. [Łaty](evidence/patch-check.txt) · [ARM32](evidence/native-test.txt) · [Java](evidence/java-test.txt)

```bash
o=camera-re4-20261130/flashhdr
bash "$o/tests/native.sh" > "$o/evidence/native-test.txt" 2>&1
python3 -B "$o/tests/java_offline.py" > "$o/evidence/java-test.txt" 2>&1
python3 -B "$o/tools/make_patches.py" > "$o/evidence/patch-check.txt" 2>&1

py=windows-ref-tools/venv/bin/python
"$py" -B "$o/tools/replay_flash.py" > "$o/build/flash-replay.json"
"$py" -B "$o/tools/replay_arc_task.py" > "$o/build/arc-task-replay.json"
"$py" -B camera-parity-20261113/full-plan/r14-auto-hdr-re-20261123/probe_selector.py > "$o/build/selector-replay.json"
for n in flash-replay arc-task-replay selector-replay; do
    cmp "$o/evidence/$n.json" "$o/build/$n.json" || break
done
```

## Plan prób na telefonie

Polecenia poniżej są dla właściciela po przygotowaniu obrazu testowego i podpisanego Aparatu 9654 z łatą. W Ustawieniach aparatu wyłącz SAF lub wskaż w nim wyłącznie `DCIM/LumiaCameraTest`. Dla zapisu bez SAF wpisz nazwę `LumiaCameraTest`, ponieważ aplikacja dodaje prefiks DCIM. Przed pierwszym zdjęciem zweryfikuj ten folder w UI. Włącz Camera2, przetwarzanie Windows ARC i JPEG. Wyłącz zapis źródłowych ekspozycji i Living Images na czas porównania. Zachowaj wartości początkowych właściwości. W obrazie v18 worker AEC i usługa ARC są już włączone przez `windowsae=2` i `windowsarc=1`.

```bash
pkg=org.lineageos.lumiacamera
adb shell 'getprop ro.product.device; getprop persist.camera.talkman.windowsae; getprop persist.camera.talkman.windowsarc; getprop init.svc.talkman-icarosd'
adb shell 'ls -lZ /vendor/bin/talkman-icarosd /vendor/bin/talkman-icaros-llf'
adb shell 'mkdir -p /sdcard/DCIM/LumiaCameraTest'
adb shell 'getprop' | rg 'winflash|fnf_order|hdrsel|\.llf|flash_guard|arc_inputs|autohdr_v2'
```

Przed każdym wierszem ustaw komplet czterech wartości. Zostaw `flash_guard` w stałej konfiguracji dla porównania. Do oceny różnicy samego `winflash` użyj `flash_guard=0` w obu przebiegach. Funkcja uruchamia nowy proces aparatu, aby ponownie odczytał stan lampy.

```bash
probe() {
    adb shell am force-stop "$pkg"
    adb shell "setprop persist.camera.talkman.winflash $1 &&
        setprop persist.debug.lumia.fnf_order $2 &&
        setprop persist.debug.lumia.hdrsel $3 &&
        setprop persist.debug.lumia.llf $4"
    adb shell am start -n "$pkg/net.sourceforge.opencamera.MainActivity"
}
# Przykład kontroli z nowymi przełącznikami na 0
probe 0 0 0 0
adb shell input keyevent KEYCODE_CAMERA
```

Po każdej zmianie ustawień poczekaj na podgląd i co najmniej 2 s stabilnej sceny przed zwolnieniem migawki. Migawkę można też nacisnąć w UI. Zapisuj przebiegi osobno według kolejności i sprawdź nazwy plików w podkatalogu testowym.

| Próba | Wartości `winflash fnf_order hdrsel llf` | Scena i kryterium |
|---|---|---|
| A0 · kontrola | `0 0 0 0` | Tylne 4:3 i 16:9, auto bez lampy i pojedynczy wymuszony błysk, potem przód i powrót. Zdjęcia zapisują się jak na v18. Brak nowych krańcowych markerów. |
| B1 · lampa | `1 0 0 0` | Tylna kamera, obiekt matowy w odległości 0,5 m i tło 2 m. Zrób po trzy zdjęcia w trybach lampa wymuszona i Auto przy słabym świetle. Powtórz Auto w jasnym świetle. Oczekuj `WINFLASH_PRECAPTURE_START` przed `LUMIA_FLASH_PRECAPTURE_READY`, po czym `LUMIA_FLASH_STILL`. Porównaj ET, ISO, clipping i odzyskanie wizjera z A0. |
| B2 · kolejność FnF | `0 1 0 0`, potem `1 1 0 0` | Włącz Dynamic Flash. Przy nieruchomym obiekcie w ciemności i wymuszonym błysku sprawdź `FNF_AMBIENT_REQUEST`, `FNF_AMBIENT_COMPLETE`, potem precapture i główny still. W logu ma być `FNF_APPLIED` tylko przy pasującej parze. Powtórz z ruchem obiektu i przerwaniem sesji między żądaniami. Następne zdjęcie ma dostać własną parę. |
| B3 · HDR | `0 0 1 0` | Jasne okno, ciemna tekstura we wnętrzu, statyw. Rich Auto, lampa Off. Zmieniaj udział okna w górę i w dół bez gwałtownej zmiany ekspozycji. Powtórz z ciemną planszą i jednolitą jasną sceną. Oczekuj `RICH_PLAN` z trybem 3 przy wysokim kontraście i `HDR_REQUEST` z trzema ET/ISO/EV. Porównaj `ARC_RAW_QUEUED`, `ARC_RAW_SIGNAL` i `HDR_APPLIED`. Powtórz dla jawnego HDR, Rich Off/Auto bez zmiany kamery, po przełączeniu przód/tył, przy Auto lampie w jasnym świetle oraz z ruchem. |
| B4 · LLF | `0 0 0 1`, potem `0 0 1 1` | Tył, Rich Auto i lampa Off. Stopniowo przyciemniaj scenę z szarą kartą i drobną fakturą, najpierw nieruchomą, potem z poruszającą się dłonią. Poczekaj na `RICH_PLAN` tryb 9, `LLF_REQUEST`, dwa `LLF_GAIN`, `ARC_REQUEST pipe=LowLightFusion` i `LLF_APPLIED`. Sprawdź wartości ISO RAW ≤402, zgodność czasów, wzrost DG ISP gdy plan przekracza ISO 400, zapis pojedynczego zdjęcia oraz brak zwieszenia po trzech kolejnych próbach. Porównaj szum i smugi z A0. |
| B5 · wyłączenie | `0 0 0 0` | Zamknij i uruchom aparat, wróć do sceny lampy i ciemnego kadru. Sprawdź zapisy i działanie standardowego wizjera. Przywróć pozostałe wcześniej zapisane właściwości i ustawienia aplikacji. |

```bash
o=camera-re4-20261130/flashhdr
adb logcat -d -v threadtime -s CameraController2 LumiaWindowsArc TalkmanWindowsARC TalkmanWindowsAEC |
    rg 'WINFLASH|LUMIA_FLASH|FNF_|AIS_LED_TRACE|ORIGINAL_AEC_ROUTE|RICH_PLAN|BRACKETING_MODE|HDR_REQUEST|HDR_(APPLIED|FALLBACK)|LLF_|ARC_RAW_(QUEUED|SIGNAL)|ARC_REQUEST' > "$o/evidence/telefon-Bx.log"
adb shell 'ls -lt /sdcard/DCIM/LumiaCameraTest'
```

Do pomiaru błysku użyj zewnętrznego rejestratora optycznego z czasem próbkowania pozwalającym rozróżnić impulsy krótsze od ekspozycji. Dla B1/B2 zmierz kolejność, szerokość impulsów i odstęp od ostatniego przedbłysku do głównego błysku. Do pomiaru prądu diody potrzebny jest odrębny pomiar elektryczny. Przy niezgodności `FIRED` z rejestratorem zachowaj oba wyniki. Marker Camera2 opisuje metadane klatki, a pomiar zewnętrzny zachowanie lampy.
