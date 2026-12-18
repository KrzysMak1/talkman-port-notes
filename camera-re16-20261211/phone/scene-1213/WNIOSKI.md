# Testy w scenie właściciela, 13.12.2026 (ADB przez Wi‑Fi, bez kabla)

Scena: tył – kalendarz na zielonej ścianie (biały papier, czerwień, drobny druk), światło dzienne z okna. Przód – w górę na okno (pod światło). Pakiet na telefonie: 1213a (frontstart=1, rearstart=0). Bateria 90% -> 66%.

## Wykonane próby
| Seria | Pliki | Wynik |
|---|---|---|
| Tył A/B 13 zdjęć (base ×3, toneidx, aecawb, bpc44, vibrance+srgb, la40, ltm, ltm+ltmhw, gammaev, lsclux, awb) | R00–R12 (*.jpg, *.png podgląd, *.logcat.txt), analyze.sh | wszystkie zapisane, 0 crashy, 14–17 s migawka->plik (w tym timer 2 s) |
| Przód frontorient 0/1 | F00, F01 (+ .after.png) | 1 = podgląd i JPEG prosto; 0 = do góry nogami |
| Wideo tył 1080p | V01.mp4 | 29,8 kl./s, 1 przerwa 67 ms, nagranie 7 s z 10 s (start ~3 s) |
| Zoom 2,03× zdjęcie | Z03 (+ preview) | zapis 13 s, kadr zgodny z podglądem (różnica tylko z przycięcia 9:16 ekranu) |

## Błędy i niedociągnięcia (od najważniejszych)
1. **Zdjęcie (ARC) dużo ciemniejsze niż podgląd i mocno winietowane.** Średnia jasność JPEG 86 vs podgląd 154; ściana przy prawym brzegu: rogi 49–60% środka w JPEG, w podglądzie 97–108%. Tor ARC z RAW nie ma pełnej korekcji winietowania (LSC) i/lub ma ciemniejszą krzywą tonalną. Plik: winiety-zdjecie-vs-podglad.png. Do zbadania: czy ARC dostaje mapę LSC/gain z Windows (LUKA 25), porównanie z JPEG z Windows tej samej sceny.
2. **Propy obrazu (re16.vibrance/srgb/la40/ltm/ltmhw/gammaev/bpc44/toneidx/aecawb/lsclux/awb) nie zmieniają zdjęcia** – JPEG-i różnią się w granicach szumu (biel, ostrość, szum ±2%). Działają tylko na tor ISP = podgląd i wideo. Wniosek: ocena tych poprawek musi iść na podglądzie/wideo; zgodność zdjęć z Windows zależy od toru ARC (Icaros), nie od ISP.
3. **Na podglądzie vibrance+srgb daje obraz jaśniejszy i MNIEJ nasycony** (sat 113 vs 115, niebo i zieleń bledsze) – odwrotnie niż zamierzone podbicie nasycenia; srgb działa w trybie „plain-safe” (brak gain_cap_q8 w AWB). Do poprawki przed włączeniem. Plik: preview-props.png. Pozostałe propy: różnice niewidoczne w tej scenie (mało kontrastowa – LTM/LA40 trzeba sprawdzić w scenie C).
4. **Grzanie i bateria przy otwartym aparacie:** sam podgląd = aplikacja ~130% CPU (wątek „LumiaLiving” ~68% + koder wideo) + mm-qcamera-daemon ~73%; telefon doszedł do 49,5 °C, bateria ~1%/min. Living Images nagrywa bez przerwy. Do rozważenia: wyłączanie Living Images domyślnie / po bezczynności, sprzętowa ścieżka jak w Windows.
5. **Biel lekko niebieska na zdjęciu:** papier B/G = 1,07, R/G = 1,00 (stabilnie we wszystkich 13 zdjęciach). AWB/CCM ARC chłodniejsze o ~7%.
6. **Ekspozycja zdjęcia ARC zawsze 33,25 ms** (EXIF 586/17623 = 1/30 s w każdej scenie, w nocy też; zmienia się tylko ISO). Do sprawdzenia, czy to zamierzone (Windows Rich Capture) – w jasnym świetle grozi poruszeniem, w nocy niedoświetleniem.
7. **Czas zdjęcia:** 14–17 s od migawki do pliku (timer 2 s w ustawieniach aplikacji + precapture lampy + ARC). LUKA 26.
8. **Start nagrywania wideo ~3 s** (z 10 s nagrania plik ma 7 s).
9. **Tryb wideo + zoom: podgląd nieostry, AF nie rusza** – POTWIERDZONE (V02): po zoomie 4× podgląd przed nagraniem pozostaje rozmyty (5 s), w logu `ORIGINAL_AF_BEGIN_REFUSED mode=continuous reason=viewport`. Po starcie nagrania pierwsze ~2,5 s filmu nieostre (ostrość 2,0–2,2 -> 3,5 od 3 s). Sam zoom 4× w wideo działa (obraz powiększony, po doostrzeniu czytelny).
10. Przód: frontorient=1 poprawny w tej scenie (podgląd i JPEG). Lustrzaność nieustalona (brak napisu w kadrze przodu).

## Co działa dobrze
Ostrość tyłu (drobny druk czytelny), powtarzalność zdjęć (±1–2%), zoom w zdjęciu, wideo 30 kl./s, brak crashy i timeoutów w ~20 sesjach, camif=8, ADB Wi‑Fi przetrwało restart.

## Uwagi do procedury
- Ustawienie aplikacji: timer 2 s (preference_timer=2) – wydłuża każdy test i zdjęcie.
- Aplikacja pamięta tryb (wideo/zdjęcie) – testy muszą ustawiać tryb jawnie; ekran gaśnie po 30 s (budzić + przesunięcie blokady).

## Zmiana po testach (13.12, 10:35) – Living Images wyłączone (prośba właściciela)
- W ustawieniach aplikacji dopisano `lumia_0_living_images=off` i `lumia_1_living_images=off` (shared_prefs, kopia: /data/local/tmp/lumiacamera_prefs.bak). Można też przełączyć z powrotem w ustawieniach aparatu („Living Images”).
- Podgląd tyłu po zmianie: aplikacja ~27% CPU (wcześniej ~130%), wątku LumiaLiving brak; mm-qcamera-daemon ~25–67% (bez zmian, to ISP/3A).
