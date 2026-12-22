# L1 • Codex (L1) • 21.12.2026
- [x] Grafy, E6–E7, logi, obraz Windows, dekompilacja i Unicorn. Rozdzielić kod poziomu od fizycznego prądu.
- [x] Porównać port, testy wierszy i progów, zmiana tylko przy dowodzie i zachowaniu zabezpieczeń.
- [x] Ocenić cykl życia LED, test i trwała poprawka praw.
- [x] Zweryfikować bazę W7/W12, zbudować pod flock z grafu, osobno boot i vendor, test transportu i regresje.
- [x] Procedura, luki, kolejka, zwolnienie blokad i wynik offline.

## Kolejność po analizie
- [x] Trzy grafy i pierwszy przebieg ARM, sprawdzenie W1–W12, kopie źródeł i plików out.
- [x] tests/l1.c plus atrapy E7, porównanie błędu 09 i nieudanego OFF przed/po. W hill_win.c odczytać 09 i odmówić po błędzie, logować prime, zachować jawne 08=03. W hill.c doprecyzować komentarz. Dla próby 1:1 użyć istniejącego flashprime=0, bez domyślnej zmiany rozruchu.
- [x] W talkman-hill-setup.sh ponowić prawa. Włączyć vendor/ueventd.rc do paczki, test powtarzanych wywołań. Osobne katalogi deploy/boot i deploy/vendor.

## 18:29 • Kontrola końcowa
- [x] Pierwszy pełny przebieg run-checks.sh, w tym 690 wektorów baterii i trzy regresje COMMON. Manifesty boot i vendor, W7/W12, testy rollbacku.
- [x] Dołożyć szóstkę dla wiersza 63 odpowiadającego trójce ARM przy (0,0), test przejściowej awarii OFF i timera 99 przy 80 ms. Powtórzyć po aktualizacji LUKI.
