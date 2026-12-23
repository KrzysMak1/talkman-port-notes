# L2: wyzwalanie błysku przez sensor jak Windows (offline)

Decyzja właściciela 21.12.2026: po L1 Codex odtwarza wyzwalanie błysku przez tor sensora.

- Wykonawca: Codex, podpis „Codex (L2)”. Katalog roboczy: `$WORK`.

## Punkt wyjścia
- Telefon 21.12: `hill_win_fire` (zapis 02–08 z 08=e7) — 11 impulsów, rc=0, zero światła. Latarka (08=06) poziomy 1–7 świeci. Logi `camera-re16-20261211/phone/lampa-20261221/`.
- L1 (`L1-lampa-blysk/RAPORT.md`): Windows wyzwala błysk z toru sensora — `qccamrearsensor_primarySMIApp8992.sys` 0x406124 → 0x40af80 `SMIApp_UpdateFlashConfigAndTriggerCciHw`, log flashOnTimeUs 0x40b064, `ConfigCciHwForFlash` 0x40b078 → 0x40b114, czasy 0x409d34/0x409d7a/0x40ab26; `qccamflash8992.sys` 0x409904 (zasilanie sesji), 0x408474 (wybór czasu), zapisy 06/07/08 ok. 0x409d26/0x409d4e.
- Przeczytaj: L1 RAPORT/PLAN/PROCEDURA, E6/E7 RAPORT i PROCEDURA, `neon-p3/LUKI.md` (29 E7, F6/F9), emulator `w10m-emulator-20261214/README.md` (ścieżka A Unicorn).

## Zadanie
1. Odtwórz dokładnie (dekompilacja + Unicorn) sekwencję Windows: co sensor IMX230 i CCI robią przy błysku (rejestry sensora strobe/flash, CCI hw trigger, ewentualna linia GPIO/strobe), kolejność względem zapisów do Hill (02–08), czasy (flashOnTimeUs, ekspozycja + odczyt), preflash i main, AUTO. Ustal, czy Hill reaguje na sprzętowy sygnał (pin STROBE/TX) zamiast na samo 08=e7 i jakie pole w 05 (0x19/0xd9/0x99) wybiera wyzwalanie sprzętowe vs programowe.
2. Sprawdź w DTS/jądrze talkmana, czy ten sygnał (GPIO strobe sensora → Hill, CCI hw trigger) jest dostępny i skonfigurowany; jeśli brakuje — dodaj w sterowniku sensora/CCI/lampy minimalną obsługę 1:1 z Windows.
3. Wbuduj to w istniejące ścieżki: test stołowy (nowy wyzwalacz, np. `hill_win_fire_sensor` wymagający otwartej sesji sensora) oraz HAL (CFG_FLASH_HIGH + `flashsof`), z zachowaniem wszystkich zabezpieczeń L1/E7 (cap, bez ACK max 600 mA, 08=03 po impulsie, blokada po błędzie 09, cooldown, require_nvm). Nowe zachowanie za propem domyślnie 0.
4. Testy hosta: sekwencje rejestrów sensora/CCI/Hill vs ARM dla kilku wierszy tabeli i czasów 8/20/40/80 ms, preflash, błędy (brak sesji sensora, timeout, błąd OFF).
5. Paczka: boot.img (baza L1, nie mieszać z vendor) + vendor (baza L1/W12). PROCEDURA-TESTU.md: najpierw tryb latarki jako kontrola, potem pojedynczy błysk 50 mA z aparatu (obserwacja właściciela), drabina jak E7 5a–5e. Wszystko, co niepewne, opisać jako hipotezę z pomiarem.

## Ograniczenia
- Graf przed grep (`graphify` z `$PROJECT`: domyślny, `-src`, `-full`).
- Build pod `flock $WORK/.android-build.lock`; jądro jak W7/L1 (GCC 4.9, bez zmian .config poza koniecznymi, opisanymi).
- Bez adb, telefonu, fastboot, commitów. kernel/** tylko sterowniki sensora/CCI/lampy. Bez zmiany limitów (>600 mA tylko decyzja właściciela), `hill_nvm_force` bez zmian.
- Kopie do `orig/`; `rear-fix/LOCKS.md`. „NIE 1:1 z Windows” → LUKI.md. Materiały Microsoftu, NVM, tabela B i dekompilacje lokalnie.
- Raport po polsku w `RAPORT.md`; na końcu „STAN ETAPU L2: zakończony offline” i wiersz L2 w `camera-re16-20261211/KOLEJKA-1do1.md`.
