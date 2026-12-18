# RE16 – testy na Lumii (12.12.2026)

Wgrane (11 plików, sha256 OK): HAL3, longexp, sensor_ack, windows_af/gamma/color/lsc, afd/awbd/lscd, property_contexts.
Kopia zapasowa: phone/backup-pre-re16 (przywrócenie: ./deploy.sh restore).

| Test | Wynik |
|---|---|
| Start aparatu (DCC12, Res 8) | działa, 0 crashy |
| Znak posture AF | aktywny (oś Z odwrócona) |
| AE watchdog (wingainstatswd=1, tryb legacy) | działa: bez niego 0 przebiegów solvera, z nim 24, converged=1 |
| Tap AF (afroimap=1) | najpierw NIE działał; naprawione (poniżej) – po poprawce TALKMAN_ROIMAP 4992x3744→2496x1872, ROI tapnięć trafia w kadr |
| PDAF: pdaforient=1/2, pdafdccregs, pdafnoclarkregs, pdafwin | bez crashy, propy się aktywują, ale nachylenie faza/DAC ≈ 0 we wszystkich (ideał 1.0) |
| P1: re16.awb + ltm + lsclux | bez crashy; brak nowych logów (ltm wymaga winltm=1, winltmalgo=1) |

## Poprawka tap AF (tapaf/patches/02-roimap-output-size.patch)
Obserwator w sensor_ack unieważniał profil, bo generyczny framework sensora zaraz po tabeli
trybu zapisuje tabelę rozmiaru wyjścia {0x034c,0x034e,0x0342,0x0340}. Teraz taka tabela
z tym samym rozmiarem co potwierdzony tryb nie unieważnia profilu. Testy tapaf: PASS.

## Wniosek PDAF
Faza nie zmienia się z pozycją soczewki w żadnej konfiguracji, a zrzuty przy DAC 675 i 1375
wyglądają tak samo. Najbardziej prawdopodobne: soczewka fizycznie się nie rusza (kernel
raportuje "complete"). To nowy P0 do potwierdzenia na scenie z teksturą ~1 m.

## Test ruchu soczewki (L2-sweep-shots, scena: drewniane pudełko z grawerem)
10 zrzutów przy DAC 825–1250 (ORIGINAL_LENS_ACK, kernel: "EACA direct position=... complete").
Wszystkie kadry są identycznie nieostre: brak zmiany ostrości i brak "oddychania" kadru (L2-all.png).
Ostrość (wariancja Laplasjanu) zmienia się o ±1%, czyli tyle co szum.
Wniosek: zapisy I2C do aktuatora przechodzą, ale soczewka fizycznie się nie rusza → P0 nr 1.

## PRZYCZYNA: soczewka bez zasilania (cam_vaf = pm8994_l23)
- Podczas strumienia: l25 (vdig) i l29 (vana) włączone, **l23 (cam_vaf, 2,85 V) wyłączone, 0 użytkowników**.
- `camera-feature-restore/make-eaca-dtb.py:8-11` usuwa z węzła `qcom,actuator@0` wszystkie `qcom,cam-vreg-*` i `*-supply`.
  Założenie z komentarza („rear sensor already owns the L23 VAF vote”) jest fałszywe: sekwencja zasilania sensora
  z biblioteki Clark nie włącza VAF. Cyfrowa część aktuatora (I2C 0x7C) działa z innego zasilania, więc zapisy i odczyty przechodzą.
- Test (bez flashowania): `echo 1 > /d/regulator/pm8994_l23/enable` w trakcie strumienia:
  - L4-vaf-on: kadry przy DAC 1075/1100 wyraźnie ostrzejsze, widać „oddychanie” kadru → soczewka się rusza.
  - S6-vaf-pdaf: nachylenie PDAF faza/DAC = **0,911** (ideał 1,0; wcześniej ≈0).
