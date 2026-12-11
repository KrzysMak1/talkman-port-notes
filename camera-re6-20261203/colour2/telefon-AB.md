# Próba na RM-1104 · ROM v17 i Aparat 9653

Poniższe polecenia są na późniejszą sesję na telefonie z przygotowanym obrazem v17 i biblioteką `libtalkman_windows_gamma.so` po nałożeniu łaty. Próba porównuje diagnostykę włączoną i wyłączoną oraz niezależnie porównuje wyjście Clark z zapisanymi referencjami Windows. W tej rundzie na telefonie niczego nie uruchamiano.

## Przygotowanie

W Aparacie wybierz miejsce zapisu **DCIM/LumiaCameraTest**. W razie użycia SAF wybierz dokładnie ten podkatalog i zatwierdź dostęp. Przed serią sprawdź ścieżkę w ustawieniach, a po pierwszym zdjęciu sprawdź nowy plik w tym podkatalogu. Dotyczy też DNG i filmów. Ustaw statyw, wyłącz HDR, lampę i efekty, wybierz zdjęcia 16:9 oraz film 1080p/30. Zapisuj ustawienia ekspozycji, CCT, kamerę i nazwę pliku z każdej próby. Ten sam plan można wykonać na niezmienionym ROM v17 jako referencję A−1.

Uruchom w terminalu A z katalogu `work`.

```bash
D=camera-re6-20261203/colour2
mkdir -p "$D/phone"
adb root
adb wait-for-device
adb shell mkdir -p /sdcard/DCIM/LumiaCameraTest
adb shell ls -ld /sdcard/DCIM/LumiaCameraTest
adb shell ls -l /sdcard/DCIM/LumiaCameraTest > "$D/phone/files-before.txt"
adb shell getprop ro.build.fingerprint > "$D/phone/fingerprint.txt"
adb shell dumpsys media.camera > "$D/phone/camera-before.txt"
adb shell sha256sum /vendor/lib/libtalkman_windows_gamma.so \
  /vendor/lib/libmmcamera_isp_luma_adaptation40.so \
  /vendor/lib/libmmcamera_isp_color_correct40.so \
  /vendor/lib/libmmcamera_isp_wb40.so \
  /vendor/lib/libmmcamera_isp_sce40.so \
  /vendor/lib/libmmcamera_isp_gamma44.so > "$D/phone/payloads.txt"

props=(wincolourdiag ispackdiag gammadiag windiag)
for name in "${props[@]}"; do
  adb shell getprop "persist.camera.talkman.$name" | tr -d '\r' > "$D/phone/before-$name"
done
adb shell getprop | grep 'persist.camera.talkman' > "$D/phone/properties-before.txt"

p() { adb shell "setprop persist.camera.talkman.$1 '$2'"; }
phase() {
  local before after svc
  adb shell am force-stop org.lineageos.lumiacamera || return 1
  p wincolourdiag "$1" && p ispackdiag "$2" && p gammadiag "$2" && p windiag "$2" || return 1
  before=$(adb shell pidof qcamerasvr | tr -d '\r')
  adb shell setprop ctl.restart qcamerasvr || return 1
  for i in {1..15}; do
    after=$(adb shell pidof qcamerasvr | tr -d '\r')
    svc=$(adb shell getprop init.svc.qcamerasvr | tr -d '\r')
    [[ "$svc" == running && -n "$after" && "$after" != "$before" ]] && return 0
    sleep 1
  done
  return 1
}
open_camera() {
  adb shell am start -a android.media.action.STILL_IMAGE_CAMERA -p org.lineageos.lumiacamera
}
```

Dla każdego scenariusza i kamery ustaw fazę w terminalu A. W terminalu B podstaw nazwę fazy/sceny/kamery, uruchom log i dopiero wtedy w terminalu A wywołaj `open_camera`. Po próbie zakończ log przez Ctrl-C. Jeżeli po powrocie z filmu przekroczono limit wpisów, powtórz film od świeżego procesu. Log zaczynaj przed konfiguracją strumienia.

```bash
D=camera-re6-20261203/colour2
RUN=B1-K-tyl
adb logcat -b main -b system -b crash -v threadtime -T 1 |
  tee "$D/phone/log-$RUN.txt" |
  grep --line-buffered -Ei 'ISP_COLOUR_WRITE|ISP_FRAME_EVENT|GAMMA_CONTEXT|CONSUMED_ORIGINAL_GAMMA|WINDOWS_BASE_GAMMA|GAMMA_DECLINED|ORIGINAL_AWB_APPLIED|Windows base CCM consumed|WINDOWS_YBOOST_SAT|WINDOWS_LTM_DMI|Fatal signal|cannot locate symbol|linker'
```

