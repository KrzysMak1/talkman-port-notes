# Przełączniki stosu aparatu v21 i v22

269 nazw z kodu, plików prop, łatek i napisów ELF. Nazwy z binariów mogą należeć do nieużywanego wariantu dostawcy. Nieustalone pola wymagają prześledzenia odwołania w źródle lub ELF. „—” w getprop oznacza brak nazwy w zapisanym zrzucie. „—” w planie oznacza brak planowanej nastawy w plikach ROM. Plan opiera się na v21 i opisanych decyzjach dla v22. Pełne ścieżki z numerami linii lub offsetami zawiera [properties.tsv](properties.tsv).

| Właściwość | Znaczenie | Wartości | Domyślna w kodzie | v21 getprop | v21 plik prop | v22 plan | Zależności / konflikt / build / kernel | Runda |
| --- | --- | --- | --- | --- | --- | --- | --- | --- |
| camera.is_type | Przełączenie typu IS odczytywane w HAL3 | liczba | 0 | — | — | — | Clark EIS2 w kontrolowanej próbie; zapisać faktyczny isType | re8/eiswarp |
| debug.camera.af_fullsweep | Literał ELF; działanie na tej ścieżce nieustalone | nieustalone | nieustalony | — | — | — | — | v21 → odnośnik źródłowy |
| debug.camera.asd.portrait | Literał ELF; działanie na tej ścieżce nieustalone | nieustalone | nieustalony | — | — | — | — | v21 → odnośnik źródłowy |
| debug.stagefright.talkmanavc | Ścieżka wyboru enkodera AVC Talkman | 0/1 | 0 | 1 | 1 | 1 | Aparat i StagefrightRecorder | re7 |
| persist.camera.CDS | Podpróbkowanie chromy | off/on/auto w HAL1, Off/On/Auto w HAL3 | on w HAL1, Auto w HAL3 | — | — | — | Sprawdza możliwości CDS strumienia | v21 HAL Qualcomm |
| persist.camera.HAL3.enabled | Wybór HAL3 | 0/1 | 1 | 1 | 1 | 1 | Stos Camera2 | HAL |
| persist.camera.ae.fd.enable | Literał ELF; działanie na tej ścieżce nieustalone | nieustalone | nieustalony | — | — | — | — | v21 → odnośnik źródłowy |
| persist.camera.af.mbs | Literał ELF; działanie na tej ścieżce nieustalone | nieustalone | nieustalony | — | — | — | — | v21 → odnośnik źródłowy |
| persist.camera.ais.debug_mask | Literał ELF; działanie na tej ścieżce nieustalone | nieustalone | nieustalony | — | — | — | — | v21 → odnośnik źródłowy |
| persist.camera.ais.force_ll | Literał ELF; działanie na tej ścieżce nieustalone | nieustalone | nieustalony | — | — | — | — | v21 → odnośnik źródłowy |
| persist.camera.ais.hdr | Literał ELF; działanie na tej ścieżce nieustalone | nieustalone | nieustalony | — | — | — | — | v21 → odnośnik źródłowy |
| persist.camera.auto.hdr.enable | Automatyczny HDR dostawcy | enable/disable | disable | — | — | — | HAL1 i zdolności sensorów | v21 HAL Qualcomm |
| persist.camera.batchcount | Liczba klatek w buforze zbiorczym | liczba | 0 | — | — | — | Obsługiwane konfiguracje wysokiej liczby klatek | v21 HAL Qualcomm |
| persist.camera.bf_scale_factor | Literał ELF; działanie na tej ścieżce nieustalone | nieustalone | nieustalony | — | — | — | — | v21 → odnośnik źródłowy |
| persist.camera.cal.af | Literał ELF; działanie na tej ścieżce nieustalone | nieustalone | nieustalony | — | — | — | — | v21 → odnośnik źródłowy |
| persist.camera.cal.awb | Literał ELF; działanie na tej ścieżce nieustalone | nieustalone | nieustalony | — | — | — | — | v21 → odnośnik źródłowy |
| persist.camera.cal.dp | Literał ELF; działanie na tej ścieżce nieustalone | nieustalone | nieustalony | — | — | — | — | v21 → odnośnik źródłowy |
| persist.camera.cal.dump | Literał ELF; działanie na tej ścieżce nieustalone | nieustalone | nieustalony | — | — | — | — | v21 → odnośnik źródłowy |
| persist.camera.cal.lsc | Literał ELF; działanie na tej ścieżce nieustalone | nieustalone | nieustalony | — | — | — | — | v21 → odnośnik źródłowy |
| persist.camera.continuous.iso | Wymuszenie numerycznego ISO w HAL1 | liczba lub pusta | pusta | — | — | — | HAL1 i zakres sensora | v21 HAL Qualcomm |
| persist.camera.cool_flash_cur | Literał ELF; działanie na tej ścieżce nieustalone | nieustalone | nieustalony | — | — | — | — | v21 → odnośnik źródłowy |
| persist.camera.cool_preflash | Literał ELF; działanie na tej ścieżce nieustalone | nieustalone | nieustalony | — | — | — | — | v21 → odnośnik źródłowy |
| persist.camera.cpp.debug.mask | Maska logowania CPP | liczba | nieustalony | 1 | 1 | 1 | Konfiguracja v21; patrz offset ELF | CPP |
| persist.camera.ducati.dpcm | Dekodowanie Ducati DPCM | 0/1 | 1 | (pusta) | — | — | Ustawienia CSI przodu | Ducati |
| persist.camera.ducati.lanes | Pakowana konfiguracja linii CSI Ducati | liczba | 0x4320 | — | — | — | Test zależny od połączeń sprzętu | Ducati |
| persist.camera.ducati.mask | Maska linii CSI Ducati | liczba | 0x7 | — | — | — | Test zależny od połączeń sprzętu | Ducati |
| persist.camera.ducati.settle | Czas settle dla CSI Ducati | liczba | 0x1b | — | — | — | Test zależny od profilu sprzętu | Ducati |
| persist.camera.dumpimg | Zrzut ramek wybranych typów, m.in. JPEG | maska dziesiętna, typ w dolnym bajcie, pomijanie w następnym, liczba w górnym słowie | 0 | — | — | — | HAL1, zapis diagnostyczny poza folderem serii | v21 HAL Qualcomm |
| persist.camera.dumpmetadata | Zrzut metadanych kamer | 0 wyłącza, wartość niezerowa uruchamia | 0 | — | — | — | Kanał metadanych i ograniczenia trybu | v21 HAL Qualcomm |
| persist.camera.eis.enable | Przełącznik elektronicznej stabilizacji | 0/1 | 0 | 1 | 1 | 1 | Flaga strumienia DIS oraz Clark/EIS | EIS |
| persist.camera.enable_vpu | Literał ELF; działanie na tej ścieżce nieustalone | nieustalone | nieustalony | — | — | — | — | v21 → odnośnik źródłowy |
| persist.camera.exif.rotation | Orientacja przez EXIF w HAL1 | on/off | off | — | — | — | Tor JPEG HAL1 | v21 HAL Qualcomm |
| persist.camera.eztune.enable | Literał ELF; działanie na tej ścieżce nieustalone | nieustalone | nieustalony | — | — | — | — | v21 → odnośnik źródłowy |
| persist.camera.facedetect | Nadpisanie trybu detekcji twarzy aparatu | -1 aplikacja, 0 OFF, 1 SIMPLE, 2 FULL | -1 | — | — | — | HAL3 i obsługa sensora | v21 HAL Qualcomm |
| persist.camera.fastaec | Literał ELF; działanie na tej ścieżce nieustalone | nieustalone | nieustalony | — | — | — | — | v21 → odnośnik źródłowy |
| persist.camera.fd.dump | Literał ELF; działanie na tej ścieżce nieustalone | nieustalone | nieustalony | — | — | — | — | v21 → odnośnik źródłowy |
| persist.camera.feature.cac | Korekcja aberracji chromatycznej przez tor dostawcy | 0/1 | 0 | — | — | — | Sprawdza możliwość CAC | v21 HAL Qualcomm |
| persist.camera.feature.restart | Wczesny restart wizjera w HAL1 | 0/1 | 0 | — | — | — | HAL1 | v21 HAL Qualcomm |
| persist.camera.feature.shutter | Przełącznik powiadomienia migawki HAL1 | 0/1 | 0 | — | — | — | HAL1 | v21 HAL Qualcomm |
| persist.camera.global.debug | Globalny poziom logowania QCamera | liczba nieujemna | 0 | 0 | — | — | QCamera | v21 HAL Qualcomm |
| persist.camera.gyro.android | Literał ELF; działanie na tej ścieżce nieustalone | nieustalone | nieustalony | — | — | — | — | v21 → odnośnik źródłowy |
| persist.camera.hal.debug | Poziom logowania HAL QCamera | liczba nieujemna | 0 | 0 | — | — | QCamera | v21 HAL Qualcomm |
| persist.camera.hal3.prv.feature | Maska cech postprocessingu wizjera w HAL3 | 0 lub ciąg 0x… | 0 | — | — | — | Zgodna maska i strumień preview | v21 HAL Qualcomm |
| persist.camera.hdr.outcrop | Kadrowanie wyjścia HDR przez HAL1 | enable/disable | disable | — | — | — | HDR HAL1 | v21 HAL Qualcomm |
| persist.camera.hdr_yuvdump | Literał ELF; działanie na tej ścieżce nieustalone | nieustalone | nieustalony | — | — | — | — | v21 → odnośnik źródłowy |
| persist.camera.hfr.enable | Publikacja wspieranych konfiguracji HFR | 0 wyłącza, niezerowe włącza | 0 | — | — | — | HAL3, niepusta lista kamer | v21 HAL Qualcomm |
| persist.camera.imglib.bsgc | Literał ELF; działanie na tej ścieżce nieustalone | nieustalone | nieustalony | — | — | — | — | v21 → odnośnik źródłowy |
| persist.camera.imglib.cac.dump | Literał ELF; działanie na tej ścieżce nieustalone | nieustalone | nieustalony | — | — | — | — | v21 → odnośnik źródłowy |
| persist.camera.imglib.cf.ver | Literał ELF; działanie na tej ścieżce nieustalone | nieustalone | nieustalony | — | — | — | — | v21 → odnośnik źródłowy |
| persist.camera.imglib.dump | Literał ELF; działanie na tej ścieżce nieustalone | nieustalone | nieustalony | — | — | — | — | v21 → odnośnik źródłowy |
| persist.camera.imglib.face_all | Literał ELF; działanie na tej ścieżce nieustalone | nieustalone | nieustalony | — | — | — | — | v21 → odnośnik źródłowy |
| persist.camera.imglib.face_sw | Literał ELF; działanie na tej ścieżce nieustalone | nieustalone | nieustalony | — | — | — | — | v21 → odnośnik źródłowy |
| persist.camera.imglib.hdr.dump | Literał ELF; działanie na tej ścieżce nieustalone | nieustalone | nieustalony | — | — | — | — | v21 → odnośnik źródłowy |
| persist.camera.imglib.logs | Literał ELF; działanie na tej ścieżce nieustalone | nieustalone | nieustalony | — | — | — | — | v21 → odnośnik źródłowy |
| persist.camera.imglib.stillmore | Liczba klatek do StillMore | liczba | 0 | — | — | — | Ograniczenia liveshot/ImgLib | v21 HAL Qualcomm |
| persist.camera.imglib.tp.effect | Literał ELF; działanie na tej ścieżce nieustalone | nieustalone | nieustalony | — | — | — | — | v21 → odnośnik źródłowy |
| persist.camera.imglib.tp.mask | Literał ELF; działanie na tej ścieżce nieustalone | nieustalone | nieustalony | — | — | — | — | v21 → odnośnik źródłowy |
| persist.camera.imglib.tp.power | Literał ELF; działanie na tej ścieżce nieustalone | nieustalone | nieustalony | — | — | — | — | v21 → odnośnik źródłowy |
| persist.camera.imx230.15fps | Literał ELF; działanie na tej ścieżce nieustalone | nieustalone | nieustalony | — | — | — | — | v21 → odnośnik źródłowy |
| persist.camera.imx230.4k_all | Literał ELF; działanie na tej ścieżce nieustalone | nieustalone | nieustalony | — | — | — | — | v21 → odnośnik źródłowy |
| persist.camera.imx230.new_4k | Literał ELF; działanie na tej ścieżce nieustalone | nieustalone | nieustalony | — | — | — | — | v21 → odnośnik źródłowy |
| persist.camera.is_type | Typ IS jako parametr trwały dostawcy | liczba | 4 | 4 | 4 | 4 | Osobno od camera.is_type w HAL3 | EIS |
| persist.camera.isp.buf_cnt | Literał ELF; działanie na tej ścieżce nieustalone | nieustalone | nieustalony | — | — | — | — | v21 → odnośnik źródłowy |
| persist.camera.isp.cac_disable | Literał ELF; działanie na tej ścieżce nieustalone | nieustalone | nieustalony | — | — | — | — | v21 → odnośnik źródłowy |
| persist.camera.isp.dualisp | Literał ELF; działanie na tej ścieżce nieustalone | nieustalone | nieustalony | — | — | — | — | v21 → odnośnik źródłowy |
| persist.camera.isp.dump | Literał ELF; działanie na tej ścieżce nieustalone | nieustalone | nieustalony | — | — | — | — | v21 → odnośnik źródłowy |
| persist.camera.isp.dump_cnt | Literał ELF; działanie na tej ścieżce nieustalone | nieustalone | nieustalony | — | — | — | — | v21 → odnośnik źródłowy |
| persist.camera.isp.ltm_disable | Literał ELF; działanie na tej ścieżce nieustalone | nieustalone | nieustalony | — | — | — | — | v21 → odnośnik źródłowy |
| persist.camera.isp.offregdump | Literał ELF; działanie na tej ścieżce nieustalone | nieustalone | nieustalony | — | — | — | — | v21 → odnośnik źródłowy |
| persist.camera.isp.regdump | Literał ELF; działanie na tej ścieżce nieustalone | nieustalone | nieustalony | — | — | — | — | v21 → odnośnik źródłowy |
| persist.camera.jpeg_burst | Zezwolenie na kodowanie JPEG w serii | 0 lub dodatnia | 0 | — | — | — | HAL1 bez save-processing | v21 HAL Qualcomm |
| persist.camera.kpi.debug | Literał ELF; działanie na tej ścieżce nieustalone | nieustalone | nieustalony | — | — | — | — | v21 → odnośnik źródłowy |
| persist.camera.led.on.period | Limit świecenia LED w serii | ms, niedodatnia oznacza 300 ms | 0 | — | — | — | HAL1, tor serii | v21 HAL Qualcomm |
| persist.camera.led.rerdbg | Literał ELF; działanie na tej ścieżce nieustalone | nieustalone | nieustalony | — | — | — | — | v21 → odnośnik źródłowy |
| persist.camera.log3a | Literał ELF; działanie na tej ścieżce nieustalone | nieustalone | nieustalony | — | — | — | — | v21 → odnośnik źródłowy |
| persist.camera.longshot.save | Tryb zapisu w serii Longshot | 0 lub dodatnia | 0 | — | — | — | HAL1 | v21 HAL Qualcomm |
| persist.camera.longshot.stages | Liczba stopni bufora serii | 1–3 lub 0 jako automatyczne | 0 | — | — | — | HAL1 Longshot | v21 HAL Qualcomm |
| persist.camera.lowlight-clamp | Literał ELF; działanie na tej ścieżce nieustalone | nieustalone | nieustalony | — | — | — | — | v21 → odnośnik źródłowy |
| persist.camera.ltm.noip | Literał ELF; działanie na tej ścieżce nieustalone | nieustalone | nieustalony | — | — | — | — | v21 → odnośnik źródłowy |
| persist.camera.ltm.out | Literał ELF; działanie na tej ścieżce nieustalone | nieustalone | nieustalony | — | — | — | — | v21 → odnośnik źródłowy |
| persist.camera.ltm.overlap | Literał ELF; działanie na tej ścieżce nieustalone | nieustalone | nieustalony | — | — | — | — | v21 → odnośnik źródłowy |
| persist.camera.ltm.sw | Literał ELF; działanie na tej ścieżce nieustalone | nieustalone | nieustalony | — | — | — | — | v21 → odnośnik źródłowy |
| persist.camera.mbs.cfg | Literał ELF; działanie na tej ścieżce nieustalone | nieustalone | nieustalony | — | — | — | — | v21 → odnośnik źródłowy |
| persist.camera.mbs.grid | Literał ELF; działanie na tej ścieżce nieustalone | nieustalone | nieustalony | — | — | — | — | v21 → odnośnik źródłowy |
| persist.camera.mem.usecache | Pamięć buforów ION z cache | 0 lub niezerowa | 0 | — | — | — | Alokator HAL | v21 HAL Qualcomm |
| persist.camera.mem.usepool | Ponowne użycie puli buforów | 0/1 | 1 | — | — | — | Alokator HAL | v21 HAL Qualcomm |
| persist.camera.mobicat | Metadane diagnostyczne Qualcomm do obrazu | liczba | 0 | — | — | — | HAL1 Mobicat | v21 HAL Qualcomm |
| persist.camera.mot_exp | Literał ELF; działanie na tej ścieżce nieustalone | nieustalone | nieustalony | — | — | — | — | v21 → odnośnik źródłowy |
| persist.camera.mot_gain | Literał ELF; działanie na tej ścieżce nieustalone | nieustalone | nieustalony | — | — | — | — | v21 → odnośnik źródłowy |
| persist.camera.motexp_update | Literał ELF; działanie na tej ścieżce nieustalone | nieustalone | nieustalony | — | — | — | — | v21 → odnośnik źródłowy |
| persist.camera.multi_pass | Dodatkowy reprocess przy zoomie ZSL | 0 lub niezerowa | 0 | — | — | — | HAL1, ZSL i zoom | v21 HAL Qualcomm |
| persist.camera.no-display | Tryb bez prezentowania wizjera | 0 lub niezerowa | 0 | — | — | — | HAL1 | v21 HAL Qualcomm |
| persist.camera.nsd.sat_rat_th | Literał ELF; działanie na tej ścieżce nieustalone | nieustalone | nieustalony | — | — | — | — | v21 → odnośnik źródłowy |
| persist.camera.nsd.sy_sat_rat_th | Literał ELF; działanie na tej ścieżce nieustalone | nieustalone | nieustalony | — | — | — | — | v21 → odnośnik źródłowy |
| persist.camera.nsd.sy_scene_th | Literał ELF; działanie na tej ścieżce nieustalone | nieustalone | nieustalony | — | — | — | — | v21 → odnośnik źródłowy |
| persist.camera.nsd.zone_cnt_ns_th | Literał ELF; działanie na tej ścieżce nieustalone | nieustalone | nieustalony | — | — | — | — | v21 → odnośnik źródłowy |
| persist.camera.offlineraw | Przetwarzanie offline RAW | 0 lub dodatnia | 0 | — | — | — | HAL1, RDI albo raw_yuv | v21 HAL Qualcomm |
| persist.camera.ois.disable | Wyłączenie optycznej stabilizacji w HAL3 | 0 lub niezerowa | 0 | — | — | — | OIS i obsługiwane sesje | v21 HAL Qualcomm |
| persist.camera.ois.video | Polityka OIS dla wideo | 0/1 | 1 | — | — | — | HAL3, potrzeba wsparcia aktuatora | v21 HAL Qualcomm |
| persist.camera.opt.livepic | Wybór zoptymalizowanej wielkości zdjęcia w trakcie nagrania | 0 lub dodatnia | 1 | — | — | — | HAL1 Liveshot | v21 HAL Qualcomm |
| persist.camera.pdaf.bf_enable | Literał ELF; działanie na tej ścieżce nieustalone | nieustalone | nieustalony | — | — | — | — | v21 → odnośnik źródłowy |
| persist.camera.pdaf.blob | Literał ELF; działanie na tej ścieżce nieustalone | nieustalone | nieustalony | — | — | — | — | v21 → odnośnik źródłowy |
| persist.camera.pdaf.debug_mask | Literał ELF; działanie na tej ścieżce nieustalone | nieustalone | nieustalony | — | — | — | — | v21 → odnośnik źródłowy |
| persist.camera.pdaf.enable | Natywne PDAF Clark | 0/1 | 0 | 1 | 1 | 1 | Tył; trasa DT36; wyłączyć z pdafbottom w próbie bazowej | camera-re9-20261204/pdaf2/README.md, re3/pdaf2 |
| persist.camera.pdaf.sat_rat_th | Literał ELF; działanie na tej ścieżce nieustalone | nieustalone | nieustalony | — | — | — | — | v21 → odnośnik źródłowy |
| persist.camera.pdaf.stability_enable | Literał ELF; działanie na tej ścieżce nieustalone | nieustalone | nieustalony | — | — | — | — | v21 → odnośnik źródłowy |
| persist.camera.pdaf.std_thold | Literał ELF; działanie na tej ścieżce nieustalone | nieustalone | nieustalony | — | — | — | — | v21 → odnośnik źródłowy |
| persist.camera.pdaf_arm | Literał ELF; działanie na tej ścieżce nieustalone | nieustalone | nieustalony | — | — | — | — | v21 → odnośnik źródłowy |
| persist.camera.pdaf_dump | Literał ELF; działanie na tej ścieżce nieustalone | nieustalone | nieustalony | — | — | — | — | v21 → odnośnik źródłowy |
| persist.camera.pdaf_lib_force_old_algo | Literał ELF; działanie na tej ścieżce nieustalone | nieustalone | nieustalony | — | — | — | — | v21 → odnośnik źródłowy |
| persist.camera.pdaf_logging | Literał ELF; działanie na tej ścieżce nieustalone | nieustalone | nieustalony | — | — | — | — | v21 → odnośnik źródłowy |
| persist.camera.pdaf_meanth0 | Literał ELF; działanie na tej ścieżce nieustalone | nieustalone | nieustalony | — | — | — | — | v21 → odnośnik źródłowy |
| persist.camera.pdaf_meanth1 | Literał ELF; działanie na tej ścieżce nieustalone | nieustalone | nieustalony | — | — | — | — | v21 → odnośnik źródłowy |
| persist.camera.pdaf_no_frac | Literał ELF; działanie na tej ścieżce nieustalone | nieustalone | nieustalony | — | — | — | — | v21 → odnośnik źródłowy |
| persist.camera.pdaf_no_rounding | Literał ELF; działanie na tej ścieżce nieustalone | nieustalone | nieustalony | — | — | — | — | v21 → odnośnik źródłowy |
| persist.camera.pdaf_no_upd_conf | Literał ELF; działanie na tej ścieżce nieustalone | nieustalone | nieustalony | — | — | — | — | v21 → odnośnik źródłowy |
| persist.camera.pdaf_old_confidence | Literał ELF; działanie na tej ścieżce nieustalone | nieustalone | nieustalony | — | — | — | — | v21 → odnośnik źródłowy |
| persist.camera.pdaf_profiling | Literał ELF; działanie na tej ścieżce nieustalone | nieustalone | nieustalony | — | — | — | — | v21 → odnośnik źródłowy |
| persist.camera.pdaf_test | Literał ELF; działanie na tej ścieżce nieustalone | nieustalone | nieustalony | — | — | — | — | v21 → odnośnik źródłowy |
| persist.camera.perflock.enable | Blokada wydajności dla sterownika aparatu | 0 lub niezerowa | 0 | — | — | — | HAL1 i interfejs perf | v21 HAL Qualcomm |
| persist.camera.pld.enable | Literał ELF; działanie na tej ścieżce nieustalone | nieustalone | nieustalony | — | — | — | — | v21 → odnośnik źródłowy |
| persist.camera.pld.sat_rat_th | Literał ELF; działanie na tej ścieżce nieustalone | nieustalone | nieustalony | — | — | — | — | v21 → odnośnik źródłowy |
| persist.camera.pld.sy_sat_rat_th | Literał ELF; działanie na tej ścieżce nieustalone | nieustalone | nieustalony | — | — | — | — | v21 → odnośnik źródłowy |
| persist.camera.pld.sy_scene_off | Literał ELF; działanie na tej ścieżce nieustalone | nieustalone | nieustalony | — | — | — | — | v21 → odnośnik źródłowy |
| persist.camera.pld.sy_scene_on | Literał ELF; działanie na tej ścieżce nieustalone | nieustalone | nieustalony | — | — | — | — | v21 → odnośnik źródłowy |
| persist.camera.pld.zone_cnt_pl_off | Literał ELF; działanie na tej ścieżce nieustalone | nieustalone | nieustalony | — | — | — | — | v21 → odnośnik źródłowy |
| persist.camera.pld.zone_cnt_pl_on | Literał ELF; działanie na tej ścieżce nieustalone | nieustalone | nieustalony | — | — | — | — | v21 → odnośnik źródłowy |
| persist.camera.pld.zone_cnt_sy_scene_th | Literał ELF; działanie na tej ścieżce nieustalone | nieustalone | nieustalony | — | — | — | — | v21 → odnośnik źródłowy |
| persist.camera.preview_raw | Zrzut RAW z wizjera | 0 lub dodatnia | 0 | — | — | — | Kompatybilny bufor i zapis diagnostyczny | v21 HAL Qualcomm |
| persist.camera.raw.debug.dump | Diagnostyka RAW według flagi backendu | liczba | 0 | — | — | — | QCamera | v21 HAL Qualcomm |
| persist.camera.raw.dump | Zrzuty RAW z toru aparatu | liczba | 0 | — | — | — | HAL1 i HAL3, zapis diagnostyczny | v21 HAL Qualcomm |
| persist.camera.raw.format | Format RAW dawcy | liczba z enum CAM_FORMAT | 16 | — | — | — | HAL1, wewnętrzny kod ustawia również 18 | v21 HAL Qualcomm |
| persist.camera.raw.packdiag | Ślad formatu pakowania RAW | pusta/TOKEN | pusta | 0 | — | pusta | Oddzielić od zrzutu RAW | HAL3 |
| persist.camera.raw_yuv | Obsługa strumienia RAW/YUV w torze HAL1 | 0 lub dodatnia | 0 | — | — | — | HAL1 | v21 HAL Qualcomm |
| persist.camera.rdi.mode | Tor bezpośrednio z interfejsu RDI | enable/disable | disable | — | — | — | HAL1 | v21 HAL Qualcomm |
| persist.camera.retro.number | Liczba wcześniejszych ramek w serii | ≥0 | 0 | — | — | — | HAL1 Retro/ZSL | v21 HAL Qualcomm |
| persist.camera.saturationext | Literał ELF; działanie na tej ścieżce nieustalone | nieustalone | nieustalony | — | — | — | — | v21 → odnośnik źródłowy |
| persist.camera.sd.enable | Literał ELF; działanie na tej ścieżce nieustalone | nieustalone | nieustalony | — | — | — | — | v21 → odnośnik źródłowy |
| persist.camera.sd.sad | Literał ELF; działanie na tej ścieżce nieustalone | nieustalone | nieustalony | — | — | — | — | v21 → odnośnik źródłowy |
| persist.camera.secure.mode | Tryb chroniony aparatu | enable/disable | disable | — | — | — | HAL1 i wsparcie platformy | v21 HAL Qualcomm |
| persist.camera.sensor.debug | Literał ELF; działanie na tej ścieżce nieustalone | nieustalone | nieustalony | (pusta) | — | — | — | v21 → odnośnik źródłowy |
| persist.camera.set.afd | Tryb detekcji migotania światła dawcy | liczba z mapy AFD | 3 | — | — | — | HAL1, wpływa na anti-banding | v21 HAL Qualcomm |
| persist.camera.snap.format | Wybór formatu snapshot HAL1 | liczba, 1 wymusza NV61 | 0 | — | — | — | HAL1 i możliwości formatu | v21 HAL Qualcomm |
| persist.camera.snapshot.fd | Dołączenie danych detekcji twarzy do snapshot | 0/1 | 0 | — | — | — | HAL1 i aktywna detekcja | v21 HAL Qualcomm |
| persist.camera.snapshot.number | Liczba klatek w serii snapshot | liczba, minimum 1 po walidacji | 0 | — | — | — | HAL1 | v21 HAL Qualcomm |
| persist.camera.snapshot_raw | Zrzut RAW podczas snapshot | 0 lub dodatnia | 0 | — | — | — | HAL1 i tor RAW | v21 HAL Qualcomm |
| persist.camera.stats.af.paaf | Statystyki Phase Assisted Autofocus dostawcy | 0 lub niezerowa | 1 | — | — | — | HAL3, różne od talkman.pdafmotor | v21 HAL Qualcomm |
| persist.camera.stats.debug | Literał ELF; działanie na tej ścieżce nieustalone | nieustalone | nieustalony | (pusta) | — | — | — | v21 → odnośnik źródłowy |
| persist.camera.stats.debug.mask | Maska diagnostyki statystyk 3A | liczba | 0 | — | — | — | QCamera i backend 3A | v21 HAL Qualcomm |
| persist.camera.stats.test | Literał ELF; działanie na tej ścieżce nieustalone | nieustalone | nieustalony | — | — | — | — | v21 → odnośnik źródłowy |
| persist.camera.std_th0 | Literał ELF; działanie na tej ścieżce nieustalone | nieustalone | nieustalony | — | — | — | — | v21 → odnośnik źródłowy |
| persist.camera.std_th1 | Literał ELF; działanie na tej ścieżce nieustalone | nieustalone | nieustalony | — | — | — | — | v21 → odnośnik źródłowy |
| persist.camera.talkman.ackdiag | Ślad programów i potwierdzeń zapisów sensora | 0/1 | 0 | (pusta) | — | 0 | Test wymaga shimu sensor_ack; używać w krótkiej próbie | re5 sensor_ack |
| persist.camera.talkman.aecdiag | Diagnostyka natywnego i oryginalnego AE | 0/1 | 0 | 0 | — | 0 | windowsae | AEC |
| persist.camera.talkman.aecprobe | Sonda oryginalnego AE | 0/1 | 0 | 0 | — | 0 | worker AEC | AEC |
| persist.camera.talkman.afdiag | Ślad sterownika AF | 0/1 | 0 | 0 | — | 0 | windowsaf | re3/re5 AF |
| persist.camera.talkman.afframe | Łączenie BF z ramką i programem AF | 0/1 | 0 | 1 | 1 | 1 | windowsaf; wymagane dla aktywnej fazy PDAF | re3 |
| persist.camera.talkman.afhpf | Przekazanie miary wysokoprzepustowej do AF Windows | 0/1 | 0 | 1 | 1 | 1 | windowsaf | re3/re5 AF |
| persist.camera.talkman.afposture | Użycie orientacji przy AF | 0/shadow/1 | 0 | 1 | 1 | 1 | Akcelerometr i świeża próbka; osie i znak do pomiaru | re5 AF |
| persist.camera.talkman.afregions | ROI, dotyk i twarz w AF Windows | 0/1 | 0 | 1 | 1 | 1 | windowsaf oraz zgodny crop | re3 |
| persist.camera.talkman.afrgbcap | Przechwycenie wejścia RGB do walidacji AF | pusta/TOKEN | pusta | (pusta) | — | pusta | worker AF; jedynie lokalna diagnostyka | re3 AF |
| persist.camera.talkman.afvideocaf | AF ciągły w filmie | 0/1 | 0 | 1 | 1 | 1 | windowsaf i windowscaf | re3/re5 AF |
| persist.camera.talkman.arc_dng | Protokół v5 dla oryginalnego kodera DNG Windows | 0/1 | 0 | — | — | 1 | Wspólny z flagą aplikacji; zgodna usługa DNG. Plan wg zasady opcji ON, wymaga próby | R19 |
| persist.camera.talkman.arc_inputs | Przekazanie AG/DG i wejść do ARC | 0/1 | 0 | 1 | 1 | 1 | Worker ARC i zgodny protokół | re5/temp2 |
| persist.camera.talkman.arcawb | Przekazanie rekordu AWB i gamma do alternatywnej gałęzi ARC | 0/1 | 0 | 0 | — | 0 | Usługa ARC i ważny pakiet | ARC |
| persist.camera.talkman.arcdump | Zrzuty pakietów ARC w katalogu prywatnym | 0/1 | 0 | 0 | — | 0 | Wyłączyć przy testach czasu | ARC |
| persist.camera.talkman.arcpipe | Wybór ścieżki ARC | default/analyzer | pusta (analyzer) | — | — | analyzer | Wymagane przez próbę sensortemp2 | ARC/temp2 |
| persist.camera.talkman.bracketing | Most metadanych serii Rich Capture | 0/1 | 0 | 1 | 1 | 1 | Stos ARC i AE | ARC |
| persist.camera.talkman.cppreproc | CPP offline przy zdjęciu | 0/1 | 0 | 0 | 0 | 0 | 0 obowiązkowe; włączenie blokuje JPEG | v21 |
| persist.camera.talkman.detail | Historyczne odcięcie ASF w still przy obróbce ARC | 0/1 | 0 | 0 | 0 | 0 | Wyłączone przy winasf; quality/13 respektuje oba tryby ASF | re4/re8/detail2 |
| persist.camera.talkman.flashnative | Zostawia metering Clark dla rear Auto/On | 0/1 | 0 | — | — | 1 | windowsae=2; quality/14 zastępuje flash2/03 | camera-re11-20261205/quality/README.md, camera-re9-20261204/flash2/README.md, re9/flash2 |
| persist.camera.talkman.flashtrace | Ślad charakterystyki, START i wyniku lampy w HAL | 0/1 | 0 | — | — | 1 | Diagnostyka v22 | camera-re9-20261204/flash2/README.md, re9/flash2 |
| persist.camera.talkman.framediag | Znacznik serii diagnostyki ramek | pusta/TOKEN | pusta | 0 | — | pusta | Testy SOF i callbacku | HAL3 |
| persist.camera.talkman.fullraw | Pełna szerokość RAW tyłu | 0/1 | zależna od odbiorcy; wrapper 0 | 1 | 1 | 1 | windowsgeometry + longexp; architektura RAW/ARC | re5/modes |
| persist.camera.talkman.fullwbcap | Przechwycenie rekordu pełnego WB | pusta/TOKEN | pusta | (pusta) | — | pusta | Wymaga pełnego toru AWB; zrzut lokalny | AWB |
| persist.camera.talkman.gammacap | Przechwycenie paczki gamma | pusta/0/TOKEN | pusta | 0 | 0 | 0 | Diagnostyka AWB/ISP | re1 |
| persist.camera.talkman.gammadiag | Ślad gałęzi gamma | 0/1 | 0 | 0 | 0 | 0 | wingamma, wingammaauto lub gammabase | re1 |
| persist.camera.talkman.hillflash | Wybór Hill i stan ścieżki latarki | 0/1 | 0 | — | — | 0 w głównym v22; 1 w odrębnej próbie Hill | TALKMAN_HILL_FLASH i boot hill→hill2; końcowe rozpoznanie IC/READY | camera-re10-20261204/hill/README.md, camera-re10-20261204/hill2/README.md, re10/hill2 |
| persist.camera.talkman.ispackdiag | Ślad potwierdzenia ioctl VFE | 0/1 | 0 | 0 | — | 0 | Włączać do korelacji programu i ramki | ISP |
| persist.camera.talkman.ispgaincap | Korelacja gain ISP z programem i ramką | 0/1 | 0 | 0 | — | 1 | Zalecane z wingainstats w planie 8.2 | re8/gainstats |
| persist.camera.talkman.longexp | Otoczka długiej ekspozycji IMX230 | 0/1 | 0 | 1 | — | 1 | Wariant źródłowy dla re8–re10; biblioteka Clark o sprawdzonym ABI | sensor wrapper |
| persist.camera.talkman.lscdiag | Ślad korekcji LSC | 0/1 | 0 | 0 | 0 | 0 | Zgodna optyka i kalibracja | LSC |
| persist.camera.talkman.nativehal1 | Trasa aparatu przez HAL1 dla wspieranych klientów | 0/1 | 0 | 1 | 1 | 1 | CameraProviderManager; Aparat testuje Camera2 | v21 |
| persist.camera.talkman.ois | Sterowanie modułem stabilizacji | 0/1 | 0 | 1 | 1 | 1 | BU24210; winois włącza osobną politykę | re5 |
| persist.camera.talkman.ownercolor | Macierze CCM powiązane z kalibracją właściciela | 0/1 | 0 | 1 | 1 | 1 | wincolor, zgodne DCC/NVM oraz tabela; quality/12 aktywne tylko przy tym przełączniku | quality/README.md |
| persist.camera.talkman.ownernoise | Zmierzony NoiseProfile jednostki po dopasowaniu dostarczonych plików kalibracji | 0/1 | 0 | — | — | 1 | HAL3, pełna para DCC/NVM właściwego aparatu, odczyt przy otwarciu | camera-re11-20261205/quality/README.md, re11/quality |
| persist.camera.talkman.pdaf | Odczyt i przeliczenie fazy AF | 0/1 | 0 | 1 | 1 | 1 | Program tabel i istniejący routing DT36 | camera-re9-20261204/pdaf2/README.md, re3/re10/pdafall |
| persist.camera.talkman.pdafall | Konfiguracja 6 zgodnych trybów Clark PDAF | 0/1 | 0 | — | — | 1 | TALKMAN_PDAF_SENSOR_LAB; ma pierwszeństwo przed próbą pdafbottom; jądro PDAFALL opcjonalne dla śladu | camera-re10-20261204/pdafall/README.md, re10/pdafall |
| persist.camera.talkman.pdafbottom | Linia embedded w pojedynczym trybie | 0/1 | 0 | 1 | 1 | 1 | TALKMAN_PDAF_SENSOR_LAB; ścieżka re5 pod pdafprobe i bez pdafall | camera-re9-20261204/pdaf2/README.md, re5/pdaf2 |
| persist.camera.talkman.pdafcap | Lokalny zrzut ograniczonej liczby rekordów fazy | pusta/TOKEN | pusta | — | — | pusta | pdaf=1 i rzeczywiste rekordy | re3 |
| persist.camera.talkman.pdafdiag | Ślad planu tabel, odczytów i RDI | 0/1 | 0 | — | — | 1 | PDAF2 i opcjonalnie boot z talkman_pdaf_trace | camera-re9-20261204/pdaf2/README.md, re9/pdaf2 |
| persist.camera.talkman.pdafmotor | Sterowanie DAC na podstawie fazy | 0/1 | 0 | 1 | 1 | 1 w planie; 0 do walidacji fazy | pdaf+pdafprobe+afframe, zgodne BF i NVM, potwierdzony znak | re3/re10/pdafall |
| persist.camera.talkman.pdafprobe | Uzbrojenie sondy Clark i konfiguracji PDAF | 0/1 | 0 | 1 | 1 | 1 | TALKMAN_PDAF_SENSOR_LAB | camera-re10-20261204/pdafall/README.md, camera-re9-20261204/pdaf2/README.md, re5/re9/pdaf2 |
| persist.camera.talkman.sensortemp | Próbki do ARC z shimu sensora | 0/1 | 0 | 1 | 1 | 1 | temp2/01–03; talkman_sensor_temp=0 w init, możliwy T20 | re9/temp2 |
| persist.camera.talkman.sharpeniso | Historyczna korekta wyostrzania dla manual ISO | 0/1 | 0 | 0 | 0 | 0 | Konflikt winasf; quality/13 blokuje również przy winasf=2 | re4/re8/detail2 |
| persist.camera.talkman.winasf | ASF Clark lub profil Windows | 0/1/2 | 0 | 1 | 1 | 2 | 0 Clark, 1 re4, 2 re8; detail=0, sharpeniso=0, cppreproc=0 | camera-re11-20261205/quality/README.md, camera-re8-20261203/detail2/README.md, re8/detail2 |
| persist.camera.talkman.winblack | Obserwator BLC/BPC VFE | 0/1 | 0 | — | — | 1 | Osobny parametr jądra dla CPP TNR | camera-re10-20261204/blacklevel/README.md, re10/blacklevel |
| persist.camera.talkman.wincolor | Macierz CCM bazowa Windows | 0/1 | 0 | 1 | 1 | 1 | Wymaga rozpoznania chromatix i poprawnego profilu | Windows Color |
| persist.camera.talkman.wincolourdiag | Ślad Luma Adaptation, WB i CCM z ioctl | 0/1 | 0 | — | — | 1 | Nakłada się na winblack; strict PASS/reverse PASS | re8/colour3 |
| persist.camera.talkman.windiag | Ślad bramek i macierzy CCM | 0/1 | 0 | 0 | — | 0 | wincolor | Windows Color |
| persist.camera.talkman.windowsae | Most Windows AE | 0/1/2 | 0 | 2 | 2 | 2 | 0 Clark, 1 obserwacja, 2 sterowanie; flashnative dla Auto/On | AEC |
| persist.camera.talkman.windowsaf | Oryginalny AF Windows dla zgodnego tyłu | 0/1 | 0 | 1 | 1 | 1 | DCC/NVM i zgodne BF lub powrót do Clark | AF |
| persist.camera.talkman.windowsarc | Publikacja wejścia RAW/YUV do ARC w HAL | 0/1 | 0 | 1 | 1 | 1 | Zgodna aplikacja, HAL i usługa ARC | ARC |
| persist.camera.talkman.windowsawb | Most automatycznego WB Windows | 0/1 | 0 | 1 | 1 | 1 | Zgodny worker, DCC i NVM | AWB |
| persist.camera.talkman.windowscaf | Oryginalny AF ciągły | 0/1 | 1 | 1 | 1 | 1 | windowsaf; afvideocaf dla wideo | AF |
| persist.camera.talkman.windowsdng | Publikacja macierzy DNG z Windows w metadanych | 0/1 | 0 | 1 | 1 | 1 | Odcisk DCC/NVM i tył; osobno od kodera arc_dng | HAL3 DNG |
| persist.camera.talkman.windowsev | Limity kompensacji EV dla Camera2 | 0/1 | 1 | — | — | 1 | Wartość 1 jest domyślna w TalkmanWindowsSizes.h | HAL3 |
| persist.camera.talkman.windowsgeometry | Korekta geometrii tylnego IMX230 | 0/1 | 0 | 1 | 1 | 1 | longexp i zgodny Clark; fullraw rozstrzyga szerokość | re5/modes |
| persist.camera.talkman.wineis | Obserwacja toru Windows EIS | 0/1 | 0 | 1 | 1 | 1 | Pomiar ruchu; prerequisite dla wineiswarp | camera-re8-20261203/eiswarp/README.md, re7/re8/eiswarp |
| persist.camera.talkman.wineisclark | Uzbrojenie warunków Clark EIS 2.0 z HAL | 0/1 | 0 | — | — | 1 | wineiswarp, faktyczne VIDEO i rodzaj EIS 2; ocena A/B | camera-re8-20261203/eiswarp/README.md, re8/eiswarp |
| persist.camera.talkman.wineiswarp | Macierz stabilizacji dla tylnego VIDEO przez C2D | 0/1 | 0 | — | — | 1 | wineis; czynny tor Clark; bez dopasowania zwykłe C2D | camera-re8-20261203/eiswarp/README.md, re8/eiswarp |
| persist.camera.talkman.winflash | Sekwencja przechwytywania lampy w Aparacie | 0/1 | 0 | 1 | 1 | 1 | Aparat; timeout przy niepotwierdzonym PRECAPTURE | re9/flash2 |
| persist.camera.talkman.winfrontcolour | Diagnostyka pełnej macierzy i BLC przedniego sensora | 0/1 | 0 | — | — | 1 | Tylko Ducati; zachowuje decyzje toru | camera-re10-20261204/frontcol/README.md, re10/frontcol |
| persist.camera.talkman.winfrontface | Wejście twarzy przedniego sensora do AE | 0/1 | 0 | 1 | 1 | 1 | windowsae; wymagany ważny ROI | re7 |
| persist.camera.talkman.winfrontgain | Podział gain front Ducati | 0/1 | 0 | 1 | 1 | 1 | Zgodny deskryptor Ducati | re5 |
| persist.camera.talkman.winfrontlsc | Korekcja LSC Ducati | 0/1 | 0 | 1 | 1 | 1 | Worker i sensowna geometria przodu | LSC |
| persist.camera.talkman.wingainsplit | Podział gain rear sensor/ISP | 0/1 | 0 | 1 | 1 | 1 | TALKMAN_WINGAINSPLIT_LAB; zgodne zgłoszenie AG/DG | re5/re8/gainstats |
| persist.camera.talkman.wingainstats | Efektywny DG na wejściu statystyk do AE | 0/1 | 0 | — | — | 1 | wingainsplit; windowsae=2; ispgaincap | camera-re8-20261203/gainstats/README.md, re8/gainstats |
| persist.camera.talkman.wingainstatsdiag | Program i statystyki przy osobnej próbce DG | 0/1 | 0 | — | — | 0 | Włączać na scenę pomiarową | camera-re8-20261203/gainstats/README.md, re8/gainstats |
| persist.camera.talkman.wingamma | Most temporal gamma | 0/1 | 0 | 1 | 1 | 1 | Zgodne metadane/AWB; wyższy priorytet od gamma bazowej | re1 |
| persist.camera.talkman.wingammaauto | Automatyczny dobór indeksu gamma bazowej | 0/1 | 0 | 1 | 1 | 1 | wingammabase wymusza indeks; wintoneidx opcjonalny | re8/toneidx |
| persist.camera.talkman.wingammabase | Ręczny indeks gamma bazowej | pusta/0–1000 | pusta | — | — | pusta | Do A/B, ważna sesja i zwykły tor tonalny | re1 |
| persist.camera.talkman.winlinear | Krzywe linearyzacji i black level Windows | 0/1 | 0 | 1 | 1 | 1 | Zgodny profil chromatix, AG/DG i odpowiedź workera | re10/blacklevel |
| persist.camera.talkman.winlsc | LSC Windows | 0/1 | 0 | 1 | 1 | 1 | Zgodne DCC/NVM i geometria | LSC |
| persist.camera.talkman.winlscgain | Użycie gain w obliczeniu LSC | 0/1 | 0 | 1 | 1 | 1 | winlsc, zgodny program sensora | re5 |
| persist.camera.talkman.winltm | Most LTM Windows | 0/1 | 0 | 1 | 1 | 1 | Profil tone/CLARK ISP | re1 |
| persist.camera.talkman.winltmalgo | Generowanie LUT LTM Windows | 0/1 | 0 | 1 | 1 | 1 | winltm; wintoneidx opcjonalny | re8/toneidx |
| persist.camera.talkman.winmodes | Polityka dopasowania trybu still, ślad aktywnego trybu Clark | 0/1 | 0 | — | — | 1 | longexp, źródłowy wrapper i sprawdzony ABI; osobno modes/02 + quality/11 do odczytu | camera-re10-20261204/modes/README.md, re10/modes |
| persist.camera.talkman.winois | Polityka OIS Windows | 0/1 | 0 | 1 | 1 | 1 | ois, jądro re5/01 już w v21 | re5 |
| persist.camera.talkman.winsat | Zmiana nasycenia zależna od AG/DG | 0/1 | 0 | 1 | 1 | 1 | wincolor i dynamiczna macierz workera | re5 |
| persist.camera.talkman.wintoneidx | Użycie dostępnej próbki indeksu Windows w gamma/LTM | 0/1 | 0 | — | — | 1 | Gdy producent nie publikuje ważnej próbki oba mosty mają proxy | camera-re8-20261203/toneidx/README.md, camera-re9-20261204/toneidx2/README.md, re8/toneidx |
| persist.camera.talkman.wintoneidxdiag | Obliczenie i korelacja indeksu WinCore w tle | 0/1 | 0 | — | — | 1 | wintoneidx=1, quality/14 dla współpracy z flashnative | camera-re9-20261204/toneidx2/README.md, re9/toneidx2 |
| persist.camera.talkman.winwnr | Odszumianie WNR w CPP | 0/1/2 | 0 | 1 | 1 | 2 | 0 Clark, 1 re4, 2 re8; cppreproc=0 | camera-re11-20261205/quality/README.md, camera-re8-20261203/detail2/README.md, re8/detail2 |
| persist.camera.thermal.mode | Sposób ograniczenia kamery termicznie | fps/frameskip | fps | — | — | — | QCamera | v21 HAL Qualcomm |
| persist.camera.tintless | Korekta dominanty przestrzennej dostawcy | enable/disable | enable | — | — | — | HAL1, VFE | v21 HAL Qualcomm |
| persist.camera.tintless.skip | Literał ELF; działanie na tej ścieżce nieustalone | nieustalone | nieustalony | — | — | — | — | v21 → odnośnik źródłowy |
| persist.camera.tnr.force_enable | Literał ELF; działanie na tej ścieżce nieustalone | nieustalone | nieustalony | — | — | — | — | v21 → odnośnik źródłowy |
| persist.camera.tnr.preview | TNR podglądu w parametrach HAL1 | 0/1 | nieustalony | 0 | 0 | 0 | Stan CPP HAL3 potwierdza ślad sprzętu | re10/blacklevel |
| persist.camera.tnr.video | TNR wideo w parametrach HAL1 | 0/1 | nieustalony | 0 | 0 | 0 | Stan CPP HAL3 potwierdza ślad sprzętu | re10/blacklevel |
| persist.camera.use_realexp | Literał ELF; działanie na tej ścieżce nieustalone | nieustalone | nieustalony | — | — | — | — | v21 → odnośnik źródłowy |
| persist.camera.video.CDS | Podpróbkowanie chromy wideo | off/on/auto | on | — | — | — | HAL1, tor wideo | v21 HAL Qualcomm |
| persist.camera.warm_flash_cur | Literał ELF; działanie na tej ścieżce nieustalone | nieustalone | nieustalony | — | — | — | — | v21 → odnośnik źródłowy |
| persist.camera.warm_preflash | Literał ELF; działanie na tej ścieżce nieustalone | nieustalone | nieustalony | — | — | — | — | v21 → odnośnik źródłowy |
| persist.camera.yhist_dbg_level | Literał ELF; działanie na tej ścieżce nieustalone | nieustalone | nieustalony | — | — | — | — | v21 → odnośnik źródłowy |
| persist.camera.yuv.dump | Zrzuty YUV | liczba | 0 | — | — | — | HAL3, zapis diagnostyczny | v21 HAL Qualcomm |
| persist.camera.zsl.backlookcnt | Cofnięcie do starszych klatek | liczba | 2 | — | — | — | HAL1 ZSL Retro | v21 HAL Qualcomm |
| persist.camera.zsl.interval | Odstęp między klatkami serii | liczba | 1 | — | — | — | HAL1 ZSL Retro | v21 HAL Qualcomm |
| persist.camera.zsl.mode | Wymuszenie ZSL | 1 włącza, 0 bez wymuszenia | 0 | — | — | — | HAL1 | v21 HAL Qualcomm |
| persist.camera.zsl.queuedepth | Głębokość kolejki klatek ZSL | liczba | 2 | — | — | — | HAL1 | v21 HAL Qualcomm |
| persist.camera.zsl_matching | Logowanie dopasowania pakietów ZSL | 0 lub dodatnia | 0 | — | — | — | HAL1 | v21 HAL Qualcomm |
| persist.camera.zsl_raw | Zrzut RAW z kolejki ZSL | 0 lub dodatnia | 0 | — | — | — | HAL1 | v21 HAL Qualcomm |
| persist.camera.zsl_yuv | Zrzut YUV z kolejki ZSL | 0 lub dodatnia | 0 | — | — | — | HAL1 | v21 HAL Qualcomm |
| persist.debug.lumia.af_wait | Oczekiwanie na AF przed still | 0/1 | 0 | 1 | 1 | 1 | Aparat Camera2 | re7 |
| persist.debug.lumia.arc_awbmode | Kodowanie trybu AWB w słowie ARC | 0/1 | 0 | 1 | 1 | 1 | Usługa ARC rozumie bity 12–15 | ARC R10 |
| persist.debug.lumia.arc_dng | Próba oryginalnego kodera DNG | 0/1 | 0 | 1 | 1 | 1 | Wymaga persist.camera.talkman.arc_dng i usługi v5; inaczej Android DngCreator | ARC R19 |
| persist.debug.lumia.arc_evshift | Przekazanie pełnej kompensacji EV do ARC | 0/1 | 0 | 1 | 1 | 1 | Usługa zgodna z wersją słowa ARC | ARC |
| persist.debug.lumia.arc_window | Okno 4:3 przygotowywane w ARC | 0/1 | 0 | 1 | 1 | 1 | Tył i zgodny RAW 3744 linii | ARC |
| persist.debug.lumia.arc_zoom | Przekazanie zoomu do ARC | 0/1 | 0 | 1 | 1 | 1 | Tylko ścieżka ARC i zgodny pakiet | ARC |
| persist.debug.lumia.autohdr_v2 | Użycie planu CBracketing do AutoHDR | 0/1 | 0 | 1 | 1 | 1 | bracketing, kompletna seria | ARC R14 |
| persist.debug.lumia.face3a | Metadane twarzy do 3A z aplikacji | 0/1 | 0 | 1 | 1 | 1 | Zgodny Aparat Camera2, nie nadpisuje dotykowego ROI | Aparat 9656 |
| persist.debug.lumia.flash_fallback | Jedno dodatkowe żądanie po timeout PRECAPTURE | 0/1 | 0 | — | — | 1 | Aparat 9657, guard lub winflash; tylko zgodny still | camera-re9-20261204/flash2/README.md, re9/flash2 |
| persist.debug.lumia.flash_guard | Kontrola potwierdzenia preflash/flash | 0/1 | 0 | 1 | 1 | 1 | Ryzyko braku zapisu w v21; flash2 dodaje ślad i fallback | re7/re9/flash2 |
| persist.debug.lumia.flash_trace | Ślad Camera2 PRECAPTURE i żądania aplikacji | 0/1 | 0 | — | — | 1 | Aparat 9657; parować z flashtrace w HAL | camera-re9-20261204/flash2/README.md, re9/flash2 |
| persist.debug.lumia.fnf_order | Kolejność klatek ambient/flash w FnF | 0/1 | 0 | 1 | 1 | 1 | ARC i decyzja potwierdzenia błysku | ARC |
| persist.debug.lumia.hdr_artistic | Styl artystyczny HDR w ARC | 0/1 | 0 | 1 | 1 | 1 | ARC; v21 czas ok. 33–37 s | ARC |
| persist.debug.lumia.hdrsel | Selektor trybu HDR | 0/1 | 0 | 1 | 1 | 1 | ARC i CBracketing | ARC |
| persist.debug.lumia.llf | Low Light Fusion | 0/1 | 0 | 1 | 1 | 1 | ARC, osobny worker LLF | ARC |
| persist.debug.lumia.ui3 | Ekrany Windows w aplikacji | 0/1 | 0 | 1 | 1 | 1 | Aparat Lumia | Aparat |
| persist.vendor.camera.privapp.list | Lista uprzywilejowanych klientów CameraService | nazwy pakietów lub pusta | pusta | — | — | — | CameraService | v21 framework |

## Parametry towarzyszące

- `talkman_sensor_temp=0` w init v22 (temp2/03). Sampler jądra pozostaje wyłączony.
- `talkman_winmodes_trace=1` tylko do próby odczytu. Wymaga boot modes/02 + quality/11.
- `talkman_pdaf_trace`, `talkman_pdaf_csid_trace` i `talkman_pdaf_rdi_trace` to ślady dla boot z pdaf2/pdafall. `talkman_pdaf_csid_cfg22=1` zmienia konfigurację CID.
- `talkman_cpp_tnr_trace=1` tylko do odczytu w boot blacklevel/02.
- `TALKMAN_PDAF_SENSOR_LAB=true` i `TALKMAN_WINGAINSPLIT_LAB=true` budują źródłową otoczkę. v21 używa obu flag.
- Hill wymaga osobnego boot i `TALKMAN_HILL_FLASH=true`. Patrz re10/hill2.
