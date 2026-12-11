# Lumia 950 RM-1104 · próba A/B tonu i koloru

Polecenia do późniejszej sesji na rozmieszczonym obrazie laboratoryjnym v17. Wersja 9653, tryb Photo 16:9, wideo 1080p30, HDR/bogate przechwytywanie i lampa wyłączone poza próbami negatywnymi. Aparat na statywie, odległość i obiektyw stałe, oświetlenie bez PWM. Wybierz w ustawieniach aplikacji katalog `DCIM/LumiaCameraTest` i sprawdź pokazany katalog przed pierwszym ujęciem. Wszystkie zdjęcia i klipy próbne zapisuj tylko tam. Pozostaw istniejące zdjęcia użytkownika w ich katalogach.

## Przygotowanie

W terminalu A uruchom poniższe funkcje. Zachowują wcześniejsze wartości właściwości, a każda faza rozpoczyna się od zatrzymania aplikacji i ponownego startu usługi `qcamerasvr`.

```bash
D=camera-re4-20261130/tone
mkdir -p "$D/phone"
adb root
adb wait-for-device
adb shell mkdir -p /sdcard/DCIM/LumiaCameraTest
adb shell ls -ld /sdcard/DCIM/LumiaCameraTest
adb shell ls /sdcard/DCIM/LumiaCameraTest > "$D/phone/files-before.txt"
adb shell dumpsys media.camera > "$D/phone/camera-before.txt"
adb shell getprop ro.build.fingerprint > "$D/phone/fingerprint.txt"
adb shell sha256sum /vendor/lib/libmmcamera_isp_gamma44.so \
  /vendor/lib/libmmcamera_isp_ltm44.so /vendor/lib/libtalkman_windows_gamma.so \
  /vendor/lib/libtalkman_windows_color.so > "$D/phone/payloads.txt"
adb shell getprop init.svc.qcamerasvr

props=(wingammaauto wingammabase wingamma winltm winltmalgo winsat wincolor ownercolor gammadiag windiag ispackdiag)
for name in "${props[@]}"; do
  adb shell getprop "persist.camera.talkman.$name" | tr -d '\r' > "$D/phone/before-$name"
done
p() { adb shell "setprop persist.camera.talkman.$1 '$2'"; }
restart_camera() {
  local before after state
  adb shell am force-stop org.lineageos.lumiacamera
  before=$(adb shell pidof qcamerasvr | tr -d '\r')
  adb shell setprop ctl.restart qcamerasvr
  for i in {1..15}; do
    after=$(adb shell pidof qcamerasvr | tr -d '\r')
    state=$(adb shell getprop init.svc.qcamerasvr | tr -d '\r')
    [[ "$state" == running && -n "$after" && "$after" != "$before" ]] && return 0
    sleep 1
  done
  return 1
}
phase() {
  p wingammaauto "$1"
  p wingammabase "$2"
  p wingamma "$3"
  p winltm "$4"
  p winltmalgo "$5"
  p winsat "$6"
  restart_camera
}
open_camera() {
  adb shell am start -a android.media.action.STILL_IMAGE_CAMERA -p org.lineageos.lumiacamera
}
p gammadiag 1
p windiag 1
p ispackdiag 0
p wincolor 1
p ownercolor 1
```

W terminalu B rozpocznij rejestrację dla każdej fazy przed otwarciem aparatu. Przerwij po zakończeniu fazy. Zapisz też płaszczyznę RAW i metadane CaptureResult z tego samego żądania, jeśli używany tryb już je zapisuje w ustalonym katalogu.

```bash
D=camera-re4-20261130/tone
FAZA=A0
adb logcat -b main -b system -b crash -v threadtime -T 1 |
  tee "$D/phone/log-$FAZA.txt" |
  grep --line-buffered -Ei 'WINDOWS_BASE_GAMMA(_AUTO)?|CONSUMED_ORIGINAL_GAMMA|ORIGINAL_GAMMA_SOLVER|GAMMA_CONTEXT|NATIVE_GAMMA_META|GAMMA_DECLINED|WINDOWS_LTM_DMI|ORIGINAL_AEC_APPLIED|NATIVE_AEC_SOF|ISP_FRAME_EVENT|WINDOWS_YBOOST_SAT|Windows base CCM consumed|Fatal signal|cannot locate symbol|linker'
```

## Kolejność faz i kryteria

Każdy wiersz oznacza osobny log. Po poleceniu `phase` rozpocznij log i wykonaj `open_camera`. Zapisz godzinę i nazwę każdego pliku w dzienniku próby hosta.

