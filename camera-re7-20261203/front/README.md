# Lumia 950 RM-1104 · pomiar twarzy przednim aparatem · ROM v20

[Łata 01](patches/01-winfrontface.patch) doprowadza główną twarz z detektora Clark do oryginalnego pomiaru NIPS w przednim aparacie Ducati SMIA 0x2140. Wymaga `persist.camera.talkman.winfrontface=1` oraz istniejącego `persist.camera.talkman.windowsae=2` do zastosowania wyniku AEC. Właściwość `winfrontface` jest domyślnie wyłączona. Kod mieści się w `camera/windows_aec/`. Łata jest przygotowana na bieżącym drzewie v19. Próba sprzętowa należy do późniejszej sesji właściciela.

## PROVEN

- **Wybór głównej twarzy.** `LumiaDeviceMFT.dll` VA `0x1002AC90`, plik `0x2A090`, liczy pole każdego prostokąta. Najbliższa poprzedniemu zwycięzcy twarz dostaje mnożnik 1,5, a najbliższa środkowi kadru 2,5. Każde mnożenie osobno obcina ułamek. `0x1002AE90` / `0x2A290` wybiera pierwsze maksimum. W 123 układach jedno- i wielotwarzowych Unicorn, Java `LumiaFaceWeights` z Aparatu 9655 i C z łaty wybrały ten sam indeks. Windows i Java dały 1932 identyczne bajty wag. Waga rankingu służy wyłącznie do wyboru prostokąta. [Replay](evidence/replay.json)
- **Prostokąt i priorytet.** `SaveFaceRoi` od VA `0x1002B150` / `0x2A550` zapisuje pojedynczy typ 1. Fragment `0x1002B332–0x1002B3A5` / `0x2A732–0x2A7A5` dzieli osobno obie krawędzie przez rozmiar kadru i odejmuje po konwersji do float32. Cztery rekordy TROI z tego fragmentu dały 112 identycznych bajtów względem C. `ConfigFaceRoi` w VA `0x10025570` / `0x24970` przy aktywnym `IsSet` sprawdza istniejące obszary użytkownika osobno dla AF, AEC i AWB. Wywołania przy `0x10025934` i `0x100259CA` podają twarz do AEC i AWB. `IsAppliedTo3A` pozwala pominąć powtórną aplikację tego samego wpisu. [Replay](evidence/replay.json) · [MFT](build/mft-config.asm)
- **AEC i AWB w Windows.** `qccamcore8992.sys` ma settery AEC `0x48DEB4` / `0x8D2B4` i AWB `0x48D970` / `0x8CD70`. Dla typu 1 wpisują ROI do własnych list. DCC Ducati `0A214000.dcc` daje `iFaceRoiWeight=60` w `0006:05` od `0xA5A6` oraz w `FE9B:05` od `0x15660`. `iHighlightTargetFace` wynosi odpowiednio 192 i 178. To pola fabrycznego tuningu. Waga rankingu twarzy i wartość Camera2 1000 należą do innych skal. AWB pod `0x499478` / `0x98878` pakuje cztery współrzędne jako `trunc(float32(v × 255))` i znacznik twarzy. Replay dał zgodne 20 B czterech takich rekordów. Zapis stash pod `0x44882E` / `0x47C2E` odczytuje `AWB.FaceROI[0].ROIWeight` z `TROI+0x18`, a `AreaPct` oblicza jako iloczyn szerokości i wysokości. Domyślna waga TROI z konstruktora Icaros `0x1009E014` / `0x9D414` wynosi 0 i MFT zapisując typ 1 jej nie nadpisuje. Adapter AWB przy liczniku 0 zachowuje poprzednią liczbę ROI, a jego gałąź dla argumentu `−1` zeruje licznik. Test zweryfikował obie gałęzie. [Replay](evidence/replay.json) · [Replay fabrycznego DCC](../../camera-re5-20261130/evidence/front-dcc-replay.json)
- **Skutek ekspozycji w emulatorze.** Na tym samym BG/BHIST i tym samym froncie DCC oryginalny solver `0x4891B0` / `0x885B0` w scenie z ciemnym polem zmienił wynik z 10 023 µs i AG 315 Q8 na 10 000 µs i AG 334 Q8. W scenie o dwóch barwach po dodaniu ROI czas wzrósł z 10 287 do 10 882 µs przy AG 512 Q8. Przed podaniem ROI obie sekwencje dały 976 identycznych bajtów odpowiedzi 3A z dodatkowymi polami transportu. W obu scenach wszystkie 112 B wyników AWB w każdej z 10 klatek odpowiadało bazie mimo poprawnego wejścia ROI. Po usunięciu ROI solver zachowywał historię ekspozycji. [Wektory i kolejność klatek](evidence/replay.json)
- **Clarity frontowego JPEG.** Frontowy DCC `0006:0F` od `0xBD06` i `FE9B:0F` od `0x16C97` podają `iClarityAmount=30`, `iClarityFacePercentage=50`. W dwóch lokalnych zdjęciach frontowych zapisano `Clarity.FacePercentage=50` przy `FaceROI.Count=0`. Icaros czyta tę nastawę w ścieżkach CPU `0x10120232` / `0x11F632` i GPU `0x1017102C` / `0x17042C`. Replay oryginalnego `CGpuAlgorithm_Clarity::CalculateClarityParams` pod `0x10171E48` / `0x171248` przechwycił 11 parametrów na granicy wywołania `0x10181A5C`. `FacePercentage` daje `minWei = trunc(255 × procent / 100) / 256`, czyli dla 50 wartość `127/256`. `centerU/V`, `sinMul`, `cosMul`, `minDistX/Y` i `maxWei` są w tym wywołaniu stałe. `clarityAmount` przyjmuje niezależną nastawę w Q8, dla 30% jest to `76/256`. W tym replayu wykonano obliczenie parametrów ARM, a wywołanie ustawiające stałą GPU zostało zastąpione rejestratorem bajtów. [Replay](evidence/replay.json) · [Próbki i DCC](../../camera-re5-20261130/evidence/front-dcc-replay.json)

