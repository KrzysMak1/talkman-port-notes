# W8 — eliminowanie luk w zgodności z Windows 10 Mobile (offline, bez telefonu)

Decyzja właściciela z 20.12.2026: po W7 Codex skupia się na usuwaniu luk w zgodności z Windows.
Wykonawca: Codex (podpis „Codex (W8)”). Katalog roboczy: `$WORK`.

## Źródła
- Mapa luk: `camera-re16-20261211/rear-fix/neon-p3/LUKI.md`. Liczą się wiersze „częściowo”, „brak” i „heurystyka, NIE 1:1”.
- Opisy granic offline w raportach W6 (`W6-reszta-luk/RAPORT.md`, rozdziały 9–13), W4 i W5.
- Wpisy „NIE 1:1 z Windows” w raportach etapów (`grep -rl "NIE 1:1" codex-stages/*/RAPORT.md`).
- Windows bez telefonu: `w10m-emulator-20261214/README.md`.
  - Ścieżka A (Unicorn) uruchamia oryginalny kod ARM z MainOS: run-camera.sh, scripts/arm-call.sh, scripts/mainos-extract.sh.
  - Ścieżka B to SDK W10M w QEMU (system i UI, bez sterowników aparatu).
  - Ghidra/ReVa do dekompilacji `qccamcore`, `qccamavs8992.sys`, Icaros, Arc*.

## Zadanie
1. Zacznij od `PLAN.md`. Wypisz luki i ułóż je według wpływu na obraz widoczny dla użytkownika:
   - ostrość i AF (zoom, ciemno),
   - ekspozycja i migotanie,
   - kolor i AWB,
   - szum, TNR, CPP,
   - czas zdjęcia,
   - reszta.

   Przy każdej luce podaj, czy da się ją domknąć offline (dekompilacja i emulacja dają dokładną logikę), czy wymaga telefonu.
2. Każdą lukę domykalną offline zamień z heurystyki na odtworzenie 1:1:
   - zdekompiluj funkcję Windows,
   - przenieś logikę i stałe,
   - zrób test porównawczy przez Unicorn (te same wejścia, te same wyjścia bitowo albo w udokumentowanej tolerancji).

   Nowe zachowanie dawaj za nowym propem `re16.*` (domyślnie 0), chyba że to oczywista naprawa błędu.
3. **Czas zdjęcia:** pomiar 19.12 daje medianę 10,4 s, z czego ARC Analyzer to 5,3 s.
   - Ustal z kodu Windows (Arc*, Icaros, potok qccamcore), jak Windows liczy Analyzer i z jaką rozdzielczością, wątkami i kolejnością.
   - Ustal, co port robi inaczej, i zaproponuj lub zrób zmiany 1:1, które skracają czas.
   - Nie podnoś limitów termicznych.
4. Po każdej domkniętej luce:
   - zaktualizuj wiersz w LUKI.md (stan, dowód, adresy funkcji),
   - jeśli coś zostaje heurystyką, oznacz to „NIE 1:1 z Windows” i wymień funkcje do dalszej dekompilacji.
5. Paczka `deploy/` według wzoru W6 i W7: base-SHA, kopie, trap, `|| true` przy stop, rollback, `PROCEDURA-TESTU.md` dla Opusa z testem 0→1→0 każdego nowego propa. Kolejność wdrożenia: po W7.

## Ograniczenia
- Graf przed grep. Komendy `graphify` uruchamiaj z `$PROJECT` (najpierw graf domyślny, potem `graphify-out-src`, potem `graphify-out-full`).
- Build tylko pod `flock $WORK/.android-build.lock`. Soong w piaskownicy pada, więc używaj Ninja z grafu.
- Bez adb, telefonu, fastboot i commitów.
- Zmiany w `kernel/**` dopuszczalne tylko, gdy luka tego wymaga. Opisz je osobno w RAPORT. Boot w osobnym pliku paczki.
- APK podpisuj tylko przez `sign-apk.py` / `sign-apk-re16.py`. Hasło czytaj z `signing/password` i nigdy go nie wypisuj.
- Kopie zmienianych plików współdzielonych zapisz w `orig/`. Sprawdź `camera-re16-20261211/rear-fix/LOCKS.md`.
- Materiały Microsoftu, zrzut NVM i pliki dekompilacji `.c` zostają lokalnie i nie trafiają do publicznych repozytoriów.
- Raport po polsku w `RAPORT.md`. Etap jest długi: pracuj partiami i na bieżąco zapisuj postęp w RAPORT/PLAN, żeby wznowienie po limicie nie zaczynało od zera.
- Gdy wszystkie luki domykalne offline są zrobione, a reszta ma uzasadnienie „wymaga telefonu”, dopisz na końcu RAPORT „STAN ETAPU W8: zakończony offline” i wiersz W8 w `camera-re16-20261211/KOLEJKA-1do1.md`.
