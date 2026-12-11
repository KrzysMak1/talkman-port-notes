# Lumia 950 · próba sRGB dla v22

Próbę wykonuje właściciel po dostarczeniu bibliotek i workera z łat 01–02. Łata 03 jest opcjonalnym obrazem boot do próby rozstrzygającej kolejność wykonania. Najpierw wykonaj A/B na tym samym obrazie boot. Przy `winsrgb=1` nadal fotografuje dotychczasowy tor v22. Próba B mierzy transport pełnej macierzy i tor zapisu Clarka. Efekt optyczny pełnego zapisu będzie odrębną próbą po spełnieniu kryteriów poniżej.

## Sceny i ustawienia

- ColorChecker Classic 24 pola, karta neutralna, czarny klin i biały mat. Statyw, aparat na wprost karty, kadr 4:3, 1×. Trzy osobne źródła bez światła mieszanego. Dzienny stabilny D65 lub symulator, wolfram około 2850 K i świetlówka z zapisanym modelem oraz CCT. Na świetlówce antybanding 50 Hz przy sieci 50 Hz. Zapisz moc/widmo źródła, odległość, EXIF czasu i ISO.
- Camera2, pojedynczy JPEG, Auto AE/WB, EV 0, lampa/twarz/HDR/filtry wyłączone w UI. Ustaw **DCIM/LumiaCameraTest** jako jedyny folder zapisu w Aparacie. Sprawdź aparat i folder po każdym restarcie. Trzy fazy dla każdej kombinacji tylna/przednia × trzy światła. Po ustabilizowaniu obrazu zbierz jeden zrzut podglądu i trzy JPEG w odstępach minimum 3 s. Odczekaj do końca zapisu. Każda seria porównawcza musi mieć tę samą trasę JPEG. Zapisz, czy użyto ARC.
- W oddzielnej fazie B dla każdej kamery wykonaj próbę ze zmiennym światłem. Włącz zimne światło na 2 s, ciepłe na 2 s, zrób JPEG zaraz po zmianie, po czym zaczekaj na stabilizację i zrób drugi. Zrób też próbę RAW+JPEG w dostępnych trybach, zasłoniętą klatkę i przejście AUTO → ręczny WB → AUTO. Tył dodatkowo lampa OFF → ON → OFF i auto z preflash. Zanotuj stany aplikacji oraz marker przy każdym przejściu. Dla frontu bez lampy zostaje zmiana WB, a dla ponownego użycia sesji zrób front → tył → front bez restartu w obrębie jednej fazy.
- Jeśli `still=1` nie pojawi się w normalnej serii, użyj klienta Camera2 z konfiguracją **snapshot-only** bez powierzchni podglądu i bez ZSL, jeżeli taki klient jest dostępny. Powtórz pojedynczy JPEG pod każdym światłem, nadal wyłącznie w tym samym folderze. Gdy klient lub konfiguracja nie są dostępne, opisz wynik jako JPEG z konfiguracji realtime. Sam spust migawki nie zmienia udokumentowanej klasyfikacji v21 na `still=1`.

## Terminal hosta

Po `adb root` sprawdź urządzenie i ustaw folder. Polecenia nie czyszczą logów ani istniejących zdjęć.

