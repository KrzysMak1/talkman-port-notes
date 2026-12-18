# Lampa Hill: AE/AWB z lampa (E6c) - qccamcore8992.sys (Windows 10 Mobile)

**NIE 1:1 z Windows:** wartosci progu AUTO i red-eye nie odczytane; to co oznaczono HIPOTEZA nie ma dowodu. Wzory potwierdzone wykonaniem oryginalnych funkcji w Unicorn.

## 2. AUTO

* Nokia ELFS Config (0x53a238): gdy flaga cooldown (ELFS+0x358!=0, +0x35c==0) -> tryb lampy wymuszony na OFF (0x443680(...,1)); inaczej tryb z properties (OFF/AUTO/ON)
* AEC (biblioteka Qualcomm, aec_process_preview_and_video 0x645250): przy led_state==0 i nie-snapshot liczy aec+0x8f80 = aec_get_flash_mode (0x63c518)
* aec_get_flash_mode: stroboskop (aec+0x25c==1; tryb 2 lub AUTO i 0x63cef0) -> 2; LED: tryb ON(2) lub AUTO(1) i 0x63ceb4 -> 1; inaczej 0

* LED AUTO (0x63ceb4): **brak lampy gdy lux_idx < prog i led_state != 1; inaczej lampa**. Emulacja vs wzor: 60 probek, rozbieznosci 0.
* Dyspozytor 0x63c518: 96 kombinacji, rozbieznosci 0.
* Stroboskop xenon 0x63cef0 (NIE Hill): 1 gdy (g0_q8/snap_fps_q8) <= (cur_lines*256/(lines_per_frame*preview_fps_q8)) * cur_gain; g0 = pierwsza pozycja tabeli ekspozycji (aec+0x2a4); 400 probek, rozbieznosci 0.
* iFlashUseThreshold (DCC) = 250; hipoteza: = prog lux_idx.

| prog | lux_idx | led_state | lampa |
|---|---|---|---|
| 250 | 0 | 0 | nie |
| 250 | 100 | 0 | nie |
| 250 | 200 | 0 | nie |
| 250 | 249 | 0 | nie |
| 250 | 250 | 0 | TAK |
| 250 | 251 | 0 | TAK |
| 250 | 260 | 0 | TAK |
| 250 | 300 | 0 | TAK |
| 250 | 400 | 0 | TAK |
| 250 | 500 | 0 | TAK |

## 4. Preflash vs main

preflash i main uzywaja TYCH SAMYCH pradow B (cache 0x44478a po budzecie baterii przy 1. wywolaniu) - dowod: calib/hill-b-default.json setflash_end_to_end

koniec preflashu: >=4 klatek ORAZ >=3 klatki z luma w tolerancji (|luma - cel| <= aec+0x32c wokol aec+0x328) albo timeout z tabeli; potem 0x6459f8 przechodzi do main

| fps podgladu | timeout po klatkach | s |
|---|---|---|
| 30 | 49 | 1.63 |
| 24 | 40 | 1.67 |
| 15 | 26 | 1.73 |
| 10 | 19 | 1.9 |
| 7.5 | 15 | 2.0 |

Formula: aec_process_check_luma_settle (0x64469c): przy led_state=1 preflash konczy sie gdy (>=4 klatek i >=3 klatki z luma w tolerancji) ALBO timeout: licznik_klatek > 1,5*fps_preview + 3 ("LED pre-flash timeout!"); x z 0x63c0ec = aec_get_preview_fps = fps (gdy czas ekspozycji <= klatka) lub fps*linie_na_klatke/linie_ekspozycji (emulacja 0x64469c vs wzor: rozbieznosci 0 na 600 przypadkach).

## 3. Red-eye

**NIE UZYSKANE.** liczba impulsow = tuning+0x65dc + 1 (gdy +0x65dc >= 0), ON = +0x65e8 ms, OFF = +0x65e0 ms, potem 300 ms. Powod: DCC wlasciciela (hardware 21 komponentow, image_processing 21) nie zawiera pol red-eye (zadne z 63+ nazw AEC komponentu 6 ani innych); immediate 0x65d8/0x65dc/0x65e0/0x65e8 wystepuja w kodzie TYLKO w odczycie 0x41e2dc (movw 0x41e352..0x41e36c) - struktura tuningu jest wypelniana blokowo/posrednio (dostawca ITuningDataAlg), nie znaleziono zapisu; wartosci domyslne konstruktora nieznane (NIE zakladac 0 ani wlaczenia)

## 5. AWB/LSC

{"iFlashDesaturationStrength": 0, "iFlashColorFaultDesaturationStrength": 0, "iNVMSensFlashCorrection": [255, 0], "iNofLSCGrids": 8, "iCieIlluminants_LSC": [6, 5, 3, 18, 19, 0, 20, 22], "iNVMIlluminantMapIndex": [1, 1, 1, 0, 0, 0, 0, 1], "iNVMDataUsedWithLSC": 1, "iCieIlluminants_CCM": [0, 3, 6, 11, 18, 19, 20]}

8 siatek LSC (20x15) dla iluminantow [6,5,3,18,19,0,20,22]; ID 5 i 22 wystepuja tylko w LSC (nie w CCM [0,3,6,11,18,19,20]) - kandydaci na tablice lampy (HIPOTEZA); NumberOfFlashLSCTables siedzi w blobie LSC.Tuning (186 B, 0x469a10/0x46a124) - nie wyodrebniony
