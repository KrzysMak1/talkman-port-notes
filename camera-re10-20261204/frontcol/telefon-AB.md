# Telefon · próba koloru Ducati w v22

Właściciel wykonuje poniższe polecenia po zainstalowaniu trzech artefaktów opisanych w README i łaty re8 colour3. Ustaw w Aparacie Camera2, front 4:3 i **DCIM/LumiaCameraTest** jako jedyny folder zapisu. Sprawdź tę ścieżkę w UI przed pierwszym zapisem. Wyłącz błysk, HDR, Rich, filtry, cyfrowy zoom i źródłowe kopie. Aparat na statywie. W kadrze karta 18%, skóra policzka, ciemny klin i biały mat. Zapisz pozycje pól na pierwszym zdjęciu i utrzymaj geometrię. Zrób całą serię osobno dla stabilnego światła dziennego, wolframowego ok. 2850 K i świetlówki (zapisz model/CCT i częstotliwość sieci). Usuń światło mieszane. Na świetlówce użyj tej samej nastawy antybandingu, w Polsce 50 Hz. Zapisz EXIF czasu i ISO.

## Polecenia hosta

```bash
D=camera-re10-20261204/frontcol
L="$D/evidence/phone"
mkdir -p "$L"
pkg=org.lineageos.lumiacamera
adb -s <SERIAL> root
adb -s <SERIAL> wait-for-device
a() { adb -s <SERIAL> "$@"; }
[[ $(a shell getprop ro.product.device | tr -d '\r') == talkman ]] || { echo "Nieprawidłowe urządzenie"; exit 1; }
[[ $(a shell id -u | tr -d '\r') == 0 ]] || { echo "Brak roota"; exit 1; }
a shell 'test ! -L /sdcard/DCIM && test ! -L /sdcard/DCIM/LumiaCameraTest && mkdir -p /sdcard/DCIM/LumiaCameraTest' || exit 1
a shell getprop > "$L/getprop-before.txt"
a shell dmesg > "$L/dmesg-before.txt"
props=(winfrontcolour wincolourdiag wincolor windowsawb winlinear ispackdiag)
for p in "${props[@]}"; do
  printf '%s=%s\n' "$p" "$(a shell getprop "persist.camera.talkman.$p" | tr -d '\r')"
done > "$L/properties-before.txt"

put() {
  local key="persist.camera.talkman.$1"
  if [[ -z $2 ]]; then
    a shell "setprop $key ''" || return 1
  else
    a shell setprop "$key" "$2" || return 1
  fi
  [[ $(a shell getprop "$key" | tr -d '\r') == "$2" ]]
}
restart_camera_service() {
  local service=$1 process=$2 old now
  old=$(a shell pidof "$process" | tr -d '\r')
  a shell setprop ctl.restart "$service" || return 1
  for i in {1..20}; do
    now=$(a shell pidof "$process" | tr -d '\r')
    if [[ -n $now && $now != "$old" &&
          $(a shell getprop "init.svc.$service" | tr -d '\r') == running ]]; then
      return 0
    fi
    sleep 1
  done
  return 1
}
phase() {
  local label=$1 diag=$2 color=$3 wb=$4 linear=$5 before after
  a shell am force-stop "$pkg" || return 1
  put winfrontcolour "$diag" && put wincolourdiag "$diag" && put ispackdiag "$diag" &&
    put wincolor "$color" && put windowsawb "$wb" && put winlinear "$linear" || return 1
  # Resetuj budżet logów frontowego workera. Sprawdź PID usługi przez init.
  before=$(a shell getprop init.svc_debug_pid.talkman-stock-front-lsc | tr -d '\r')
  a shell setprop ctl.restart talkman-stock-front-lsc || return 1
  for i in {1..20}; do
    after=$(a shell getprop init.svc_debug_pid.talkman-stock-front-lsc | tr -d '\r')
    [[ -n $after && $after != "$before" &&
       $(a shell getprop init.svc.talkman-stock-front-lsc | tr -d '\r') == running ]] && break
    sleep 1
  done
  [[ -n $after && $after != "$before" &&
     $(a shell getprop init.svc.talkman-stock-front-lsc | tr -d '\r') == running ]] || return 1
  restart_camera_service qcamerasvr mm-qcamera-daemon || return 1
  a shell ls -1 /sdcard/DCIM/LumiaCameraTest > "$L/$label-before-media.txt"
  a shell log -t LumiaFrontColour "BEGIN_$label"
  a shell am start -a android.media.action.STILL_IMAGE_CAMERA -p "$pkg"
}
finish_phase() {
  a shell log -t LumiaFrontColour "END_$1"
  a shell ls -1 /sdcard/DCIM/LumiaCameraTest > "$L/$1-after-media.txt"
  a shell dmesg > "$L/$1-dmesg.txt"
}
export D L
```