```bash
D=camera-re11-20261205/srgb
L="$D/evidence/phone-$(date +%Y%m%d-%H%M%S)"
mkdir -p "$L"
pkg=org.lineageos.lumiacamera
phone=/sdcard/DCIM/LumiaCameraTest
a() { adb -s <SERIAL> "$@"; }
a root
a wait-for-device
[[ $(a shell getprop ro.product.device | tr -d '\r') == talkman ]] || exit 1
[[ $(a shell id -u | tr -d '\r') == 0 ]] || exit 1
a shell 'test ! -L /sdcard/DCIM && test ! -L /sdcard/DCIM/LumiaCameraTest && mkdir -p /sdcard/DCIM/LumiaCameraTest' || exit 1
a shell getprop > "$L/getprop-before.txt"
hal_debug=$(a shell getprop persist.camera.hal.debug | tr -d '\r')
printf '%s\n' "$hal_debug" > "$L/restore-hal-debug.txt"
a shell dmesg > "$L/dmesg-before.txt"
a shell 'sha256sum /vendor/etc/camera/windows-rear.dcc /vendor/etc/camera/windows-front.dcc; ls -l /data/vendor/camera/windows-owner*parsed-nvm.bin' > "$L/calibration.txt"
a shell 'getprop init.svc.talkman-stock-lsc; getprop init.svc.talkman-stock-front-lsc' > "$L/worker-state.txt"
props=(winsrgb wincolourdiag winfrontcolour ispackdiag)
for p in "${props[@]}"; do
  printf '%s=%s\n' "$p" "$(a shell getprop "persist.camera.talkman.$p" | tr -d '\r')"
done > "$L/restore-props.txt"

put() {
  local key="persist.camera.talkman.$1"
  if [[ -z $2 ]]; then
    a shell "setprop $key ''" || return 1
  else
    a shell setprop "$key" "$2" || return 1
  fi
  [[ $(a shell getprop "$key" | tr -d '\r') == "$2" ]]
}
restart_camera() {
  local old now
  old=$(a shell pidof mm-qcamera-daemon | tr -d '\r')
  a shell setprop ctl.restart qcamerasvr || return 1
  for i in {1..20}; do
    now=$(a shell pidof mm-qcamera-daemon | tr -d '\r')
    [[ -n $now && $now != "$old" &&
       $(a shell getprop init.svc.qcamerasvr | tr -d '\r') == running ]] && return 0
    sleep 1
  done
  return 1
}
media() {
  a shell ls -1 "$phone" | tr -d '\r' | LC_ALL=C sort
}
phase() {
  local label=$1 winsrgb=$2
  a shell am force-stop "$pkg" || return 1
  put winsrgb "$winsrgb" && put wincolourdiag 1 && put winfrontcolour 1 &&
    put ispackdiag 1 && restart_camera || return 1
  media > "$L/$label-before-media.txt"
  a shell log -t LumiaSrgb "BEGIN_$label"
  a shell am start -a android.media.action.STILL_IMAGE_CAMERA -p "$pkg"
}
preview() {
  a shell log -t LumiaSrgb "PREVIEW_$1"
  a exec-out screencap -p > "$L/$1-preview.png"
}
shot() {
  a shell log -t LumiaSrgb "SHUTTER_$1"
}
finish() {
  local label=$1 name
  a shell log -t LumiaSrgb "END_$label"
  a shell dmesg > "$L/$label-dmesg.txt"
  a shell 'p=$(pidof mm-qcamera-daemon); test -n "$p" && ls -l /proc/$p/fd' > "$L/$label-fd.txt"
  a shell dumpsys media.camera > "$L/$label-camera.txt"
  media > "$L/$label-after-media.txt"
  mkdir -p "$L/$label"
  LC_ALL=C comm -13 "$L/$label-before-media.txt" "$L/$label-after-media.txt" > "$L/$label-new-media.txt"
  while IFS= read -r name; do
    case "${name,,}" in
      *.jpg|*.jpeg|*.dng|*.mp4) a pull "$phone/$name" "$L/$label/$name" || return 1 ;;
    esac
  done < "$L/$label-new-media.txt"
}
a logcat -T 1 -v threadtime -v monotonic -b main -b system -b crash > "$L/logcat.txt" &
logger_pid=$!
```

Dla każdego światła i każdej kamery zmień `scena` na jedną z wartości `rear-dzien`, `rear-wolfram`, `rear-swietlowka`, `front-dzien`, `front-wolfram`, `front-swietlowka`. Obrabiaj kolejne fazy ręcznie. Przed każdym wciśnięciem spustu wykonaj `shot` z kolejnym numerem.

```bash
scena=rear-dzien
phase "${scena}-A0" 0
# Wybierz aparat i scenę. Odczekaj 5 s po pokazaniu ostrego podglądu.
preview "${scena}-A0"
shot "${scena}-A0-1"
# Wciśnij spust. Analogicznie wykonaj ujęcia 2 i 3, potem odczekaj do końca zapisu.
finish "${scena}-A0"

phase "${scena}-B" 1
# W tych samych warunkach wykonaj preview, shot 1/2/3 i zapis.
finish "${scena}-B"

phase "${scena}-A1" 0
# Powtórz preview, shot 1/2/3 i zapis.
finish "${scena}-A1"
```

Przy próbie zamknięcia logów w krótszym oknie zrób pojedynczy JPEG w fazie B. Limity logowania liczą się od startu procesu, a późny brak znacznika bez świeżego restartu jest nierozstrzygający. Rejestruj zmiany `shot "${scena}-B-WB-manual"` itd. przed ich wykonaniem.

## Opcjonalny boot z łatą 03

Uruchom krótki B dla każdej kamery przy dziennym świetle, a następnie B ze skokiem światła. W tym wariancie włącz ślad przed otwarciem aparatu i wyłącz po każdej fazie. Włącz też istniejący debug HAL, aby dostać `meta frame_number = ..., capture_time = ...` dla buforów Camera2. Jeśli `dmesg` zgłasza utratę wpisów przez ratelimit, użyj krótszego okna i sprawdź ciągłość numerów oraz czasów.

