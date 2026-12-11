# Lumia 950 RM-1104 · warp EIS Windows dla ROM v21

Próba przekazuje macierz modelu Windows do zdarzenia bufora **tylnego VIDEO w C2D**. Wymaga `persist.camera.talkman.wineiswarp=1`, `persist.camera.talkman.wineis=1` i czynnego Clark EIS 2.0. Domyślna wartość obu właściwości to `0`. Na każdą klatkę bez poprawnego dopasowania działa oryginalny tor Clark.

## PROVEN · ELF Clark i replay ARM32

Adresy kodu poniżej są VA Thumb bez bitu 0. Podane adresy kodu w pierwszym segmencie LOAD mają tę samą wartość co offset pliku. Harness zapisuje SHA-256 lokalnych ELF. Wywołania systemowe, alokacja i granice między wybranymi modułami są podstawiane przez fixture. [Wynik replayu](evidence/clark-replay.json)

| Etap i ELF | Offset | Ustalenie |
| --- | --- | --- |
| Wybór toru w `libmmcamera2_pproc_modules.so` | `0x5224–0x524E`, `0x5436–0x545E` | HAL tworzy VIDEO dla Surface z flagą VIDEO_ENCODER. Tablica PPROC dla VIDEO (4) umieszcza C2D przed CPP przy IS type 4. Replay potwierdza przejście dla podstawionych modułów CPP, C2D i opcjonalnego VSTAB, z maską dodatkowych funkcji 0. Dla IS type 0 przy tej masce C2D jest pomijany. |
| Overscan w `libmmcamera_isp_scaler_encoder44.so` | `0x2770`, `0x2FF0–0x308A`, `0x4488–0x44BE` | Przy aktywnym DIS scaler bierze zgłoszony wymiar (d), liczy `align32(d + trunc(0.1 × d))` i ogranicza do okna sensora. Kopia parametrów przekazuje dalej wymiary wyjściowe i bazowe. Replay bez limitu sensora daje **2112×1216** dla 1080p i **1408×800** dla 720p. Test z limitem sensora daje 4001×2300 dla żądania 3840×2160. To wymiary z algorytmu scalera. |
| Konfiguracja IS w `libmmcamera2_isp_modules.so` i `libmmcamera2_stats_modules.so` | ISP `0x8ED6–0x8F26`, stats `0x28D1C`, `0x28D78`, `0x2B170–0x2B18C`, `0x29DBC–0x29DCC` | ISP wysyła DIS_CONFIG (0x2C). Stats tworzy parametry z oddzielnych wymiarów DIS i VFE. Inicjalizator Clark przekazuje połówkę różnicy do `eis2_init`. Dla wymiarów scalera daje to 96×68 i 64×40 px na stronę. Windows z wcześniejszego replayu ma 2112×1188 i 1408×792, czyli 96×54 i 64×36 px. |
| Producent gyro i macierzy w `libmmcamera2_stats_modules.so` oraz `libmmcamera2_is.so` | stats `0x2AFCC–0x2B05E`, `0x29718`, `0x29C74`, is `0x3864`, `0x42E8` | Stats przekazuje trzy S32 oraz U64 w µs do `poke_gyro_sample`. Producent podaje wyjście `+0x24` jako 9×F32. W testowym rozruchu Clark z marginesem wirtualnym 0,025 zapisał diag(1/1,05, 1/1,05, 1) i zwiększył licznik. Puste okno pozostawiło licznik i poprzednie bajty mimo statusu 0. |
| ID i pakiet w `libmmcamera2_stats_modules.so` | `0x2B404–0x2B430`, `0x2B5A4–0x2B618`, `0x287F4–0x2896A` | Worker łączy zdarzenia statystyk i gyro według ID. DIS_UPDATE 0x34 niesie identity i ID klatki pod +0/+4, flagę warpu pod +8, 36 B od +0x0C, flagi 0x0F pod +0x30, crop i rozmiar od +0x34. Replay packera objął nagranie, wybór PREVIEW po opuszczeniu nagrania i odrzucenie ujemnego cropu. |
| Konsumenci `libmmcamera2_c2d_module.so` i `libmmcamera2_cpp_module.so` | C2D `0x4EF4`, CPP `0x94C0`, C2D `0x4298` i `0x715A–0x716C` | C2D kopiuje macierz i flagi także do strumienia powiązanego. CPP pobiera crop. Przy DIS aktywnym oba moduły oznaczają aktualizację jako dostępną i zwalniają przytrzymany bufor z ID ≤ ID aktualizacji. Ważność DIS i flaga warpu są oddzielne. Konstruktor C2D kopiuje ID bufora pod +0x50 oraz macierz pod +0x11C. |
| Konwencja `libmmcamera2_c2d_module.so` i `libC2D2.so` | C2D `0x7F56–0x804A`, Lens `0x11E64–0x12084` i `0x11CFA–0x11D52` | C2D przekazuje 9 kolejnych F32 wierszami, origin 0,0 i flagi 15. To odwrotna homografia, z przesunięciami w pikselach w układzie o początku w środku. Normalizator dodaje początek po projekcji przez domnożenie trzeciego wiersza w jednorodnych współrzędnych. Korekta formatu dotyczy `m02 += m01 × 0,5 × (W/H − 1)`, bo gałąź C2D odejmuje w członie mieszanym X pół piksela w skali H. Replay porównał 24 punkty dla jednostkowej, afinicznej i niesymetrycznej macierzy perspektywicznej w dwóch rozmiarach. Błąd w punktach przed kodowaniem polecenia GPU był mniejszy niż 0,001 px. |