Po każdej fazie zachowaj komunikaty kernela i spis nowych plików. `dmesg` jest odczytem pierścienia i nie czyści wcześniejszych wpisów.

```bash
adb shell dmesg > "$D/phone/kernel-$RUN.txt"
grep -Ei 'msm_isp_(send_hw_cmd|proc_cmd_list)|cmd_data_offset|dmi|vfe' "$D/phone/kernel-$RUN.txt"
adb shell ls -l /sdcard/DCIM/LumiaCameraTest > "$D/phone/files-$RUN.txt"
```

## Fazy i sceny

| Faza | Polecenie w terminalu A | Oczekiwany log |
|---|---|---|
| A0 | `phase 0 0` | Zero nowych markerów `ISP_COLOUR_WRITE`. Dostępne obie kamery, zdjęcia i film. |
| B1 | `phase 1 1` | `ISP_COLOUR_WRITE` dla bloków faktycznie zapisanych przez dany profil i `ISP_FRAME_EVENT` podczas startu strumienia. |
| A1 | `phase 0 0` | Powtórzenie scen K i C. Zero nowych markerów `ISP_COLOUR_WRITE`. Po powrocie z filmu sprawdź, czy podgląd i zapis działają jak w A0. |

- **K · krzywa.** Szara rampa oraz jasne okno, w centrum dodaj pola czerwone i niebieskie o podobnej luminancji. W wizjerze pozostaw 3 s, przejdź w 5 stopniach od jasnego do ciemnego i wróć przy takim samym czasie każdego stopnia. Wykonaj 3 JPEG i 10 s filmu na stabilnej scenie. Powtórz przy EV +1 i −1. W B1 zestaw `LA_DMI` z `LA_BANK` po fd, czasie i banku, oczekuj 256 B i zapisz `selectorBytes`. W kernelu sprawdź błędy z offsetem 4 i zadeklarowaną długością 4. Powiąż zmianę Y i chromy z markerami Gamma/LTM. Przejście jasności, numer IRQ i czas klatki Camera2 mogą mieć osobne domeny. Zanotuj opóźnienie w klatkach tylko po synchronizacji na obserwowanym przejściu.
- **S · chroma skóry.** Użyj pól skóry na ColorCheckerze oraz nasyconych pól po obu stronach badanego odcienia, przy dziennym i ciepłym świetle. Dla każdej sceny zrób po 3 zdjęcia i 10 s filmu. Powtórz przy słabszym świetle, zachowując położenie tablicy. Porównaj w UV promień i kąt w tych samych polach JPEG/filmu z Windows. W B1 odnotuj obecność `SCE40 bytes=136`, czas ładowania i zmianę hash między scenami. Brak markera oznacza brak zaobserwowanego zapisu w badanej liście. Osobno zanotuj, czy dany JPEG pochodzi z toru ARC.
- **C · macierz.** ColorChecker oraz neutralne pola w świetle dziennym, żarowym około 2850 K i mieszanym. Na każdym iluminancie zrób 3 JPEG i 10 s filmu. Zapisz DNG jedynie jeśli dany tryb udostępnia go w ustalonym katalogu. Śledź `ORIGINAL_AWB_APPLIED`, `Windows base CCM consumed` oraz `WB40 bytes=8`/ `CC40 bytes=52`. Porównaj wzmocnienia mostu z obecnością pakietu WB i sprawdź stabilność szarości, ΔE pól i odsetek klipowania każdego kanału. Powtórz początek po przełączeniu na drugą kamerę i powrocie na pierwszą. W trybie Pro z ręcznym WB i podczas jednej próby z lampą sprawdź odrębne ścieżki bez przypisywania im zachowania Auto.

W A0 i B1 utrzymaj istniejące właściwości tonu i koloru zgodne z obrazem właściciela. Porównuj klatki przy podobnych ekspozycji i CCT, a lokalizację pól opisuj tym samym cropem. Dla potwierdzenia, że sam log nie zmienia obrazu, sprawdź mediany kolejnych klatek stabilnej sceny, rozrzut i odstępy między timestampami. `aggregate_return_only=true` oznacza wynik listy. Zbieżność programu i reakcji optycznej wymaga powtarzalnej zmiany w sprzęcie.

## Zakończenie

```bash
adb shell am force-stop org.lineageos.lumiacamera
adb pull /sdcard/DCIM/LumiaCameraTest "$D/phone/"
adb shell dumpsys media.camera > "$D/phone/camera-after.txt"
for name in "${props[@]}"; do
  p "$name" "$(cat "$D/phone/before-$name")"
done
adb shell setprop ctl.restart qcamerasvr
adb shell getprop | grep 'persist.camera.talkman' > "$D/phone/properties-after.txt"
diff -u "$D/phone/properties-before.txt" "$D/phone/properties-after.txt"
```