Przed pierwszym `phase` zacznij ciągły log w drugim terminalu:

```bash
L=camera-re10-20261204/frontcol/evidence/phone
adb -s <SERIAL> logcat -T 1 -v threadtime -v monotonic -b main -b system -b crash > "$L/logcat.txt"
```

Dla każdego z trzech świateł wywołaj kolejno poniższe fazy. Zmień `scena` na `wolfram` i `swietlowka` przed kolejnymi seriami. Po każdym `phase` wybierz front, sprawdź folder i ustaw AUTO AE/WB, EV 0. Po 5 s stabilnego wizjera wykonaj trzy JPEG w odstępach co najmniej 3 s. Poczekaj na zapis, potem zakończ fazę. Powtórz osobno z 5 s klipem po 5 s stabilizacji, z tagiem `wideo` w `scena`. Osobne otwarcie utrzyma próbę w budżecie logów. Osobno wykonaj ujęcie zasłoniętego obiektywu w B i N, ze stałym ręcznym ISO i czasem, oraz RAW+JPEG w każdej fazie, w której UI udostępnia RAW dla tego samego trybu. RAW jest kontrolą czerni i ekspozycji. Do wniosków o JPEG porównuj tylko pary z tą samą obsługą ARC.

```bash
scena=dzien
phase "${scena}_A0" 0 1 1 1
# Wykonaj ujęcia i zaczekaj na zapis.
finish_phase "${scena}_A0"
phase "${scena}_B"  1 1 1 1
# Wykonaj ujęcia i zaczekaj na zapis.
finish_phase "${scena}_B"
phase "${scena}_N"  1 0 0 0
# Wykonaj ujęcia i zaczekaj na zapis.
finish_phase "${scena}_N"
phase "${scena}_A1" 0 1 1 1
# Wykonaj ujęcia i zaczekaj na zapis.
finish_phase "${scena}_A1"
```

B mierzy ten sam tor kolorów co A. N to kontrola natywnego WB/CCM/BLC, bez zmian gain/face. Jeżeli B i N się różnią, powtórz serię z trzema niezależnymi kontrolami, za każdym razem zmieniając tylko jeden tor względem B: `phase "${scena}_nCC" 1 0 1 1`, `phase "${scena}_nWB" 1 1 0 1`, `phase "${scena}_nBLC" 1 1 1 0`. Zapisz dla każdej `finish_phase`. Kontrolę WB interpretuj z rzeczywistą trasą CCM, bo brak pełnego AWB może przestawić ją na `response`. Na końcu w B sprawdź ręczny WB i przełączenie front → tył → front, bez resetu usługi w obrębie tej próby. Tylna kamera nie powinna emitować nowych markerów Ducati.

```bash
a shell am force-stop "$pkg"
while IFS='=' read -r p value; do put "$p" "$value" || break; done < "$L/properties-before.txt"
a shell setprop ctl.restart talkman-stock-front-lsc
restart_camera_service qcamerasvr mm-qcamera-daemon
a shell dmesg > "$L/dmesg-after.txt"
a shell getprop > "$L/getprop-after.txt"
a pull /sdcard/DCIM/LumiaCameraTest "$L/"
rg -n 'LumiaFrontColour|WIN_FRONT_COLOUR_|ORIGINAL_AWB_APPLIED profile=1|CONSUMED_STOCK_LINEAR sensor=1|ISP_COLOUR_(WB|CC|WRITE)|ISP_FRAME_EVENT|ARC_(APPLIED|FALLBACK)|Fatal signal|cannot locate symbol|avc: denied' "$L/logcat.txt" > "$L/selected.txt"
rg -ni 'ducati|CSID|CAMIF|IOMMU|overflow|timeout|fatal' "$L"/*dmesg*.txt > "$L/kernel-selected.txt"
```