Model i granice okien Windows pochodzą z v20. Dowód ich zgodności numerycznej z WinCore jest opisany w poprzedniej rundzie. [WinCore](../../camera-re7-20261203/eis/README.md)

## Implementacja i łaty

- [01-wineiswarp-clark.patch](patches/01-wineiswarp-clark.patch) zawiera moduł ARM32 i zmianę HAL3 w dozwolonych katalogach. W HAL skorygowano wymiary sesji podawane obserwatorowi dla 720p i 1080p. Dotychczas odczytywał parę wypełnianą przez gałąź 4K. Próba może włączyć Clark EIS 2.0 na tylnym VIDEO mimo zgłoszonej możliwości OIS, przy `persist.camera.eis.enable=1`, deklarowanej obsłudze EIS 2.0 i obsługiwanym rozmiarze. `persist.camera.talkman.wineisclark=1` pod tą samą bramką uruchamia Clark w fazie porównawczej z `wineiswarp=0`. Domyślna wartość `wineisclark` to `0`. Wybór sesji odbywa się przy ponownym otwarciu aparatu. HAL wybiera typ 4 przy aktywnym DIS, więc w próbie `camera.is_type` pozostaje na 0.
- [90-rom-v21-integracja-demona.patch](patches/90-rom-v21-integracja-demona.patch) jest oddzielną łatą dla integratora. Dodaje moduł do pakietów produktu i preload w usłudze `qcamerasvr`. Oba pliki są poza zakresem źródeł warpu. Są potrzebne, ponieważ C2D i stats działają w `mm-qcamera-daemon`, który ma odrębną przestrzeń adresową od HAL3. Kopie i obie łaty są w tym katalogu. Produkcyjnych plików drzewa nie zmieniono.
- Przechwytywane funkcje wywołują oryginały. Odczyty struktur prywatnych i podmiana są możliwe tylko dla sprawdzonych GNU Build ID stats, IS, C2D i libC2D2. Edycja ogranicza się do 36 B w nowym zdarzeniu bufora C2D. Stats przechowuje jednego kandydata, a pakiet DIS musi potwierdzić jego identity, ID, flagi, rozmiar i rodzime bajty macierzy. Konsument jeszcze raz sprawdza te bajty, wiek ≤50 ms, pozycję strumienia w torze VIDEO EIS 2.0, konfigurację wyjścia i wejścia oraz orientację warpu. Pozwala to ominąć ponowne użycie macierzy przez starszą klatkę lub PREVIEW.
- EIS liczy model z logicznym marginesem Windows. Na ścieżce z wyrównanym wejściem Clark używa tego samego środka i skali ruchu w pikselach, z ograniczeniem projekcji do aktywnego wejścia. Dopuszczone są tylko cztery pary wejście→wyjście z powyższych tabel, przy zgodności aktywnego wymiaru stats i C2D. Bufor bez próbki po obu stronach każdego okna, luka >12 ms, brak nowego wyniku native i zatrzymana gałąź modelu (`held`) pozostawiają macierz Clark. Stan sesji wygasa na deinit i skokach SOF. Bufory i kolejki C2D nadal obsługuje kod Clark.

## INFERRED · warunki próby i ryzyka

