# W2 — błąd z testów telefonu po W1: brak `MemAvailable` w jądrze 3.10 blokuje worker ARC i ZSL

Wykonawca: Neon (gemini-4-neon-high); przy limicie przejmuje Sonnet w agy (podpis „Sonnet-agy (W2)”).
Katalog roboczy: $WORK. Zasady: `../../COMMON.md`, `rear-fix/LOCKS.md` (zablokuj pliki), build tylko pod
`flock $WORK/.android-build.lock`, **bez adb/telefonu** (wgrywa Opus), bez commitów, nie cofać F1–F11/N1–N6b/W1.
Graf: z $PROJECT `graphify def/callers` przed grep.

## Dowód z telefonu (19.12 21:03–21:12, W1 wgrane, logi w `camera-re16-20261211/phone/X8a-*`, `X8b-zsl1*`, `X9*`)
- `re16.arcworker=1`: każde zdjęcie `RE16_ARC_WORKER_SKIP camera=0 reason=meminfo-unreadable avail_kb=0 limit_kb=358400 errno=22`
  i `RE16_ARC_WORKER_FALLBACK seq=4 reason=meminfo-unreadable errno=22` → zimna ścieżka, `worker_ms≈5200–5400` przy każdym z 5 zdjęć (brak przyspieszenia).
  Heartbeat działa (3× w 200 s), boost wraca (384000/384000/5, arcboost=0), zdjęcia OK.
- `/proc/meminfo` jądra **3.10.108 nie ma pola `MemAvailable:`** (dodane w 3.14). Pierwsze linie: MemTotal, MemFree, Buffers, Cached,
  SwapCached, Active, Inactive, Active(anon), Inactive(anon), Active(file), Inactive(file), … (SReclaimable dalej). `min_free_kbytes=6597`.
  Parser `arc_parse_memavailable_kb()` (`windows_arc/talkman_arc_worker_protocol.h:254`) → 0 → `EINVAL` w `talkman_arc_worker_mgr.inc:58`.
  To samo w HAL: `zslMemAvailableOk()` (`QCamera2/HAL3/talkman_arc_hal.cpp:103`) — ZSL też będzie zawsze odrzucany.
- `re16.zsl=1` z APK (ścieżka ARC): **zero** logów `RE16_ZSL_*` — ZSL nie był w ogóle wywołany (osobny punkt 2).
- `re16.arcwin1to1=1`: `RE16_ARC_WIN1TO1_HAL_FRAME … source=sof-ack … sent=1` działa; `RE16_ARC_WIN1TO1_WORKER` brak (bo worker odpada przez meminfo).

## Do zrobienia
1. **Fallback MemAvailable dla jądra < 3.14** w obu miejscach (wspólna funkcja, jeśli się da): gdy brak `MemAvailable:`, oszacuj jak jądro 3.14
   `si_mem_available()`: `MemFree − reserve + pagecache − min(pagecache/2, low) + SReclaimable − min(SReclaimable/2, low)`, gdzie
   pagecache = `Active(file)+Inactive(file)`, `low` = suma `low` z `/proc/zoneinfo` (albo, jeśli czytanie zoneinfo jest problemem
   SELinux/kosztowne, `min_free_kbytes*5/4` — udokumentuj wybór), reserve ≈ `min_free_kbytes`. Log jednorazowo `source=estimated-3.10`.
   Fail-closed zostaje, gdy plik naprawdę nieczytelny. Testy hosta z prawdziwym tekstem meminfo z telefonu (powyżej + pełny plik
   pobierz z logów lub odtwórz) → wynik w rozsądnym zakresie (np. MemFree 372500 + file 574776 → ~ 600–900 MB) i ≥ 350 MiB przepuszcza.
   Sprawdź, czy sepolicy pozwala `camera`/`hal_camera` czytać `/proc/zoneinfo` (jeśli używasz); jeśli nie — wariant min_free_kbytes.
2. **Dlaczego ZSL się nie wywołał z APK (zsl=1):** ustal ze źródeł HAL3/APK, którą ścieżką idzie zdjęcie APK z ARC (RAW16+YUV?) i czy
   ZSL N5 w ogóle dotyczy tej ścieżki (projekt N5: JPEG z HAL3/ARC na HAL?). Napisz w RAPORT dokładną procedurę wywołania ZSL na telefonie
   (np. APK z `windowsarc=0` / tryb HAL JPEG, aparat systemowy, `am start` intent) i oczekiwane logi. Jeśli to błąd (ZSL powinien działać
   z APK, a nie działa) — popraw i test.
3. Build pod flock (`camera.msm8992`, `talkman-icarosd`, `talkman-icaros-worker` jeśli zmieniony), `W2/modules.sha256`,
   `N5`/`N6`/`F11` run-checks bez regresji funkcjonalnych, `W2/run-checks.sh`.
4. **Mini-paczka `W2/deploy/`** wg wzoru `W1-paczka-wdrozenia/deploy/deploy.sh`: tylko zmienione pliki vendor, `SKIP_BOOT`/bez APK,
   kopia z telefonu, weryfikacja SHA, restart usług aparatu zamiast rebootu (lub reboot — uzasadnij), `rollback.sh`, test na sucho z atrapą adb.
   Telefon: `LUMIA=<PHONE-IP>:5555` (adb po Wi-Fi) — skrypt musi działać z adresem IP jako serial.

Wyjście: `W2/RAPORT.md` po polsku, wiersz W2 w `KOLEJKA-1do1.md`, blokady zwolnione, na końcu **„STAN ETAPU W2: zakończony offline”**.

## Uwaga Opusa 21:28 (nie przerywaj pracy, uwzględnij w RAPORT)
Na telefonie są teraz NA STAŁE: arcwin1to1=1 (z arcframe3a=0, arcrawlsc=0), nativemodes=1, bpc44=2, yboost, la40frame, wbcap, abfoff,
colorconv, demosaic, chromaoff, ltmwin, cppdyn, tnrwin = 1. Po W2 właściciel chce włączyć też arcworker=1 i zsl — procedura ZSL i testy
w RAPORT mają zakładać ten zestaw propów. Obserwacja: przy arcframe3a=1 + arcwin1to1=1 HAL publikuje v1 `source=iso` zamiast v2 sof-ack —
opisz w RAPORT, czy to zamierzone (pierwszeństwo), i jeśli nie — popraw (arcwin1to1 powinien wygrywać).
