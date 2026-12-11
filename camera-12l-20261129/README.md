# Aparat na 12L v15: inwentarz i stan (29.11.2026)

## Czy wszystko z 18.1 jest w 12L

| Co | Porównanie | Wynik |
| --- | --- | --- |
| Źródła aparatu `device/msft/talkman/camera` (HAL QCamera2, Windows AEC/AWB/AF/LSC/gamma/color/ARC, aktuatory, sensor_ack) | ostatni stan 18.1 odtworzony z `archiwum/rom-18.1/android-18.1-lokalne-20261127` (bundle + diff + untracked) vs drzewo 12L | identyczne poza 7 plikami budowania (Android.mk ×4, 2 nagłówki logów, `qomx_core.c`) |
| Pliki vendor aparatu | 228 plików z migawki telefonu 18.1 (`phone-20261120/vendor-files`) vs `out/.../vendor` v15, SHA-256 | 163 identyczne (blobs, DCC, kalibracje, chromatix, XML), 64 różne (wszystkie kompilowane od nowa w 12L albo pliki HIDL 12L), 1 brak (`init.talkman.gps.rc`, nie aparat). `inventory/hashes.tsv` |
| Właściwości `persist.camera.talkman.*` | trwałe właściwości 18.1 z 20.11 vs telefon teraz | wszystkie 32 takie same; dodatkowo `persist.debug.lumia.arc_evshift=1` (R09 z usługi ARC 9641) |
| Usługa ARC (Icaros) | `install.py status` | wersja 9641 na telefonie (SHA zgodne z `arc-service-9641-20261122/candidate`) |
| Aplikacja | | 18.1: 9645; 12L v15: 9648; teraz 9649 (ekran panoramy od Codexa, 141/141 testów, zainstalowana, w drzewie ROM) |

## Sprawdzone na telefonie (12L v15)

- Seria S1 (29 zdjęć: auto, DNG ×3, ISO 100–3200, EV −2…+2, 5 presetów WB): wszystkie zapisane, pary JPEG+DNG (40 MB) działają. `smoke-s1/`.
- Oryginalny Windows AEC działa w podglądzie (`ORIGINAL_AEC_APPLIED`), AWB też (`ORIGINAL_AWB_APPLIED`), ARC MultiFrame przetwarza zdjęcie (ok. 11–12 s).
- Scena (kąt pokoju) jest bardzo ciemna: przy wyłączonej lampie AEC daje maksimum ISO 1600 i 1/15 s, a obraz ma średnio 17/255. Z tego powodu serie S1 nie oceniają jakości.
- Lampa w trybie auto: przed zdjęciem natywne AE przejmuje ekspozycję (`route=native reason=4`) i ustawia ISO 50, 1/40 s, jak pod błysk, a EXIF mówi „nie błysnęła”. Czy dioda faktycznie błyska, trzeba zobaczyć (HAL nie raportuje FIRED). Do sprawdzenia z właścicielem.
- Ręczne ISO w serii S1 nie przeszło do zdjęć (EXIF 50/64 przy 100–3200), do zbadania.

## Otwarte z procedury `camera-parity-20261113/full-plan/powrot-do-androida-20261124.md`

| Krok | Stan |
| --- | --- |
| Przełączniki A/B (`awbmode`, `face3a`, `dng`, `artistic`, `autohdr`, `inputs`, `window`, `arczoom`) | nigdy nie testowane; wyłączone |
| LTM z Windows (`install_ltm.py`) | nie wgrane; potrzebna scena okno + ciemne wnętrze |
| Czcionka Segoe UI w systemie | decyzja właściciela (zmienia wygląd Lineage) |
| Łatka temperatury sensora w jądrze | po teście temperatury i osobnej zgodzie |
| Porównanie interfejsu ze zrzutami Windows (`ui_compare.py`) | do zrobienia |
| Seria A/B final (67 ujęć) | potrzebne sceny przygotowane przez właściciela |
| Ustalenia Codexa (`camera-re-20261129/`): gamma R01, LTM, ARC/kontrast, NR, wyostrzanie, HDR, słabe światło, wideo | rozpoznane, niewdrożone; wymagają zdjęć porównawczych |

## Ciąg dalszy 29.11, 16:05 (bez właściciela)

- **Ręczne ISO i presety WB „nie działały” przez narzędzie testowe, nie przez aparat.** Aparat 9646+ trzyma własne klucze katalogu (`lumia_0_iso`, `lumia_0_wb`) i przy każdym otwarciu kamery kopiuje je na klucze Open Camery; `android_ab_series.py` ustawiał tylko `preference_iso`/`preference_white_balance`. Poprawione w `windows-ref-tools/android_ab_series.py` (`lumia_catalog`, kopia oryginału w `android-19-port/fixes-20261129-orig/`). Po poprawce EXIF: ISO 800 i 100, WB tryb ręczny (`iso-exp2/`). Barwy presetów na tej ciemnej scenie (średnio 10–27/255) nie dają się ocenić.
- **Aparat 9650** (`camera-parity-20261113/full-plan/aparat-9650-20261129/`, SHA `b1bcda25…`, 141/141 testów, zainstalowany, w drzewie ROM): w trybie Windows wizjer nie pokazuje już napisów Open Camery (godzina, wolne miejsce, ISO/czas, ikony), paska baterii ani przycisku „LUMIA • OPCJE” (opcje zostają w Ustawieniach, pierwsza pozycja). Porównanie z `wp_ss_20261120_0015.png`: `ui-compare/`.
- **Pozostałe różnice wizjera Auto względem Windows:** okrągłe półprzezroczyste tła pod przyciskami Panorama/Wideo/Ustawienia (na Androidzie brak); dolny pasek przyklejony do dołu ekranu Androida (Windows ma 192 px paska systemowego, więc migawka jest ok. 136 px wyżej) — zgodnie z projektem pozycje liczone od paska.
- **Przełączniki ARC (artistic, autohdr, awbmode, window):** pojedyncze zdjęcia z każdym włączonym dają te same znaczniki co bez nich (`toggles/toggles.json`): na tej scenie Rich Capture wybiera „single still”, a HDR i 16:9 trzeba włączyć z interfejsu aplikacji (klucze `lumia_0_hdr`/`lumia_0_aspect` w preferencjach nie wystarczają). Test wymaga scen i obsługi ekranu. Wszystkie przełączniki z powrotem na 0.

## Podsumowanie i dalsze kroki

Zestawienie „zrobione / w v16 do testu / możliwe dalej” na podstawie wszystkich analiz Codexa: `camera-parity-20261113/full-plan/STAN-APARATU-20261129.md`.