- Aktywne wymiary na telefonie zależą od okna sensora, podglądu/VIDEO na wspólnym wejściu, wyboru strumienia natywnego i konfiguracji downstream. Reguła scalera jest zmierzona w ELF. Konkretny rozmiar dotarcia do C2D oraz sposób, w jaki GPU ustawia próbki Y/UV, wymagają klipu z urządzenia. Centrowane powiązanie obszaru Windows z wyrównanym Clark jest wyborem portu. Optyczne pole widzenia, zgodność osi i faza SOF względem Windows pozostają do pomiaru.
- Wariant pobiera jedną kopię istniejących danych gyro w demonie, bez dodatkowego HIDL wymaganego przez observer. Hostowy replay używa sztucznych próbek. Rzeczywista dostępność okna Windows (szczególnie jego końca dla krótkich ET), przeliczenie w µs i zgodny znak ruchu trzeba zweryfikować. Przy brakującym końcu okna kod zachowuje Clark bez opóźniania bufora.
- Relokacje ARM `R_ARM_JUMP_SLOT` wskazują punkty przechwycenia, a linkowanie ARM32 sprawdza prototypy i zależności. Skuteczność preloadu w konkretnym obrazie v21 weryfikuje faza 0 wraz ze sprawdzeniem map procesu. Przy błędach linkera moduł należy wycofać wraz z jego wpisem preload.
- Przechowywanie tylko ostatniego kandydata może zwiększyć fallback przy zmianie kolejności callbacków. Naprzemienne użycie Windows i Clark może powodować skoki kadru. Test ruchu powinien zmierzyć ich częstość i wielkość wraz z PTS. Próba zachowuje natywne bufory i synchroniczne wywołania. Narzut C na wątku stats i logowanie trzeba zmierzyć na urządzeniu.

## Próba telefonu po wgraniu v21

Polecenia poniżej są dla właściciela. W tej rundzie wykonano wyłącznie próby offline. W Aparacie 9656 ustaw folder **DCIM/LumiaCameraTest** przed pierwszym zapisem, Camera2, 1×, HDR wideo wyłączone, 30 fps i tylny moduł. Utrzymaj te same ustawienia stabilizacji, zapisu, ostrości i orientacji w fazach A i B. Potrzebny jest build testowy z działającym adb root i wgranymi obiema łatami.

Ustaw właściwy numer seryjny, potwierdź wersję i zapisz właściwości. W terminalu na hoście z katalogu `work`:

```bash
o=camera-re8-20261203/eiswarp
phone="$o/evidence/phone"
mkdir -p "$phone"
serial=<SERIAL>
a() { adb -s "$serial" "$@"; }
pkg=org.lineageos.lumiacamera
a shell getprop ro.product.device
a shell getprop ro.build.display.id
a shell id
a shell ls -l /vendor/lib/libtalkman_wineis_warp.so
a shell 'grep libtalkman_wineis_warp /proc/$(pidof mm-qcamera-daemon)/maps'
a shell mkdir -p /sdcard/DCIM/LumiaCameraTest
keys=(persist.camera.talkman.wineis persist.camera.talkman.wineiswarp
      persist.camera.talkman.wineisclark persist.camera.eis.enable
      camera.is_type persist.camera.gyro.android persist.camera.stats.debug)
for k in "${keys[@]}"; do
    printf '%s\t%s\n' "$k" "$(a shell getprop "$k" | tr -d '\r')"
done > "$phone/restore.tsv"

phase() {
    local old now j k
    local vals=("$@")
    old=$(a shell pidof mm-qcamera-daemon | tr -d '\r')
    a shell am force-stop "$pkg" || return
    for j in "${!keys[@]}"; do
        k=${keys[j]}
        a shell setprop "$k" "${vals[j]}" || return
        [[ $(a shell getprop "$k" | tr -d '\r') == "${vals[j]}" ]] || return 1
    done
    a shell setprop ctl.restart qcamerasvr || return
    for j in {1..20}; do
        now=$(a shell pidof mm-qcamera-daemon | tr -d '\r')
        if [[ -n $now && $now != "$old" &&
              $(a shell getprop init.svc.qcamerasvr | tr -d '\r') == running ]]; then
            a shell am start -a android.media.action.VIDEO_CAMERA -p "$pkg"
            return
        fi
        sleep 0.5
    done
    return 1
}
```

| Faza | Komenda | Oczekiwany wynik |
| --- | --- | --- |
| 0 | `phase 0 0 0 0 0 1 1` | Kamera działa z wczytanym modułem i domyślną bramką. Brak podmian. Zdjęcie i klip kontrolny zapisane w folderze testowym. |
| A | `phase 1 0 1 1 0 1 1` | `clarkTrial=1`, `dis=1`, `isType=4` dla VIDEO. Natywny EIS i te same parametry sesji co w B. |
| B | `phase 1 1 1 1 0 1 1` | `WINEISWARP_GEOMETRY`, potem `READY` i `APPLY` ze zgodnym ID. `FALLBACK` wskazuje faktyczny powód pominięcia. |
| C | `phase 0 1 1 1 0 1 1` | Kontrola zależności od `wineis`. Brak podmiany przy `wineiswarp=1`. |
| D | `phase 1 1 1 0 0 1 1` | Kontrola braku natywnego toru DIS. Brak podmiany. |

Zbieraj log w drugim terminalu od otwarcia aparatu do końca sceny. Powtórz z osobną nazwą dla każdej fazy i rozdzielczości.

