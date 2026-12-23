# W13: diagnostyka do domknięcia luk + błąd spustu w trakcie CAF (offline)

Decyzja właściciela 21.12.2026: kolejny etap w stronę domykania aparatu. W11 wykazał, że ok. 35 grup luk wymaga danych z telefonu. W13 przygotowuje narzędzia, żeby JEDNA sesja testowa na telefonie dała komplet danych, a następny etap domknął luki offline.

- Wykonawca: Codex, podpis „Codex (W13)”. Katalog roboczy: `$WORK`.

## Przeczytaj
- `W11-luki-dalej/PLAN.md` (tabela luk i „brakujące dane”), `W11/PROCEDURA-TESTU.md`, `W9/PROCEDURA-TESTU.md`, `W12/deploy/PROCEDURA-TESTU.md`, `neon-p3/LUKI.md`.
- `UWAGI-TESTY-20261221.md` (ten katalog nadrzędny) — błąd spustu podczas skanu CAF.
- Emulator `w10m-emulator-20261214/README.md`.

## Zadanie
1. **Błąd spustu w trakcie CAF** (priorytet): naciśnięcie spustu przy ORIGINAL_AF_STATE 2→3 daje rozmyte zdjęcie albo brak zdjęcia (afTrigger=2, AF dochodzi do state=4, aplikacja nie wysyła żądania still). Odtwórz na kontrolerze z atrapami (logi `phone/w21-scena0.logcat.txt`, `phone/w21-clar1-0.logcat.txt`), ustal z kodu Windows (Camera2/PhotoSequence, AF ARM, LumiaDeviceMFT), co Windows robi przy spuście w trakcie skanu (czeka? anuluje? limit czasu?) i napraw 1:1 (APK/HAL), z uwzględnieniem W12 `fastshot`. Domyślnie włączone tylko, jeśli to czysta poprawka błędu (zawieszenie) — inaczej prop.
2. **Pakiet diagnostyczny** (`re16.diagpack`, domyślnie 0, tylko zbieranie danych, bez zmiany obrazu): dla każdej grupy luk z W11 PLAN, którą da się zmierzyć, dodaj zrzut brakujących danych: Embedded Data/PIX/fired, statystyki BG/BE na klatkę z SOF, ROI twarzy po PP, aktywne banki DMI/LTM/gamma, efektywny AG×ET×DG w ISP, pakiety CPP (ASF/WNR/TNR), zatrzask CCI shift i czas czujnika, gyro + znacznik klatki + OIS, oś zdarzeń zdjęcia (z W12 shottime). Format binarny/tekstowy z wersją, limit rozmiaru, zapis do `/data/vendor/camera/diag/`, rotacja. Zero kosztu przy 0.
3. **Skrypt sesji** `phone/w13-sesja.sh` (host, adb): kolejne sceny (dobre światło statycznie, ruch ręki, półmrok, ciemność, zmiana światła, zoom 2×/4×, przód, wideo 1080p w marszu, lampa jeśli L1/L2 gotowe) z jasnymi komunikatami dla właściciela, włączenie diagpack, zebranie plików, przywrócenie propów. Wzór: istniejące `phone/shoot.sh`, `run-test.sh`, `w20-*.sh`.
4. **Analizatory offline** (`tests/analiza/`): dla każdej grupy skrypt, który z zebranych danych + Unicorn (oryginalny ARM) rozstrzyga lukę albo podaje, czego jeszcze brakuje. Przetestuj na danych syntetycznych i istniejących logach.
5. **Paczka** `deploy/` na bazie W12 (pod nim W11–W9) i L1/L2 jeśli dotyka tych samych plików; transfer/rollback testowane lokalnie.

## Ograniczenia
- Graf przed grep (`graphify` z `$PROJECT`: domyślny, `-src`, `-full`).
- Build pod `flock $WORK/.android-build.lock`; Ninja z grafu. APK: nowy versionCode, podpis wyłącznie `sign-apk-re16.py`, hasło z pliku, nigdy nie wypisywać.
- Bez adb, telefonu, fastboot, commitów. Bez `kernel/**` poza minimalnym, opisanym logowaniem (osobny boot.img na bazie L2).
- Dane z telefonu mogą zawierać dane osobowe (twarze) — trzymać lokalnie, nie publikować.
- Kopie do `orig/`; `rear-fix/LOCKS.md`. „NIE 1:1 z Windows” → LUKI.md. Materiały Microsoftu i dekompilacje lokalnie.
- Raport po polsku w `RAPORT.md`; na końcu „STAN ETAPU W13: zakończony offline” i wiersz W13 w `camera-re16-20261211/KOLEJKA-1do1.md`.
