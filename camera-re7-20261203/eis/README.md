# Lumia 950 RM-1104 · EIS Windows i próba HAL3 dla ROM v20

Port C odtwarza producenta okien i obliczenia macierzy WinCore. W 14 sekwencjach dla 720p i 1080p wszystkie **1274 macierze F32** miały te same wartości co oryginalny Thumb w Unicorn. **968** macierzy było identycznych bajtowo, w pozostałych **306** różnił się wyłącznie bit znaku zera. Próba HAL3 jest domyślnie wyłączona. Po włączeniu liczy macierz w tle i zapisuje ją do logu, bez podawania jej do toru obrazu. [Replay macierzy](evidence/core-replay.json) · [Replay granic okien](evidence/timing-replay.json)

## PROVEN · geometria, czas i macierz

AVStream `qccamavs8992.sys` ma tablicę w VA `0x4410D8` / plik `0x404D8`. Kod `0x4A8244` / `0x8C844` dla flagi `0x08` wybiera 1408×792→1280×720 i 2112×1188→1920×1080. Daje to odpowiednio 64×36 i 96×54 px centrowanego fizycznego zapasu na stronę. Na wejściu 3840×2160 badana gałąź wywołała tylko wyłączenia EIS i DIS. [Negocjacja AVStream](../../camera-re6-20261203/gain-eis/evidence/eis-replay.json)

W tabeli **VA / plik** odnosi się do lokalnego `local-resources/extracted/windows-camera-audio/qccamcore8992.sys`. Skrót binarium znajduje się w wynikach replayu. Prywatne binaria i dane pomiarowe pozostają lokalne.

| Etap | VA / plik | Wynik |
| --- | --- | --- |
| Producent czasu | `0x438304 / 0x37704`, `0x430E34 / 0x30234` | Wrapper bierze całkowity FPS z wartości Q8, po czym producent liczy `T = floor(10⁹/FPS)` i `h = trunc(F32(F32(ET × 10⁹) × 0,5))`, gdzie ET jest F32 w sekundach. Dla wejściowego stempla `t` okno RS to `[t−h, t+T−h]`. Koniec 3DR to `t+floor(T/2)−h`. Początek to poprzedni koniec 3DR, a przy braku poprzednika lub jego wyprzedzeniu bieżącego końca jest to `t−h−15 ms`. |
| Odczyt okien | `0x438358 / 0x37758`, `0x4383E8 / 0x377E8`, `0x5574B8 / 0x1568B8` | Tablica metod w pliku `0x1E5FE4–0x1E5FEC` zawiera wrapper i oba gettery. Gettery zwracają granice, powiązane dane i ET. Dla niedopasowanego frame ID zwróciły 39. WinCore dla tej samej klatki zapełnia dwa oddzielne bufory maks. 15×24 B. X/Y/Z są S32, timestamp U64 na `+0x10`. Puste okno daje status 29. |
| RS | `0x5594FC / 0x1588FC`, `0x558570 / 0x157970`, `0x558648 / 0x157A48` | Całkowanie trapezami w Q16. Endpointy interpolowane całkowitoliczbowo, z iloczynem w dolnych 32 bitach. Dla dwóch próbek badana gałąź RS przycina początek. Całki osi X/Y stają się przesunięciami w pikselach z bazową skalą 19,5 px/° dla W=1920. Z przesunięć narożników powstaje jedna macierz RS, zasadniczo ścinanie X i skala Y zależna od wiersza. |
| 3DR i filtr | `0x55976C / 0x158B6C`, `0x5590F8 / 0x1584F8`, `0x55884C / 0x157C4C`, `0x558B38 / 0x157F38` | Średnia odchyleń standardowych osi w oknie zasila filtr ruchu `0,9×historia + 0,1×nowy pomiar`. Poniżej 0,003 WinCore zachowuje ostatnią macierz. Koryguje bias każdej próbki przez EMA z obcięciem do S32, dla Z używa `alpha+0,01`. Całkuje od końca okna, mnożąc znormalizowane kwaterniony małych rotacji z prędkości i odstępu próbek. Składa je z orientacją historyczną i stosuje SLERP od identyczności z retencją 0,93 lub 0,98 przy `alpha < 0,015`. Ogniskowa modelu to `1755×W/1920` px. |
| Model orientacji | `0x5578F8 / 0x156CF8`, `0x558B38 / 0x157F38` | Projektowany obrót jest skalowany intrinsics modelu (K), a w konwencji wierszowej składany jako `RS × 3DR`. Horyzont wynika z kompensacji składowej roll i powrotu orientacji do identyczności. Ścieżka użyta w replayu operuje na żyroskopie. Brak wejścia z wektorem grawitacji w tych wywołaniach. |
| Margines i ograniczenie ruchu | `0x5574B8 / 0x1568B8`, `0x558D5C / 0x15815C`, `0x557E12 / 0x157212` | `dx=(IW−W)/2`, `dy=(IH−H)/2`, `p=min(dx/W,dy/H)`. Progi wewnętrzne to `(dx/2,dy/2)×(p+virtual)/p`, czyli (48,27) w 1080p przy `virtual=0`. Sprawdzane są projekcje czterech wycentrowanych narożników wejścia. Po przekroczeniu progu jest druga próba z połową nowej rotacji. Drugie przekroczenie przywraca ostatnią macierz i przesuwa bias ku ostatniej próbce. Przesunięcia narożników, ET i wielkość bias zmieniają alpha. |
| Wyjście | `0x5578F8 / 0x156CF8`, `0x55846C / 0x15786C`, `0x558990 / 0x157D90`, `0x438236 / 0x37636` | Dla frame ID ≤15 wyjście zawiera tylko odwrotny zoom w X/Y. Dalej WinCore mnoży dwa diagonalne elementy złożonej macierzy przez `1+2×virtual`, odwraca macierz i zapisuje 9×F32. Getter sprawdza ID klatki przy wydaniu dziewięciu słów. [Getter](../../camera-re5-20261130/evidence/ois-core-4381f0.asm) |

