# N5 — stały worker ARC i ZSL jak w Windows (pkt 24 i 25 kolejki: E9b–E9d / A2 oraz A1) — WDROŻENIE OFFLINE

Katalog roboczy: $WORK. Katalog etapu: camera-re16-20261211/rear-fix/neon-tuning/N5-worker-zsl/ (RAPORT.md, orig/, tests/, logs/, pending/, modules.sha256, run-checks.sh).

## Decyzja właściciela (19.12.2026)
Właściciel zlecił zrobienie stałego workera ARC i ZSL w celu zgodności z Windows. To już nie jest tylko projekt – implementujesz, offline, za propami domyślnie 0.

## Przeczytaj najpierw
- Dowody Windows: rear-fix/neon-tuning/N4-pomoc-F10/DOWODY.md (Icaros InitShaders=1 → 30 shaderów, HasPipe cache, MaxHistoryFrames=8, PhotoTriggerTime 100 ns, nShutterLagCompMS, ZslFindNearestFrame qccamisp:0x0040cb70, liczby buforów PhotoSequence/VPS).
- Projekt Codexa: codex-stages/F10-architektura-plan/ (BRIEF.md; PROJEKT.md/RAPORT.md, jeśli już są – Codex pisze tam dokument projektowy równolegle; ten katalog jest ZABLOKOWANY przez Codexa, tylko czytaj). Twoje stare notatki: F10-architektura-plan/agy-neon.json.
- Zasady: codex-stages/COMMON.md (build, regresje, emulator Windows ścieżki A/B, sekcja „Praca równoległa”), rear-fix/LOCKS.md, KOLEJKA-1do1.md (pkt 24, 25, E9a, L4, „Testy odłożone”), raporty F3 (RE16_ARC_TIME, arcdiag), E4 (camcpu/prędkość), E8 (hwjpeg), F8 (wejścia ARC), N1–N3.
- Graf: z $PROJECT `graphify query "..."` przed grep (graf 2 `--graph graphify-out-src/graph.json` dla HAL/cameraserver).

## Zadanie
A. Stały worker ARC (pkt 24, E9b–E9d/A2) – prop `persist.vendor.camera.talkman.re16.arcworker` (domyślnie 0):
   - talkman-icarosd (lub osobny proces) trzyma zainicjalizowany Icaros z InitShaders=1 (rozgrzane 30 shaderów, cache HasPipe) przez cały czas otwartej kamery, jak Windows; kolejne zdjęcia bez zimnego startu.
   - Podbicie taktowania CPU/GPU tylko na czas przetwarzania zdjęcia (jak Windows, jeśli DOWODY to pokazują; inaczej „NIE 1:1 z Windows”), z powrotem do normy; uwzględnij istniejące re16.camcpu.
   - Zwolnienie zasobów przy zamknięciu kamery / niskiej pamięci; limit pamięci i zachowanie termiczne opisz liczbowo.
B. ZSL (pkt 25, A1) – prop `persist.vendor.camera.talkman.re16.zsl` (domyślnie 0):
   - Bufor historii klatek w HAL3 (QCamera3HWI/kanały) wielkości jak Windows (MaxHistoryFrames=8; format/rozdzielczość wg DOWODÓW), znaczniki czasu SOF.
   - Wybór klatki jak ZslFindNearestFrame: target = czas_naciśnięcia − nShutterLagCompMS; czas naciśnięcia z żądania capture (np. ANDROID_SENSOR_TIMESTAMP / znacznik żądania / vendor tag) – udokumentuj, skąd go bierzesz.
   - Ścieżka zdjęcia: klatka z historii → istniejący tor ARC/Icaros i JPEG (E8/F8) bez zmiany wyniku obrazu dla tej samej klatki RAW (porównanie pikseli NV12/JPEG z ścieżką bez ZSL).
   - Lampa, AE-lock, tryby ręczne, DNG, przód: kiedy ZSL jest wyłączany (jak Windows – udowodnij lub oznacz).
   - Zmiany jądra (jeśli konieczne) → tylko łatka w N5/pending/, kernel/** NIE edytuj.
C. Każde odstępstwo od Windows: „NIE 1:1 z Windows” w RAPORT.md + wiersz w rear-fix/neon-p3/LUKI.md.

## Równoległość i bezpieczeństwo
- Codex robi F10 (dokument projektowy, katalog F10-architektura-plan/** zablokowany). Nie edytuj jego plików. Twoje pliki android-19/** blokuj w LOCKS.md (wykonawca: Neon lub Sonnet-agy, etap N5) przed edycją; plik zablokowany przez kogoś innego → łatka w N5/pending/.
- Kopie oryginałów do N5/orig/ przed edycją. Nie cofaj zmian F1–F9, N1–N4.
- Build wyłącznie: `flock $WORK/.android-build.lock <polecenie>`.
- Bez adb/telefonu, flashowania, commitów, instalacji. Materiałów Microsoft i dekompilatów .c nie wysyłaj na zewnątrz.

## Przekazanie pracy (WAŻNE)
Przy limicie modelu pracę przejmie inny model od miejsca przerwania. Dlatego RAPORT.md aktualizuj po KAŻDYM kroku: co zrobione, które pliki zmienione (ścieżki), co zbudowane, co dalej (sekcja „NASTĘPNY KROK”), aktualne blokady.

## Wyjście
Build zmienionych modułów, testy hosta + emulacja (prototyp: zimny vs rozgrzany Icaros na tych samych danych RAW, czasy; ZSL: wybór klatki dla lag 0/50/100/200 ms, porównanie obrazu), N5/run-checks.sh, regresje (COMMON + F1…F9 + F1b + E5 + E8 + N1–N3). RAPORT.md po polsku: per punkt dowód (adresy Windows), poprawka, prop, 1:1 czy nie, moduły + sha256 (16 zn.), oczekiwane logi, wpływ na pamięć/temperaturę/czas; testy telefonu → „Testy odłożone” w KOLEJKA-1do1.md; wiersz N5 w harmonogramie; „STAN ETAPU: zakończony offline” na końcu. Zwolnij blokady.