```bash
a shell 'p=/sys/module/msm_isp_util/parameters/talkman_srgb_trace; test -w "$p" && echo 1 > "$p" && cat "$p"'
a shell setprop persist.camera.hal.debug 2
[[ $(a shell getprop persist.camera.hal.debug | tr -d '\r') == 2 ]] || exit 1
phase rear-dzien-B-boot 1
# Ujęcia jak w krótkiej fazie B. Powtórz ze stroną front i nową etykietą.
finish rear-dzien-B-boot
a shell 'p=/sys/module/msm_isp_util/parameters/talkman_srgb_trace; test -w "$p" && echo 0 > "$p" && cat "$p"'
```

Jeżeli sysfs zwraca brak pliku, sprawdź obraz boot i ścieżkę w `a shell 'find /sys/module -name talkman_srgb_trace -print'`. Główne łaty i diagnostyka logcat działają niezależnie od śladu boot.

### Zakończenie

```bash
a shell am force-stop "$pkg"
while IFS='=' read -r p value; do put "$p" "$value" || exit 1; done < "$L/restore-props.txt"
hal_debug=$(cat "$L/restore-hal-debug.txt")
if [[ -n $hal_debug ]]; then
  a shell setprop persist.camera.hal.debug "$hal_debug"
else
  a shell "setprop persist.camera.hal.debug ''"
fi
restart_camera
a shell dmesg > "$L/dmesg-after.txt"
a shell getprop > "$L/getprop-after.txt"
kill "$logger_pid"
wait "$logger_pid" || true
rg -n 'LumiaSrgb|WIN_SRGB_|ISP_COLOUR_(WB|CC|WRITE)|WIN_FRONT_COLOUR_|ORIGINAL_AWB_APPLIED|Windows base CCM consumed|ISP_FRAME_EVENT|ARC_(APPLIED|FALLBACK)|meta frame_number =|Fatal signal|cannot locate symbol|avc: denied' "$L/logcat.txt" > "$L/selected.txt"
rg -ni 'TALKMAN_SRGB|suppressed|eaca|ducati|CSID|CAMIF|timeout|IOMMU|overflow' "$L"/*dmesg*.txt > "$L/kernel-selected.txt"
```

Po awarii zrób od razu `finish` dla otwartej fazy, wyłącz opcjonalny ślad boot i odtwórz ustawienia. Zachowaj dmesg i logcat także, gdy ujęcie nie powstało.

## Interpretacja rejestrów i przypisanie do klatki