- **Strojenie tonu i skóry.** W tych samych podblokach `0F` serializator `qccamcore8992.sys` `0x46370C` / `0x62B0C` zwrócił tablice `iYBoostFaceMeanTargetTable` z sześcioma wartościami 125 dla `0006` i 140 dla `FE9B`. Oba profile mają `iYBoostFaceSizeThrHi/Lo=13/3`, `iYBoostFaceWeightHi/Lo=255/0` i `iColorSkinVibranceStrength=15/15/15/15/15/10/10/10`. Dowód obejmuje odczyt danych. Warunek wyboru tych zakresów oraz efekt na klatce z aktywnym ROI pozostają otwarte. [Replay strojenia](../../camera-re5-20261130/evidence/front-dcc-replay.json)

## Port v19 i zakres łaty

Aparat 9655 z `persist.debug.lumia.face3a=1` wybiera ten sam główny prostokąt z wyników Camera2. Podaje go przez `CONTROL_AE_REGIONS` z wagą 1000. Zmiana prostokąta musi przekroczyć próg 5% szerokości i przejść ograniczenie 300 ms, wyjątkiem jest pierwsze ustawienie i usunięcie regionu. Obszar ustawiony dotykiem ma pierwszeństwo. Aplikacja użyłaby `CONTROL_AWB_REGIONS` przy dodatniej liczbie dostępnych regionów, a HAL v19 zgłasza `AWB=0`. Ścieżka Camera2 prowadzi do natywnego sterowania Clark, podczas gdy istniejący most Windows AEC dobiera zwykłe wyniki z BG/BHIST. [R07](../../camera-parity-20261113/full-plan/r07-metering-20261122/README.md) · [Aparat 9655](../../lumia-camera-app/opencamera/app/src/main/java/net/sourceforge/opencamera/cameracontroller/CameraController2.java) · [HAL v19](../../android-19/device/msft/talkman/camera/QCamera2/HAL3/QCamera3HWI.cpp#L4984)

Łata pobiera twarze z natywnej operacji 21 po istniejącym callbacku AEC. W `libmmcamera2_stats_modules.so` VA `0x23DFE–0x23EA0` przygotowuje tę operację, z prostokątami od `param+8` i licznikiem przy `+0x84` po odjęciu nagłówka komunikatu. Przesłanie jest zależne od istniejącego `persist.camera.ae.fd.enable`, z wartością 1 używaną przez Clark w razie braku właściwości. W `libmmcamera2_q3a_core.so` op21 `0x25C70` przechodzi do walidacji `0x26528` i mapowania `0x26B3E`. Op47 `0x25FC6` zapisuje konfigurację cropu. Łata wykorzystuje pole widzenia VFE i jego skalę do przeliczenia wybranej twarzy na granice w siatce BG. Prostokąt styczny do jej krawędzi jest przycinany. Bufor tej koperty pozwala na maksymalnie siedem wejściowych prostokątów. [Clark i hasze wejść](evidence/clark.txt)

Włączony tor frontu pakuje cztery krawędzie U16 w istniejące osiem bajtów zarezerwowanych i oznacza żądanie AEC jako v2. Żądania bez ważnego ROI oraz tył używają bieżącego v1 o identycznym rozmiarze i zerowych rezerwach. Worker używa oryginalnych setterów AEC i wewnętrznego AWB tego żądania. Wydawanie WB do ISP pozostaje w niezależnej sesji mostu AWB z własnym protokołem. Przy utracie twarzy, zmianie geometrii, dotykowym ROI op17, AE OFF, zamknięciu sesji lub po 250 ms bez aktualizacji wrapper przestaje podawać ROI. AE lock korzysta z istniejącego utrzymania wcześniej zastosowanej ekspozycji. Nowe ROI wymaga poprawnego VFE i braku dodatkowego cropu PP. [Łata](patches/01-winfrontface.patch)

## INFERRED i ryzyka

- Przeliczenie współrzędnych Clark do rzeczywistej przestrzeni BG i limit 250 ms są decyzjami adaptera. Zdarzenie FD jest wiązane z kontekstem i wiekiem, więc może dotyczyć wcześniejszej klatki niż pomiar BG. Błędna orientacja, skala albo opóźnienie może przesunąć pomiar na tło. Przełączanie kadru i zoom mogą przełączyć na pomiar bez twarzy. Priorytet ekspozycji może dać jaśniejszą twarz kosztem klipowania świateł w tle.
- Wykazane parametry GPU wskazują na tłumienie Clarity zależne od chromy w pobliżu zadanych współrzędnych UV. Potwierdzenie przetwarzania pikseli wymaga wykonania shadera i pary tej samej klatki RAW przed i po Clarity. W zbadanym bloku parametrów brak przestrzennej maski z detektora. Dwie próbki frontowych zdjęć mają zerowy FaceROI, więc nie rozstrzygają działania osobnego lokalnego tonu, wygładzania lub deformacji twarzy przy aktywnym trackerze. Łata obejmuje wyłącznie pomiar.
- Pomiar AEC w emulatorze potwierdza reakcję dla dwóch sztucznych scen. Potwierdzenie skutku optycznego, zachowania WB i zgodności z Windows przy ruchu wymaga pomiaru na telefonie. Dwa nowe komponenty ARM32, `libtalkman_windows_af` i `talkman-stock-awbd`, muszą trafić razem do ROM-u v20, ponieważ worker v19 odrzuca żądania z wersją 2.

## Weryfikacja offline

Z katalogu `work` uruchomić `bash camera-re7-20261203/front/tests/offline.sh`. Test kompiluje pojedyncze jednostki `aec_live.c` i `original_awb_worker.c` na ARM32, test C i klasę R07 z bieżącej aplikacji. Replay używa istniejących harnessów PE/DCC/AEC i lokalnej biblioteki Unicorn. Łata przeszła `patch -p1 --dry-run --fuzz=0` względem v19 oraz porównanie kopii po zastosowaniu. [Log](evidence/offline.txt) · [Replay](evidence/replay.json)

## Próba A/B na telefonie po wgraniu v20

Polecenia poniżej są do późniejszego wykonania na `userdebug`. W Aparacie 9655 wybrać Camera2, włączyć wykrywanie twarzy i ustawić **`DCIM/LumiaCameraTest`** jako jedyny folder zapisu. Sprawdzić folder w ustawieniach przed pierwszym zdjęciem. W SAF wybrać katalog pod DCIM. Bez SAF wpisać `LumiaCameraTest`. Wyłączyć zapisy źródeł, Living Images i HDR. Na początek użyć przodu 4:3 bez zoomu, AE/WB AUTO, EV 0 i stałego oświetlenia. Zdjęcia, DNG i klipy testowe zapisywać wyłącznie w tym folderze.

```bash
adb root
adb wait-for-device
adb shell getprop ro.product.device
adb shell mkdir -p /sdcard/DCIM/LumiaCameraTest
adb shell ls -ld /sdcard/DCIM/LumiaCameraTest

pkg=org.lineageos.lumiacamera
logdir=camera-re7-20261203/front/evidence/phone
mkdir -p "$logdir"
props=(persist.camera.talkman.winfrontface persist.debug.lumia.face3a
       persist.camera.talkman.windowsae persist.camera.ae.fd.enable
       persist.camera.talkman.ackdiag)
for key in "${props[@]}"; do
  printf '%s=%s\n' "$key" "$(adb shell getprop "$key" | tr -d '\r')"
done > "$logdir/properties-before.txt"

phase() {
  adb shell am force-stop "$pkg"
  adb shell setprop persist.camera.talkman.winfrontface "$1"
  adb shell setprop persist.debug.lumia.face3a "$2"
  adb shell setprop persist.camera.talkman.windowsae 2
  adb shell setprop persist.camera.ae.fd.enable 1
  adb shell setprop persist.camera.talkman.ackdiag 1
  local old current
  old=$(adb shell pidof mm-qcamera-daemon | tr -d '\r')
  adb shell setprop ctl.restart qcamerasvr || return 1
  for attempt in {1..15}; do
    current=$(adb shell pidof mm-qcamera-daemon | tr -d '\r')
    if [[ -n $current && $current != "$old" ]] &&
       [[ $(adb shell getprop init.svc.qcamerasvr | tr -d '\r') == running ]]; then
      adb shell am start -a android.media.action.STILL_IMAGE_CAMERA -p "$pkg"
      return
    fi
    sleep 1
  done
  return 1
}
```

W oddzielnym terminalu rozpocząć log przed A0. Zmiany faz wykonać jako `phase 0 0` (A0), `phase 1 0` (B), `phase 0 1` (porównanie R07), `phase 0 0` (A1). Po każdym uruchomieniu ponownie wybrać ten sam aparat i sprawdzić konfigurację. Opisać granicę fazy komendą `adb shell log -t LumiaFaceTest A0`, analogicznie dla `B`, `R07` i `A1`.

```bash
adb logcat -b main -b system -b crash -v threadtime |
  grep --line-buffered -Ei 'LumiaFaceTest|WIN_FRONT_FACE_(INPUT|SOLVER)|ORIGINAL_AEC_(SOLVER|APPLIED|ROUTE|UNAVAILABLE) profile=1|ORIGINAL_AWB_APPLIED profile=1|KERNEL_WRITE_SUCCESS profile=1|ARC_(APPLIED|FALLBACK)|Fatal signal|CSID|IOMMU' |
  tee camera-re7-20261203/front/evidence/phone/face.log
```

1. **Pojedyncza twarz i podświetlenie.** Ustawić statyw, szarą kartę, jasne okno i jedną twarz w zaznaczonym miejscu. Przed każdym zdjęciem odczekać 5 s. Zrobić po trzy ujęcia bez twarzy, z twarzą przy środku i z twarzą przy lewej krawędzi. W B oczekiwać `WIN_FRONT_FACE_INPUT active=1` z właściwymi krawędziami oraz `WIN_FRONT_FACE_SOLVER active=1`. Zestawić klatkę źródłową z `ORIGINAL_AEC_APPLIED`, z czasem i gain w EXIF, sprawdzić luminancję policzka i szarej karty oraz klipowanie tła. `KERNEL_WRITE_SUCCESS` potwierdza transakcję rejestrów.
2. **Priorytet i zanik ROI.** Dwie twarze w różnym świetle. Ustawić najpierw większą przy brzegu, a mniejszą na środku. Stopniowo zamienić ich miejsca, następnie zasłonić obie na ponad 1 s. Zapisać czasy zmiany ekspozycji, przeskoki i pozycję z markerów. W B oczekiwać `active=0` po utracie twarzy. Sprawdzić dotyk jasnej karty, AE lock/unlock w UI oraz ręczny czas i ISO. Po odblokowaniu sprawdzić ponowne wykrycie. Powtórzyć w pionie, poziomie oraz w 16:9 z przodu, a potem przełączyć przód → tył → przód. Na tyle nie powinny pojawić się markery `WIN_FRONT_FACE_*`.
3. **WB i Clarity.** Przy dwóch iluminantach umieścić obok twarzy neutralne pole i ColorChecker. Zebrać odczyty `ORIGINAL_AWB_APPLIED` i porównać barwę neutralnego pola oraz skóry. Osobno przy stałych ręcznych AE/WB fotografować twarz i kartę z drobną fakturą, rejestrując `ARC_APPLIED` lub `ARC_FALLBACK`. Porównać twarz i tło dopiero przy tym samym torze JPEG i tej samej ekspozycji RAW. Referencję z Windows dopiąć po powrocie telefonu na ten system, z identycznym kadrem i przynajmniej jednym JPEG z dodatnim `FaceROI.Count`. Sprawdzić AEC/AWB FaceROI, `Clarity.Amount` i `Clarity.FacePercentage` w MakerNote.
4. **Przywrócenie.** Zamknąć Aparat, zatrzymać logcat, skopiować zdjęcia zgodnie z poniższym poleceniem i przywrócić właściwości. Seryjne różnice działania potwierdzić przez powrót z B do A1. Dla A0/A1 i R07 nie oczekiwać aktywnych markerów `WIN_FRONT_FACE_*`.

```bash
adb shell am force-stop "$pkg"
adb shell ls -lt /sdcard/DCIM/LumiaCameraTest
adb pull /sdcard/DCIM/LumiaCameraTest "$logdir/"
while IFS='=' read -r key value; do
  if [[ -z "$value" ]]; then
    case "$key" in
      persist.camera.talkman.windowsae) value=2 ;;
      persist.camera.ae.fd.enable) value=1 ;;
      *) value=0 ;;
    esac
  fi
  adb shell setprop "$key" "$value"
done < "$logdir/properties-before.txt"
adb shell setprop ctl.restart qcamerasvr
adb shell getprop init.svc.qcamerasvr
```

Przywrócić początkowe ustawienia zapisu i wykrywania twarzy w aplikacji.
