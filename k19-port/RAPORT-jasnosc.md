# Automatyczna jasność Lumii 950 (talkman): Windows 10 Mobile a LineageOS 19.1

Stan 23.12, po niezależnej recenzji: zrobione offline (kod, build, testy, paczka). **Nic nie wgrane, nic nie sprawdzone na telefonie.**
Poprawki po recenzji: punkt 8.

## 0. Przyczyna

HAL czujników (`sensors/sensors_hal.c`) liczył luksy wzorem katalogowym dla APDS-9930 bez szyby
(`0,52 * max(CH0-1,862*CH1, 0,63*CH0-CH1)`, wzmocnienie 1x). Nie uwzględniał tłumienia szybki
(GA ok. 10,3) ani fabrycznej kalibracji egzemplarza z DPP. Dla światła wzorcowego z fabrycznej
kalibracji tego telefonu dawał **12,2 razy za mało**. Przy innym widmie światła (inny CH1/CH0)
współczynnik będzie inny. Skutek w modelu: przy 500 lx ekran dostawał DCS 40 zamiast 153.
Dodatkowo krzywa Androida różniła się od windowsowej, a przy 1x poniżej ok. 40 lx czujnik miał
tylko kilka zliczeń (2 lx = 0).

## 1. Jak liczy Windows (dowody)

### 1.1 Panel: `oempanel.sys`
sha256 93fc2e9bb2956cd6e28f6fbdef8b8b45e2e2e5c21352e52411733bccff801dbf, adresy VA.

- Tabela: SYSTEM `ControlSet001\services\MmoPanel\Parameters\Settings`, `LIGHT_LuxToNitD_LuxIn0..11` / `NitOut0..11`
  - lux: 0, 2, 10, 40, 100, 250, 500, 1000, 3000, 12000, 20000, 50000
  - nit: 16, 32, 60, 90, 130, 160, 180, 225, 300, 400, 500, 750
- Interpolacja liniowa na liczbach całkowitych, ekstrapolacja ostatnim odcinkiem, wynik 0..4000 (`FUN_0043e1ec`).
- `lux = (milliluksy+500)/1000` (`FUN_00402f10`). Histerezy po luksach w sterowniku panelu nie ma, jest czasowa.
- Opóźnienia: rozjaśnianie 500 ms, przyciemnianie 8000 ms (`FUN_004023cc`).
- Rampa {poziom nit, nit/s, okres ms} (`FUN_004023cc`, `FUN_0043e11c`, `FUN_004036b4`):
  - w górę (poziom = cel): {0,10,150} {40,20,150} {120,100,500} {450,300,500} {1000,1000,500}
  - w dół (poziom = bieżący): {0,50,150} {60,50,250} {80,80,250} {100,80,250} {500,80,250}
- Suwak (`FUN_004038dc`): w auto mnożnik 30/100/200 % dla pozycji 0/50/100; w ręcznym
  `nit = (x/100)^1,6*(300-min)+min`, `x = trunc(s*100/102+2)` (stałe 0x403a14..0x403a20).
- Panel Duke, id 0xdd (`FUN_0041a194`): max 300 nit, min PWM16 0x0B00,
  `DCS51 = floor(nit*65535/300) >> 8` (`FUN_00403b5c`, `FUN_00422d68`). Powyżej 300 nit tryby HBM (400/550 nit).

### 1.2 Czujnik: `AlsPrxAlphamon.dll` (ACPI MSHW1016)
- Plik `\MMO\Sensors\ALS_AVAGO_QPDST900.bin` (424 B, partycja DPP), czytany w `FUN_10007e30`:
  Cal 0x24, VisibleCc 0x28, IrCc 0x30, GA 0x38, B 0x3c, C 0x40, D 0x44, tabela korekcji 0x154/0x158,
  rozszerzenie zakresu 0x198..0x1a4.
- Wartości domyślne sterownika (`FUN_10007bb0`): Cal 1, GA 11,594, B 1,891, C 0,497, D 0,921, czas 18 cykli, wzmocnienie 16x.
- Wzór (`FUN_1000f6f4`): `lux = GA*52*Cal/(ceil(cykle*2,72)*gain) * max(CH0-B*CH1, C*CH0-D*CH1)`,
  potem korekcja z tabeli w kolejności z pliku (`FUN_10015364`).
