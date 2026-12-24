# X4: płynność wideo i stabilizacja (24.12.2026)

**WGRANE 24.12.2026.** Zmienia się jeden plik: `/vendor/lib/hw/camera.msm8992.so`.

## Przycinanie: przyczyna i poprawka
Film tylny 1080p miał 17-18 kl./s. Aparat robi klatkę co 33 ms, ale nasze filtry na procesorze nie nadążały:

| Próba na telefonie | kl./s | luki > 50 ms |
|---|---|---|
| wszystko włączone | 16,7-18 | 25 |
| bez Clarity | 19,0 | 19 |
| bez `yboost` | 28,9 | 5 |
| bez obu | 29,9 | 0 |

Bufor filmu jest w pamięci bez cache, a `yboost` czytał go po jednym bajcie. Spóźnione klatki pomijały filtr, więc tylko część klatek filmu miała poprawione kolory.

| Czas na klatkę 1080p (program testowy na telefonie) | było | jest |
|---|---|---|
| `yboost`, bez cache, duże rdzenie | 200 ms | 2,6 ms |
| `yboost`, bez cache, małe rdzenie | 447 ms | 7,1 ms |
| Clarity, bez cache, duże rdzenie | 28,7 ms | 24,1 ms |
| Clarity, bez cache, małe rdzenie | 108 ms | 31,8 ms |

Zmiany: odczyt po 64 bajty (`talkman_blockread.h`), Clarity czyta z kopii w zwykłej pamięci, a `yboost` liczy się, gdy karta graficzna rysuje. Wynik bajt w bajt taki sam: 264 przypadki `yboost` (w tym wszystkie 65 536 kolorów), ta sama suma obrazu Clarity.

Tabela czasów i zgodność „bajt w bajt” Clarity dotyczą wersji 1. Wgrana jest wersja 3 (bufory PBO, krótszy shader): Clarity ok. 20 i 26 ms, obraz podglądu różni się najwyżej o 1 stopień na 255 (sporadycznie 2). `yboost` bez zmian, bajt w bajt.

**Zmierzone na telefonie, wersja ostateczna:** tył 29,5 i 29,7 kl./s (2 i 1 luka po ok. 70 ms w 5 s), przód 30,0 kl./s bez luk.

## Zgubiona klatka przy starcie nagrywania
Demon aparatu czasem nie oddaje ostatniego bufora podglądu, gdy żądania się kończą. System czeka 5 s i zgłasza „Nie można uruchomić aparatu”. Ten sam błąd jest w logu z 13.12. Przyczyna w demonie jest **nieznana**.

| Próba startów nagrywania | wynik |
|---|---|
| X4 bez zabezpieczenia | 2 błędy na 25 |
| stary sterownik (X3) | 0 na 25 |
| X4, filtry wyłączone | 0 na 30 |
| X4 z pierwszą wersją zabezpieczenia | 0 na 45 (klatka ani razu nie zginęła) |
| sterownik testowy gubiący klatkę celowo, zabezpieczenie włączone | 0 błędów na 49 |
| to samo, zabezpieczenie wyłączone | 2 błędy na 2 |
| X4 wersja ostateczna | 0 na 45 |

Zabezpieczenie w HAL-u (`rescueLostBuffers`, log `RE16_RESCUE`): po 1,5 s bezruchu oddaje bufor jako błędny i wznawia strumienie. Wyłącznik: `re16.rescue=0`. **NIE 1:1 z Windows.** Kod przeszedł trzy rundy recenzji.

## Restart
Restart po wgraniu ostatecznej wersji (24.12, 12:27) nie doszedł do skutku: czarny ekran, brak USB, dopiero przytrzymanie zasilania uruchomiło telefon. PMIC: „Long Power Key hold”, brak pstore i logów. Przyczyna nieznana, wystąpiło raz; wcześniejsze restarty tego dnia były poprawne.

## Stabilizacja: przyczyna
`liboemcamera.so` wypełnia `cam_capability_t` tylko do `0x282c` i nie zna pola „typy stabilizacji” (`0x282d`). HAL widzi zero (`eisCap=0`, tak samo w logach od 12.12), więc tor EIS Clark/Windows nigdy nie wystartował.

Nowy przełącznik `persist.vendor.camera.talkman.re16.eiscap=1` (domyślnie 0, tylko tył, 1080p i 720p) uzupełnia to w HAL-u. Nieuruchamiany. Do sprawdzenia z ruchem telefonu: kierunek osi żyroskopu, brzegi kadru, `WINEISWARP_APPLY` w logu.

Sprostowanie: `WINEIS_WARP status=invalid_timing` pochodzi z modułu podglądowego (`source=shadow`), który niczego nie stabilizuje. To nie była przyczyna.

## Paczka
`LUMIA=<numer z adb devices> bash deploy/deploy.sh check`, potem `deploy.sh`; cofanie `rollback.sh`. Baza: HAL z X3. Test z atrapą adb: OK. Próby: `tests/film.sh`, `starty-filmu.sh`, `zdjecia.sh`, `zgubiona-klatka.sh` (ta ostatnia wymaga sterownika testowego).
