# Lumia 950 RM-1104 · detal i odszumianie CPP

[Łata dla bieżącego v17](patches/01-cpp-detail.patch) dodaje dwa opcjonalne strojenia tylnego IMX230. `persist.camera.talkman.winasf=1` włącza krzywe ASF dla wizjera, filmu i natywnego JPEG. `persist.camera.talkman.winwnr=1` włącza krzywe szumu WNR. Obie właściwości są domyślnie wyłączone. Każdą zmianę właściwości stosuje się po ponownym uruchomieniu `qcamerasvr`. CPP dobiera wiersze przy swoich aktualizacjach AEC, również przy Auto ISO.

## PROVEN · Windows

- `qccamcore8992.sys` wywołuje wspólny konfigurator `0x507FDC` w Preview `0x513DFA`, Update `0x515454`, Snapshot `0x51685C` i Offline `0x51783A`. Offsety pliku wywołań to odpowiednio `0x1131FA`, `0x114854`, `0x115C5C` i `0x116C3A`. W zwykłej gałęzi `0x5081DC` czyta flagę `+0x13F0` i podaje profil do `0x508B0C`. Ten czyta sześć par float `+0x13F4/+0x13F8 + n·0x9B0` i wybiera przedział z gainu `signed_value / (1 << fractional_bits)`. Podgląd, nagrywanie i snapshot współdzielą konfigurator, a `0x508374` rozróżnia wyjścia. Do samego wyboru są też ścieżki specjalne zależne od typu i wymiarów wyjścia. [Disassembly WinCore](evidence/wincore-asf.asm) · [Wywołania v16](../../camera-re2-20261129/driver/README.md#detal-wyostrzanie-odszumianie)
- W `qccamrearsensor_primarySMIApp8992.sys` plik `0x47AA8` / VA `0x449CA8` daje blok CPP, wskazywany przez literał od pliku `0x1A38` i instrukcję `0x402562`. Sprawdzone `0x884C` B są identyczne w trzech modułach sensora Windows. Pary ASF i WNR zaczynają się od `0x48E9C` i `0x4EA68`. Pierwsze progi to 1,4–1,68, ostatnie 16–19,2. Replay z tym blokiem uruchomił oryginalny selektor WinCore `0x503A7C` i porównał 13 896 B kerneli, LUT-ów i limitów skopiowanych przez `0x508D24/0x508E7C`. Odbiornik profilu w replayu dostaje blok przez syntetyczny interfejs. Zakres dowodu obejmuje layout i rutyny czytające blok. [Odwołanie w sensorze](evidence/win-sensor-cpp.asm) · [Wyniki replayu](evidence/windows-replay.json)
- Tylny `0AEACA05.dcc`, blok `0006` od `0x2A1AD`, podblok `0x0B` od `0x2DA93`. Replay oryginalnego parsera `0x4D0814` i serializatora `0x460A18` porównał 232 B tablic względem wcześniejszego eksportu. `iSharpeningPowerVideoVF` od `0x2DAB0` ma sześć wierszy 80/70/60/30. `iSharpeningPowerVideoVFDG` od `0x2DAF0` ma 36 wartości 20. `iSharpeningPowerStill` od `0x2DA97` ma cztery wiersze 90/80/70/70, potem 85/75/65/65 i 80/70/60/60. `iSharpeningPowerStillDG` leży od `0x2DACB`. Wszystkie cztery skalarne promienie still i Video/VF (AG/DG) to 100. Tablice ARC od `0x2DB3F`, `0x2DB5A` i `0x2DB6C` zawierają osobno promień, próg i limit. Skaler ma dwa węzły zoomu 256/512 Q8 i dziewięć całkowitych gainów 256…65535 Q8. Płaska tablica 18 B od `0x2DB2D` ma ciąg 22,22,20,20,15,10 i dwanaście jedynek. [Dane DCC](evidence/windows-replay.json)
- W `Icaros.dll` replay `0x100CEBC4` (plik `0xCDFC4`) i `0x100CEE5C` (plik `0xCE25C`) odtworzył 464 B konfiguracji sharpen i white noise. `0x100CF448` (plik `0xCE848`) odtworzył 108 288 B konfiguracji BM3D z poprzednich 192 wektorów. Porównanie objęło całe struktury. Osobna próba ze stałym AG 8× i DG sensora 1× zmienia wyjście konfiguratora BM3D przy DG ISP 1×/4×/8×. Sharpen ma jedno wejście DG bez osobnego argumentu ISP. Podanie na to wejście 1×/4×/8× przy AG 8× daje odpowiednio Power 70/60/50, Radius 140/170/190 i Threshold 44/56/64. Z makernote tylnych zdjęć S1 pochodzą też ChromaNoiseFilter i BayerBlur. [Replay Icaros](evidence/windows-replay.json) · [Parametry zapisanych klatek S1](../../../outputs/windows-ref-session/analysis/R08-R02-wzmocnienie-nr.md)

## PROVEN · Clark i pola wejściowe

`libmmcamera2_cpp_module.so` przy `0x900C` kopiuje czterobajtowy gain z wydarzenia AEC `+4` do `trigger+4`, a przy `0x9014` kopiuje lux z `+0x40` do `trigger+0`. Manual ma osobny układ `0x8D98–0x8DA4`. Obie funkcje strojenia czytają `trigger+4` dla selektora 1. Jest to `real_gain` AEC przed rozdzieleniem w sensorze na AG, DG sensora i resztkowy DG ISP. To dostępny gain z aktualizacji AEC strumienia. W chwili przetwarzania bufora może obowiązywać ostatnia zaakceptowana aktualizacja, szczególnie w reprocess/ZSL. Synchronizacja 1:1 z ekspozycją konkretnego bufora wymaga pomiaru. [AEC w CPP](evidence/clark-aec.asm) · [Źródło AEC v17](../../android-19/device/msft/talkman/camera/windows_aec/aec_live.c)

| Pole | Clark, względem początku wiersza | Potwierdzenie |
| --- | --- | --- |
| ASF, trigger i pole siły | Plik `0x43F8+n·0x9B0`, para float gain. `+0x470` to 64 punkty LUT używane w ścieżce gainu. | `0x157F0`, czytanie gainu `0x15848`, interpolacja LUT od `0x15FA2`. Replay przy ostrości 1,0 w jednostkach wewnętrznych daje pierwszy punkt LUT Q5 przy `hw+0x64C`. |
| ASF, kernel | `+0x54`, `+0x86`, `+0xB8`, `+0xEA`, po 25 s16. Taki sam względny układ ma blok Windows. | WinCore `0x508D24`. Clark `0x15D00–0x15D36` wraz z porównaniem 200 B na parametrach wyjściowych. Clark kopiuje kernel z jednego wiersza. W badanych węzłach snapshot przy 8×/32×/64× wybierał wiersze 2/3/4, licząc od zera. Powyżej 64× wybiera wiersz 5. |
| ASF, LUT i clamp | `+0x570` to 64 punkty LUT w dziedzinie 0…1, resamplowane przez CPP do 256 bajtów. Granice dodatnia/ujemna to s32 `+0x98C/+0x990`. | WinCore `0x508E7C`, Clark m.in. `0x1642E–0x16490` i `0x161B2–0x161F2`. Replay koduje symetryczne limity jako parę `(512 − L, L)` przy `hw+0x29E`. |
| WNR, trigger i profile | Plik `0x9FC4+n·0xE0`, para float gain. Cztery float dla każdego pasma kanału od `+0x20` Y, `+0x40` Cb, `+0x60` Cr. | `0x17F34` wybiera i interpoluje wiersze. `0x17210/0x173B4` zapisują do 12 pól double. Osobne współczynniki poziomów, skali i blendowania pochodzą z innych pól. |

Replay kalkulatora ekspozycji `libmmcamera_mot_imx230.so` od pliku i VA `0x10E8` zwrócił dla wywołań 32× i 64× odpowiednio `(AG, DG sensora, DG ISP) = (8,4,1)` i `(8,8,1)`. Windows S1 raportuje odpowiednio `(8,1,4)` i `(8,1,8)`. Przy tym samym liczbowym triggerze CPP materiał na wejściu ma inny podział gainu. [Replay kalkulatora Clark](evidence/clark-replay.json)

Porównałem w Unicorn oryginalny `load_chromatix` ze skompilowanym dostawcą dla wszystkich 12 wariantów. OFF, także dla aliasu `fullres_vf`, daje 34 892 B zgodnych z odpowiednim oryginałem na profil. Warianty ASF i WNR niezależnie dotykają wyłącznie opisanych pól. Wywołania CPP sprawdzają dokładne węzły 1/2/4/8/32/64, wartości między nimi, oba końce zakresu i dwie różne wartości lux przy tym samym gainie. [Instrukcje ASF](evidence/clark-asf.asm) · [Instrukcje WNR](evidence/clark-wnr.asm) · [Wyniki Clark](evidence/clark-replay.json)

## INFERRED · mapowanie użyte w łacie

Wspólny layout pól CPP pozwala na bezpośrednie porównanie kerneli, tablic i limitów WinCore z Clark. Power, Radius, Threshold i BM3D z Icaros opisują inne etapy potoku obrazu. Nie udało się wyznaczyć dokładnego równania ich odpowiedzi optycznej względem Clark. Poniżej jest dokładna definicja zastosowanego przybliżenia, z rozdzieleniem na ścieżki.

| Gain AEC | ISO przy bazie 50 | Power still / VF i film | Radius still | Threshold | Limit still | BM3D R/G/B | Chroma | BayerBlur |
| ---: | ---: | ---: | ---: | ---: | ---: | --- | ---: | ---: |
| 1 | 50 | 90 / 80 | 120 | 24 | 52 | 36/29/29 | 30 | 0 |
| 2 | 100 | 80 / 70 | 120 | 32 | 48 | 53/42/42 | 40 | 0 |
| 4 | 200 | 70 / 60 | 128 | 40 | 44 | 68/58/60 | 50 | 16 |
| 8 | 400 | 70 / 30 | 140 | 44 | 44 | 87/77/82 | 55 | 30 |
| 32 | 1600 | 60 / 20 | 170 | 56 | 38 | 93/83/93 | 65 | 44 |
| 64 | 3200 | 50 / 20 | 190 | 64 | 32 | 101/90/105 | 70 | 54 |

- **ASF.** `LUTgain[k] = stock_row0_gain[k] · Power/90`. Próg jest zmianą osi LUT `+0x570`, przez próbkowanie liniowe `stock_row0_soft[24·k/Threshold]`. Wspólne wartości progu dla VF/filmu i still to hipoteza oparta na ARC. Każdy z czterech kerneli still to złożenie taps z oryginalnych wierszy 0 i 5, z udziałem wiersza 5 równym `(Radius − 120)/70` i zaokrągleniem s16 do najbliższego. Dla stałego promienia VF/filmu używam wszystkich 100 taps wiersza 0 tego samego dawcy. W still dwa clampy to `±Limit`. VF/film zachowują clampy dawcy. Skaler i jego wzmocnienie przy zoomie pozostają z Clark. Sama tabela DCC skalera nie daje odpowiednika wejścia CPP per zoom i per gain.
- **WNR.** Przy gainie `g` oryginalne cztery wartości każdej płaszczyzny w wierszu 0 mnożę dla Y przez stosunek `(299R+587G+114B)(g)/(299R+587G+114B)(1×)`, a dla Cb i Cr przez `Chroma(g)/30`. Czwarte pasmo Y dostaje dodatkowo `1+BayerBlur(g)/256`. Profil Y dla badanych węzłów skaluje się o około 1,000/1,457/1,969/2,591/2,802/3,055, a czwarte pasmo Y o 1,000/1,457/2,092/2,895/3,284/3,700. Jest to skalowanie profilu szumu, bez zmiany polecenia frameworka włączającego NR. BM3D, filtr chromy i BayerBlur pracują w innych domenach sygnału. Parametry odpowiadające ich odpowiedzi przestrzennej i czasowej pozostają do pomiaru.
- **Domena WNR i ASF.** Kotwice Windows 1600/3200 odnoszą się do gainu po ISP 32×/64×, przy bieżącym RAW 8×. W obu nowych krzywych steruje wyłącznie natywne `AEC.real_gain` przekazane **przed podziałem**, bez dodatkowego przemnożenia przez DG ISP. Próbka AEC 32× wybiera wiersz 32 także jeśli sensor sam część tego gainu przekieruje do ISP. Gdy aktualizacja AEC przenosi tylko 8×, a osobny etap dodaje 4× lub 8×, CPP wciąż wybierze 8×. Własność `arc_inputs` dotyczy wejść ARC. Optyczne dopasowanie wymaga sparowanego pomiaru obu rodzajów gainu.
- **Ścieżki.** W trybach sensora 0/1 wariant `fullres_vf` dostarcza te same 34 892 B co snapshot przy OFF i używa Video/VF przy ON. Tryby 2/3/5/6 już rozdzielają w XML `CPPPreview/CPPVideo` i `CPPSnapshot`. HFR zachowuje wspólnego dostawcę Video/VF dla wszystkich jego wyjść. Night i liveshot stosują krzywą still w miejscach, które już wybierały te profile. Własność `winasf=1` wyklucza powtórne nałożenie historycznego mnożnika `sharpeniso` w HAL. Żądanie EDGE OFF i istniejąca izolacja `detail=1` dalej mają pierwszeństwo. Powodzenie ARC daje JPEG z osobnego potoku. Wpływ CPP na zdjęcie mierzy się na natywnym JPEG.

## Łata, weryfikacja i ryzyka

Źródła są w [src](src/). Łata obejmuje HAL3 i dostawców CPP w vendorze. Każdy dostawca włącza strojenie jednokrotnie przez `pthread_once`. Pliki fabryczne są wejściami `.incbin` z repozytorium. Dane z Windows pozostały w lokalnych narzędziach i dowodach, a łata zawiera jedynie parametry krzywych. Domyślne obrazy CPP powinny pozostać takie same dzięki zgodnym payloadom. W trybach 0/1 XML wybiera odrębną nazwę dla VF i filmu. Zachowanie cache i negocjowanie profili przez daemon w tych trybach wymagają próby OFF na telefonie.

Ryzyka ON obejmują skok charakteru obwódki przy zmianie kernela, wzrost halo na kontrastowych krawędziach, zmianę szumu po ASF i zanik tekstury przy wyższym WNR. Szczególnie sprawdź wysokie gainy, przejścia AE i działanie przy zmianie streamu. WNR może działać łącznie z istniejącym TNR. Porównanie wymaga stałych ustawień TNR, stabilizacji i ekspozycji. Jeśli vendor wybierze inny silnik odszumiania albo specjalną gałąź CPP, wynik z `0x17F34` nie rozstrzyga odpowiedzi tego trybu.

```bash
D=camera-re4-20261130/detail
bash "$D/tests/native.sh"
python3 -B "$D/tools/check_patch.py"
```

Skompilowałem i zlinkowałem osobno 12 dostawców ARM32 oraz skompilowałem obiekt HAL3 z flagami istniejącego ROM-u. `patch -p1 --dry-run --fuzz=0` przeszedł na bieżącym drzewie. Zastosowanie na kopii dało sześć plików identycznych z `src`. [Kompilacja](evidence/native.log) · [Weryfikacja łaty](evidence/patch-check.txt)

## Plan na telefon po instalacji ROM-u z łatą

Polecenia poniżej są do wykonania na userdebug podczas osobnej sesji. Na statywie ustaw tablicę z ukośną krawędzią około 5°, druk drobnego tekstu, tkaninę i płaską szarą kartę w tym samym kadrze. Przygotuj ruchomy czarno-biały cel do osobnego klipu. Zablokuj ostrość i WB po ustawieniu kadru. Wyłącz lampę, HDR i Rich Capture i zostaw to samo OIS/EIS oraz TNR w każdej fazie. W aplikacji ustaw i zweryfikuj folder zapisu **`DCIM/LumiaCameraTest`** dla zdjęć i wideo. Zachowaj wcześniejszą zawartość katalogu oraz własności przed próbą.

```bash
D=camera-re4-20261130/detail
mkdir -p "$D/phone"
adb root
adb wait-for-device
adb shell mkdir -p /sdcard/DCIM/LumiaCameraTest
adb shell ls -la /sdcard/DCIM/LumiaCameraTest > "$D/phone/files-before.txt"
adb shell getprop > "$D/phone/properties-before.txt"
adb shell dumpsys media.camera > "$D/phone/camera-before.txt"

cpp_ab() {
    local old now
    adb shell am force-stop org.lineageos.lumiacamera || return
    old=$(adb shell pidof mm-qcamera-daemon | tr -d '\r')
    adb shell setprop persist.camera.talkman.winasf "$1" || return
    adb shell setprop persist.camera.talkman.winwnr "$2" || return
    adb shell setprop ctl.restart qcamerasvr || return
    for i in {1..10}; do
        now=$(adb shell pidof mm-qcamera-daemon | tr -d '\r')
        if [[ -n $now && $now != "$old" ]]; then
            return 0
        fi
        sleep 1
    done
    return 1
}
adb shell setprop persist.camera.talkman.detail 0
adb shell setprop persist.camera.talkman.sharpeniso 0
adb shell setprop persist.camera.talkman.windowsarc 0
cpp_ab 0 0 && adb shell am start -a android.media.action.STILL_IMAGE_CAMERA -p org.lineageos.lumiacamera
```

Przez cały blok A/B zapisuj log od wznowienia demona. `TALKMAN_CPP_PROFILE` zawiera nazwę rzeczywiście wczytanego profilu, flagi i tryb. `TALKMAN_CPP_RESULT` daje wynikowe ISO i numer klatki, więc umożliwia porównanie do znacznika AEC. Sam wpis ISO nie dowodzi użycia profilu przez CPP. W natywnym JPEG sprawdź, czy nie ma `ARC_APPLIED` z tej próby.

```bash
D=camera-re4-20261130/detail
adb logcat -b main -b system -b crash -v threadtime |
  tee "$D/phone/cpp-ab.log" |
  grep --line-buffered -Ei 'TALKMAN_CPP_(PROFILE|RESULT)|NATIVE_AEC_SOF|ORIGINAL_AEC_APPLIED|ARC_(GAIN_DERIVED|APPLIED|FALLBACK)|cpp.*(asf|wnr|error)|Fatal signal|IOMMU'
```

1. Fazy A/B/C/D to kolejno `cpp_ab 0 0`, `cpp_ab 1 0`, `cpp_ab 0 1`, `cpp_ab 1 1`. Otwórz Aparat po każdej fazie i odczekaj na stabilizację. Zbierz co najmniej pięć natywnych JPEG przy ręcznych ISO 50/100/200/400/1600/3200. Zanotuj ekspozycję i dopasuj poziom szarości przez ustawienie czasu i oświetlenia. Wykonaj też Auto ISO, obniżając oświetlenie stopniami, z co najmniej 3 s ustalenia na każdym stopniu. Porównuj wg logowanego gainu AEC, EXIF i poziomu szarości. Rozbieżność przy 32×/64× wymaga sprawdzenia rozdziału AG/DG.
2. W każdym wariancie sprawdź osobno wizjer i film 1080p30. Nagraj 10 s nieruchomej tablicy, 10 s przy skoku jasności i 10 s z ruchem. Zapisz też JPEG 4:3 i 16:9 oraz krótki film 4K i próbę JPEG podczas nagrywania. Przy 2× powtórz scenę ze skośną krawędzią dla pomiaru skalowania. Zapisuj wizjer przy ustabilizowanym ISO np. `adb shell screencap -p /sdcard/DCIM/LumiaCameraTest/CPP-B-VF.png`. Pomiar MTF JPEG lub klatki filmu jest oddzielny od pomiaru wizjera po skalowaniu ekranu.
3. Dla C sprawdź odchylenia Y/Cb/Cr po usunięciu gradientu ze środkowego ROI szarej karty, oddzielnie szum przestrzenny i międzyklatkowy. Dla B porównaj MTF50, szerokość obwódki i overshoot na tej samej krawędzi w obu orientacjach. Dla D powtórz pomiar i oceń mikroteksturę oraz smużenie ruchomego celu. Cel to zmniejszenie różnicy względem sparowanej referencji Windows zarówno w płaskich polach, jak i na krawędzi. Samo zmniejszenie wariancji przy dużej utracie faktur to sygnał do przestrojenia WNR. Do MTF użyj `python3 -B windows-ref-tools/chart_analyze.py edge PLIK --roi X,Y,W,H` z tym samym ROI po wyrównaniu kadrów.
4. Zrób fazę E z `windowsarc=1` i natywnym CPP OFF, a potem jeden JPEG z oboma włącznikami CPP przy aktywnym ARC. Potwierdź `ARC_APPLIED` oraz, jeśli dostępne, `ARC_GAIN_DERIVED`. Ten znacznik rozkłada gain według kalkulatora sensora dla otrzymanego ISO. Dla rozdziału fizycznego porównaj parę RAW/JPEG z rzeczywiście zapisanymi metadanymi ekspozycji. Sprawdź przód w A i D oraz powrót do OFF po restartach i przejściach zdjęcie–film. Przerwij serię przy błędzie demona, zawieszeniu podglądu lub utracie bufora i wróć do A.

```bash
# Po każdej fazie zmień etykietę w katalogu docelowym.
FAZA=A
adb pull /sdcard/DCIM/LumiaCameraTest "$D/phone/$FAZA"
adb shell dumpsys media.camera > "$D/phone/camera-$FAZA.txt"

cpp_ab 0 0
# Przywróć wartości detail, sharpeniso i windowsarc z properties-before.txt.
# Przywróć folder zapisu i ustawienia sesji w Aparacie.
```
