# Lumia 950 RM-1104 · plan późniejszej próby na telefonie

Polecenia są do wykonania w osobnej sesji po zainstalowaniu pasujących do siebie mostu AF i workera. Do próby flagi sensora potrzebny jest opcjonalny moduł z łaty 02. Ten raport powstał przy wyłączonym telefonie.

## Przygotowanie i punkt odniesienia

Użyj ROM-u userdebug, tylnego aparatu i wyłącz HDR oraz HFR. Ustaw proporcje zdjęć na 16:9. Przygotuj równo oświetloną tablicę ze skośną krawędzią i drobnym tekstem, drugi cel przy 25–35 cm i odległy cel przy co najmniej 5 m. Aparat na statywie, oświetlenie stałe. W ustawieniach zapisu wskaż `DCIM/LumiaCameraTest` i potwierdź ścieżkę w aplikacji przed zrobieniem zdjęcia. Próba nie wymaga dostępu do OTP przez I2C ani ręcznych zapisów do soczewki.

```bash
D=camera-re3-20261130
mkdir -p "$D/phone/pdaf"
adb root
adb wait-for-device
adb shell mkdir -p /sdcard/DCIM/LumiaCameraTest
adb shell ls -ld /sdcard/DCIM/LumiaCameraTest
adb shell getprop > "$D/phone/properties-before.txt"
adb shell dumpsys media.camera > "$D/phone/camera-before.txt"
adb shell setprop persist.camera.talkman.pdaf 0
adb shell setprop persist.camera.talkman.pdafprobe 0
adb shell setprop persist.camera.talkman.pdafcap 0
adb shell setprop persist.camera.talkman.pdafmotor 0
adb shell setprop persist.camera.talkman.afregions 0
adb shell setprop persist.camera.talkman.afvideocaf 0
adb shell setprop persist.camera.talkman.sharpeniso 0
adb shell setprop persist.camera.pdaf.enable 0
adb shell setprop persist.camera.talkman.windowsaf 1
adb shell setprop persist.camera.talkman.windowscaf 1
adb shell getprop init.svc.talkman-stock-af
adb shell am start -a android.media.action.STILL_IMAGE_CAMERA -p org.lineageos.lumiacamera
```

Zbierz 10 cykli blisko→daleko→blisko i po pięć zdjęć tablicy dla 0°/90°, przy 1× i 2×. Zapisz FPS, opóźnienie pomiędzy żądaniem a pierwszym ruchem DAC, czas do blokady, liczbę ruchów i końcowy stan AF. W oddzielnych ujęciach wykonaj ręczny sweep wokół maksymalnej ostrości w trybie Pro. Określ maksimum MTF50 z tej samej krawędzi przy stałym ISO/czasie i z zachowaną kolejnością DAC.

W osobnym terminalu uruchom śledzenie przed otwarciem wizjera w każdym bloku, podmieniając `FAZA` na `A`, `B0`, `B1`, `C` itd.

```bash
D=camera-re3-20261130
FAZA=A
adb logcat -b main -b system -b crash -v threadtime |
  tee "$D/phone/log-$FAZA.txt" |
  grep --line-buffered -Ei 'PDAF_(PROBE|DIVERT|SHADOW|CAPTURE|NIPS)|ORIGINAL_AF|ORIGINAL_LENS_ACK|ORIGINAL_CAF|AF_VIEWPORT|AF_DIAG_SET|TALKMAN_ISO_ASF|missing configuration|CSID|IOMMU|Watchdog|Fatal signal'
```

## B · faza przy wyłączonym sterowaniu PDAF

**B0.** Włącz obserwatora. Powtórz cykle z bazową konfiguracją sensora. Zdarzenie `PDAF_DIVERT` pokaże, czy w tym trybie jest już dostępne rzeczywiste źródło.

```bash
adb shell setprop persist.camera.talkman.pdaf 1
adb shell setprop persist.camera.talkman.pdafcap B0
```

