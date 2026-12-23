# W13b: potrzeby danych dla 41 grup z W13/tests/analiza/luki.tsv

Źródła: H = HAL (tag hal/jpeg, co wynik/zdjęcie), A = AF (tag af, co ramkę BF), E = AE (tag ae, co ramkę statystyk),
K = ACK sensora (tag ack, co zapis CCI), I = nowe: listy rejestrów/DMI VFE i zdarzenia EPOCH0/REG_UPDATE (tag isp,
każde ioctl reg_cfg; treść przy zmianie), C = nowe: pakiety CPP (tag cpp, każdy pakiet; treść przy zmianie),
F = nowe: pełna siatka BG (co N klatek i przy zdjęciu), G = nowe: żyroskop (tag gyro), L = logcat, Z = zdjęcia/wideo,
R = działanie ręczne właściciela. Kategoria „po sesji”: TAK / CZĘŚĆ / NIE.

| Grupa | Potrzebne wielkości | Skąd i jak często | Co ją zamyka | Po sesji |
|---|---|---|---|---|
| 25 R1-4,6 | stan enforcing, transport | getenforce, L; raz | praca przy enforcing | NIE (tu permissive; osobny test) |
| 8,25 R5,7 | twarze + klatka LSC, banki LSC | H co wynik, I co zmianę | replay FD na tej samej klatce, tabela zgodna z 0x4d5420 | CZĘŚĆ (bank i treść z I; replay FD wymaga obrazu klatki) |
| 25,26 R8-11 | czas żądania, SOF, ekspozycja, EXIF | H, I; co klatkę | czas otwarcia migawki | NIE (bez pomiaru optycznego); czasy programowe TAK |
| 7,8,12,25 | zysk AWB, siatka LSC z DMI, preset | E, I | LSC z DMI = siatka z oryginału dla presetu i sceny | TAK (treść); porównanie z solverem = analizator |
| 14a | AG, DG, DG ISP, WB, CCM, demux | E, I co klatkę | macierz efektywna z rejestrów = Q8 oryginału | TAK |
| 14b | kolejność YBoost w Windows | - | dowód w binariach Windows | NIE (telefon nie pomoże) |
| 1,2 | ET/AG/DG, shift, klatka zatrzaśnięcia, błysk | K co zapis, I EPOCH0, E/F co klatkę, H flash_state | skok jasności BG w klatce N+2 od zapisu; DG ISP w tej klatce | CZĘŚĆ (Embedded Data nie ma; zastępuje odpowiedź BG) |
| 3,6 | BG/BHIST kolejnych klatek, wynik AWB, zyski | E, F, H | replay Unicorn: te same skip i zyski | TAK (dane); harness w kroku 5 |
| 4,7 | prostokąty twarzy przed/po PP, AE/AWB | H co wynik | ROI zgodne z przeliczeniem oryginału dla >=2 osób | CZĘŚĆ (op21 tylko z oryginału; potrzebne 2 osoby) |
| 5,8,30 | RAW płaskiej planszy, oba tryby, ISO, temperatura | Z (DNG), E | profil winiety i baza ISO z RAW | CZĘŚĆ (R: płaska plansza; RAW przodu z aparatu) |
| 8,11,12 | score RGBC, seria SOF, LSC | E/F, I | score z oryginału na tych samych statystykach | CZĘŚĆ (score liczy replay, port go nie loguje) |
| 8,25 ton | wejścia ekspozycji HDR, historia sensora | Z (arcdump), K | zgodność tonu z Icaros | CZĘŚĆ (arcdump tylko pojedyncza klatka) |
| 9,10 | BF, fazy, soczewka, ruch, AEC | A co ramkę, G, H | przebieg faz zgodny z replay oryginału | TAK bez AE+40/echo BF z jądra |
| 9,32 | okno BF i crop w VFE, zoom | I, A, H | rejestry okna BF zgodne z zoom/cropem | TAK (rejestry z I) |
| 13 | rejestry WB40/CC40 na SOF | I (listy + EPOCH0) | para WB/CC przypisana do klatki i równa oczekiwanej | TAK |
| 14c | NV12 przed/po ISP | - | zrzut R16 przed draw | NIE (brak haka bez zmiany drogi obrazu; Z porównawcze) |
| 15,16,18 | gamma DMI, ToneIdx, Y16 | I, E | tabele gamma w czasie zgodne z replay | CZĘŚĆ (gamma TAK; settings+0x70 i Y16 źródłowe NIE) |
| 17,N1-5 | tabele LTM, bank, moment przełączenia | I | bank i treść LTM stałe w obu VFE na klatce | TAK (programowane; odczyt sprzętowy banku NIE) |
| 19 | LA40 bank i SOF | I | PIX i LA dla tego samego SOF | TAK (programowane) |
| 20,N1-6 | rejestry BPC/BCC/ABCC | I | mapa rejestrów = tabela 0x440 | CZĘŚĆ (lista wad sensora niedostępna) |
| 21-23,N1-7 | ASF, WNR per strumień | C co pakiet | rejestry pakietu = chromatix/oryginał dla ISO | TAK |
| 21-23,N1-8 | TNR, CDS, ruch | C, G; R: ETW w Windows | rejestry TNR = oczekiwane dla ruchu | CZĘŚĆ (bez ETW i UV) |
| 25,28 | shift CCI, N+2, DG ISP, temperatura, EXIF | K, I, E/F, H, L | opóźnienie zapisu do odpowiedzi BG | CZĘŚĆ (odczyt zatrzaśniętego shift z Embedded Data NIE) |
| 25,32 | kadr 4:3 i 16:9 | Z + R: ta sama plansza w Windows | ten sam kadr | CZĘŚĆ (potrzebne zdjęcia z Windows) |
| 26 A1 | ring, lag, presja pamięci | H, L, Z | czasy programowe | CZĘŚĆ (zegar optyczny ręczny) |
| 26 A2/A3 | czasy prewarm, termika | H/jpeg stage, strefy termiczne w skrypcie | seria zimna i ciepła | TAK |
| 26 A4 | oś zdarzeń JPEG | jpeg stage, L demona | czasy etapów kompletne | CZĘŚĆ (enkoder sprzętowy tylko z logu) |
| 29 E7 | prąd, optyka, NVM | dumpsys/sysfs prądu w skrypcie | pomiar elektryczny/optyczny | NIE (bez przyrządów); liczniki sterownika TAK |
| 29 F6 | B-table, widmo LED | H, E | widmo | NIE (spektrometr) |
| 29 F6/F9 | AUTO 393, preflash | H, E/F, K | decyzja błysku zgodna z replay; lux | CZĘŚĆ (lux i impulsy optyczne ręcznie) |
| 27,H2 | żyroskop z czasem, SOF, żądania OIS | G (~200 Hz), I EPOCH0, A (OIS) | znaki/opóźnienie gyro z korelacji z przesunięciem obrazu | CZĘŚĆ (stan/pozycja soczewki OIS wymaga jądra) |
| N2/13 | INCK, DPCM, tryby | L jądra, I | CSI/PLL z jądra | CZĘŚĆ (pomiar PLL NIE) |
| 7 | preset 5 | R: UI Windows | wybór w Windows | NIE |
| 22,23 | aktywny profil ASF przodu | C (identity, rejestry ASF) | profil rozpoznany po treści | TAK |
| 24,28 | pary DNG/RAW dla ISO i temperatur | Z (DNG), E, L temperatura | NoiseProfile/BlackLevel zgodne | CZĘŚĆ (R: serie DNG) |
| N1-2,14 | wejście enkodera wideo | Z (wideo) | zakres/macierz z pliku | CZĘŚĆ (zrzutu wejścia brak; analiza pliku) |
| 30 | orientacja, lustro | Z + R | porównanie plansz | CZĘŚĆ (ocena właściciela) |
| 31 | pierwsze 10 SOF, drop | I EPOCH0, L jądra, H | czasy SOF bez dziur | TAK |
| 33 | pierwsza próbka wideo | Z, H | czas pierwszej próbki | TAK |
| diag,34,35 | RSS, termika, klastry | skrypt: co 2 s | przebieg w czasie | TAK |
| W13 | spust w CAF, brak zdjęcia | A, H, jpeg | ciąg żądanie -> JPEG kompletny | TAK (jeśli błąd się powtórzy) |

## Czego nie da się pobrać i czym to zastąpić

- Embedded Data sensora (zatrzaśnięte ET/AG/shift/licznik klatek): wymaga osobnego strumienia RDI
  (CSID/ISPIF/VFE i konfiguracji demona), to nie jest „minimalny odczyt” w jądrze. Zastępstwo: ACK zapisu CCI
  + EPOCH0 + skok jasności siatki BG (klatka, w której ekspozycja zadziałała).
- Stan i pozycja soczewki OIS (BU24210): tylko przez I2C w jądrze. Zastępstwo: żądania OIS z mostu AF,
  próbki żyroskopu i pomiar na obrazie.
- Odczyt sprzętowy banków DMI: zastępstwo - treść wszystkich list rejestrów wysłanych do sterownika VFE.
- Osobnego obrazu jądra w W13b nie ma.
