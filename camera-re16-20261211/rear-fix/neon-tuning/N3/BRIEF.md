# N3 (Neon) — JPEG q95 jak Windows: zbudować i podpisać APK aparatu (pozycja 7 Twojego rankingu)

Katalog roboczy: $WORK. Katalog etapu: camera-re16-20261211/rear-fix/neon-tuning/N3/ (RAPORT.md, logs/, tests/, run-checks.sh).

## Przeczytaj najpierw
- rear-fix/neon-tuning/N1/RAPORT.md (Zadanie 9) i łatka N1/pending/opencamera-jpeg-q95.patch (90→95 w 3 plikach).
- Zasady: rear-fix/codex-stages/COMMON.md i rear-fix/LOCKS.md; KOLEJKA-1do1.md (wiersz E8 i aplikacja 9662).
- Jak zbudowano obecną aplikację 9662-e8: lumia-camera-app/build-re16-e8/, lumia-camera-app/sign-apk-re16.py, sign-apk.py, gradle-*-assemble.log, rear-fix/codex-stages/E8-hw-jpeg/RAPORT.md. Ustal dokładne źródło (drzewo opencamera + łatki E1/E4/E8…) – nowa wersja ma być 9662-e8 + wyłącznie q95.
- Graf: z $PROJECT `graphify query "..."` przed grep.

## Zadanie
1. Zablokuj w LOCKS.md lumia-camera-app/** (Neon, N3).
2. Zastosuj łatkę q95 na tym samym źródle co 9662-e8 (lub kopii w lumia-camera-app/build-re16-n3/), podbij versionCode/nazwę (np. 9663-n3), zbuduj tym samym gradle/SDK co E8.
3. Podpisz WYŁĄCZNIE skryptem lumia-camera-app/sign-apk.py (lub sign-apk-re16.py, jeśli tak podpisano 9662) obecnym kluczem signing/lumia-camera.jks. Hasło czytaj z pliku signing/password przez skrypt – nigdy go nie wypisuj, nie loguj, nie wpisuj ręcznie. Nie zmieniaj klucza/certyfikatu.
4. Wynik: lumia-camera-app/Aparat-Lumia-9663-n3.apk (+ .idsig). NIE nadpisuj istniejących APK ani prebuiltu AparatLumia.apk w drzewie urządzenia (podmiana prebuilta/wgranie na telefon = decyzja właściciela).
5. Testy offline: apksigner verify (ten sam certyfikat SHA-256 co 9662-e8), aapt/dump versionCode, diff dex/zasobów vs 9662-e8 pokazujący tylko zmianę 90→95 (i wersji), testy jednostkowe aplikacji (run_unit_tests.py / test-*.log jak w poprzednich buildach), N3/run-checks.sh (sha256 APK, certyfikat, domyślna jakość = 95 w zasobach), regresje E8 + COMMON + N1.
6. Oznaczenie: 1:1 z Windows (DQT IJG q95) – opisz w RAPORT.md; jeśli coś nie 1:1 → „NIE 1:1 z Windows” + LUKI.md.

## Równoległość
Codex ma blokadę na F10-architektura-plan/** (wróci po 16:43). Nie dotykaj jego plików ani android-19/**. Build Androida (jeśli w ogóle potrzebny) tylko przez `flock $WORK/.android-build.lock …`.

## Wyjście
RAPORT.md po polsku dopisywany po każdym kroku, sha256 APK, testy telefonu (instalacja, zdjęcie tył+przód, DQT = q95, l1_err=0) → „Testy odłożone” w KOLEJKA-1do1.md, nowy wiersz N3 w harmonogramie, „STAN ETAPU”. Zwolnij blokady.
Bez adb/telefonu, instalacji, flashowania, commitów; nie wysyłaj materiałów Microsoft ani klucza/hasła na zewnątrz.