**B1.** Zamknij Aparat, odblokuj flagę trybu 2, uruchom ponownie daemon i wróć do 16:9. Zacznij od samego wizjera, potem oddzielny cykl AF. Przy udanej próbie oczekuj `PDAF_PROBE mode=2`, dalej `PDAF_DIVERT`, a w zaakceptowanej klatce BF również `PDAF_SHADOW` z tym samym numerem. Sprawdź także `ORIGINAL_AF_WINDOW` i końcowy wynik AF. Następny token stosuj dopiero po ponownym otwarciu sesji.

```bash
adb shell am force-stop org.lineageos.lumiacamera
adb shell setprop persist.camera.talkman.pdafprobe 1
adb shell setprop persist.camera.talkman.pdafcap B1
adb shell setprop ctl.restart qcamerasvr
adb shell getprop init.svc.qcamerasvr
adb shell am start -a android.media.action.STILL_IMAGE_CAMERA -p org.lineageos.lumiacamera
```

Jeśli B1 ma prawidłowy obraz i brak zdarzeń, zrób oddzielną krótką próbę **B2** z `persist.camera.pdaf.enable=1`. Ta właściwość uruchamia ścieżki dostawcy, więc rozpocznij od statycznej sceny i ręcznie zablokowanej soczewki, sprawdź bufor, a następnie wróć do oryginalnego AF na krótki cykl. Szukaj również `missing configuration: cal:0 settings:0`. Pojawienie się samego logu parsera bez `PDAF_DIVERT usable=1` może oznaczać brak wiarygodnej długości. Wtedy przechwyć deskryptor i długość źródłowego transferu IFACE przed próbą odczytania zawartości.

```bash
adb shell am force-stop org.lineageos.lumiacamera
adb shell setprop persist.camera.pdaf.enable 1
adb shell setprop persist.camera.talkman.pdafcap B2
adb shell setprop ctl.restart qcamerasvr
adb shell getprop init.svc.qcamerasvr
adb shell am start -a android.media.action.STILL_IMAGE_CAMERA -p org.lineageos.lumiacamera
```

Gdy pojawią się błędy CSID/IOMMU, ekran przestanie się odświeżać lub znikną BF/BHIST, zakończ tę próbę i użyj poniższego wyłączenia:

```bash
adb shell am force-stop org.lineageos.lumiacamera
adb shell setprop persist.camera.pdaf.enable 0
adb shell setprop persist.camera.talkman.pdafprobe 0
adb shell setprop persist.camera.talkman.pdafcap 0
adb shell setprop persist.camera.talkman.pdafmotor 0
adb shell setprop persist.camera.talkman.pdaf 0
adb shell setprop ctl.restart qcamerasvr
```

Przy prawidłowym strumieniu sprawdź odwrócenie znaku w stałej scenie po każdej stronie najlepszego DAC. Porównaj `DAC − mftDefocus` z maksimum kontrastu w tej samej części obrazu. `mftDefocus` to arytmetyczne `clarkDefocusQ14 >> 13`, zgodnie z fabrycznym MFT. Obliczenie zakłada położenie okna Clark z trybu 2. Powtórz próbę dla skrajnych odległości i położenia poza środkiem. Dla płaskiej szarości, słabego światła i tła o powtarzalnej fakturze sprawdź rozkład confidence względem prawdziwego błędu DAC. Fabryczny MFT podaje surowe confidence do progu 230 w NIPS. Sprawdź ten sam rozkład po stronie Clark.

```bash
D=camera-re3-20261130
adb shell 'ls -1 /data/vendor/camera/pdaf-*.bin' |
  tr -d '\r' | while IFS= read -r file; do
    adb pull "$file" "$D/phone/pdaf/"
  done
adb pull /sdcard/DCIM/LumiaCameraTest "$D/phone/"
adb shell dumpsys media.camera > "$D/phone/camera-after-pdaf.txt"
```

## B3 · ruch od PDAF po sprawdzeniu bufora

