# W6 — usunięcie pozostałych znalezionych problemów i różnic z Windows (po W2–W5)

Decyzja właściciela 20.12: „pozbyć się także naszych wszystkich innych znalezionych problemów”.
Wykonawcy: Codex (gpt-6.3-astra, high) jako główny; Neon (gemini-4-neon-high), a przy jego limicie Sonnet w agy, pomaga — każdy bierze
**inne pozycje** (podział w `W6/PLAN.md`, blokady w `rear-fix/LOCKS.md`). Opus nie przejmuje pracy.
Katalog roboczy: $WORK. Zasady: `../../COMMON.md`, build tylko pod
`flock $WORK/.android-build.lock` (Soong w piaskownicy pada → Ninja z grafu jak F11), bez adb/telefonu
(testuje i wgrywa Opus), bez commitów, bez `kernel/**` (zmiany jądra tylko jako łatki w `W6/pending/`), nie cofać F1–F11/N1–N6b/W1–W5.
Materiały Microsoft/dekompilacje lokalnie. Heurystyki „NIE 1:1 z Windows” + wiersz w LUKI.md. Graf przed grep.

## Źródła listy problemów
1. `rear-fix/neon-p3/LUKI.md` — wszystkie wiersze i sekcje oznaczone „NIE 1:1” (ok. 66) oraz otwarte luki z tabeli głównej.
2. `KOLEJKA-1do1.md` — „Testy odłożone” i uwagi z przeglądów (np. N6b nity: ZSL EXIF flash przy braku metadanych, temp-snapshot przed connect,
   APK `& 127` maska; W1: `sensor_ack.c` nie czyta `talkman_cci_ack_last`; N2: brak dynamicznego przełączania 1×↔2× crop; zoom HAL3 poza ARC; …).
3. Wyniki testów telefonu 19.12: `phone/w1-results.txt`, `phone/AFZOOM-*`, `phone/AEDARK-*`, `phone/tnrwin-artefakty-20261219.png`
   (o ile nie zamknięte w W2–W5), oraz kombinacja `arcframe3a=1` + `arcwin1to1=1` → v1 `source=iso` zamiast v2.

## Kolejność (decyzja właściciela 20.12 09:35)
**Najpierw wszystkie błędy znalezione w dotychczasowych testach na telefonie, które jeszcze zostały** (źródło 3, uwagi z przeglądów W1–W5,
„Testy odłożone” z błędami, zagadka sRGB `RE16_SRGB_IOCTL off=000`, konflikty propów, AVC aplikacji przy enforcing, `AEC invalid crop info`,
wolny zapis zdjęcia ~10 s, `qcamerasvr` tylko na A53), **dopiero potem luki z LUKI.md** („NIE 1:1”, „BRAK”).

## Krok 1 — `W6/PLAN.md` (Codex, najpierw)
Tabela: problem · źródło · wpływ na zdjęcie · koszt · czy da się offline · plik(i) · wykonawca (Codex/Neon) · kolejność.
Odrzuć pozycje niemożliwe bez sprzętu/telefonu (oznacz „wymaga telefonu” i dopisz do „Testy odłożone”) oraz takie, które są świadomą
decyzją właściciela. Podziel tak, żeby Codex i Neon nie dotykali tych samych plików. Pozycje w kolejności wpływ/koszt.

## Krok 2 — realizacja partiami
Każda partia: kopie do `W6/orig/`, poprawka za propem `re16.*` (dom. 0) jeśli zmienia zachowanie, test hosta/emulacja Windows, build,
aktualizacja `W6/modules.sha256`, `W6/run-checks.sh` (+ regresje N5/N6/W1–W5), wpis do `W6/RAPORT.md` (sekcja na partię) i LUKI.md.
Po każdej partii mini-paczka `W6/deploy/` jak W1 (bez boot/APK, chyba że partia ich wymaga — wtedy osobno opisz), `LUMIA=<PHONE-IP>:5555`.

Wyjście: `W6/RAPORT.md` po polsku, wiersz W6 w `KOLEJKA-1do1.md`, blokady zwolnione,
na końcu **„STAN ETAPU W6: zakończony offline”** (gdy wszystkie pozycje z PLAN.md zrobione albo uzasadnione jako niemożliwe offline).

## Dopisane przez Opusa 20.12 09:30 (uwagi z przeglądu W2/W3, do PLAN.md)
- `N1/run-checks.sh` stale czerwony: `test_n1_partb.py:316` zakłada „still profile not touched by tnrwin”, a W3 celowo zmienia `cpp_snapshot` — zaktualizuj test.
- `W2/W3 deploy.sh` + `rollback.sh`: brak `trap` — nieudany push/SHA zostawia zatrzymane usługi aparatu i pliki `.w2tmp/.w3tmp`; dodaj trap przywracający usługi
  (i ten wzorzec w kolejnych paczkach); W2 po W3 po cichu cofa HAL — blokada kolejności (sprawdzaj SHA HAL na telefonie).
- Szacunek MemAvailable dla 3.10 (`talkman_arc_worker_protocol.h:277-300`) jest luźny (pagecache prawie w całości) — rozważ ostrożniejszy wariant
  (np. tylko Inactive(file) + połowa Active(file)) po pierwszych pomiarach z telefonu (LMK przy arcworker/zsl).
- `QCamera3HWI.cpp:1448`: CDS wyłączany także, gdy `persist.camera.hal3.prv.feature` ma bit `0x20000` bez `tnrwin` — zawęź do `tnrwin`.
