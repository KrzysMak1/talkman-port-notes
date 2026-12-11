# Oddzielna propozycja Hill dla RM-1104

## Dowody z lokalnego Windows

| Odczyt | `qccamflash8992.sys` |
|---|---|
| Odczyt identyfikatora | VA `0x40631C–0x406324`, plik `0x571C–0x5724`: odczyt rejestru `0x00` spod adresu 8-bitowego `0x60`. `0x40633A–0x406340` próbuje adresu alternatywnego `0x50` po braku ID. |
| Binder Hill | VA `0x4063B0–0x4063D8`, plik `0x57B0–0x57D8`: ID `0x16` wybiera tabelę funkcji Hill. Jej inicjalizator pod `0x4098E0`, plik `0x8CE0`, zapisuje adres `0x60`. |
| Wartości inicjalizacji rejestrów | VA `0x409A78–0x409AC4`, plik `0x8E78–0x8EC4`: kolejno `02=C0 03=C0 04=C0 05=19 06=00 07=00 08=06`. Wywołanie `0x405AAC` kolejkuje parę, `0x405B34` zatwierdza grupę. |
| Program błysku | VA `0x409C8C–0x409CCA`, plik `0x908C–0x90CA`: trzy wyliczone bajty do `02/03/04`, `05=19/D9/99` zależnie od trybu. VA `0x409D18–0x409D82`, plik `0x9118–0x9182`: wyliczone parametry do `06/07`, warunkowy `08=E7` lub `08=07`, zatwierdzenie pod adresem układu. |

[Odczyt kodu](evidence/hill-registers.txt), [adresy napisów](evidence/hill-xrefs.txt) i [wiązanie funkcji](evidence/hill-disassembly.txt). Wartości Windows wymagają walidacji przed wykorzystaniem w tabeli LOW/HIGH Androida. Odczyty `E0/19/06` w czasie świecenia, `03` po zgaszeniu, CCI master 0, GPIO 12 i poziomy 2/7 pochodzą z lokalnej dokumentacji pomiarów społeczności na 950. Wyniki na tym egzemplarzu są do zebrania.

## Plan integracji dla osobnego obrazu

1. **DT i kernel.** Przygotować osobny wariant boot z jednym urządzeniem platformowym `qcom,camera-flash` podpiętym przez `qcom,led-flash-src` tylko do tylnego IMX230. W `msm_flash.c` użyć istniejącego CCI przy `qcom,cci-master=0` i grupy `MSM_CAMERA_SUBDEV_FLASH=16`. Przypisać GPIO 12 wyłącznie temu wariantowi. Po włączeniu zasilania odczytać ID i logować `TALKMAN_HILL_ID master=0 addr=0x60 reg=0 id=0x16` przed pierwszym zapisem. Konwersja adresu na SID to `0x60 >> 1`. Przy błędzie odczytu lub innym ID odmówić LOW/HIGH i zwolnić zasilanie. Obsłużyć też ścieżkę latarki HAL, która może wysłać INIT/LOW bez tabel z biblioteki.
2. **Vendor.** Zaimplementować `libflash_hill.so` od podstaw w ABI faktycznie wywoływanym przez binarny `libmmcamera2_sensor_modules.so` z portu Clark. Potwierdzić rozmiary i offsety struktury oraz podpis eksportu `flash_driver_open_lib()` na lokalnych `libflash_sky81296.so` i demonie. W dopasowanym wariancie DT wybierać `flash_name=hill` wyłącznie dla tyłu przy `persist.camera.talkman.hillflash=1` (domyślnie 0). Bramka użytkowa wymaga uzgodnionego backendu w jądrze przed otwarciem sesji. Zmiana property w działającym procesie nie może przełączać sterownika. Do weryfikacji elektrycznej najpierw użyć odczytu ID i przetestowanego niskiego poziomu, potem osobno przedbłysku i głównego błysku.
3. **Zgaszenie i budżet cieplny.** Twardy watchdog HIGH w jądrze, OFF/RELEASE, zgaszenie przy błędzie CCI, zamknięciu, suspend i anulowaniu. Przed HAL HIGH zweryfikować prąd, czas, temperaturę i mapowanie rejestrów na wszystkich używanych kanałach. Czas 1500 ms jest watchdogiem z obcego portu. Lokalne DFC i replay dają skalę w µs i inne czasy logiczne. Wyznaczyć limit z pomiaru tej płytki, oddzielnie od limitu awaryjnego. Zarejestrować wyniki `INIT/LOW/HIGH/OFF`, czas startu i zgaszenia, błędy I2C, odmowy temperaturowe oraz `available` i `modes` tuż po starcie.
4. **Kontrola przyczyny.** Powtórzyć A/B z README z tą samą wersją aplikacji, z fallbackiem i zmianą meteringu ustawionymi na 0. Porównać dopasowane pary HAL START, przedbłysk optyczny, AE=5 i trzy poprawne rezultaty, zgłoszenie still, błysk optyczny, FIRED i JPEG. Zmierzyć po osobnym teście wyłączenie po abort i stop podglądu. Do rollbacku użyć kompletnej zgodnej pary boot/vendor z toru GPIO.

Ryzyko dotyczy współwłasności GPIO, błędnego formatu tabel Clark, programowania złego urządzenia, zbyt długiego HIGH, obciążenia cieplnego i balansu bieli. Bieżące logi v21 pokazują zarejestrowany subdev i programowy ciąg AIS po timeoutcie. Zależność od Hill w samym braku potwierdzenia AE pozostaje do sprawdzenia. Wariant Hill pozostaje projektem do walidacji.