Przejdź do B3 po uzyskaniu na kontrolowanej scenie wiarygodnego formatu 16×12, zgodnego frame ID i poprawnego kierunku przewidywanego DAC. Porównaj odległy cel z bliskim, a potem tę samą zmianę przy obniżonym świetle. Zachowaj wyłącznie wstępnie potwierdzony wariant dostawy B1 lub B2.

```bash
adb shell am force-stop org.lineageos.lumiacamera
adb shell setprop persist.camera.talkman.afframe 1
adb shell setprop persist.camera.talkman.pdaf 1
adb shell setprop persist.camera.talkman.pdafprobe 1
adb shell setprop persist.camera.talkman.pdafcap B3
adb shell setprop persist.camera.talkman.pdafmotor 1
adb shell setprop ctl.restart qcamerasvr
adb shell am start -a android.media.action.STILL_IMAGE_CAMERA -p org.lineageos.lumiacamera
```

Sprawdź `PDAF_NIPS frame=… physical=… confidenceCells=…`, następny `ORIGINAL_LENS_ACK` i końcowy status po nowym SOF. Kryteria dla pierwszej próby to prawidłowy kierunek skoku, pozycja w zakresie 621–1481, kontrastowa weryfikacja oraz możliwość powtórzenia stanu A przy braku fazy. Porównaj liczbę ACK, czas do blokady oraz maksimum MTF50 z A. Jeśli kierunek lub odległość skoku nie zgadzają się z pomiarem, ustaw `pdafmotor=0`, zamknij i otwórz sesję oraz pozostaw obserwację. Wyłącz PDAF według procedury B przed C.

## C · twarz, wielokrotne ROI i zoom

Po wyłączeniu B ustaw `adb shell setprop persist.camera.talkman.afregions 1`. W aplikacji włącz wykrywanie twarzy. Zbierz tablicę centralnie, dotyk na bocznym celu, twarz przemieszczającą się wolno, i dwie twarze na różnych odległościach. Przy kilku polach Camera2 użyj klienta, którego HAL akceptuje więcej niż jeden region. Wykonaj 1×, 1,5× i 2×, oba obroty oraz powrót z zoomu podczas AF. Sprawdź `ORIGINAL_AF_EXTENDED_ROI`, `ORIGINAL_AF_CROP`, `ORIGINAL_AF_WINDOW`, odmowy konfiguracji i kolejność SOF/BF. W centrum typowy kadr 1× powinien dać okno 55×55%, dotyk i twarz 20×35%. Przy 2× porównaj położenie z rzeczywistym kadrem, a nie z pełną matrycą.

## D · CAF wideo

W osobnej serii A/B ustaw `adb shell setprop persist.camera.talkman.afvideocaf 1`, restartując aplikację pomiędzy seriami. Użyj 1080p/30. Wykonaj trzykrotnie wizjer→REC→pauza→wznowienie→stop, w trakcie przenieś cel z bliska na daleko i sprawdź dotyk lub lock/cancel. Szukaj `ORIGINAL_CAF_RUNMODE` i `ORIGINAL_AF_BEGIN mode=continuous controls=4`, a następnie stabilizacji bez stałego pompowania AF. Zbierz FPS i upuszczone klatki.

## E · wyostrzanie

Wyłącz poprzednie próby, ustaw `adb shell setprop persist.camera.talkman.sharpeniso 1`. Obserwuj `TALKMAN_ISO_ASF`. W tylnym still wybierz Pro z ręcznym ISO i czasem, lampa wyłączona, zapis natywnego JPEG. Zmieniaj oświetlenie/czas dla ISO 50/100/200/400/1600/3200 w zakresie wspieranym przez urządzenie. Porównaj tę samą tablicę i płaskie pole z `sharpeniso=0/1`. Przy pomiarze obróbki zablokuj fizyczny focus na maksimum. Zmierz MTF50, overshoot, szum i utratę tekstury, zapisując także rzeczywiste ISO z wyniku. Materiał z ARC porównaj w osobnej serii.

Po zakończeniu przywróć wartości z `properties-before.txt` oraz wyjściowy katalog zapisu dopiero po zebraniu zdjęć. Użyj `0` dla nowych przełączników, które przed testem były puste.