- `ALS_AVAGO_QPDST900_CALIB.bin` (68 B): cel 2956383 mlux i 3 surowe próbki; sterownik przelicza z nich Cal
  (`FUN_10011e38` -> `FUN_10010738` -> `FUN_1001012c`). Odtworzenie naszym kodem: błąd **0,07 %**.
- Progi wzmocnienia (`FUN_1000837c`, czas 18 cykli): w dół od 3/4 pełnej skali, w górę poniżej ok. 1 %.
- W rejestrze SYSTEM nie ma nadpisań tych parametrów dla MSHW1016.
- Praca ciągła (`FUN_1000f6f4`, `FUN_1000f61c`, `FUN_10014cc0`, `FUN_10014e80`, `FUN_10002a70`):
  - IR nie pochodzi z bieżącej próbki: `CH1 = średnia(CH1/CH0 z historii) * CH0`. Historia: 5 ostatnich stosunków
    mniejszych od `min(1, max(C/D, 1/B))`; skok o 10 % lub więcej ją czyści. Gdy historii nie ma,
    zostaje poprzedni odczyt. Historia przeżywa wyłączenie czujnika.
  - Nasycenie: tylko przy CH0 >= `cykle*1024`. Układ liczy najwyżej `cykle*1024-1`, więc w Windows ten warunek
    nie zachodzi i przesterowana próbka liczy się jak zwykła. Ścieżka DynRangeExt: `CH0 = CH1/stosunek`,
    stosunek = średnia, jeśli mieści się w min..max z pliku, inaczej wartość domyślna.
  - Auto gain (`FUN_10002850`): start 16x (`AlsInitialGainIndex` 2); próbka przesterowana lub prawie pusta,
    po której zmienia się wzmocnienie, nie jest liczona.

### 1.3 Droga od DLL do panelu
- DLL wysyła luksy jako float bez dalszego mnożnika (`FUN_10002a70`, pole +0x818).
- `SensorService.dll`: `mlux = round(lux*1000)` (`FUN_10043720`), średnia ważona czasem (`FUN_10045bf0`).
  Wartości od 100000 lx zastępuje dotychczasowym maksimum.
- `oempanel.sys`: `FUN_00402f10` zaokrągla do luksów; `FUN_004030b4` mnoży procentami już wynik w nitach, nie luksy.
  `LIGHT_GlassDampingCompensationFactor` jest wczytywany (`FUN_00441f90`, +0x42c), odczytu tego pola nie
  znalazłem i nie ma go w wyeksportowanym rejestrze ekranu.
- W przejrzanych miejscach nie ma drugiego skalowania. **Nie wykluczone**: nie przejrzana warstwa
  SensorsApi/SensorsCx pod `SensorGetAlsData` ani samo pakowanie IOCTL.

## 2. Porównanie z Androidem przed zmianą

| | Windows | Android przed | po zmianie |
|---|---|---|---|
| luksy | GA, Cal z DPP, auto gain | wzór bez szyby, 1x | wzór Windows, Cal z DPP, auto gain |
| krzywa | 12 punktów nit | 10 poziomów, inne | zgodna z Windows ±1 DCS |
| rozjaśnianie | 500 ms | 4000 ms | 500 ms |
| przyciemnianie | 8000 ms | 8000 ms | 8000 ms |
| histereza jasności ekranu | brak | 10 % / 20 % | brak |
| histereza luksów | brak w sterowniku panelu | 10 % / 20 % | 10 % / 20 % (zostawiona) |
| max | 300 nit, dalej HBM | 255 | 255 (bez HBM) |

Wartość jasności Androida 0..255 = bajt DCS 0x51 (`mdss_fb`, używany DTB compat: bl-max 0xff).

## 3. Zmiany (drzewo `work/android-19/device/msft/talkman`)

- `sensors/talkman_als.h` (nowy): parser pliku DPP, wzór Windows z historią stosunku kanałów, DynRangeExt,
  tabela korekcji, dobór wzmocnienia. Plik dający stale 0 jest odrzucany. Bez danych egzemplarza.
