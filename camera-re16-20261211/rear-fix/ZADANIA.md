# Tylny aparat: błędy z testów 12.12 + pozostałe P0

Kopia plików przed zmianami: `rear-fix/tree-before/` (windows_af, sensor_ack, windows_aec, HAL3).
Drzewo: `work/android-19/device/msft/talkman/camera/`. Logi z telefonu: `phone/*.logcat.txt`, raport `phone/RAPORT-TESTOW.md`.

| ID | Błąd | Dowód (logi w phone/) | Wykonawca |
|---|---|---|---|
| B1 | CAF stawia „ostro” na fałszywym szczycie ~903 (pudełko ~1100) w ~50% startów; krok ±18 w płaskim FV | R1..R5-caf, Q2-ltm vs J1-caf/C5/C6 | Sonnet (agent) — guard `cafsweep=1` za propem, niezweryfikowany na telefonie |
| B2a | Po zdjęciu CAF startuje, gdy sensor jest jeszcze w trybie pełnej rozdzielczości (slot 0) → `RESTORE_NATIVE reason=configuration-or-statistics-timeout`, soczewka zostaje na 901 | J1-caf 12:23:49–12:23:57 | Sonnet — poprawione (`afreadout`, domyślnie on) |
| B2b | Tap po zdjęciu: `ORIGINAL_AF_CONTROL type=9 value=2` → `NATIVE_AF_REQUEST`, Windows AF nie startuje, natywny AF rozostrza | J2-post 12:25:32 (porównaj T4-tap-roi: type=10) | Sonnet — logowanie odrzuceń + `afroifallback` (off) |
| B3 | Po przejściu wideo → zdjęcia CAF nie startuje, podgląd rozmyty | m.png (sesja po V2) | Sonnet — watchdog `afrestorewait` (on) |
| B4 | ~~Czarne wideo po przełączeniu~~ — NIE BŁĄD: nagranie szło z PRZEDNIEGO (tył→przód o 12:35:04, migawka 12:35:09), przód patrzył w ciemność (WIN_TONE_SHADOW mean=1 przy AEC max). Brak testu przód→tył z nagraniem na tylnym | F1-front | zamknięte (agent Sonnet) |
| B5 | Tył: migawka → zapis JPEG 11–12 s (przód 5 s) | J1-caf, J3, Q0 (RE16SHUTTER press/saved) | Codex — oczekiwanie HAL na RAW 1,5 s usunięte za `halarcrawguard=1`; ~4 s to jednoklatkowy ARC Analyzer (algorytm) |
| B6 | Wideo: pierwsza ~1 s rozmyta | V1-video | wynika z B1/B3 |
| P0-1 | PDAF nigdy nie steruje: centerPhase −512, confident=0 | S6/S7, V0–V5 | Neon (przerwany 14:30) → Sonnet kończy |
| P0-2 | Klej AEC↔Run3A zawsze włączony, brak przełącznika | windows_aec | Codex — prop `run3aglue=0` przywraca stare zachowanie |
| P0-3 | Sporne RE: `0x449cdc` (szum vs BLC), 5. argument `0x48fef8` | decomp/ | Codex: 0x449cdc = model szumu CMCD (BLC liczy 0x44a4fc); 5. arg 0x48fef8 = wskaźnik konfiguracji trybu (still dla 2/4). Bez zmian w kodzie |
| P0-4 | AE twarzy tylnego aparatu `0x49aca0` | decomp/ | Codex — 0x49aca0 to krzywa tonalna; ROI twarzy przez 0x48deb4; `winrearface=1` |
| P0-5 | Legacy PDAF zakłada y0=224 | windows_af/af_pdaf.h | Neon (przerwany) → Sonnet kończy |
| P0-6 | `pdaforient=2` wyłącza logowanie siatki PD | windows_af | Neon (przerwany) → Sonnet kończy |

Zasady dla wszystkich: bez telefonu (adb), bez flashowania, bez commitów; nowe zachowanie za propem, chyba że to oczywista poprawka błędu; testy offline + build `m` modułów; raport: werdykt, zmienione pliki, wynik testów/builda, ryzyka.
