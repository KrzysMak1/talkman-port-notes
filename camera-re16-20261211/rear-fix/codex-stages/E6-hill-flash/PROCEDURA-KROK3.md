# Krok 3 planu (LUKA 29): pierwszy test lampy Hill na sprzęcie. PROCEDURA DO DECYZJI WŁAŚCICIELA

Nic z tego nie zostało wykonane (etap E6 jest offline). Test robi właściciel, tylko na własnym egzemplarzu RM-1104.
Kolejność jest wiążąca: nie przechodzić do następnego kroku, jeśli poprzedni nie dał opisanego wyniku.

## 0. Co jest potrzebne, czego nie
- Obraz: `boot-hill-variant.img` (SHA-256 w `SHA256SUMS`). Ramdysk, cmdline i offsety są z głównego `boot.img`, różni się tylko jądro (+ DTB wariantu). Kroki 1–4 NIE wymagają żadnych zmian w `/vendor` ani żadnych propów (wszystko przez `/sys/module/...` i `/sys/class/leds/flash-torch`).
- Moduły `modules/*.so` (+ prop `persist.vendor.camera.talkman.re16.hillflash=1`) są potrzebne dopiero od kroku 5 (kafelek latarki i aparat).
- Powrót (rollback): wgrać główny `boot.img` (SHA-256 w raporcie), `setprop persist.vendor.camera.talkman.re16.hillflash 0`. Jeśli bootloader pozwala na `fastboot boot boot-hill-variant.img` (bez zapisu do partycji), użyć tego: zwykły restart wraca do głównego jądra.
- Bateria Lumii 950 jest wyjmowana: **wyjęcie baterii to ostateczne odcięcie prądu**, gdyby diody nie zgasły (układ Hill NIE ma sprzętowego auto-off, zmierzone przez hraj9258).
- Pomiar: dyfuzor lub biała kartka 10 cm przed lampą (nie patrzeć w diody), drugi telefon/fotodioda do oceny światła, `adb shell cat /sys/class/power_supply/battery/{current_now,temp}` co ~0,5 s (prąd baterii przed/w trakcie), opcjonalnie miernik w torze baterii. Aparat i kafelek latarki wyłączone, `cameraserver` zatrzymany (`adb shell stop cameraserver; stop qcamerasvr`).

## 1. Wartości prądu i czasu (co jest pewne, co nie)
| Wielkość | Wartość w wariancie | Źródło / pewność |
|---|---|---|
| Poziom torch (LOW w DT, kafelek) | **1** z 0..7 (`0x20` w bitach [7:5] rejestrów 02–04) | hraj9258: poniżej poziomu 1 nic nie świeci, więc to najniższy użyteczny. Pomiar względny (czasy ekspozycji: poz. 0: 3292 linii, 1: 197, 2: 127, 4: 77, 7: 20). **Prąd w mA na poziom NIEZNANY**, brak kalibracji egzemplarza. |
| Poziom „HIGH” w DT | **2**, tryb torch (`08=06`), nie flash (`08=07`) | wybór własny (najniższy sensowny), NIE 1:1 z Windows. Upstream (hraj9258) używa 4 i 7. |
| Limit poziomu w LED class / subdev | `hill.max_level=1` | własny |
| Auto-off torch (software) | `hill.torch_timeout_ms=60000`, `msm_flash.hill_torch_timeout_ms=60000`; na czas prób ustawić 5000 | własny; układ nie ma sprzętowego auto-off |
| Auto-off HIGH | `flash_high_timeout_ms=1500` (hraj9258) | upstream; poniżej ~300 ms zdjęcie ciemne |
| Budżet cieplny | 800 ms budżetu, 1600 ms kary (hraj9258, z `qccamflash8992.sys` fcn `0x406b1c`) | upstream, odtworzony z Windows; BEZ pomiaru temperatury LED (w Windows jest drugi, termiczny hamulec) |
| Windows: limit prądu | `mA/50`, max `0x18` na LED i `0x30` łącznie (komentarz hraj9258 do `0x408504`) | **sprzeczne z pomiarem** na sprzęcie (zakres 0..0x18 nic nie świeci, liczą się bity [7:5]). Wartości Windows NIE przenosić. |
| Rejestr 07 (timer bezpieczeństwa) | w torch = 0 | w trybie flash NIE wraca do standby (zmierzone u dawcy), więc nie jest zabezpieczeniem |

Zasada: dopóki nie ma pomiaru mA na poziom, **wolno tylko poziom 1** i krótkie czasy. Wyższe poziomy wymagają przebudowania DTB (`TALKMAN_HILL_LOW_LEVEL`/`TALKMAN_HILL_HIGH_LEVEL`, 1..7) i `hill.max_level`, czyli świadomej decyzji po pomiarze.

## 2. Kroki
Wszystkie polecenia jako root (`adb root`). Log: `adb shell dmesg -w | grep -E 'TALKMAN_HILL|hill:|msm_cci|msm_flash'` w osobnej konsoli.

