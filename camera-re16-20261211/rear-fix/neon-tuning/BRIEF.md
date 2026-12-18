# Zadanie Neon: pełny tuning aparatu Windows 10 Mobile vs nasz port (badanie, bez zmian kodu)

Projekt: Lumia 950 „talkman”, LineageOS 19.1, MSM8992. Cel całego projektu: aparat 1:1 z Windows 10 Mobile.
Katalog roboczy: $WORK. Katalog tego zadania (TYLKO tu wolno pisać):
camera-re16-20261211/rear-fix/neon-tuning/

## Cel
Szczegółowo porównać KOMPLETNY tuning obrazu obu kamer (tył IMX230 „primarySMIApp”, przód OV5693) w Windows z tym, czego używa nasz port, z dekompilacją i emulatorem jako dowodem. Wynik: lista, co dokładnie trzeba dopracować, w kolejności opłacalności.

## Źródła Windows (lokalne, materiał Microsoft – nie publikować, nie wysyłać na zewnątrz)
- Tuning DCC: local-resources/extracted/windows-camera-dsp/dcc/*.dcc (0A214000/0A214001 i 0AEACA*); mapa bloków: local-resources/dcc-blocks.json. Parsery/emulacja DCC: windows-rear-camera-20261030/parser-port/{emulate_dcc.py,emulate_full_dcc.py,complete-dcc-result.json}, camera-feature-restore/front-candidate/{extract-ducati-dcc.py,ducati_dcc_tables.h,dcc-register-manifest.json}, image-tuning-port-20261031/ (np. windows-awb-dcc-map.asm, ccm_oracle.py, color_math_oracle.py).
- Binarki: camera-re16-20261211/decomp/ (qccamcore8992.sys, qccamisp8992.sys, qccamflash8992.sys, qccamavs8992.sys, qccamrearsensor_primarySMIApp8992.sys, Icaros.dll, LumiaDeviceMFT.dll). Ghidra 12.2 headless: $HOME/.local/opt/ghidra_12.2_PUBLIC/support/analyzeHeadless; capstone/unicorn w camera-re16-20261211/.pylib.
- Emulator (używaj do potwierdzania wartości i ścieżek): $WORK/w10m-emulator-20261214/README.md. Ścieżka A (Unicorn, oryginalny kod ARM z MainOS Lumii): ./run-camera.sh (solver AEC qccamcore, Icaros, --raw16 RAW→statystyki→solver), ./run-registry.sh (rejestr – klucze tuningu aparatu), scripts/arm-call.sh (dowolny eksport/adres DLL ARM), scripts/mainos-extract.sh. Ścieżka B: emulator SDK W10M x86 w QEMU (./run-sdk.sh) – bez sterowników aparatu, tylko system/UI; obrazów nie publikować.
- Zdjęcia/makernote Windows: android-return-20261030/windows-tree/, camera-parity-20261113/.

## Źródła naszego portu
- Chromatix: android-19/vendor/msft/talkman/proprietary/vendor/lib/libchromatix_{mot_imx230,ov5693}_*.so (UWAGA: tył używa chromatixa Motoroli dla IMX230 – sprawdź, które parametry są nadpisywane naszymi modułami, a które zostają motorolowe).
- Nasze moduły „windows_*” (AEC/AWB/AF/LSC/gamma/color/sat) i HAL: android-19/device/msft/talkman/** (szukaj katalogów windows_aec, windows_awb, windows_af, windows_lsc, windows_gamma, windows_color), plus propy persist.vendor.camera.talkman.re16.*.
- Dotychczasowa mapa luk i różnic (przeczytaj NAJPIERW, nie powtarzaj zrobionego): camera-re16-20261211/rear-fix/neon-p3/LUKI.md, camera-re16-20261211/ROZNICE-APARAT-vs-WINDOWS.md, camera-re16-20261211/POZOSTALO-DO-1do1-20261217.md, camera-re16-20261211/KOLEJKA-1do1.md, raporty etapów camera-re16-20261211/rear-fix/codex-stages/*/RAPORT.md.
- Graf wiedzy: z $PROJECT `graphify query "..."` (domyślny), `--graph graphify-out-src/graph.json` (jądro/HAL), `--graph graphify-out-full/graph.json` (archiwum rund). Używaj grafu przed grep.

## Zakres – każdy blok, osobno dla tyłu i przodu, osobno podgląd/wideo/zdjęcie
Czujnik (tryby, BLC/pedestał, linearizacja, PDAF), BPC/BCC, LSC (tablice per illuminant, interpolacja), demosaic, WB/AWB (punkty referencyjne, granice, wagi, CCT), CCM (per CCT, desaturacja przy gainie), gamma, AEC (tablice ekspozycji, cele luma, metering, flicker, limity), AF (parametry CAF/PDAF), szum (ABF/WNR/CPP/TNR), wyostrzanie (ASF/Clarity), chroma/skóra (SCE/YBoost/Vibrance), tone/LTM/LA, lampa (prądy, B-table, AWB z lampą), stilla ARC w Icaros (parametry Analyzer/Renderer), JPEG (jakość, tabele kwantyzacji).

## Metoda
1. Wyciągnij wartości Windows z DCC (zdekoduj bloki; jeśli bloku nie umiesz zdekodować – znajdź konsumenta w qccamcore/qccamisp w Ghidrze i podaj adres) i potwierdź kluczowe wartości emulatorem (ścieżka A).
2. Wyciągnij nasze wartości: z chromatixa (struktury Qualcomm chromatix 0x0310/0x0309 – nagłówki znajdziesz w drzewie hardware/qcom lub w grafie src) oraz z naszych modułów windows_*.
3. Porównaj liczbowo (nie opisowo) tam, gdzie to możliwe.

## Wynik (pisz NA BIEŻĄCO, praca może zostać przerwana limitem)
camera-re16-20261211/rear-fix/neon-tuning/TUNING-WIN-vs-NASZ.md, po polsku:
- Na górze tabela zbiorcza: blok | kamera | tryb | źródło Windows (plik DCC/blok/adres) | wartość/opis Windows | nasza wartość/źródło | różnica | wpływ na obraz | stan (zgodny / częściowo / brak / nieznany) | co dopracować | koszt | priorytet.
- Potem sekcja na blok z dowodami (offsety DCC, adresy funkcji, wynik emulatora, pliki naszego portu z liniami).
- Wyraźnie oznacz, gdzie nasze rozwiązanie to heurystyka „NIE 1:1 z Windows”.
- Sekcja „Co dopracować – lista kolejności” (od największego zysku do najmniejszego), z odnośnikiem do istniejącego punktu KOLEJKA-1do1.md lub jako NOWY punkt.
- Na końcu „STAN BADANIA: zakończone / niedokończone: …”.
Wyodrębnione tabele liczbowe zapisuj jako pliki w katalogu zadania (np. dcc-decoded/*.json, ours/*.json) i skrypty, których użyłeś (scripts/).

## Zasady
- Tylko badanie. NIE edytuj android-19/**, kernel, local-resources, decomp, emulatora ani innych katalogów rund. Nie commituj, bez adb/telefonu, bez flashowania.
- Równolegle Codex może pracować w drzewie android-19 – tylko czytaj.
- Nie wysyłaj materiałów Microsoft ani danych właściciela do zewnętrznych usług.
- Gdy nie da się czegoś ustalić offline, napisz, jaki zrzut z telefonu by to rozstrzygnął.
