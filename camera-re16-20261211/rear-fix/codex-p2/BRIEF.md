Zadanie: dalsza praca nad tym, co w aparacie Lumii 950 (LineageOS 19.1, MSM8992) nadal NIE zgadza się z Windows. OFFLINE: bez adb, bez flashowania, bez commitów, bez ruszania work/publish-prep/ (tam pracuje inna sesja). Katalog: $WORK. Kod: android-19/device/msft/talkman/camera/, android-19/vendor/msft/talkman/.
Kontekst: camera-re16-20261211/SCENA-TESTOWA.md (plan testów), camera-re16-20261211/phone/RAPORT-TESTOW.md (wyniki z telefonu, m.in. Q1 re16.awb ±1 bez efektu, Q3 re16.lsclux pogłębia przyciemnienie rogów, testy 12.12), camera-re16-20261211/p1/README.md (werdykty 7–13), rear-fix/codex-p1/RAPORT.md (Twoja poprzednia runda P1), rear-fix/front/RAPORT.md (przód F1–F3), specyfikacje camera-re16-20261211/specs/, dekompilacja decomp/ i v2/. Graf: z $PROJECT `graphify query "..." [--graph graphify-out-src/graph.json]` przed szukaniem w kodzie.
Przed każdą edycją kopia pliku do camera-re16-20261211/rear-fix/codex-p2/orig/ (ścieżka względna). Wszystko nowe za propem persist.*talkman* domyślnie 0. Zapisuj RAPORT.md na bieżąco (po polsku) w camera-re16-20261211/rear-fix/codex-p2/.

Zadania (kolejno; każde: przyczyna z dowodem z dekompilacji/emulacji -> poprawka -> test offline -> co i na jakiej scenie z SCENA-TESTOWA.md sprawdzić na telefonie):
1. re16.lsclux: dlaczego pogłębia winietowanie rogów (Q3)? Porównaj z Windows 0x5393f8/0x458f10/0x4d5420 i lsc_isp_bridge/full_wb_worker; napraw.
2. re16.awb: dlaczego brak efektu (Q1 ±1)? Czy ścieżka jest w ogóle używana w torze tylnym (ARC robi własne AWB na stillu)? Ustal, gdzie AWB podglądu i stilla się rozchodzą z Windows; popraw lub opisz.
3. Gamma z EV na żywo: P1-G zostawił EV=0 w torze live; podłącz prawdziwe EV/flagę z AEC (windows_aec/windows_awb) do adaptera gammy jak w Windows (0x48ef86 -> CResults +0x1950).
4. LTM: nałóż i zweryfikuj rear-fix/codex-p1/02b-p1-l-ltm44-overlay.patch (routing LTM44), tak by re16.ltm=1 działało na urządzeniu.
5. Przód, still: Windows daje stillowi przodu do 133 ms (200 ms z FE9B), u nas 66 ms jak podgląd. Zaimplementuj osobny limit ekspozycji stilla przodu (windows_aec + HAL3) za propem.
6. Jeśli zostanie czas: CPP WNR dla przodu (wrapper ov5693/ducati) analogicznie do re16.cpp tyłu.

Build z $WORK: build-host/run-ubuntu -C android-19 /bin/bash -lc 'source build/envsetup.sh >/dev/null && lunch lineage_talkman-userdebug >/dev/null && m -j12 <moduły>'; jeśli m nie działa w piaskownicy, Ninja i napisz to. Raport końcowy: per zadanie werdykt z dowodem, pliki, prawdziwe wyjście testów i builda, propy, oczekiwane linie logu, scena testowa, ryzyka.
