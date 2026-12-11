# Test v26 na telefonie — 10.12.2026

v26 wgrany 14:21–14:23 (TWRP), odczyt: boot/vendor PASS, system ten sam łagodny wzorzec 9 bloków co v25, e2fsck czysty. Start OK, LTE.

## B — natywne tryby (nativemodes=1, nativepdaf=0, pdafall/pdafbottom/pdafprobe=0)
- Sensor: `NATIVEMODES_INIT installed=1 inck=24000000`, 4 tabele (DCC 2/3/11/12), `PD_GRID outside=0` dla wszystkich.
- Aplikacja 9658 (prebuilt w ROM) w Camera2 zawsze dodaje strumień RAW16 5344×3744 → HAL `raw_explicit=1` → slot 0 (stary tryb). Zmiana `lumia_0_format=jpeg` nie pomaga.
- Prebuilt `AparatLumia.apk` (9658, 6.12) NIE zawiera zmian aplikacji z RE13 (rozdzielone sesje `winmodes_stream`), choć są w źródłach `lumia-camera-app/opencamera`. Zbudowano 9659 z bieżących źródeł (`Aparat-Lumia-9659.apk`).
- Z 9659 + `winmodes_stream=1` (oba propy): `WINMODES_SESSION role=preview raw=false`, `NATIVEMODES_PICK req=1440x1080 … slot=8 dcc=12`, `New Res ID 8`.
- WYNIK: natywny wizjer DCC 12 (2496×1872, bin 2×2, DPCM 10→8) NIE DZIAŁA: fioletowe pionowe pasy, potem „Nie można uruchomić aparatu”. dmesg: `msm_vfe44_process_error_status: violation`, `Unexpected IOMMU page fault`, `msm_isp_process_iommu_page_fault vfe_dev`. CSID `pkts=0` po CFG. Log: B4.logcat.txt, zrzut B4-viewfinder.png.
- Wniosek: tor ISP/CAMIF dla trybu binned/DPCM (format 0x30, 2496×1872) nie jest poprawnie skonfigurowany (rozmiar bufora/format wyjścia CAMIF vs dane z sensora) — zgodne z ryzykiem opisanym w README RE14.

## Stan po teście (przywrócony)
nativemodes=0, nativepdaf=0, winmodes_stream=0 (oba), pdafprobe=1; aplikacja wrócona do 9658 (system). Aparat działa (Res ID 0, ostry obraz).
UWAGA: `pm uninstall-system-updates` czyści dane aplikacji — ustawienia aparatu przywrócone z kopii /data/local/tmp/lumiacam-prefs.orig.xml.

## Do zrobienia (następna runda)
1. DCC 12/11 (binned, DPCM): konfiguracja CAMIF/VFE/IOMMU dla wyjścia 2496×1872/2672×1504 i formatu DPCM 0x30 — dlaczego violation + page fault.
2. Przetestować natywne zdjęcie DCC 3/DCC 2 (bez binningu, RAW10) — potrzebna sesja zdjęcia bez RAW (aplikacja 9659 rola still) albo wizjer w trybie legacy.
3. Do ROM: dołączyć aplikację 9659 (zmiany RE13) — prebuilt jest nieaktualny.

# v27 (wgrany 10.12 15:07, odczyt OK, start OK)
- Uwaga: po wgraniu PackageManager pokazywał starą aplikację 9658 (cache) — pomogło `rm -rf /data/system/package_cache/*` + reboot → 9659.
- Natywny wizjer DCC 12 `nativepreview=dpcm` DZIAŁA: obraz poprawny, >30 s, brak camif violation/IOMMU (C27-dpcm.*).
- Aplikacja miała ostrość „auto” (brak CAF). Ustawiono `lumia_0_focus=continuous-picture` → `ORIGINAL_AF_BEGIN mode=continuous`. Właściciel: „lepiej, ale ostrość gorsza niż na Windows”. CAF przemiata małymi krokami ±18 DAC wokół 900–960 (C27-caf.logcat.txt), brak skoku ku dali → potrzebny PDAF.
- Jasność lekko pływa (gain 11,25–11,45) — do strojenia AE.
- PDAF w natywnym trybie (nativepdaf=1 pdaf=1 pdafrdi=1 motor=0): `PDAF_DIVERT used=0 usable=0 capacity=21376` — faza nie dekoduje się w DCC 12 (C27-pdaf-transport.*). Wyłączone z powrotem.
- Guard misfire: restart usług <15 s po wyborze slotu 7/8 zapisuje talkman-native-preview.failed (usunąć ręcznie). Przy testach czekać >15 s.
- Stan zostawiony: nativemodes=1, nativepreview=dpcm, winmodes_stream=1 (oba), nativepdaf/pdaf/pdafrdi=0, aplikacja CAF ciągły.
## Następne: (1) PDAF w DCC 12 — dlaczego RDI usable=0 (pojemność/format PD przy binningu+DPCM), (2) test zdjęcia DCC 3/2, (3) stabilność AE.