W `timing.py` wykonano procedurę `0x430E34` i oba oryginalne gettery na siedmiu klatkach. Porównano wszystkie cztery U64 bajtowo, również przy zmianie FPS, zmianie ekspozycji i poprzednim końcu 3DR późniejszym od nowego. W `compare.py` na wejściu do WinCore podstawiono dostawcę granic i próbek, a jego funkcje inicjalizacji, pobrania okien i transformacji wykonano w Unicorn. Wektory obejmowały spoczynek, panoramę, sinus, przejście z silnego ruchu do spoczynku, duży jitter oraz 1, 2 i 15 próbek. Porównano wszystkie bity macierzy i policzono osobno przypadki różniące się znakiem zera. Stan C zachowuje ostatnie pomiary narożników przy wykryciu spoczynku, jawnie zastępując zależność oryginału od zachowanych danych na stosie.

## INFERRED · granica dowodu

- Wejściowy `t` jest 64-bitowym czasem przekazanym producentowi Windows. Jego faza wobec pierwszego wiersza i fizycznego SOF, wartość `virtual` dla konkretnej sesji i zgodność osi/czasów gyro obu systemów wymagają pomiaru. Konstruktor pod `0x5573C4 / 0x1567C4` inicjuje `virtual=0,025`, alpha 0,05 i filtr ruchu 0,01. RS WinCore jest jedną globalną macierzą dopasowaną do narożników. Implementacja nie zakłada dowolnej mapy obrotu per wiersz.
- W Androidzie kandydat `t` jest stemplem bufora metadanych przeniesionym z MONOTONIC do BOOTTIME za pomocą pary odczytów przy callbacku. `CAM_INTF_META_SENSOR_TIMESTAMP`, stempel bufora, ET i skew są rejestrowane osobno. Camera2 w v19 deklaruje `TIMESTAMP_SOURCE_UNKNOWN`. Pole `driverNs` może oznaczać inną fazę niż SOF. Native Clark może raportować `gyro_data.sof` w oddzielnej domenie. [Źródło znacznika V4L2](../../android-19/device/msft/talkman/camera/QCamera2/stack/mm-camera-interface/src/mm_camera_stream.c#L1263) · [Zegary jądra](../../android-19/kernel/mmo/msm8994/drivers/media/platform/msm/camera_v2/isp/msm_isp_util.c#L335)
- Obserwator przyjmuje 30 fps, `virtual=0` i surowe osie Androida w rad/s, kwantowane do Q16. Prosi o okres 5 ms, odrzuca zbyt duże przerwy oraz okna bez próbek po obu stronach. Daje próbę numeryczną i pomiar dostępności danych. Logowany roll nie dowodzi stabilizacji względem rzeczywistego horyzontu. Wyników optycznych ani zgodności 1:1 na telefonie jeszcze nie ma.

## Łaty i markery

1. [01-wineis-core-observer.patch](patches/01-wineis-core-observer.patch) dodaje `camera/eis` z biblioteką C i opcjonalnym modułem ARM32 `libtalkman_wineis_observer`. Do obrazu próbnego v20 należy włączyć ten moduł w liście pakietów integratora, tak by był w `/vendor/lib/libtalkman_wineis_observer.so`. Obie łaty mieszczą się w dozwolonych katalogach. Moduł może też być zbudowany samodzielnie. `tests/offline.sh` weryfikuje linkowanie z lokalnymi zależnościami ARM32.
2. [02-wineis-hal3-observation.patch](patches/02-wineis-hal3-observation.patch) dodaje obserwację przy `persist.camera.talkman.wineis=1`. Zmianę wartości stosuje się po zamknięciu i ponownym otwarciu sesji. Odczyt domyślny to `0`. Kod nie wysyła nowego typu strumienia, nowych wartości DIS/OIS ani geometrii do sterownika. Sesja metadanych żyroskopu jest tworzona przez próbny moduł tylko dla tylnego wideo 1920×1080 lub 1280×720. Worker jest zatrzymywany przy flush, rekonfiguracji lub zamknięciu sesji. Okna i macierze są liczone bez oczekiwania na żyroskop w wątku HAL3.
3. Dwa dry-runy z `--fuzz=0` wykonano względem obecnego drzewa v19. Osobno skompilowano zmienione pliki `QCamera3HWI.cpp`, `QCamera3Stream.cpp`, `QCamera3Channel.cpp`, C i część HIDL, a następnie zlinkowano moduł ARM32. [Dry-run](evidence/patch-dry-run.txt) · [Kompilacja](evidence/offline.txt)

| Marker | Interpretacja |
| --- | --- |
| `WINEIS_CONFIG` | Rozmiar Camera3, typ IS i DIS wysyłane do backendu oraz `buffer`/stride/scanline z alokacji wyjściowego streamu. `expectedOverscan` odnosi się do tablicy Windows. Dla prywatnego bufora ISP log jawnie podaje `ispOverscan=unavailable`. |
| `Input Frame Cfg VFE WxH=… DIS WxH=…`, `MCT_EVENT_MODULE_ISP_DIS_CONFIG` | Źródła rzeczywistej geometrii wewnętrznej, jeżeli ścieżka Clark wyemituje te logi. W `libmmcamera2_stats_modules.so` ciągi mają offset pliku `0x37D80/0x3746C`. Brak rekordu oznacza brak pomiaru. Stride/scanline są wyrównaniem alokacji. |
| `WINEIS_BUFFER`, `WINEIS_SYNC` | Związek request ID, driver ID i stempla bufora wideo z czasem metadanych, ET, skew oraz przesunięciem zegarów. Klucz połączenia to request ID w tej samej sesji. |
| `WINEIS_SENSOR`, `WINEIS_GYRO`, `WINEIS_WARP` | Wynik subskrypcji HIDL, granice i pokrycie obu okien oraz macierz `source=shadow`. `status=29` oznacza brak pokrycia, `queue_full` przeciążenie, `invalid_timing` błędny czas, ekspozycję lub odstęp klatek. `warmup`, `stationary`, `narrowed`, `held` to gałęzie modelu C. |
| `gyro_data.sof`, `gyro frame id`, `Gyro: evt_timestamp` | Dodatkowe markery blobu Clark przy diagnostyce statystyk. Publiczne metadane `cam_intf.h` nie przekazują macierzy Clark ani próbek EIS do HAL3. Macierz Clark pozostaje w backendzie, a macierze w `WINEIS_WARP` pochodzą z biblioteki C. |

Skompilowana polityka v19 blokuje `cameraserver → fwk_sensor_hwservice:hwservice_manager find`. To proces używany przez 32-bitowy HAL w konfiguracji HIDL passthrough v19. Domena `camera` oraz `hal_camera_default` mają tę operację dozwoloną, a połączenie Binder `cameraserver ↔ system_server` jest dozwolone w obie strony. Przy zachowaniu polityki v19 niezależna subskrypcja nie dostarczy macierzy. Logi geometrii i zegarów HAL są wtedy dostępne. Do uruchomienia kompletnego pomiaru w v20 integrator musi dopuścić wyszukanie tej usługi dla rzeczywistej domeny (dla passthrough `allow cameraserver fwk_sensor_hwservice:hwservice_manager find;`) albo dostarczyć próbki od demona `camera`. Zmiany polityki, listy pakietów i blobów wykraczają poza te łaty. Po integracji sprawdź nazwę biblioteki i przestrzeń nazw linkera na podstawie `observerLoadError`, następnie `WINEIS_SENSOR enabled=1` i faktyczne dostarczanie zdarzeń. Dodatkowy klient gyro i logowanie co klatkę mogą wpłynąć na zużycie CPU i opóźnienie. [Zapytania do binarnej polityki v19](evidence/sensor-policy.txt)

## Podłączenie warpu

- Po stronie Clark pierwszy punkt do zbadania to pakiet aktualizacji EIS 2.0 z `libmmcamera2_stats_modules.so:eis2_process` (`0x29718`), który obecnie korzysta z `libmmcamera2_is.so:eis2_stabilize_frame` (`0x42E8`). Docelowy konsument to handler `DIS_UPDATE` w `libmmcamera2_c2d_module.so` (`0x4EF4`) lub `libmmcamera2_cpp_module.so` (`0x94C0`). Trzeba ustalić rzeczywisty routing tylnego streamu VIDEO, układ macierzy konsumenta, ID i czas jej ważności. Clark ma własny EIS i jego formuła marginesu ma podobne ślady w binarium. Porównanie algorytmu lub macierzy między Clark a Windows pozostaje do wykonania.
- Jeżeli warp ma być w HAL, źródłem powinien być prywatny, przedcropowy bufor YUV ze streamu VIDEO ISP/PPROC o **aktywnych** wymiarach 2112×1188 (dla 720p 1408×792), a celem oddzielny gralloc Surface enkodera 1920×1080 (1280×720). Teraz `QCamera3RegularChannel::streamCbRoutine` otrzymuje gotowy bufor docelowy i zaraz oddaje go przez `bufRelease`, `unregisterBuffer` i `mChannelCB`. Potrzebny jest dodatkowy prywatny stream/bufor przed tą granicą. Warp ma skończyć przed `mChannelCB` video. Zmiana stride końcowego bufora nie dostarcza brakującego pola obrazu.
- Po potwierdzeniu zakresu cropu, orientacji, PTS i właściwych wejść gyro stosować macierz C jako mapę odwrotną w układzie o początku w środku obrazu. Dla punktu wyjścia `x,y` po odjęciu środka wyjścia obliczyć `(m0*x+m1*y+m2, m3*x+m4*y+m5)/(m6*x+m7*y+m8)`, a następnie dodać środek wejścia. Przed podaniem do C2D/CPP zweryfikować konwencję na planszy i syntetycznych punktach, właściwy format i płaszczyzny UV. Potrzeba osobnej bramki dla warpu, ograniczonej kolejki, walidacji całego kadru i fence, zachowania PTS, zwalniania na flush oraz centralnego cropu z prawdziwego overscanu w razie utraty danych. Nie liczyć na odzyskanie zapasu z gotowego NV12 enkodera.

## Test telefonu po wgraniu v20

Polecenia poniżej są planem dla właściciela po zakończeniu flashowania. Podczas tej sesji nie wykonano połączeń z telefonem. W Aparacie 9655 wybierz folder **DCIM/LumiaCameraTest** w ustawieniach zapisu i potwierdź ścieżkę przed pierwszym zapisem. Jeśli selektor podaje nazwę względną wobec DCIM, wpisz `LumiaCameraTest`. Zachowaj dotychczasowe ustawienia zapisu, FPS i stabilizacji do przywrócenia po próbie. Włącz Camera2, ustaw tylny moduł, 1×, 1080p30, wyłącz HDR wideo i utrzymaj stałą orientację. Zadbaj o jasne oświetlenie i krótki ET. Użyj tych samych ustawień w fazach A i B.

Z katalogu roboczego `work` w pierwszym terminalu:

```bash
o=camera-re7-20261203/eis
phone="$o/evidence/phone"
pkg=org.lineageos.lumiacamera
mkdir -p "$phone"
adb shell ls -l /vendor/lib/libtalkman_wineis_observer.so
adb shell mkdir -p /sdcard/DCIM/LumiaCameraTest
keys=(persist.camera.talkman.wineis persist.camera.talkman.ois
      persist.camera.eis.enable camera.is_type persist.camera.gyro.android
      persist.camera.stats.debug)
for k in "${keys[@]}"; do
    printf '%s\t%s\n' "$k" "$(adb shell getprop "$k" | tr -d '\r')"
done > "$phone/restore.tsv"

phase() {
    local old now
    old=$(adb shell pidof mm-qcamera-daemon | tr -d '\r')
    adb shell am force-stop "$pkg" || return
    adb shell setprop persist.camera.talkman.wineis "$1" || return
    adb shell setprop persist.camera.talkman.ois "$2" || return
    adb shell setprop persist.camera.eis.enable "$3" || return
    adb shell setprop camera.is_type "$4" || return
    adb shell setprop persist.camera.gyro.android "$5" || return
    adb shell setprop persist.camera.stats.debug "$6" || return
    adb shell setprop ctl.restart qcamerasvr || return
    for attempt in {1..15}; do
        now=$(adb shell pidof mm-qcamera-daemon | tr -d '\r')
        if [[ -n $now && $now != "$old" &&
              $(adb shell getprop init.svc.qcamerasvr | tr -d '\r') == running ]]; then
            adb shell am start -a android.media.action.VIDEO_CAMERA -p "$pkg"
            return
        fi
        sleep 1
    done
    return 1
}
```

Dla każdej nowej fazy uruchom monitor w drugim terminalu, podstawiając `A`, `B` lub `C` do `FAZA`. Uruchom odpowiednie `phase` w pierwszym terminalu. Na końcu zatrzymaj logcat przez Ctrl+C. Nie czyść logu globalnego.

```bash
o=camera-re7-20261203/eis
FAZA=B
adb logcat -b main -b system -b crash -v threadtime -T 1 |
    grep --line-buffered -Ei 'WINEIS_|Input Frame Cfg VFE|MCT_EVENT_MODULE_ISP_DIS_CONFIG|eis2|Gyro Sensor:|gyro_data.sof|gyro frame id|gyro sample|gyro rs interval|gyro s3d interval|evt_timestamp|WINDOWS_OIS_RUNMODE|avc: denied|fatal signal|CAMIF|CSID|IOMMU|frame.*drop' |
    tee "$o/evidence/phone/$FAZA.log"
```

| Faza | Komenda i cel |
| --- | --- |
| A | `phase 0 0 0 0 0 0` · kontrola, OIS standby, natywny EIS wyłączony. Brak markerów `WINEIS_`. |
| B | `phase 1 0 0 0 0 0` · ten sam tor obrazu, HAL śledzi strumień i macierz próbną. `WINEIS_SENSOR enabled=1`, następnie `covered=1` i `source=shadow` potwierdzają działanie pomiaru. |
| C | `phase 1 0 1 4 1 1` · diagnostyka geometrii Clark. W aplikacji zaznacz stabilizację wideo, o ile ustawienie jest dostępne. Sam `isType=4` nie wystarcza do aktywacji warpu. Sprawdź `dis` i `MCT_EVENT_MODULE_ISP_DIS_CONFIG`. Przy bramce OIS stan standby aktuatora nie zmienia możliwości raportowanych do HAL. |

1. W każdej fazie nagraj tę samą planszę z kratką dochodzącą do krawędzi. W jednym klipie wykonaj 10 s bez ruchu, 10 s panoramy poziomej i 10 s pionowej ±3° w rytmie 1 Hz, 10 s powolnego roll ±3°, a potem 20 s marszu po tej samej trasie. W każdej fazie zanotuj FPS, ET, orientację i ustawienie stabilizacji. Oddzielnie powtórz B w 720p30, po obrocie telefonu o 90° oraz w 4K i na przodzie jako kontrolę braku macierzy. Zrób też po jednym zdjęciu w A i B, nadal w `DCIM/LumiaCameraTest`. W B sprawdź start→stop→start nagrania i powrót z uśpienia. Wykonaj 180-sekundową serię B do oceny pokrycia i wydajności.
2. W trakcie nagrania oraz po fazie zbierz stan. Połącz `WINEIS_BUFFER`, `WINEIS_SYNC`, `WINEIS_GYRO` i `WINEIS_WARP` po `requestFrame` i zweryfikuj zgodność `driverFrame` dla tej sesji. Potwierdź SOF według identyfikatora natywnego gyro, jeżeli Clark go emituje. Policz opóźnienie ostatniej próbki względem SOF oraz różnicę `captureNs−driverNs`, po potwierdzeniu zegarów. Z klipu wyznacz PTS, odstępy klatek i położenie krawędzi kratki. Porównaj A i B, pomijając drobne różnice wynikające z powtarzalności ruchu i OIS. Przy błędach ISP, czerni, utracie nagrania lub długich przerwach wróć do A. Kryterium dalszego warpu to udokumentowane 2112×1188 przed cropem, monotoniczne PTS, co najmniej 99% pokrycia obu okien po rozruchu, p95 błędu dopasowania zegara poniżej 2 ms i brak dodatkowych dropów wobec A.

```bash
FAZA=B
adb shell dumpsys sensorservice > "$phone/sensors-$FAZA.txt"
adb shell dumpsys media.camera > "$phone/camera-$FAZA.txt"
adb shell ps -AZ > "$phone/processes-$FAZA.txt"
adb shell ls -lt /sdcard/DCIM/LumiaCameraTest > "$phone/files-$FAZA.txt"
mkdir -p "$phone/$FAZA"
adb pull /sdcard/DCIM/LumiaCameraTest "$phone/$FAZA/"
```

Przywróć ustawienia aplikacji, wartości właściwości i sesję aparatu:

```bash
adb shell am force-stop "$pkg"
while IFS=$'\t' read -r k saved; do
    if [[ $k == persist.camera.talkman.wineis && -z $saved ]]; then saved=0; fi
    adb shell "setprop '$k' '$saved'" || break
done < "$phone/restore.tsv"
adb shell setprop ctl.restart qcamerasvr
adb shell getprop persist.camera.talkman.wineis
```

## Weryfikacja offline

```bash
o=camera-re7-20261203/eis
bash "$o/tests/offline.sh"
bash "$o/tests/check_patches.sh"
```