1. **Android.** A0/A1 bez `WIN_SRGB_*`. W B po pojawieniu się `ORIGINAL_AWB_APPLIED` oczekuj `WIN_SRGB_SOURCE status=0 workerStatus=0`, a przy natywnych konfiguracjach kolorów `WIN_SRGB_IOCTL`. Oczekiwane offsety `58c` z 2 słowami WB40 i `5d0` z 13 słowami CC40. Zapis `588/594/598` lub inny zapis nakładający się na te bloki traktuj jako drugiego writera do wyjaśnienia. Łącz próbki frontu z `WIN_FRONT_COLOUR_WINDOWS` po `awbHash`, AG/DG, `still` i monotonicznej kolejności. Porównaj `plain` oraz `full` po 36 B każda. Klucz może się powtarzać, więc identycznych wejść nie licz jako niezależnych klatek. `WIN_SRGB_IOCTL_INCOMPLETE` wyklucza wniosek o braku konkurencyjnego zapisu.
2. **Kolejka.** Dla tego samego PID/FD/`device`/`inode` pogrupuj `WIN_SRGB_IOCTL` po `sequence` i zachowaj kolejność `node`, `command`, w tym typy maskowane. `status` jest zbiorczy. Dopasuj `TALKMAN_SRGB_VFE` po TID i przedziale `beforeUs..doneUs`, z porównaniem słów LE do `bytesLE` i kodu `rc` każdej komendy. `TALKMAN_SRGB_PIX_IRQ` daje zdarzenie PIX i kernelowy numer klatki dla tego VFE. Połącz z `ISP_FRAME_EVENT phase=reg_update_irq` i `pixel_epoch0_irq` po czasie, źródle 0, tożsamości VFE i klatce kernela. IFACE może mieć oddzielny fd dla tego samego urządzenia. Ustal, czy zawsze można znaleźć zamknięte okno z parą lub czy WB40/CC40 rozdzielają się na różne listy i IRQ. Wykonaj ten test przy przełączaniu lampy, ręcznej macierzy, rozruchu, zmianie trybu i końcu sesji. `srcFrame` AWB jest klatką statystyk. Porównaj zapis `meta frame_number = ..., capture_time = ...` z timestampem bufora i kontrolowanym skokiem barwy na obrazie. HAL loguje czas w ns, VFE w µs. Odrzuć interpolowane powiadomienia HAL `Support notification` dla brakującej metadanej. Samo podobieństwo numerów i stała różnica licznika nie ustanawiają zgodności. Wnioskuj osobno dla każdego VFE, również w split.
3. **Windows.** W następnej sesji Windows na tym samym egzemplarzu zbierz dla obu sensorów i trzech świateł tryby podglądu i still. Jeśli jest dostępny lokalny ślad debugowania sterownika, rejestruj wejście/wyjście `qccamcore8992+RVA 0x33000` (getter WB w jednostkach fixed-point), `0x11C824` (konfigurator CAC), przed mnożeniem `0x12306C`: dziewięć F32 macierzy, offsety i oba gainy spod `[r0+4]→+0x24→+0x20`, końcowe pola `+0x21278/+0x4C64`. Zapisz 80 B `0x75` na wejściu `qccamisp8992+RVA 0x16790` oraz komendy CCM `0x23/0x6B` z ich numerem aktualizacji PIX, stanem enable i trybem. Porównaj odtwarzalne rejestry z Unicorn. Numery to RVA liczone od oryginalnego image base `0x400000`. Przy uruchomieniu przelicz je względem faktycznej bazy modułu. Androidowy ślad adb rozstrzyga zachowanie Clarka. Statyczny replay nie dostarcza zawartości ustawień Windows dla tego pomiaru.
4. **Warunek następnej łatki.** Znane są wejścia CAC/CC dla obu trybów, statusy obu zapisów i ich ostatni aktywny writer w oknie PIX. Brak konfliktu z autorami efektów, ręcznym WB i lampą. Po jednoznacznym potwierdzeniu podmień w planie fazę B na aktywne `winsrgb`, powtórz macierz zdjęć i odczyty. Dla still bez dedykowanego toru sklasyfikuj po pochodzeniu klatki ZSL i ścieżce JPEG/ARC.

## ColorChecker i ΔE00

Użyj lokalnego `windows-ref-tools/chart_analyze.py`. Wyznacz rogi obszaru pól w pikselach po obrocie EXIF, w kolejności TL skóra ciemna, TR niebieskozielony, BR czarny, BL biały. Dla innych proporcji wizjera lub odbicia frontu wyznacz rogi dla każdego obrazu w kolejności pól karty. Użyj identycznego ułamka obszaru próbki. Gdy obraz ma profil ICC inny niż sRGB, najpierw przygotuj lokalną kopię sRGB. Zrzuty wizjera służą do porównań z odpowiadającym wizjerem Windows, a JPEG z JPEG tej samej sceny. Jeśli referencji dla danego światła/aparatu brakuje, raportuj tylko rozrzut A0/A1/B i neutralność.

```bash
T=windows-ref-tools/chart_analyze.py
# Podstaw plik, etykietę i cztery rogi dla każdego z trzech powtórzeń i referencji.
python3 -B "$T" colorchecker "$JPG" --corners "$TL" "$TR" "$BR" "$BL" \
  --preview "$L/$LABEL-roi.png" -o "$L/$LABEL.json"
python3 -B "$T" compare "$L/$WIN_LABEL.json" "$L/$LABEL.json" -o "$L/$LABEL-vs-Win.json"
python3 -B "$T" compare "$L/$A0_LABEL.json" "$L/$A1_LABEL.json" -o "$L/$A1_LABEL-drift.json"
```

Z każdego z trzech powtórzeń weź ΔE00 dla 24 pól względem lokalnego Windows. Oblicz medianę dla każdego pola i raportuj medianę 24 pól, 95. percentyl, maksimum, osobno 6 pól neutralnych i dwa pola skóry. Zapisz clipping i rozjazd Y neutralnej szarości przez `ab_kit.flat_metrics`, z tym samym ROI karty. Zaznacz przypadki różnego ISO/czasu, braku porównywalnego ARC, odbłysku i migotania. Jeśli rozjazd A0/A1 jest podobny do B/A, światło albo AE nie pozwalają przypisać różnicy kolorowi. Z tej łaty oczekuj różnicy na poziomie rozrzutu powtórzeń. Dla przyszłej aktywnej B oczekuj mniejszego ΔE00 względem Windows ponad drift A0/A1, bez utraty pól jasnych/czarnych i bez nowego skoku przy zmianie trybu.