- `sensors/sensors_hal.c`: używa powyższego; 1x/8x/16x/120x, start 16x po każdym włączeniu, 250 ms na
  ustalenie; po błędzie zapisu I2C ponawia (3 razy, potem przy następnym odczycie); poniżej 2 lx zgłasza
  zmiany od 0,1 lx; maxRange 1e6. Zbliżeniówka (próg, LED, PGAIN) bez zmian.
- `rootdir/etc/init.talkman.rc`: trzeci plik z DPP -> `/data/system/lumia/als_qpds_t900.bin` (system, 0440).
- `overlay/.../values/config.xml`: 19 progów / 20 wartości, debounce 500/8000, progi ekranu 0.
- `sensors/README.md`: opis.
- Jądro, SELinux, obraz startowy: bez zmian.

Oryginały: `D5-jasnosc/orig/` (+SHA256SUMS). Całość jako łatka: `D5-jasnosc/jasnosc.patch`.
Blokady w LOCKS.md zdjęte. `graphify update .` wykonane.

### NIE 1:1 z Windows
1. Krzywa: Android rysuje monotoniczny spline przez dobrane punkty (±1 DCS od Windows).
2. Histereza luksów 10/20 % i średnia ważona 2 s / 10 s Androida zostają (ochrona przed migotaniem).
3. Rampa bez zmian (60 jedn./s w przestrzeni gamma, jedna wartość dla obu kierunków). Windows: w górę zwykle
   0..1,2 s, w dół 0,75..3,9 s; u nas 0,3..2,7 s w obu. Osobne prędkości wymagałyby pliku displayconfig.
4. Suwak w trybie auto działa po androidowemu (model krótkoterminowy), nie jako mnożnik 30..200 %.
5. Brak HBM: powyżej 3000 lx zostaje 255 (300 nit), Windows szedł do 400..750.
6. Czujnik: czas całkowania 101 ms zamiast 49 ms; progi wzmocnienia skokami po jednym (przesterowanie od
   razu 1x); Cal brane z pliku statycznego, nie przeliczane z CALIB (różnica 0,07 %).
7. Nasycenie wykrywane przy `cykle*1024-1` (Windows go nie wykrywa). Przy pełnym CH0 odczyt nie jest niższy
   niż to, co oznacza pełny CH0 z ostatnim stosunkiem, ani niż poprzedni odczyt.
8. Przed pierwszą użyteczną próbką HAL nic nie zgłasza (Windows miałby 0).
9. Plik z domyślnymi stałymi zastępuje też plik, który czytałby stale 0.

### Niepotwierdzone
- Podwójne skalowanie w Windows: nie znalezione, nie wykluczone (punkt 1.3). Rozstrzygnie pomiar luksomierzem.
- Czy `+0x1eb4` (mnożnik procentowy w `FUN_004030b4`) to zawsze 100.
- Czy wersja plików na telefonie to baza paczki (`deploy.sh check`).

## 4. Testy

- `D5-jasnosc/host-hal/run.sh` (log `run.log`): prawdziwy `sensors_hal.c` z symulowanym APDS-9930
  (maksimum `cykle*1024-1`): **140 PASS, 0 FAIL**. Rosnące światło 0..200000 lx przy CH1/CH0 0,1..0,6,
  skoki ciemność -> słońce, błędy zapisu I2C, start 16x, próg przy ciemności; kalibracje: syntetyczna,
  syntetyczna z DynRangeExt, domyślna, ten egzemplarz (lokalnie z DPP).
  Ten sam zestaw na kodzie sprzed recenzji (`run.sh ../pre-review`, log `run-pre-review.log`):
  **61 PASS, 79 FAIL**.
  Dla kalibracji tego egzemplarza odczyty porównywane są obcięte do 12000 lx: fabryczna tabela korekcji
  nie jest posortowana i powyżej 60000 lx zmniejsza wynik tak samo jak w Windows (jasność jest maksymalna
  od 3000 lx).