- Hipotezy odrzucone: blok sensora 0x0005 (0x1B40–0x1B45, prop lenslink, L3) nic nie zmienił.
- Poprawka docelowa: w DTB dodać do `qcom,actuator@0` `cam_vaf-supply = <L23>`, `qcom,cam-vreg-name = "cam_vaf"`,
  min/max 2850000, op-mode 100000 (jak w wyłączonym `qcom,actuator@1`). msm_actuator_power_up włączy wtedy L23
  przy otwarciu aparatu. Wymaga nowego boot.img.

## Flash boot z poprawką VAF (12.12, ~11:21)
- Kopia oryginału: boot-vaf/boot-backup-pre-vaf.img (sha256 565696855f08…, cały 34 MiB z partycji mmcblk0p37).
- Nowy: boot-vaf/boot-vaf.img (sha256 9b32063f746b…): identyczne parametry i ramdisk, zmieniony tylko DTB0 (+5 właściwości vreg w qcom,actuator@0).
  Ponowne spakowanie oryginału dawało obraz bajt w bajt identyczny.
- Po `dd` i reboot telefon NIE pojawił się na USB (ani adb, ani fastboot) przez ~9 min.
- Przywrócenie: LK2ND fastboot (Volume Down po logo) → `fastboot flash boot boot-vaf/boot-backup-pre-vaf.img`.
- Po wyjęciu i włożeniu baterii Android wstał z nowym bootem (sha 9b32063f…). Czarny ekran przy `adb reboot`
  prawdopodobnie nie wynika z DTB, bo zimny start działa. Do obserwacji przy kolejnych restartach.
- S7-vaf-dt (bez debugfs): l23=1 przy otwartym aparacie, nachylenie PDAF **0,836**, 0 crashy.
- A1-tap-af: zwykły AF, 24 ruchy soczewki, kalendarz na ścianie czytelny.
- Drzewo: compat/talkman-camera-duke.dtb podmieniony (stary w boot-vaf/talkman-camera-duke.pre-vaf.dtb),
  SHA256SUMS i compat/README.md zaktualizowane; komentarz w make-eaca-dtb.py oznaczony jako błędny.

## Powtórka testów z ruchomą soczewką (12.12, po flashu VAF)
| Test | Wynik |
|---|---|
| PDAF sweep, domyślnie (V0) | nachylenie 0,867 |
| pdafwin=1 (V3) | 0,863 (bez zmian) |
| pdafnoclarkregs=1 (V5) | 0,890 (lekko lepiej) |
| pdaforient=1 (V2) | −0,053, **psuje PDAF** |
| pdafdccregs=1 (V4) | −0,054, **psuje PDAF** |
| pdaforient=2 (V1) | 0 siatek: kod przestaje logować PDAF_GRID, niemierzalne |
| CAF (C1) | pętla: NIPS wyzwala co ~6 klatek, krok ±18 wokół 900, brak pełnego szukania |
| Tap AF (T3, afroimap=1) | ostrość łapie w ~1,5 s (stan 4, DAC 1081–1152); zdjęcie ostre. ROI dotyku NIE jest używane w AF single (ROI zawsze 560/420/1372/1029) |
| PDAF motor (M1) | dane PDAF dochodzą (19 klatek), ale confident=0 zawsze, centerPhase=−512 w 83/85, więc PDAF nigdy nie steruje soczewką |

Wniosek: domyślna orientacja PDAF jest poprawna; łatka pending-01 (MountAngle/BGGR) i pdaforient=1 są niepotrzebne i szkodliwe.

## Naprawa ROI dotyku i pętli CAF (12.12 popołudnie)
- ROI dotyku (Antigravity Sonnet 5.5, roi/patches/01-touch-roi.patch): single AF startuje od razu z oknem dotyku
  20×35% (wcześniej silnik przełączał się ~5 klatek później). T4-tap-roi: 3/3 tapnięcia zbieżne w 0,9–1,8 s, 0 crashy.
