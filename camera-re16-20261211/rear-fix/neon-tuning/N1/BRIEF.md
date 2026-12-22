# N1 (Neon) — usuwanie różnic tuningu Windows vs nasz port

Projekt: Lumia 950 „talkman”, LineageOS 19.1, MSM8992. Cel: aparat 1:1 z Windows 10 Mobile.
Katalog roboczy: $WORK. Katalog etapu: camera-re16-20261211/rear-fix/neon-tuning/N1/ (RAPORT.md, orig/, tests/, logs/, modules.sha256, run-checks.sh).

## Przeczytaj najpierw
- Twoje badanie: camera-re16-20261211/rear-fix/neon-tuning/TUNING-WIN-vs-NASZ.md (+ dcc-decoded/, ours/, scripts/).
- Zasady wspólne: camera-re16-20261211/rear-fix/codex-stages/COMMON.md (build, regresje, emulator A/B) i camera-re16-20261211/rear-fix/LOCKS.md (blokady plików, build tylko przez flock).
- Stan: camera-re16-20261211/KOLEJKA-1do1.md, rear-fix/neon-p3/LUKI.md, raporty codex-stages/F1…F5/RAPORT.md (już zrobione: F4 BPC44+Clarity, F5 role CPP ASF/WNR za re16.cpproles).
- Graf: z $PROJECT `graphify query "..."` przed grep.

## Równoległość (WAŻNE)
Codex jednocześnie robi etapy F6…F10 w tym samym drzewie android-19. Przed edycją pliku wpisz go do LOCKS.md; pliku zablokowanego przez Codexa NIE edytuj (zapisz łatkę w N1/pending/). Build Androida wyłącznie: `flock $WORK/.android-build.lock build-host/run-ubuntu -C android-19 /bin/bash -lc 'source build/envsetup.sh >/dev/null && lunch lineage_talkman-userdebug >/dev/null && m -j12 <moduły>'` (przy błędzie Soong socket – Ninja z istniejącego grafu, też przez flock). Nie cofaj zmian F1–F5 ani zmian Codexa. Po zakończeniu usuń swoje blokady.

## Zadania (kolejność = Twój ranking; każde osobno, każde za WŁASNYM propem persist.vendor.camera.talkman.re16.<nazwa>, domyślnie 0)
Najpierw dla każdego punktu POTWIERDŹ twierdzenie z badania (adres Windows + emulator A, nasza wartość z chromatixa) – jeśli się nie potwierdzi, opisz i pomiń.
1. ABF44 wyłączony jak w Windows (`ABF_s6` 0x47697c) — prop `re16.abfoff`.
2. ColorConversion tyłu bez biasu Motoroli 0.48/0.52 → wartości z `ColorConv_s6` 0x471788 (VF/JPEG full-range; wideo wg Windows) — prop `re16.colorconv`.
3. Demosaic44 = override Nokii 376 B (`Demosaic_s4` 0x46dd90) obie kamery — prop `re16.demosaic`.
4. ChromaSuppress40 / SCE40 / MCE40 wyłączone tam, gdzie Windows je wyłącza (CNS 0006/14) — prop `re16.chromaoff`. Uwaga na SCE używany przez nasze vibrance (F7 E1 – Codex) – nie koliduj.
5. LTM44 w zwykłym VF/wideo jak Windows (0x4747e0 / 0x52e64a) — prop `re16.ltmwin` (obecne `winltm` zostaw bez zmian).
6. BPC44 + BCC44 z dynamicznego AutoTunera (0x476b08 / 0x471500 + DCC 0006/10) dla obu kamer — tryb `re16.bpc44=2` (1 = obecne F4, zostaje).
7. CPP ASF 9×9 + WNR dynamiczne z `ASF_s6` 0x46d9bc i `WNR_s6` 0x475664 dla 0AEACA05 i 0A214001 — tryb `re16.cpproles=2` lub osobny prop (1 = obecne F5, zostaje).
8. CPP TNR w VF/wideo z `TNR_s6` 0x46fd48 + DCC 0006/19 — prop `re16.tnrwin` (nie zmieniaj globalnie persist.camera.tnr.*).
9. JPEG: potwierdź q95 Windows. Uwaga: jakość ustawia APLIKACJA (domyślnie 90, preferences_sub_photo.xml i MyApplicationInterface.java w źródłach aplikacji), nie HAL. Przygotuj tylko łatkę aplikacji w N1/pending/ (APK nie budujesz i nie podpisujesz).

Mechanizm: użyj istniejących dróg nakładania tuningu w naszych modułach (np. podmiana bloków Chromatix w libtalkman_windows_gamma.so/P3, talkman_cpp_chromatix.c dla CPP) – nie edytuj binarnych .so z proprietary. Każda zmiana, która nie odtwarza dokładnie ścieżki Windows: „NIE 1:1 z Windows” + wiersz w rear-fix/neon-p3/LUKI.md.

## Wyjście
- Build zmienionych modułów, testy hosta (porównanie bajtów bloków z wyjściem emulatora Windows), N1/run-checks.sh, regresje z COMMON + F1…F5 run-checks.
- N1/RAPORT.md po polsku, dopisywany PO KAŻDYM punkcie (praca może być przerwana limitem): przyczyna/dowód (adresy, emulator), poprawka, prop, 1:1 czy nie, moduły + sha256 (16 zn.), oczekiwane logi (tag RE16_…), test telefonu. Testy telefonu dopisz do „Testy odłożone” w KOLEJKA-1do1.md. Na końcu „STAN ETAPU”.

## Zakazy
Bez adb/telefonu, flashowania, commitów. Nie edytuj kernel, local-resources, decomp, emulatora, katalogów innych etapów, phone/deploy-F5. Nie wysyłaj materiałów Microsoft ani danych właściciela na zewnątrz.