- `D5-jasnosc/test_jasnosc.py` (log `test_jasnosc.log`): **33 PASS, 0 FAIL**. Krzywa w 3165 punktach
  0..100000 lx: max różnica 1 DCS, monotoniczna, zakres 13..255. Historia stosunku, DynRangeExt, odrzucanie
  plików; odtworzenie kalibracji 0,07 %; auto gain bez oscylacji; model kontrolera Androida 500/8000 ms.
- `D5-jasnosc/mockadb/test.sh` (log `test.log`): deploy/check/rollback na atrapie adb, **17 PASS, 0 FAIL**.
- Czy testy łapią błędy (celowo zepsuty kod): pełna skala +1, brak dolnej granicy przy nasyceniu, brak
  ponawiania I2C, IR z próbki zamiast z historii, próg 1 lx, brak startu 16x, brak odrzucania pliku —
  każda zmiana daje FAIL w co najmniej jednym zestawie.
- Build: `D5-jasnosc/build.sh hal` (flock, `m -j6 sensors.talkman`, 32 i 64 bity), udany, `build.log`.
  `framework-res.apk` i `init.talkman.rc` bez zmian od 22.12 (różnica zasobów: tylko 5 naszych wartości,
  ten sam certyfikat).

| lx (prawdziwe) | Windows DCS | nowe | stare (stary HAL, model) |
|---|---|---|---|
| 0 | 13 | 13 | 10 |
| 10 | 51 | 51 | 11 |
| 100 | 110 | 110 | 16 |
| 500 | 153 | 153 | 40 |
| 1000 | 191 | 191 | 48 |
| 3000 | 255 | 255 | 64 |
| 10000 | 255 | 255 | 153 |

## 5. Paczka

`D5-jasnosc/deploy/`: `files.txt` (HAL 32 i 64, init.talkman.rc, framework-res.apk), `base/`, `new/`, sumy,
`deploy.sh [deploy|rollback|check]`, `rollback.sh`. framework-res jest budowany z całego drzewa: jeśli
telefon ma inną wersję, skrypt odmówi.

Suwak: `check` pokazuje `screen_auto_brightness_adj`, `deploy` zapisuje pierwszą odczytaną wartość w
`phone-backup/` i **niczego w ustawieniach nie zmienia**, `rollback` ją przywraca (`null` = usunięcie).

Sumy `new/` (`new.sha256`):
```
b5ab2f3e4c2c733d806f39591932bd342e34ab1eb3d34f6eec3fa3a8d3af5d1e  vendor/lib/hw/sensors.talkman.so
4aee13f4f0346ba893442c820e8ad60c74d37aa610151ecd4035a0b7478df71f  vendor/lib64/hw/sensors.talkman.so
8f67783c3118b9a1bd527a462c9459877fa03af460ac06caf8a1aa264badaab4  vendor/etc/init/hw/init.talkman.rc
3c0c8f8fafd83e5680aad0830a7b87ac5567983d72c146883a2ee701473e2c8b  system/framework/framework-res.apk
```

## 6. Procedura dla właściciela

1. `cd work/k19-port/D5-jasnosc/deploy; LUMIA=<id z adb devices> ./deploy.sh check`. Wynik „INNY”: nie wgrywać,
   trzeba zbudować na bazie z telefonu (lub wgrać zmiany pełnym ROM-em). Zanotować pokazaną wartość
   `screen_auto_brightness_adj`.
2. `./deploy.sh` (zapisze starą wartość suwaka w `phone-backup/screen_auto_brightness_adj`).
3. Ustawić neutralny suwak: `adb shell settings put system screen_auto_brightness_adj 0`. Bez tego stara
   poprawka (robiona pod dużo ciemniejszą krzywą) może oślepiać w nocy. Potem restart. Jeśli system nie
   wstanie do pulpitu: gdy adb działa, `./rollback.sh` i restart; bez adb przywrócić pliki z `deploy/base/`
   z recovery. `rollback.sh` przywraca też starą wartość suwaka.
4. Kalibracja: `adb shell ls -l /data/system/lumia/als_qpds_t900.bin` (424 B) oraz
   `adb logcat -d -b all | grep 'ALS:'` -> „ALS: factory calibration from DPP”.