- Pętla CAF (Codex, przerwany limitem; dokończył i zweryfikował Antigravity Sonnet 5.5; caf/patches/01-caf-loop.patch):
  - przyczyna główna: silnik czytał płaszczyzny RGB z statistics+0x12c (puste) zamiast +0x110 →
    hash RGB = FNV zer (02b7edc5) → NIPS widział stałą „zmianę sceny” (rgbMotion 1,9 > limit 0,3) → retrigger co ~6 klatek.
  - props (domyślnie 0): cafrgb (płaszczyzny +0x110), cafbusy (klatki z busy=1 w ruchu soczewki).
    Bez propa: zapis motion do pól źródłowych CSettings+0x358 (AF single bez zmian).

| Test (30 s, scena statyczna) | retrigger | ruchy soczewki | wynik |
|---|---|---|---|
| C2 bez propów | 174 | 174 (884–921) | pętla |
| C3 cafbusy=1 | 172 | 173 | pętla |
| C4 cafbusy=1 cafrgb=1 | 1 | 5 (901→956→946) | stan 4 po 0,6 s |
| C5 cafrgb=1 | 2 | 17 (pełne szukanie do 1106, pik 1096) | stan 4, obraz ostry |

## Pełny zestaw testów na obecnej scenie (12.12, 12:20–12:40; pudełko-lampa ~0,5 m, ściana, monitor)
| Test | Wynik |
|---|---|
| Zdjęcie CAF (J1) | 4992x3744, 1/30 s ISO160, napis ostry w 100%. Migawka → plik 11–12 s (J1 12,1; J3 11,4; Q0 10,9), przód 5 s |
| Tap pudełko / monitor / ściana (J3–J5) | DAC 1103 / 1003 / 1060; po tapnięciu w monitor napis na pudełku rozmyty, czyli selektywna ostrość działa |
| Powtarzalność CAF (R1–R5) | 5/5 stan 4 po 0,86–0,90 s, ale zawsze ~903 (fałszywy szczyt) |
| CAF łącznie 12 uruchomień | 6× poprawnie ~1100, 6× fałszywy szczyt 883–906 (krok ±18 w płaskim FV) |
| Po zdjęciu (J1, J2) | (a) wyścig: CAF startuje jeszcze w trybie pełnej rozdzielczości → timeout → natywny AF, soczewka 901; (b) tapnięcie po zdjęciu wysyła type=9 mode=2 → Windows AF nie startuje, natywny AF rozostrza |
| Po zmianie trybu wideo → zdjęcia | podgląd rozmyty (CAF nie wznawia się) |
| AWB re16.awb (Q1) | praktycznie bez zmian kolorów (±1) |
| LTM (Q2) | środek +7, rogi −4; w tym przebiegu CAF trafił w fałszywy szczyt (zdjęcie nieostre, to nie wina LTM) |
| LSC lux (Q3) | środek jaśniejszy (250 vs 227), rogi ciemniejsze, czyli winietowanie silniejsze. Do oceny |
| Wideo 1080p30 (V1) | h264 1920x1080, 29,6 kl./s, AF łapie ostrość po ~1 s i ją trzyma |
| Wideo V2 (po przełączeniu tył→przód) | czarne, bo nagrywał PRZEDNI aparat skierowany w ciemność (tak jak F3); to nie błąd tylnego. Przypadek przód→tył z nagraniem tylnym jeszcze nietestowany |
| Przedni aparat (F3) | czarne zdjęcie (średnia 2/255) w poprzednim ułożeniu telefonu; po zmianie ułożenia przód działa (G1, G2), więc to scena/zasłonięcie, nie błąd toru |
| Przedni aparat po odsłonięciu (G1, G2) | działa: podgląd OK, JPEG 2592x1944 po 5 s, ale AEC na maksimum (1/15 s, ISO800), średnia 57/255, czyli niedoświetlony, z zielono-turkusowym odcieniem (rgb 38/70/63). W dmesg powtarzane `camif error status: 0xa28` (VFE44) przy starcie strumienia przedniego |
| 10× otwórz/zamknij (S1) | bez crashy i ANR, procesy bez restartu, RSS bez wzrostu |
| Przedni aparat, powtórka 12:47 (H1) | 1/15,7 s, ISO640, średnia 72/255 (G2: 57). Kolory naturalniejsze (ściana jasnoniebieska zamiast turkusowej). `camif error 0xa28` dalej, 12× na start. Bez crasha |

