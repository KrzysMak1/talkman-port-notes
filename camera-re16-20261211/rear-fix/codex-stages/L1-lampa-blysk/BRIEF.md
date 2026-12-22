# L1: lampa Hill — błysk nie świeci + uprawnienia latarki (offline)

Wynik testów na telefonie 21.12.2026 (właściciel obserwował; logi `camera-re16-20261211/phone/lampa-20261221/`):
- Latarka (tryb 08=06, 05=19) poziomy 1–7: wszystkie świecą, każdy jaśniejszy; rejestry 02–04 = level<<5 (0x20…0xe0). T baterii 31,0→31,2 °C.
- Błysk z profilu Windows (E7 krok 4, `hill_win_fire`, 05=d9, 08=e7, 07=03, 06=00): 10 impulsów 50 mA i 1 impuls 100 mA, rc=0, 08 wraca do 03, fired=11 — **zero światła**. Zapis: 02=01 / 02=02 (c z tabeli B po `hw_cap_counts`, `HW_MA_PER_COUNT=50`), 03=04=00.
- Komentarz `kernel/.../sensor/flash/hill.c:63-66`: w 02–04 tylko bity [7:5] to poziom, dolne 5 bitów „read back but do nothing” (pomiar hraj9258 w trybie 0x19). Hipoteza: `hw_build_flash` (`hill_win_core.h:442`) wpisuje liczniki w nieaktywne bity, a skala 50 mA/licznik to założenie portu.
- Osobno: po zmianach propów lampy `/sys/class/leds/flash-torch/brightness` miał root:root 0644 zamiast system:camera 0660 (ueventd.talkman.rc:19) → HAL `QCameraTorch::hasTorch()` = false, kafelek latarki „Camera 0 has no flashlight”. Ręczny chown/chmod naprawił (do restartu).

## Zadanie
1. Ustal z kodu Windows (qccamflash / sterownik Hill w obrazie Windows, LumiaDeviceMFT, tabela B 200 wierszy i NVM; dekompilacja + Unicorn ścieżka A, `w10m-emulator-20261214/README.md`) dokładnie: jak Windows zamienia wiersz tabeli B / prąd w mA na bajty rejestrów 02–04 w trybie błysku (0xd9/0x99, 08=0xe7), czy bity [7:5] czy pełny bajt, skala mA na jednostkę, rola 05 (0x19/0xd9/0x99), 06 (droop) i 07 (timer) — z adresami. Porównaj z `hill_win_core.h` / `hill_win.c` portu.
2. Popraw jądro tak, by błysk był 1:1 z Windows (przy zachowaniu wszystkich zabezpieczeń: cap łączny, bez ACK max 600 mA, watchdog 08=03 po impulsie, cooldown, require_nvm). Testy hosta (tests jak E7) z oczekiwanymi bajtami dla kilku wierszy tabeli i capów 50/100/150/250/400/600 mA. Jeśli Windows nie daje jednoznacznej odpowiedzi — opisz hipotezy i najbezpieczniejszy pomiar (np. tryb 0x19 z poziomem [7:5] na 8 ms), bez wdrażania zgadywania jako domyślne.
3. Uprawnienia latarki: znajdź, czemu węzeł traci właściciela (rejestracja LED class przy hillapply/stage? ueventd nie dopasowuje ścieżki?) i napraw trwale (ueventd/rc lub `talkman-hill-setup.sh` po każdej zmianie: chown system:camera, chmod 0660, restorecon), plus test.
4. Paczka: boot.img (jądro) osobno od plików vendor; baza = aktualny boot z W7 (`~/Lumia950/kopie/W7-phone-backup-20261220`, sumy w W7 deploy) i najnowszy vendor po W12. Skrypty deploy/rollback wzorem W7 (boot) i W11 (vendor), test transportu lokalnie. PROCEDURA-TESTU.md: krok 4 powtórka (50 mA, obserwacja), potem drabina 5a–5e jak E7.

## Ograniczenia
- Graf przed grep (`graphify` z `$PROJECT`: domyślny, `-src`, `-full`).
- Build tylko pod `flock $WORK/.android-build.lock`; Ninja z grafu.
- Bez adb, telefonu, fastboot, commitów. Bez zmiany limitów (>600 mA tylko decyzja właściciela), `hill_nvm_force` bez zmian.
- Kopie plików współdzielonych do `orig/`; `rear-fix/LOCKS.md`.
- Heurystyki „NIE 1:1 z Windows” → LUKI.md. Materiały Microsoftu, NVM, tabela B właściciela i dekompilacje zostają lokalnie.
- Raport po polsku w `RAPORT.md` na bieżąco; na końcu „STAN ETAPU L1: zakończony offline” i wiersz L1 w `camera-re16-20261211/KOLEJKA-1do1.md`.
