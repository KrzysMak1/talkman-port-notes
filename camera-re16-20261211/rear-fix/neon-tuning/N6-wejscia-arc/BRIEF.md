# N6 — wejścia ARC (Icaros) 1:1 z Windows (luki 8, 25, 30; F8 B2/B4; E1 arcstill) — WDROŻENIE OFFLINE

Katalog roboczy: $WORK. Katalog etapu: camera-re16-20261211/rear-fix/neon-tuning/N6-wejscia-arc/ (RAPORT.md, orig/, tests/, logs/, pending/, modules.sha256, run-checks.sh).

## Decyzja właściciela (19.12.2026)
„Doprowadzić wejścia ARC do 1:1 z Windows.” Cel: każde wejście, które Windows podaje do Icaros.dll przy zdjęciu (obie kamery), ma u nas tę samą wartość, z tego samego źródła i z tej samej klatki co w Windows – albo udowodnione, że inaczej się nie da (wtedy „NIE 1:1 z Windows” + LUKI.md z dokładnym powodem).

## Przeczytaj najpierw
- rear-fix/neon-p3/LUKI.md: wiersze 8, 25, 30 (tabela główna), sekcje E1-arc-still, F3, F8 (B2, B4), F7 (E2), N5.
- codex-stages/F8-arc-wejscia/{RAPORT.md,PLAN.md,replay/,tests/} – obecny stan B2/B4 i replay A/FA; codex-stages/F1b-front-turkus, F3-dng-pomiar, E1/E5/E8; neon-tuning/N4-pomoc-F10/DOWODY.md, N5-worker-zsl/RAPORT.md (worker i ZSL przekazują te same wejścia – zachowaj zgodność obu ścieżek: zimnej i workera, oraz ZSL z historycznymi metadanymi).
- rear-fix/neon-tuning/dcc-decoded/arc-icaros-both.json, windows-registry-camera.json.
- Zasady: codex-stages/COMMON.md (emulator Windows ścieżki A Unicorn / B QEMU, build, regresje, „Praca równoległa”), rear-fix/LOCKS.md, KOLEJKA-1do1.md.
- Graf: z $PROJECT `graphify query "..."` przed grep (`--graph graphify-out-src/graph.json` dla HAL/cameraserver).

## Zadanie
1. Inwentarz: pełna lista wejść Icaros w Windows (LumiaDeviceMFT → Icaros: RAW i jego format/BLC, mapa LSC 17×13 i LSCA 33×25, wynik i historia AWB, ocena oświetlenia/CCT/lux, gain analogowy/cyfrowy i ISO, czas ekspozycji, flaga i parametry lampy, temperatura sensora, NVM/kalibracja, tuning DCC, EXIF/makernote, complexity, tryb (Analyzer/HDR/FnF/LLF), orientacja, crop/zoom). Dla każdego: adres źródła w Windows (qccamcore/qccamisp/LumiaDeviceMFT/Icaros), z której klatki pochodzi, nasza obecna wartość i źródło, różnica. Tabela w RAPORT.md.
2. Usuń każdą różnicę, którą da się usunąć, za propem `persist.vendor.camera.talkman.re16.arcwin1to1` (domyślnie 0; może grupować istniejące arcrawlsc/arcframe3a/arcstill – opisz relację, nie psuj istniejących propów). W szczególności:
   - B2: historia AWB/LSC i dodatkowe oceny oświetlenia jak w qccamcore (0x4977b8, 0x4d5420 i ich stan/histereza), zamiast pojedynczej klatki.
   - B4: zamiast ISO/50 prawdziwe przeliczenie gain→ISO jak Windows (adresy), ET/AG/DG z klatki fizycznie zatrzaśniętej (dopasowanie SOF/ACK bez heurystyki „4 stabilne PIX”, jeśli Windows robi to inaczej – odtwórz).
   - Luka 25 / E1: decyzja i parametry lampy, EXIF/makernote do ARC jak w Windows; usuń potrzebę `arcstill=1` w APK, jeśli Windows nie wymaga odpowiednika (jeśli trzeba zmian w aplikacji – łatka w N6/pending/ dla lumia-camera-app, bez budowania APK).
   - Spójność obu kamer (tył IMX230, przód OV5693/Ducati) i obu ścieżek (zimny analyzer, stały worker N5, ZSL N5).