```bash
phase_name=B-1080p
adb -s <SERIAL> logcat -b main -b system -b crash -v threadtime -T 1 |
    grep --line-buffered -Ei 'WINEIS_|WINEISWARP_|DIS_CONFIG|Input Frame Cfg VFE|gyro_data.sof|eis2|camera.*(drop|error)|IOMMU|CSID|avc: denied|fatal signal|linker' |
    tee "camera-re8-20261203/eiswarp/evidence/phone/$phase_name.log"
```

1. W A i B dla 1080p30 i 720p30 przy jasnym świetle nagraj tę samą planszę z liniami dochodzącymi do brzegów. Zrób 10 s na statywie, 10 s panoramy poziomej ±3°, 10 s pionowej ±3°, 10 s roll ±3° i 20 s marszu po tej samej trasie. Powtórz trzykrotnie i zamień kolejność A/B w drugiej parze. Zanotuj ET, FPS i orientację. Sprawdź kratkę, brak czarnych krawędzi i kierunek ruchu. Powtórz z obrotem o 90°.
2. W B nagraj 180 s do pomiaru klatek, potem wykonaj stop→start, wyjście z aparatu i ponowne otwarcie. Sprawdź 4K, przód, zdjęcie w trybie foto i livesnapshot, jeśli aplikacja go obsługuje. Żadne zdjęcie ani film testowy nie powinny trafić poza **DCIM/LumiaCameraTest**. Dla przodu i 4K oczekuj braku `APPLY`.
3. Dla każdego `APPLY` połącz `READY` po identity i ID z tej sesji oraz sprawdź `WINEIS_BUFFER driverFrame`. `WINEISWARP_GEOMETRY` pochodzi z inicjalizatora stats. W `FALLBACK stage=c2d` pole `input` pochodzi z właściwego zdarzenia C2D. `gyro_window` oznacza brak pełnego pokrycia. `clark_no_matrix` oznacza, że native nie zwiększył licznika. `identity_or_age` wskazuje brak aktualizacji pasującej do bufora. Porównaj odsetek podmian i przerwy między nimi, oddzielnie po 15 klatkach rozruchu. Dla oceny optycznej wymagaj stabilnego ruchu w B, braku dodatkowych zatrzymań względem A i ciągłych PTS. Spadek pokrycia poniżej 99% po rozruchu wymaga osobnego sprawdzenia skoków kadru. Do oceny rozmiaru używaj aktywnych wymiarów z logu, a nie stride.
4. Zapisz stan i pobierz do podkatalogu fazy. Trzymaj osobno klipy każdej próby. To są polecenia hosta, po wykonaniu testu na telefonie:

```bash
phase_name=B-1080p
a shell dumpsys media.camera > "$phone/$phase_name-camera.txt"
a shell dumpsys sensorservice > "$phone/$phase_name-sensors.txt"
a shell ls -lt /sdcard/DCIM/LumiaCameraTest > "$phone/$phase_name-files.txt"
mkdir -p "$phone/$phase_name"
a pull /sdcard/DCIM/LumiaCameraTest "$phone/$phase_name/"
ffprobe -v error -select_streams v:0 -show_entries frame=best_effort_timestamp_time \
    -of csv=p=0 "$phone/$phase_name/LumiaCameraTest/NAZWA_KLIPU.mp4"
```

Zestaw A/B ma sceny `film-1080p30`, `film-720p30`, `film-4K30` i `film-przod` w planie `eis`. Dostarczony [adapter](tests/ab_warp.py) korzysta z jego tych samych scen, journalu i zbierania klipów, podstawiając właściwości faz A/B. Uruchom go z A/B zamiast ręcznej funkcji `phase`. Nie uruchamiaj obu procedur równocześnie.

```bash
python3 -B "$o/tests/ab_warp.py" plan eis
python3 -B "$o/tests/ab_warp.py" run eis --variant B --case film-1080p30 --case film-720p30
```

Po próbie ręcznej zamknij aparat, przywróć ustawienia aplikacji, przywróć właściwości z kopii i zrestartuj daemon. Przy próbie z adapterem journal i odtwarzanie obsługuje abkit.

```bash
a shell am force-stop "$pkg"
while IFS=$'\t' read -r k saved; do
    a shell "setprop '$k' '$saved'" || break
done < "$phone/restore.tsv"
a shell setprop ctl.restart qcamerasvr
a shell getprop persist.camera.talkman.wineiswarp
```

## Weryfikacja offline

```bash
o=camera-re8-20261203/eiswarp
bash "$o/tests/offline.sh"
bash "$o/tests/compile_hal.sh"
bash "$o/tests/check_patches.sh"
```

[ARM32 i replay](evidence/offline.txt) · [Kompilacja HAL3 ARM32](evidence/hal-offline.txt) · [Dry-run łatek](evidence/patch-dry-run.txt)