## Test zbiorczy po wgraniu pakietu 12.12 (15:07–15:17)
Wgrane: 17 plików (HAL3, windows_af/afd, gamma, awbd, 12× chromatix cpp) + boot.img z łatką camif (jądro #4 14:02). Skrypt: rear-fix/deploy-1212/deploy.sh, kopie: deploy-1212/phone-backup/.
- Front, `camif_front_line_pad=8`: 0× `camif error 0xa28` (wcześniej 9–23/sesję), podgląd bez przesunięcia, kolory naturalne.
- Tył, scena z pudełkiem, 1/30 s ISO125, 0 crashy we wszystkich próbach:

| próba | propy | sharp | migawka→plik |
|---|---|---|---|
| T0 | — | 0,58 | 12,4 s |
| T1 | cafsweep=1 | 1,34 | 11,8 s |
| T2 | halarcrawguard=1 | 0,82 | **10,7 s** |
| T3 | pdaf+pdafconf=1 | 1,15 | 12,3 s |
| T4 | re16.cpp=1 | 1,18 | 12,3 s |
| T5 | tap 720,1200 | 1,21 | 11,7 s |
| T6 | — | 1,24 | 12,3 s |

- T1: `CAF_SWEEP_ARMED` w logu. T3: `PDAF_CONF ... mode=consensus`, 524× `PDAF_NIPS action=2`, 15 skoków soczewki z PDAF, 16× `PDAF_AGG_REJECT`; czas do AF state=4 taki jak bez PDAF (~1,2 s). T4: `TALKMAN_CPP_PROFILE snapshot re16Asf=1 re16Wnr=1`.
- T0 ma niską ostrość (0,58) przy tym samym DAC co inne – pierwsze zdjęcie po wgraniu; T6 bez propów = 1,24, więc nie przypisuję tego żadnej poprawce.
- halarcrawguard skraca zapis o ~1,6 s (zgodnie z analizą Codexa).
- V5: wideo z tyłu po przełączeniu przód→tył: 1920×1080, 174 klatki / 5,84 s, średnia jasność 142, bez crashy.

## Seria powtarzalności (12.12, 15:18–15:35) – przerwana
- Pierwsza próba (15:18–15:21) nieważna: aplikacja została w trybie wideo po V5, „zdjęcia” startowały nagrywanie, skrypt ubijał usługi w trakcie. O 15:20:30, przy `stop cameraserver/qcamerasvr...` w trakcie nagrywania z EIS, telefon zniknął z USB i wrócił po ~5 min (`sys.boot.reason=reboot`, pstore pusty). Możliwe przyczyny: błąd przy zatrzymaniu usług w trakcie nagrywania albo spadek napięcia baterii (o 15:35 telefon rozładował się całkowicie). Wyniki: batch2-failed/. Na karcie został zbędny VID_20261212_153016.mp4 (228 MB).
- Druga próba (tryb zdjęć): G1 halarcrawguard=0 → 13,0 s, ARC_APPLIED=1, sharp 1,24; G1 halarcrawguard=1 → 10,7 s, ARC_APPLIED=1, sharp 1,24 (ta sama jakość, −2,4 s). G2 bez JPEG – telefon rozładował się w trakcie (~15:35). Reszta (cafsweep, pdafconf, camif pad) do powtórzenia po naładowaniu.

## Wgranie pakietu 1212b (12.12, 20:34)
- rear-fix/deploy-1212b: 31 plików (P2 + neon-p3 + orientacja przodu `libmmcamera_ducati`), zmienionych 27, sumy OK, kopie w deploy-1212b/phone-backup/.
- Po restarcie `camif_front_line_pad=8` ustawiony przez wyzwalacz `persist.camera.talkman.camifpad` w talkman-stock-af.rc (działa).
- R1 (42 s po starcie systemu): „Nie można uruchomić aparatu”, `processCaptureRequest: Unblocked on timeout` – wyścig startu usług. R2 (104 s po starcie): OK, zapis 10,4 s, bez błędów.
- Przód po przełączeniu: obraz OK, 0× camif error, 0 crashy (after-deploy-switch.mp4 w rear-fix/front-colour-start/).
- Zoom: HAL raportuje availableMaxDigitalZoom=4, zoomRatioRange 1–4, cropping FREEFORM, a zoom w aplikacji nie działa (zgłoszenie właściciela) – do zbadania.

## Pakiet 1212c (12.12, 21:02): zoom + frontstart
- Wgrane 6 plików (HAL3 camera.msm8992, libmmcamera_mot_imx230_longexp, talkman-stock-awbd, windows_af/awb/lsc), sumy OK.
- Zoom tył: szczypanie (sendevent, /data/local/tmp/pinch.sh) -> aplikacja 2,03x, podgląd powiększony; JPEG 4992x3744 z kadrem przybliżonym (porównanie 1x/2x OK). Pierwsza próba zdjęcia przy 2x po restarcie zawisła na WINFLASH_PRECAPTURE_TIMEOUT (brak pliku), powtórka zapisała się w 11 s – do obserwacji, nie powtórzyło się.
- frontstart A/B (rear-fix/front-colour-start/ab/, ab-montage.png): 0 = ~0,6 s prześwietlenia (różowo-biało), ~1,8 s do koloru; 1 = mniejsze prześwietlenie (szczyt ~205), ale silny żółty zafarb ~1,5 s (kanał B ~10–30) przy zasiewie WB previous-front 256/330/918 Q8. Wniosek: frontstart=1 gorszy, prop wrócił na 0; Codex runda 2.

## Pakiet 1212d (12.12, 21:22): frontstart runda 2
- 4 pliki (awbd, windows_af/awb/lsc), sumy OK. A/B w rear-fix/front-colour-start/ab2/ (ab2-montage.png), dwa przełączenia na przód na przebieg.
- frontstart=0: jak wcześniej, ~0,7 s prześwietlenia (~225/215/210), potem ~105/100/105 i dochodzenie.
- frontstart=1: 1 klatka (0,1 s) z zafarbem (126/109/46 lub 169/70/68), od następnej neutralnie ~107–117 bez prześwietlenia; po ~1 s jasność rośnie do ~135–145. Duża poprawa; zostaje 1 klatka zafarbu.
- Prop zostawiony na 0 (decyzja o domyślnym włączeniu po akceptacji właściciela).
- 21:30: frontstart=1 włączony na stałe (persist) za zgodą właściciela.

## Pakiet 1212e (13.12, 09:00): runda 3 startu + Neon/Sonnet P4
- 17 plików (awbd, windows_af/awb/lsc/gamma/color, 7 cpp imx230, 4 cpp ov5693), wszystkie zmienione, sumy OK. 0 crashy, 0 timeoutów.
- rear-start3/: nieważny (6/8 przebiegów z zasłoniętą soczewką, AE 66 ms/32x). rear-start4/ (dzień, regał): rearstart=0 – 5–11 klatek odchylonych >6 od ustalonej jasności, rearstart=1 – 15–19 (B spada 74->61). Pierwsze 2–3 klatki tyłu ciemne/ciepłe w obu. rearstart zostaje 0.
- ab3/ (dzień): frontstart=0 – 2 różowe klatki, od 0,3 s stabilnie 88/72/68; frontstart=1 – start za ciemny (37/26/20), ~1,5 s rozjaśniania (sufit 280000 µs×gain). Sufit dobrany do nocnej sceny – runda 4 (Sonnet, advanced-developer), poprawka niezależna od sceny.

## Pakiet 1213a (13.12, 09:33): runda 4 startu (Sonnet) – heurystyka, NIE 1:1 z Windows
- Zmienione 2 pliki (talkman-stock-awbd, libtalkman_windows_af), sumy OK, 0 crashy/timeoutów.
- ab4/ (przód, scena przyciemniona, natywny AEC ~1,2 s·gain): frontstart=0 – 2–3 klatki fioletowo-różowe, od ~0,3 s stabilnie ~47/38/34; frontstart=1 – 2–4 klatki fioletowe (18/7/15, 46/23/33), od ~0,4 s stabilnie ~45/36/33. Log: AE_WAIT (native 38 ms·gain vs Windows 1056), TAKEOVER po 447 ms przy ustabilizowanym natywnym, LIMIT bez skoku. Brak prześwietlenia i brak rampy – obie wersje równoważne w tej scenie; do sprawdzenia jeszcze w jasnym dniu i nocą.
- frontstart=1, rearstart=0 zostawione. Zapis w front-colour-start/RAPORT.md i LUKI.md (wiersz 31): start aparatów to heurystyka, nie 1:1 z Windows – do przyszłych prac (dekompilacja startu podglądu Icaros/LumiaDeviceMFT/qccamcore).

## ADB przez Wi‑Fi (13.12, 09:50)
- Za zgodą właściciela: `persist.adb.tcp.port=5555` (na stałe). Adres w sieci domowej: 10.4.18.135:5555 (DHCP – może się zmienić). Skrypty: `LUMIA=10.4.18.135:5555 bash shoot.sh ...`, `fsab.sh`, `run-test.sh`. Pobieranie ~6 MB/s. Cofnięcie: `setprop persist.adb.tcp.port ""` + restart.
- 13.12 10:35: Living Images wyłączone w preferencjach aplikacji (lumia_{0,1}_living_images=off), patrz scene-1213/WNIOSKI.md.

## Pakiet 1213b (13.12, 10:37): HAL z DNG (luka 28, re16.dngwin, domyślnie 0)
- camera.msm8992.so, suma OK (4fd763c3e0a5). Łatka aplikacji (rear-fix/luka28/talkman_camera_app-dngwin.patch) NIE wgrana – aplikacja to prebuilt APK.
- Uwaga: `adb root` po restarcie przełącza adbd na USB i gubi port Wi‑Fi – po restarcie adbd i tak działa jako root (id 0), więc `adb root` przez Wi‑Fi pomijać; w razie zgubienia: `adb -s <SERIAL> tcpip 5555`.

## Pakiet 1213c (13.12, 11:17): poprawki po scenie (Codex scene-fixes), moduły vendor
- 8 plików (camera.msm8992, windows_af/awb/color/gamma, stock-awbd/afd, talkman-icarosd), sumy OK; nowe propy re16: arcgain, srgb(full), videocropaf, arcdirect, quietpreview – domyślnie 0. Łatki aplikacji (arclsc, videostart, stillfast, EXIF) czekają na APK podpisany kluczem właściciela.
- Po restarcie: zdjęcie tyłu zapisane (13 s), 0 crashy; obraz czarny – soczewka zasłonięta (telefon na kablu, AE ISO1600 1/15 s), nie błąd.
- Wi‑Fi: po restarcie port 5555 NIE nasłuchuje mimo persist.adb.tcp.port=5555 (Android 12 adbd go nie czyta); trzeba `adb -s <SERIAL> tcpip 5555` przez USB. DHCP zmienił adres na 10.4.18.127.