3. Dowód 1:1: dla scen A i FA (replay F8) porównaj wejścia bajt w bajt z tym, co Windows wyliczyłby z tych samych danych (Unicorn ścieżka A na oryginalnym kodzie ARM); wynik obrazu (NV12/JPEG) z prop=0 bez zmian, z prop=1 – opisz różnicę.
4. Zmiany jądra → tylko łatka w N6/pending/ (kernel/** nie edytuj).

## Równoległość i bezpieczeństwo
- Etap startuje PO zakończeniu N5b (te same pliki: talkman_arc_hal.*, talkman_icarosd.c, QCamera3HWI.*). Sprawdź LOCKS.md; Codex ma tylko F10-architektura-plan/** (nie edytuj).
- Blokuj swoje pliki w LOCKS.md (Neon lub Sonnet-agy, N6), kopie do N6/orig/, build tylko `flock $WORK/.android-build.lock …`. Nie cofaj F1–F9, N1–N5b.
- Bez adb/telefonu, flashowania, commitów, instalacji APK. Materiałów Microsoft i dekompilatów .c nie wysyłaj na zewnątrz.

## Przekazanie pracy (WAŻNE)
Przy limicie modelu pracę przejmie inny model. RAPORT.md aktualizuj po KAŻDYM kroku: co zrobione, zmienione pliki, build, sekcja „NASTĘPNY KROK”, aktualne blokady.

## Wyjście
Build (flock), testy hosta + Unicorn, N6/run-checks.sh (w tym test: przy prop=0 zero zmian zachowania), regresje COMMON + F1…F9 + F1b + E5 + E8 + N1–N5. RAPORT.md po polsku: tabela wejść (Windows adres | nasze źródło przed | po | 1:1?), moduły + sha256 (16 zn.), oczekiwane logi, testy telefonu → „Testy odłożone” w KOLEJKA-1do1.md, wiersz N6 w harmonogramie, LUKI.md zaktualizowane (wiersze 8/25/30 i F8), na końcu linia „STAN ETAPU N6: zakończony offline”. Zwolnij blokady.

> UWAGA (Opus 17:15): krok 0 (a–i) wykonuje Codex w etapie F11 (codex-stages/F11-n5-poprawki/) PRZED Twoim startem. Przeczytaj F11/RAPORT.md, zweryfikuj, nie powtarzaj; zacznij od kroku 1 N6. Blokady oddane Ci przez Codexa jako „Neon | N6”.

## Krok 0 (przed N6) — resztki z ponownego przeglądu N5b (19.12 16:50)
Zrób najpierw, w tych samych plikach (zablokuj je w LOCKS.md), z testem w N5-worker-zsl/run-checks.sh lub N6/run-checks.sh; opisz w N6/RAPORT.md sekcja „Krok 0”:
a) [możliwe-ważne] `wmgr_init_signals()` (talkman_icarosd.c ~588) działa na każdej nie-stockowej ścieżce, także przy arcworker=0 z innym re16.*: SIGTERM ustawia tylko flagę, a przy arcworker=0 poll ma timeout -1 → wyścig między sprawdzeniem g_daemon_stop a poll() (init czeka na stop/restart). Poprawka: inicjalizuj obsługę sygnałów tylko gdy arcworker=1 (przywróć dotychczasowe zachowanie przy 0), a przy 1 – zapis do self-pipe w handlerze SIGTERM (lub ppoll z maską). Test: przy arcworker=0 identyczna obsługa sygnałów jak przed N5.
b) [drobne] HAL nie wysyła heartbeatu: kamera otwarta >3 min bez zdjęcia traci rozgrzanego workera (lease). Dodaj lekki heartbeat z HAL (np. co 60 s przy otwartej kamerze i arcworker=1) albo odśwież lease klatkami podglądu; przy arcworker=0 zero ruchu.
c) [drobne] Log `RE16_ZSL_SKIP reason=low-memory` także gdy meminfo nieczytelne → osobny reason=meminfo-unreadable.
d) Do „Testy odłożone” (KOLEJKA): po pierwszym starcie z nowym sepolicy sprawdzić AVC dla nowych typów sysfs_cpu_scaling_min_freq / sysfs_kgsl_min_pwrlevel (relabel działa przy każdym boot, nie tylko arcworker=1).

## Krok 0 cd. — błędy N5b odtworzone testem przez Codexa (F10, 19.12 17:03)
Szczegóły i testy: rear-fix/codex-stages/F10-architektura-plan/PROJEKT.md sekcja „Uwagi do N5” oraz zsl_replay.py / selection.cpp / verify_windows.py / logs/checks.log (tylko czytaj; uruchamiaj kopie w N6/tests/). Napraw w kodzie N5b (Twoje blokady N6 obejmują te pliki) i dodaj testy regresji:
e) [PILNE] Powiązanie żądania z JPEG: trySelectZslLocked (talkman_arc_hal.cpp ~514–546) bierze najnowszy wpis kamery zamiast wpisu danego żądania; encodeData nie przekazuje klucza żądania. Test Codexa: rejestracja 41 (lampa) i 42 (bez lampy) → zamiana. Wiąż po frame_number/kluczu żądania.
f) [PILNE] Nadpisanie historii: żądanie nie rezerwuje klatki; 8 klatek @30 fps ≈ 233 ms, przy lag 200 ms margines ~33 ms; selektor porównuje moduł różnicy i wybrał klatkę 300 ms PO spuście. Rezerwuj/przypinaj wybraną klatkę przy rejestracji żądania; odrzucaj klatki po spuście, jeśli Windows tak robi (sprawdź znak w 0x0040cb70/0x0046aa44).
g) [PILNE] Spójność obrazu i metadanych: RAW 100 sparowany z metadanymi 101 (ts-direct). Wymagaj dokładnego frame_idx; fallback po czasie tylko z udowodnionym błędem < pół okresu klatki, inaczej SKIP.
h) [1:1] Selektor różni się od Windows ARM: dla [0,0,100] i [0,0,0] (100 ns) N5b daje indeks 0, ARM 1 (Windows: minimum od pierwszego wpisu, kontrola liczności 0x0040cbc8–ca, test zera PO aktualizacji w pętli 0x0040cc02–0e; N5b kończy przed pętlą). Popraw na dokładny port i rozszerz test Unicorn o te wektory (wcześniejsze 120/120 ich nie obejmowały).
i) Ryzyka z PROJEKT.md do rozważenia (napraw, jeśli tanie; inaczej opisz): AUTO_FLASH bez SINGLE i FIRED z klatki historycznej, ANDROID_CONTROL_ENABLE_ZSL=false, crop bieżący vs historyczny, wspólny termin worker (10+30+30 s > 40 s callService HAL), boost cofany ciągle po przekroczeniu 48 °C.
