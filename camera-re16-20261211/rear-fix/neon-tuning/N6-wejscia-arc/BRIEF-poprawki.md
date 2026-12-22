# N6b — poprawki po przeglądzie kodu N6 (Opus 19.12 19:55)

Wykonawca: Neon (gemini-4-neon-high); przy limicie Gemini przejmuje Sonnet w agy (podpis „Sonnet-agy (N6b)”).
Katalog roboczy: $WORK. Zasady jak w `BRIEF.md` N6 i `../../COMMON.md`
(flock na build, bez adb/telefonu/commitów, bez `kernel/**`, nie cofać F1–F11/N1–N6, kopie do `N6/orig/` już są).
Graf: z $PROJECT `graphify query`/`graphify def` przed grep.
Blokady: w `rear-fix/LOCKS.md` przepisz na „Neon | N6b” (lub Sonnet-agy) pliki, których dotykasz.

Weryfikacja Opusa: N6/run-checks.sh rc=0; F11 i N5 run-checks funkcjonalnie PASS (tylko historyczne SHA).
Przegląd (reviewer): przy `arcwin1to1=0` brak zmiany zachowania — **to musi zostać zachowane**. Do poprawy:

1. [WAŻNE] `talkman_arc_win1to1.h` `arc_sof_ack_match`: odrzucenie wpisu, gdy `raw_ns - ack_us > 2 s`.
   `sensor_ack.c` (~290–300) przepisuje ten sam `ack_us` przy stabilnym AE (AEC pisze tylko przy zmianie),
   więc w spokojnej scenie >2 s SOF-ACK jest zawsze odrzucany → fallback na heurystykę F3/iso-split.
   Usuń kontrolę czasu ściennego albo oprzyj ją o `latched_frame`/generację. Test hosta: stabilne AE, wpis >2 s → `source=sof-ack`.
2. [WAŻNE] `talkman_arc_worker_protocol.h:113–132`: `struct arc_worker_job` urósł o 16 B bez podbicia
   `ARC_WORKER_JOB_VERSION`; worker wymaga `n == sizeof(job)` → nowy daemon + stary worker (także przy prop=0) = każde
   zadanie `job-failed`. Podbij wersję i przyjmuj stary rozmiar (kopiuj krótszą strukturę), albo rozszerzenie tylko przy
   `ARC_WFLAG_WIN1TO1`. Test: stary rozmiar joba akceptowany, prop=0 bajtowo jak przed N6 na gnieździe.
3. [WAŻNE?] `talkman_arc_hal.cpp` ~894 `talkmanArcPublishFrameV2` w `talkmanArcApply`: klucz klatki = `slot.frameIdx`
   (indeks strumienia RAW), a SOF-ACK/F3 są indeksowane klatką VFE z metadanych (komentarz ~826 sam mówi, że indeksy
   strumieni się nie pokrywają). Użyj `frame_idx` metadanych (w `QCamera3PostProc.cpp` ustaw `target.metadataFrame`
   z `src_metadata` także dla win1to1 bez ZSL). Test: przesunięcie indeksów RAW/meta o N → właściwy wpis.
4. [WAŻNE?] `arc_frame_v2_match` + `talkman_arc_hal_lsc.inc:80–87`: kilka datagramów v2 z tym samym `raw_ns` i kamerą
   odrzucanych, jeśli nie są identyczne bajtowo; HWI publikuje v2 per klatka meta, a `talkmanArcApply` drugi raz
   (różne źródło lampy FLASH_STATE vs FLASH_MODE, różny moment odczytu ACK/F3) → cichy fallback. Jedno źródło publikacji
   (nie publikuj z HWI, gdy Apply to zrobi) albo „najnowszy wygrywa”. Test duplikatów.
5. [WAŻNE, łatka pending] `pending/opencamera-arcwin1to1.patch`: włącza `queryWindowsFeaturesAsync` dla przodu "1",
   co ustawia przodowi też `windowsFlashSchedule/FastStill/FastVideo/StillLsc`; maska `& 63` i
   `strictRawMatch = features & (16|64)`, a bit 32→64 daemon już ustawia dla `arcframe=1`/`arcrawlsc=1`
   → strictRawMatch bez arcwin1to1. Daj win1to1 własny, wolny bit (sprawdź wszystkie bity v6 w daemonie) i dla przodu
   stosuj tylko `strictRawMatch`. Dry-run `-F0` po poprawce.

Drobne (zrób, jeśli tanie; inaczej opisz w RAPORT):
- `arc_sof_ack_match`: `et_ns * 600000000` i `ll_ns_num * eff_lines` przepełniają uint64 > ~30,7 s, a walidacja dopuszcza 32 s → `__int128` lub dzielenie najpierw.
- `talkman_arc_worker_mgr.inc`: budżet retry temperatury 1 s vs RAPORT „35 s” — popraw opis; nie trzymaj boostu CPU w trakcie sleep, nie zjadaj `job_deadline`.
- `QCamera3PostProc.cpp`: EXIF Flash dla ZSL z wybranej klatki (nie z bieżącego żądania), przy win1to1=1.
- `pending/kernel-cci-sof-ack.patch`: nic nie czyta `talkman_cci_ack_last` — dodaj eksport (sysfs/odczyt) albo opisz jako niekompletną.
- `arc_update_win_iso_word` (`talkman_icarosd.c` ~637): ISO > 4095 przy bitach AWB — opisz ograniczenie / clamp jawnie z logiem.
- `test_zero_impact_n6.py` sprawdza tylko grep; dodaj test dynamiczny prop=0 (mock daemon/replay: identyczne bajty joba i ramek jak przed N6).
- `codex-stages/F11-n5-poprawki/run-checks.sh` krok 7: `verify_windows.py` wymaga `cd` do `work/` i PYTHONPATH jak w
  `F10-architektura-plan/run-checks.sh` (inaczej FileNotFound/capstone) — popraw sam skrypt (F11 zakończony, tylko ta linia).

Wyjście: build pod flock (jak `N6/build.sh`), nowe `N6/modules.sha256`, `N6/run-checks.sh` rozszerzony o testy 1–5,
regresje (COMMON, F1, F1b, E5, N3, N4, F8, N5, F11 — historyczne SHA to oczekiwany szum), `LUKI.md` jeśli coś pozostaje
NIE 1:1, wiersz N6b + „Testy odłożone” w `KOLEJKA-1do1.md` (uwaga: daemon i worker wgrywać razem).
W `N6/RAPORT.md` sekcja „N6b — poprawki po przeglądzie” i na końcu **„STAN ETAPU N6b: zakończony offline”**.
Blokady na koniec zwolnij.