Zatrzymaj ciągły log po przywróceniu właściwości. Przy awarii lub czarnym wizjerze od razu zakończ fazę, zachowaj log, przywróć ustawienia i zrestartuj usługi według ostatniego bloku. W dmesg oczekiwany jest istniejący `ducati probe succeeded` po starcie systemu. Porównaj przyrost komunikatów CSID/CAMIF/IOMMU względem `dmesg-before.txt`. Łata nie dodaje markera jądra.

## Rozstrzygnięcie

1. **Dopasowanie.** W B oczekuj `ORIGINAL_AWB_APPLIED profile=1`, przejścia `table/response → full-awb`, `WIN_FRONT_COLOUR_WINDOWS` oraz `WIN_FRONT_COLOUR_BLC route=windows status=1`. Po dopasowaniu przez `awbHash + AG + DG + still` porównaj 9×LE I32 `plain` i `q14` bajt w bajt. Kontroluj `saturation` przy porównaniu `appliedFloat`. Odtwórz BLC dla zmierzonych par narzędziem `blacklevel_oracle.BlackLevel(True).frame(AG,DG)` i porównaj FNV w kolejności R/Gr/Gb/B. A0/A1 nie emitują `WIN_FRONT_COLOUR_*`. N zachowuje działający wizjer z natywnymi WB/CCM/BLC i bez udanych nowych ścieżek Windows.
   Do powtarzalnego porównania jednej fazy B, np. dziennej, odfiltruj ją po dwóch znacznikach i uruchom lokalny checker. Liczniki `unpaired/ambiguous` wymagają zawężenia fazy lub powtórki ze świeżych procesów.

   ```bash
   awk '/LumiaFrontColour.*BEGIN_dzien_B$/ {keep=1} /LumiaFrontColour.*END_dzien_B$/ {keep=0} keep' "$L/logcat.txt" > "$L/dzien-B-only.txt"
   python3 -B "$D/tests/check_capture.py" "$L/dzien-B-only.txt"
   ```

2. **Pakiet ISP.** Dopasuj `ISP_COLOUR_CC/WB` z colour3 przez fd, czas monotoniczny i zdarzenia `ISP_FRAME_EVENT`, zapisując wszystkie powtórzone aktualizacje. Rozkoduj kolejność i Q według replay colour3. Sprawdź zgodność CC z `appliedFloat`, a WB z zyskami Clark/Q7. W Windows porównaj `full` i `plain` przy tych samych wejściach. Zapis niezależnych węzłów i udany ioctl nadal mogą wymagać potwierdzenia składu aktywnej listy. Gdy para WB/CC zgrywa się z oczekiwaniem Clark, a różnica względem Windows utrzymuje się i nie znika po izolacji BLC, następny patch dotyczy wspólnej aplikacji pełnej macierzy i WB z zachowaniem priorytetów Camera2. Gdy brak dopasowania `awbHash` lub trasa pozostaje `response/table` podczas stabilnego kadru, ustal najpierw błąd transportu/dopasowania AWB. Gdy tylko czarne i ciemne pola się przesuwają po nBLC, zbadaj gain, stan linearization i ewentualny pedestal przestrzenny.
3. **Obraz.** Użyj `ab_kit.image_metrics` lub `flat_metrics` do mediany z trzech ujęć na tych samych obszarach karty i skóry. Zapisz Lab, neutralne ΔE00, luminancję, clipping i EXIF. Porównaj A0/A1, następnie B z N i kontrolami. Jeżeli A0/A1 różnią się w stopniu zbliżonym do B/N, powtórz scenę przy stabilniejszym świetle. Pomiar RAW wykonaj także na poziomie CFA, osobno R/Gr/Gb/B, z wyrównaniem gain, czasu i temperatury. Windowsowe zdjęcia i wideo tej samej sceny wykonaj przy przyszłej sesji Windows, z tym samym statywem i oświetleniem. Zapisz informacje o AWB/CCM z oryginalnego MakerNote tam, gdzie występują. To oddzielna kontrola sygnału Windows, potrzebna do oceny kierunku odchyłki barwnej Androida.
