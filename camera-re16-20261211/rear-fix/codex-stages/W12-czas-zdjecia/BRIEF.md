# W12: krótszy czas zdjęcia bez straty jakości (offline)

Decyzja właściciela z 21.12.2026: Codex po W11 realizuje pomysły Opusa na przyspieszenie zdjęcia. Warunek: obraz wynikowy bez zmian (bajtowo identyczny albo ta sama obróbka). Kontynuuje W9 (arcprewarm/arcfeedopt) i W10 (ZSL).

- Wykonawca: Codex, podpis „Codex (W12)”.
- Katalog roboczy: `$WORK`.

## Punkt wyjścia (telefon, Y2-worker1, arcworker=1)
Spust→plik ok. 7,2 s: spust→przygotowanie zdjęcia ok. 2,1 s (logcat 32.033→34.100), czekanie na RAW ok. 1,5 s (→35.571), ARC ok. 3,4 s (Feed ok. 3,2 s), reszta JPEG/EXIF/zapis.
Przeczytaj: `W9-czas-analyzer/RAPORT.md` §7, `W10-zsl-aplikacja/RAPORT.md`, `W11-luki-dalej/RAPORT.md`, `phone/w20-results.txt`, `neon-p3/LUKI.md`. Emulator: `w10m-emulator-20261214/README.md` (ścieżka A Unicorn — oryginalny ARM; ścieżka B SDK QEMU — tylko system).

## Zadanie (każdy punkt za osobnym propem `persist.vendor.camera.talkman.re16.<nazwa>` domyślnie 0, chyba że opisano inaczej)
0. **Pomiar.** Dodaj (za propem `re16.shottime`, log `RE16_SHOT_TIME`) znaczniki każdego odcinka: spust, decyzja AF/AE precapture, żądanie zdjęcia, RAW w HAL, RAW w demonie, start/koniec Feed, koniec odczytów, JPEG, zapis pliku, gotowość spustu. W `PROCEDURA-TESTU.md` dokładna próba A/B na telefonie.
1. **Pomijanie zbędnej sekwencji AF/AE przed zdjęciem** (APK, `lumia_fastshot`/prop): gdy CAF jest PASSIVE_FOCUSED/FOCUSED_LOCKED i AE CONVERGED/LOCKED i bez lampy — bez ponownego skanu i precapture. Sprawdź w kodzie Windows (Camera2 PhotoSequence / AF ARM), jak Windows decyduje; jeśli reguła nie jest 1:1 — oznacz „NIE 1:1 z Windows”.
2. **RAW bez kopiowania**: przekazanie bufora RAW do talkman-icarosd przez fd (gralloc/ION/memfd) zamiast kopii i rozpakowania po drodze; zachowaj obecny format wejścia Analyzera (dowód: ten sam NV12 SHA-256 co w W9).
3. **Strumieniowanie pasów**: rozpoczęcie przetwarzania pierwszych pasów zanim dotrze cały RAW — tylko jeśli kolejność operacji i wynik pozostają identyczne; jeśli wymaga zmian w kolejności wywołań Icaros, opisz i nie wdrażaj.
4. **Odczyt GPU w tle**: rozpoczęcie glReadPixels→PBO pasa n podczas rysowania pasa n+1 (bez glFinish, bez zmiany formatu/liczby odczytów); dowód bajtowy.
5. **Trwały cache programów GLES** (`glProgramBinary`, katalog w danych usługi, unieważnianie po zmianie sterownika/ELF/sumy shaderów); zero linkowania także po restarcie. Polityka SELinux tylko minimalna, dla nowej domeny talkman_arc z W9.
6. **Bufory z góry**: rezerwacja i wstępne dotknięcie stron buforów zadania (RSS 26→128 MB w JOB) przy OPEN/rozgrzaniu, z zachowaniem progów pamięci W2 i zwolnieniem przy CLOSE/presji pamięci.
7. **Bez zbędnego JPEG w HAL**: gdy ARC ma wyprodukować zdjęcie, nie kodować natywnego JPEG, który jest wyrzucany; zabezpieczenie: przy odrzuceniu/błędzie ARC natywny JPEG nadal powstaje (reprocess z zachowanego YUV lub wcześniejsze kodowanie). Sprawdź też, czy używany jest sprzętowy koder msm jpeg; jeśli nie, oceń przejście bez zmiany jakości (te same tablice kwantyzacji) — jeśli wynik nie byłby identyczny, tylko opisz.
8. **Obróbka w tle jak Lumia Camera** (APK): spust gotowy od razu po RAW, miniatura natychmiast, ARC kończy w tle i podmienia plik (MediaStore, atomowa zamiana, poprawny EXIF); kolejka maks. tylu zadań, ile pozwala pamięć (progi W2), zabezpieczenie przy zamknięciu aplikacji/LMK (plik natywny zostaje). Sprawdź, jak robił to Windows (stan „Przetwarzanie…”) i oznacz różnice.
9. **Podbicie zegarów tylko na czas ARC — TYLKO PRZYGOTOWANIE, BEZ WŁĄCZANIA**: min. częstotliwość GPU i A57 = obecne maksimum na czas zadania, przypięcie wątków Icaros do A57, bez zmian limitów termicznych i maksymalnych zegarów. Prop domyślnie 0, nie umieszczać w żadnym skrypcie ustawiającym propy — włączenie wymaga osobnej decyzji właściciela. Opisz ryzyko termiczne.

Każdy punkt: test offline (Unicorn/llvmpipe jak W9, porównanie bajtowe NV12/JPEG gdzie dotyczy), wpis w RAPORT z szacowanym zyskiem, pomiar do zrobienia na telefonie w PROCEDURA-TESTU.md.

## Paczka `deploy/`
Baza = W11 (pod nią W10, W9). Pliki zmieniane też wcześniej buduj na ich wersjach; kontrola SHA bazy i zależności; transfer/rollback testowany lokalnie. APK: nowy versionCode, podpis wyłącznie `sign-apk-re16.py`.

## Ograniczenia
- Graf przed grep: `graphify` z `$PROJECT`, kolejno domyślny, `-src`, `-full`.
- Build tylko pod `flock $WORK/.android-build.lock`; Ninja z grafu.
- Bez adb, telefonu, fastboot, commitów. Bez `kernel/**` (punkt 9 przez istniejące sysfs/devfreq z przestrzeni użytkownika; jeśli wymaga jądra — tylko opis).
- Hasło podpisu czytaj z pliku, nigdy nie wypisuj ani nie loguj.
- Kopie plików współdzielonych do `orig/`; `rear-fix/LOCKS.md`.
- Heurystyki „NIE 1:1 z Windows” → LUKI.md. Materiały Microsoftu i dekompilacje zostają lokalnie.
- Raport po polsku w `RAPORT.md` na bieżąco; na końcu „STAN ETAPU W12: zakończony offline” i wiersz W12 w `camera-re16-20261211/KOLEJKA-1do1.md`.
- Jeśli w tym katalogu pojawi się `UWAGI-RECENZJI.md` (dopisek Opusa), uwzględnij go.