5. Włączyć jasność automatyczną, suwaka nie ruszać. W stałym świetle, telefon ekranem do góry, luksomierz
   tuż przy czujniku (góra ekranu), po 10 s zapisać trzy liczby:
   - luksomierz,
   - `adb shell dumpsys display | grep -E 'mAmbientLux=|mScreenAutoBrightness='`,
   - `adb shell cat /sys/class/leds/lcd-backlight/brightness`.
   Punkty: ciemność (czujnik zakryty), ok. 10, 50, 100, 300, 500, 1000, 3000 lx (okno/dwór), słońce.
   Dodatkowo żarówka/halogen (dużo podczerwieni).
6. Ocena: `mAmbientLux` w granicach ok. ±30 % luksomierza; podświetlenie zgodne z kolumną „Windows DCS”
   dla zmierzonych przez telefon luksów (±4 przez histerezę). Stały iloraz luksów w różnym świetle
   oznacza błąd skali (np. drugie skalowanie), zmienny z barwą światła oznacza współczynniki B/C/D.
7. Czasy: zapalić lampę przy ciemnym pokoju (rozjaśnia po ok. 0,5..1,5 s), zgasić (przyciemnia po ok. 8 s).
   Przy stałym świetle przez minutę jasność nie może pływać ani migać (szczególnie w półmroku).
8. Zbliżeniówka: w rozmowie lub z aplikacją testową zakryć i odsłonić czujnik, ekran gaśnie i wraca.

## 7. Ryzyka

- Nieprzetestowane na sprzęcie: przełączanie wzmocnienia na prawdziwym układzie, odczyt pliku przez system_server.
- Ekran będzie dużo jaśniejszy niż dotąd (to zamierzone), większy pobór prądu przy jasnym otoczeniu.
- Montowanie DPP i kopiowanie w `init.talkman.rc` działa tylko dzięki `androidboot.selinux=permissive`:
  polecenia z pliku `.rc` z `/vendor` wykonuje `vendor_init`, a montować wolno tylko `init`
  (`sepolicy/init.te`); `vendor_init` ma jedynie odczyt. W enforcing kalibracja (także kolorów) nie zostanie
  skopiowana bez nowych reguł dla `vendor_init` i HAL użyje wartości domyślnych. SELinux bez zmian.
- Światło o CH1/CH0 powyżej granicy (ten egzemplarz ok. 0,65, domyślne 0,54) nie zmienia odczytu, zostaje
  poprzedni, jak w Windows; po przejściu z jasnego do takiego ciemnego światła ekran może zostać jasny.
- Powyżej 11500 lx tabela korekcji z DPP daje skoki (do 2x) i spadek powyżej 60000 lx jak w Windows;
  jasność i tak jest tam maksymalna.
- Egzemplarz bez pliku w DPP: wartości domyślne sterownika Windows (bez DynRangeExt: pełny CH0 = 1e6 lx).

## 8. Poprawki po recenzji

| Uwaga | Wynik |
|---|---|
| Pełna skala 37888 zamiast 37887, symulator to ukrywał | Potwierdzone, poprawione w kodzie i symulatorze; stary kod: 79 FAIL |
| Odczyt spada przy nasyceniu i dużym IR | Zrobione jak w DLL (historia stosunku, poprzedni odczyt, DynRangeExt); nasycenie i dolna granica NIE 1:1 |
| Suwak przechodzi na nową krzywą | `check` pokazuje, `deploy` zapisuje bez zmiany, procedura ustawia 0, `rollback` przywraca |
| Próg 1 lx przy 0..2 lx | 0,1 lx poniżej 2 lx |
| Błędy zapisu I2C | Ponawianie; wzmocnienie w HAL zmienia się tylko po udanym zapisie CONTROL |
| Plik kalibracji dający stale 0 | Odrzucany |
| Start na 16x | Po każdym włączeniu |
| LiveDisplay 12000 lx | Ryzyko usunięte: `config_enableLiveDisplay=false` (overlay lineage-sdk) |
| Montowanie DPP w enforcing | Opisane w ryzykach |
| Podwójne skalowanie w Windows | Nie znalezione, nie wykluczone (punkt 1.3) |
