# Przegląd otwartych PR-ów dla 19.1 (24.12.2026)

Część aparatu i aplikacja 9671 wgrane na telefon 24.12.2026; zdjęcia i filmy z obu aparatów działają. Nowe przełączniki domyślnie wyłączone nie były próbowane.

| PR | Ocena | Co zrobione |
|---|---|---|
| device 35 (filtry, dotyk, Rich Capture, twarz, błysk) | dobry; opis o zdjęciach nocnych LLF jest nieprawdziwy: przy domyślnych ustawieniach usługa uruchamia wersję bez LLF | scalony; antybanding włączony domyślnie, według kraju |
| device 42 (suma pliku CPP) | konieczny razem z 35, bez niego ekstrakcja odrzuca plik | wdrożony |
| device 37, 39, 45 (twarz w AF, reset AWB, SIGPIPE) | dobre | wdrożone |
| device 48, 52, 54, 56 (same notatki) | właściwe poprawki były w prywatnym repo; przeczytane linia po linii | poprawki wdrożone, notatki pominięte |
| device 49 (kontrola APK) | dobry; sprawdzony na prawdziwym APK 9670 | wdrożony; zna tylko przejście 9668 -> 9670 |
| device 27 (kroki, żyroskop, wibracje, zasilanie) | prawie wszystko mamy w nowszych wersjach | scalony bez zmian w drzewie; pominięta opcja jądra -O2 |
| aplikacja 2 (ostrość przed zdjęciem, twarz, Rich Capture) | dobry | scalony, 2 drobne poprawki, wersja 9671 |
| aplikacja 3 (notatka) | z prywatnej łatki wzięte 2 z 3 zmian; usunięcie twarzy z podglądu odrzucone, bo mogłoby wyłączyć funkcję | zamknięty |
| prywatne 1, 2 | dobre | scalone |

PR-y jądra 65-77 dotyczą wersji 24 i nie były ruszane.

Uwagi na później: `touchae` przy dotyku poza kadrem zostawia stary obszar; `arcface`, `richon`, `cover`, `fnfstats` wymagają restartu usługi zdjęć; `arcface` i `fnfstats` wymagają przebudowy rendererów.
Paczki: `X2-migotanie/deploy` (twarz + migotanie), `k19-port/D17-aparat-app` (aplikacja 9671), `X3-pr-reszta/deploy` (pozostałe 23 pliki); wszystkie wgrane.