| Faza | Polecenie w terminalu A | Pomiar |
|---|---|---|
| A0 | `phase 0 -1 1 0 0 0` | Otwórz i zamknij wizjer obu kamer po trzy razy, wykonaj po pięć zdjęć neutralnej tablicy i 10 s filmu. Porównaj z tym samym ustawieniem na v17. Sprawdź start obu modułów, błędy loadera i brak nowych markerów aktywacji. |
| G0 | `phase 0 -1 0 0 0 0` | Natywna gamma. Ustaw w kadrze skalę szarości oraz jasne okno. Zmień oświetlenie od jasnego do ciemnego w 5 krokach z 3 s postoju. Powtórz od ciemnego do jasnego, tył i przód. |
| G1 | `phase 0 137 0 0 0 0` | Jawna gamma pośrodku pierwszego blendu. Sprawdź `WINDOWS_BASE_GAMMA fixtureIndex=137` i zapisz `DMI_FNV`. |
| G2 | `phase 1 -1 0 0 0 0` | Powtórz G0. Zapisz `aecSof/index/aecGain/DMI_FNV` w `WINDOWS_BASE_GAMMA_AUTO`. Szukaj indeksów po obu stronach 118–157 i 354–394. Jeśli realny zakres ich nie przecina, oznacz dany próg jako nieprzetestowany. W G1 i G2 dla tego samego indeksu i profilu porównaj hash DMI. |
| G3 | `phase 1 -1 1 0 0 0` | Zwykłe Auto EV 0, potem EV ±1, blokada AE, tryb Pro z ręcznym czasem/ISO i jawna krzywa tonemap w Camera2, jeśli jest dostępna. Zestaw `sourceFrame` Windows solvera z `CONSUMED_ORIGINAL_GAMMA`, a w fallbacku sprawdź indeks z G2. Powtórz z LED i przełączaniem wizjer/film. Jawny tonemap i fazy LED mają pozostać na zwykłej drodze dla danego trybu. |
| L0 | `phase 0 -1 1 0 0 0` | Bazowa rampa jasności z oknem i czarną planszą. Tył, JPEG oraz 1080p30. |
| L1 | `phase 0 -1 1 1 0 0` | Te same sceny z danymi A/B i algorytmem Clark. |
| L2 | `phase 0 -1 1 1 1 0` | Zachowaj 3 s światła, zasłoń okno na 1 s, odsłoń, powtórz 10 razy. Zbierz stan co najmniej 20 świeżych aktualizacji i przypadki `settled=0/1`, gain po obu stronach 461 oraz zbliżony do 4096. W logu `WINDOWS_LTM_DMI` porównaj siłę ze wzorem dla historii indeksów. Zmierz opóźnienie i czas ustalenia jasności, szukaj pompowania kontrastu i nowych opóźnień klatek. Powtórz po przejściu na przód i powrocie na tył. |
| L3 | `phase 0 -1 1 0 1 0` | Kontrola zależności. `WINDOWS_LTM_DMI` nie powinien się pojawić. |
| C0 | `phase 0 -1 1 0 0 0` | Kolor odniesienia. ColorChecker i fragment skóry w świetle dziennym, żarowym około 2850 K i mieszanym. Obie kamery, niski oraz najwyższy stabilny gain, po pięć RAW/JPEG i 10 s filmu, gdy tryb to obsługuje. Dla JPEG zbierz osobno natywny tor i ARC. |
| C1 | `phase 0 -1 1 0 0 1` | Powtórz C0. `WINDOWS_YBOOST_SAT` pojawia się przy niejednostkowej skali i ważnej ścieżce koloru. Szukaj gain ponad 32× dla tyłu i ponad 8× dla przodu. Jeżeli tryb nie osiąga progu, oznacz go jako brak aktywacji. Zmierz zmianę chromy pól ColorCheckera, różnice RGB neutralnych pól i odcień skóry. |
| C2 | `p wincolor 0; phase 0 -1 1 0 0 0` | Kontrola dawcy. Powtórz ColorChecker, zanotuj zniknięcie markera mostu oraz porównaj z C0. Po próbie przywróć wincolor. |

Dla próby powiązania czasu powtórz początek G2 i L2 z `p ispackdiag 1` oraz świeżą sesją. Porównaj kolejność `aecSof/sourceFrame`, kolejki, `ISP_FRAME_EVENT phase=request/reg_update_irq/pixel_epoch0_irq` i prezentowanego numeru/timestampu klatki Camera2. Numery z różnych granic trzeba najpierw skorelować z jednym przejściem jasności. Do uznania związku fizycznego potrzebna jest powtarzalna zgodność optyczna między zmianą krzywej a przejściem, także po restarcie sesji. Wykresy A/B licz z tych samych pól obrazu. Zapisz medianę i rozrzut od kodów szarości przez ΔE i kąt odcienia skóry do czasu ustalenia po skoku światła.

## Zakończenie

```bash
adb shell am force-stop org.lineageos.lumiacamera
adb pull /sdcard/DCIM/LumiaCameraTest "$D/phone/"
adb shell dumpsys media.camera > "$D/phone/camera-after.txt"
for name in "${props[@]}"; do
  p "$name" "$(cat "$D/phone/before-$name")"
done
restart_camera
adb shell getprop | grep 'persist.camera.talkman' > "$D/phone/properties-after.txt"
```