**Krok A – start, bez zapisów.**
```
adb shell 'cat /sys/module/msm_flash/parameters/hill_stage; ls /sys/class/leds | grep -E "flash|torch"; grep -c . /sys/kernel/debug/gpio | head -1; grep -E "gpio-12 " /sys/kernel/debug/gpio'
```
Oczekiwane: `hill_stage` = 0, jest `flash-torch`, NIE ma `led:flash_torch`, w dmesg `TALKMAN_HILL_BOUND master=0 sid=0x30 stage=0 dt_only=1 id_check=1` i `hill: flash at 8-bit 0x60 on cci master 0, /sys/class/leds/flash-torch`. Światła brak, prąd bazowy zapisać. Gdy brak `TALKMAN_HILL_BOUND` lub węzła `flash-torch` → STOP (DTB wariantu nie zadziałał).

**Krok B – tylko odczyt ID (zero zapisów do układu).**
```
adb shell 'echo 1 > /sys/module/msm_flash/parameters/hill_identify'
```
Oczekiwane w dmesg: `TALKMAN_HILL_ID master=0 addr8=0x60 reg=0x00 read=0x16 expect=0x16 rc=0 MATCH`. Wynik `NO-ANSWER` albo `MISMATCH` → STOP, nie przechodzić dalej (nie zmieniać adresu na 0x50 ani nie podnosić GPIO12 ręcznie; to osobna analiza). Powtórzyć 3 razy. Po tym kroku prąd i temperatura bez zmian względem bazowego, brak światła.

**Krok C – potwierdzenie blokady stage 0.**
```
adb shell 'echo 1 > /sys/class/leds/flash-torch/brightness; sleep 1; echo 0 > /sys/class/leds/flash-torch/brightness'
```
Oczekiwane: `TALKMAN_HILL_DENY torch stage=0 ...`, ŻADNEGO światła, żadnych `TALKMAN_HILL_TORCH`. Jeśli zaświeci → natychmiast `echo 0` do `brightness`, wyjąć baterię, STOP i raport (błąd blokady).

**Krok D – minimalny torch, 2 s.** (tylko jeśli A–C zgodne)
```
adb shell 'echo 5000 > /sys/module/hill/parameters/torch_timeout_ms; echo 1 > /sys/module/msm_flash/parameters/hill_stage'
adb shell 'echo 1 > /sys/class/leds/flash-torch/brightness; sleep 2; echo 0 > /sys/class/leds/flash-torch/brightness'
```
Oczekiwane: `TALKMAN_HILL_TORCH level=1 (brightness 1, cap 1)`, słabe, jednolite światło (3 diody), po `echo 0` zgaszenie w mniej niż 100 ms (ocenić na drugim telefonie/fotodiodzie), prąd baterii rośnie o skończoną wartość i wraca do bazowego. Zapisać wzrost prądu (to pierwszy pomiar mA/poziom 1). Przerwać, jeśli: światło nie gaśnie po `echo 0`, prąd rośnie nieoczekiwanie (> ~300 mA ponad baza), temperatura baterii rośnie o > 3 °C, w dmesg `TALKMAN_HILL_OFF_FAULT`, `msm_cci ... error`.

**Krok E – watchdog.** Torch bez ręcznego wyłączenia: `echo 1 > .../brightness; sleep 8`. Oczekiwane: po 5 s `TALKMAN_HILL_OFF reason=torch-timeout 5000 ms` i zgaszenie. Powtórzyć raz.

**Krok F – seria.** 10 razy: 2 s świeci, 5 s przerwy. Temperatura baterii i obudowy przy lampie przed/po. Dopiero potem 10 s ciągłego świecenia (jeden raz), 60 s przerwy.

**Krok G – ścieżka aparatu (osobny test, po decyzji):** wgrać `modules/*.so` do `/vendor/lib` (`adb remount` wymaga zgody właściciela), `setprop persist.vendor.camera.talkman.re16.hillflash 1`, restart `qcamerasvr`/`cameraserver`. Oczekiwane `TALKMAN_HILL_VENDOR flash_name=hill` w logcat. `hill_stage` 1: preflash (LOW) tylko poziom 1. `hill_stage` 2: HIGH poziom 2 w trybie torch, 1500 ms watchdog. Kafelek latarki (`QCameraTorch`) pisze brightness 1. NIE włączać `flash_sof_sync` ani `flash_high_repeat_ms` (nieweryfikowane u dawcy, zepsuty styk diod w jego egzemplarzu).

## 3. Awaryjne wyłączenie
1. `echo 0 > /sys/class/leds/flash-torch/brightness; echo 0 > /sys/module/msm_flash/parameters/hill_stage`
2. nie gaśnie → `adb reboot` (kernel nie wyłącza układu przy restarcie; sprawdzić, czy światło gaśnie)
3. nie gaśnie → wyjąć baterię.

## 4. Wyniki do zebrania (do RAPORT-TESTU)
dmesg z kroków A–F, prąd/temperatura (CSV), nagranie światła (drugi telefon, 240 fps jeśli się da) z zaznaczeniem momentów `echo`, odczyt `cat /sys/kernel/debug/gpio | grep gpio-12` w stanie świecenia i zgaszenia (czy GPIO12 jest wysoki podczas torch w ścieżce `hill.c`: kod `msm_flash_led_init` podnosi FL_EN, czyli GPIO12, PRZED zapisem rejestrów; w wariancie FL_NOW jest zaliasowany do GPIO12 przez `qcom,gpio-flash-now = <0>`, żeby nie dotykać GPIO 0, patrz RAPORT). Sprawdzić też `grep -E 'gpio-(0|12) ' /sys/kernel/debug/gpio` przed/w trakcie/po.
