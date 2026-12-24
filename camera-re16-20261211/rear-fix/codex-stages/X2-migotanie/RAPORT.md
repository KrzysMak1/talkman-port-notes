# X2: twarz + ochrona przed migotaniem lamp + poprawki z PR-ów (24.12.2026)

**WGRANE 24.12.2026** (zgoda: „Wgraj wszystko”). Wynik na telefonie na końcu pliku.

## Migotanie (A5)
- Silnik Windows zaokrągla czas naświetlania do siatki 10 ms (50 Hz) albo 8,33 ms (60 Hz) w zakresie 1-4 półokresów. Port nigdy tego nie włączał, a własna granica ISO wyłączała to w każdej klatce.
- Teraz włączone domyślnie (`re16.antiband`: puste = według kraju, `50`, `60`, `0` = wyłączone). Kraj z sieci, potem z karty SIM; 50 krajów z 60 Hz z tablicy 0x5de930, reszta 50 Hz, jak w 0x53a5a0.
- NIE 1:1 z Windows: bez kodu kraju Windows bierze własne ustawienie, port przyjmuje 50 Hz.
- Niepotwierdzone: czy Windows w trybie auto naprawdę nie podaje granicy ISO. Czyta ją z właściwości wtyczki (0x53b8f4), a te są puste, gdy użytkownik nic nie ustawił.
- Emulator, oryginalny kod: przód 14,2 / 30,7 ms -> 10 / 40 ms, tył 24,7 -> 30 ms, iloczyn naświetlenia w granicach 2 %, limit wzmocnienia zachowany, 0 błędów dla obu aparatów.

## Paczka `deploy/`
Trzy pliki (talkman-stock-awbd, talkman-stock-afd, libtalkman_windows_af.so) na bazę z telefonu. `LUMIA=<SERIAL> bash deploy.sh check`, potem `deploy.sh`; cofanie `rollback.sh`. Zawiera X1-twarz.
Reszta zmian z PR-ów (icarosd, HAL, EIS/CPP, gamma, LSC, AWB) jest w osobnej paczce `../X3-pr-reszta/deploy` (23 pliki), też wgranej.

## Testy
Regresja z `antiband=0`: odpowiedzi bajt w bajt jak wersja z telefonu; twarz 4/4, AF 35/35, regresja 12/12. `lock_priority` przepisany: dotyk idzie teraz protokołem 3, stary test pisał wprost do pamięci. `test_deploy.sh` z atrapą adb: OK (poprawione sortowanie w teście).

## Na telefonie (24.12)
- Po restarcie wszystkie usługi aparatu działają, zdjęcia i filmy z obu aparatów zapisane, zero awarii.
- Przód: `RE16_ANTIBAND profile=1 mode=1` (50 Hz, bez karty SIM), ekspozycja z oryginalnego silnika. `antiband=0` wyłącza, puste przywraca.
- W ciemnym pokoju czas wyszedł 66 ms, czyli ponad zakres 10-40 ms, w którym Windows zaokrągla. Efektu pod lampą nie sprawdzono.
- Tył: w logu ekspozycja Qualcomma (`route=native reason=5`), więc ochrona się nie włączyła (luka A3).
- Twarz: niesprawdzona na prawdziwej twarzy.
