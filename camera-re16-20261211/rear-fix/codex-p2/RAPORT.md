# RE16 P2 · aparat Lumia 950

Praca offline. Kolejność: LSC → AWB → gamma EV → LTM44 → AEC still przodu → opcjonalny CPP. Dla każdego punktu zapisuję ślad Windows, zmianę, wynik offline oraz próbę sprzętową. Kopie plików źródłowych w `orig/` zachowują ścieżki względem workspace.

## 1. LSC z lux

W Q3 ISP44 przyjął m.in. lux 55,41, gain Q8 2048 i siłę 0,69. Q0 przy Q8 2048 miał 0,70. Różnica ma kierunek zgodny z niższą korekcją naroży w ISP. Oba końcowe JPEG-i mają `LumiaWindowsArc: ARC_APPLIED`, z własnym `Run3AAndLSCA` z RAW. Przy zapisanym RAW średnia sygnału wynosiła 170,2 (Q0) i 209,5 (Q3). Seria nie izoluje wpływu ISP44 na końcowy JPEG. Replay oryginalnego `0x4d5420` z DCC/NVM, przy stałych CCT 6672 i gain 2048 oraz lux −1 → 55,41, dał w kanale Gr środek 1,00561 w obu próbach. Wzmocnienia naroży spadły z 2,18198/2,21162/2,30816/2,09973 do 2,15081/2,18003/2,27519/2,06974. Spadek korekcji ISP44 jest oczekiwanym wynikiem Windows przy tych samych wejściach. Zmiana Androida koryguje pochodzenie i ważność wejścia. Zachowuje ten wynik dla zgodnych danych.

Windows `0x5393f8` uruchamia 3A i przekazuje wyniki do `0x458f10`. Adapter `0x49f978` czyta lux z CResults +0x718 i CCT z +0x6d8 oraz iloczyn AG/DG Q8 z rekordu ustawień. `0x4d5420` daje ważnej tabeli DCC lux pierwszeństwo i dopiero potem używa gainu. Android przekazuje prawidłowe pole lux, lecz do tego samego żądania wkłada najnowszy gain z sensora, który może już pochodzić z następnego programu ekspozycji. Ponadto wygaśnięcie lux samo nie wymusza przepakowania siatki.

**Zmiana.** `windows_awb/{applied_wb.h,windows_awb_bridge.c}` przekazuje Q8 obliczone z pary użytej przez AWB, w dotychczasowym polu zarezerwowanym. `windows_lsc/{lsc_isp_bridge.c,lsc_live_pair.h}` używa pary lux/gain z jednego rozwiązanego żądania i zleca ponowny zapis po 250 ms albo po wyłączeniu propa. `full_wb_worker.c` już wywołuje oryginalną funkcję z priorytetami DCC. Zachowałem jej działanie. Dopasowanie po RGB/CCT nadal nie identyfikuje fizycznej klatki RAW. Pominięte są wyniki skip, lock/Kelvin bez kompletnego rekordu i przypadki bez potwierdzonego gainu. Oryginalny post-pass ze scoringiem illuminantów pozostaje poza tym transportem.

**Offline.** `test_v2_awb_lsc_tone.py` zakończył się `ALL AWB/LSC/TONE V2 TESTS PASSED`, w tym `[3A] ... 123.75 bit-exact` i `[3C] ... lux=10 -> 51% vs gain=2x -> 70% (19 pp delta exact)`. Test hosta po zmianie wypisał `PASS LSC paired gain: Q8 product, bounds, opt-in and 250 ms expiry`.

**Telefon.** Sceny A i B, biała matowa plansza o równomiernym oświetleniu, wypełniająca kadr. Zablokować geometrię, ekspozycję i ostrość. Porównać VF i natywny JPEG z `persist.vendor.camera.talkman.re16.lsclux=0/1` przy aktywnych `winlsc`, `windowsgeometry` i 3A. Szukać `LSC_LUX_PAIR sensor=0 sourceFrame=… gainQ8=… lux=…` i `CONSUMED_STOCK_LSC … strength=… useLux=1`, a po utracie próbki `useLux=0`. Spadek korekcji w słabym świetle może być zgodny z DCC. Jeśli rogi ciemnieją tylko w końcowym JPEG ARC, zebrać RAW i porównać osobno przy tej samej ekspozycji i wersji renderera.

## 2. AWB podglądu i stilla

**Werdykt.** Q1 rzeczywiście uruchomił samodzielny solver tyłu: `RE16_AWB_CONTROLS profile=0 enabled=1 control0=0 control1=1 aperture=profile-tuning`. Przykładowa klatka 7 ma kolejno `ORIGINAL_AWB_SOLVER` i `ORIGINAL_AWB_APPLIED`, CCT 6781 i gain Q8 585/256/340. `0x4977b8` potwierdza zmianę wyboru gałęzi i skip, zarówno z dekompilacji, jak i z [3B] Unicorn. `exposure[0]=0` odczytuje właściwą przysłonę z DCC. Ścieżka oryginalna Windows bierze ekspozycję i tryb z tej samej instancji Run3A. Port ma osobny AWB live i AWB wewnątrz AEC, który używa `preview_control=1` oraz dotychczasowej polityki skip. Gdy wybrany tryb sensora jest niezidentyfikowany, log przechodzi w `ORIGINAL_AWB_INPUT_UNAVAILABLE profile=-1`.

`arcawb=0` w Q0/Q1, a oba wyjścia oznaczono `LumiaWindowsArc: ARC_APPLIED`. `windows_arc/talkman_icarosd.c` tworzy deskryptory zewnętrznego AWB dopiero dla `arcawb=1`. ARC liczy tu AWB z własnych statystyk RAW w `Run3AAndLSCA`. Dlatego ±1 na JPEG Q1 nie mierzy działania przełącznika VF. Nie wprowadzam podmiany AWB stilla, ponieważ aktualny mechanizm nie wiąże pomiaru podglądu z fizyczną klatką stilla. Zmiana w `windows_awb_bridge.c` z pkt 1 dotyczy metadanych dla LSC.

**Telefon.** A (biel i szarość) oraz B (jedno ciepłe źródło), na pełnym trybie tylnego sensora. Porównać ustalony VF i przejście po zmianie światła przy `persist.vendor.camera.talkman.re16.awb=0/1`. Zebrać sekwencje `RE16_AWB_CONTROLS`, `ORIGINAL_AWB_SOLVER`, `ORIGINAL_AWB_APPLIED` i CCT/gain, oddzielnie zapisać ten sam kadr jako natywny JPEG i ARC. Przełączenie pozostawia osobny solver AEC oraz dotychczasowe zachowanie trybów twarzy i flasha.

## 3. Gamma i EV na żywo

Windows `0x452100` buduje wejście gamma z flagi znormalizowanych statystyk i ich AG/DG, EV z settings +0x150, deskryptora od CResults +0x1944 oraz kontroli czasowej. `0x48ef86` kopiuje bajt AE z +0x10 do CResults +0x1950. W dotychczasowym porcie gamma była oddzielnym klientem z EV 0 i bajtem 0, a most wprost odrzucał sesję przy EV różnym od zera.

`persist.vendor.camera.talkman.re16.gammaev=1` z aktywnym `wingamma=1` i `windowsae=2` odpytuje tego samego klienta math o LUT dla numeru sekwencji i klatki z AEC. Worker czyta EV i bajt z własnego, zakończonego wywołania oryginału. Most weryfikuje pełną LUT, sesję, generację, świeżość i zgodność AG/DG, a wynik udostępnia po wyborze odpowiadającego rezultatu AEC na SOF. AE lock/manual, flash i brak zgodnego rezultatu oddają wybór istniejącemu fallbackowi gamma, który może użyć krzywej bazowej Windows lub natywnego ISP zależnie od konfiguracji i trybu. Pozostałe warunki czasowe Windows, w tym kontrola temporalna z etapów flasha, nie zostały odtworzone. Zmiana trafia do `windows_aec/{aec_live.c,original_aec_engine.h}`, `windows_awb/{original_awb_worker.c,windows_awb_bridge.c}` i `windows_gamma/{gamma_protocol.h,gamma_live_ev.h}`.

**Offline.** `PASS gamma live EV: exact signed sixths, rejects stale, out-of-range and NaN`. Testuje walidację, a test P1 sprawdza skutki resamplingu w PE. Fizyczna zgodność klatki pozostaje niepotwierdzona. Zwłoka obliczeń lub inny gain w chwili programowania ISP może spowodować natywny fallback. Zmieniłem standardowy interfejs workera tylko o dodatkowe zapytanie gamma v2.

**Telefon.** C, tylny VF/wideo i natywny JPEG. Zestawić 0/1 propa dla EV −1/0/+1, następnie skok +1 → 0 i restart strumienia. Oczekiwane `RE16_GAMMA_EV … EVsixths=6 EV=1.000 descriptor=1 normalized=…` oraz `CONSUMED_ORIGINAL_GAMMA … sourceFrame=… … DMI_FNV=…` z mostu ISP44. Gdy normalized=1, Windows nie skaluje indeksów LUT. W ciemnej części planszy porównać zmiany przy zarejestrowanym czasie i ISO, ponieważ ten sam EV zmienia także AEC.

## 4. Routing LTM44

Nałożyłem dostarczoną łatę na `android-19/vendor/msft/talkman/proprietary/vendor/lib/libmmcamera_isp_ltm44.so` po `git apply --check`. `git apply --check --reverse` przeszedł na wyniku. SHA-256 bazy `0a0072a06cdc2f04a90580f286c4ce4332256fcaaf1d9e7550b59b42fdf86308`, overlay `0309bc0bf2c4b769f393f392e4feeb0a83f04281c18fc1463b7bc7447b766e08`.

Oba historyczne propy LTM mają produktową wartość 1. `windows_gamma/windows_ltm_hook.c` wymaga teraz także `persist.vendor.camera.talkman.re16.ltm=1` dla podmiany banków, więc nowy routing domyślnie przechodzi przez writer Clarka. Gdy RE16 kończy działanie w trakcie strumienia, most może wciąż zlecić pełne przywrócenie tablic natywnych.

**Offline.** `PASS LTM: blend, six banks, split weights, queue attempt, default native and restore`. `PASS libmmcamera_isp_ltm44.so native .text/PLT/rodata/unwind and 3 Thumb detours`. `PASS applied LTM44 binary matches independently regenerated overlay byte for byte`.

**Telefon.** Scena C, w pierwszej kolejności VF/wideo, potem natywny JPEG. A/B przy jednakowej ostrości i ekspozycji. Szukać `WINDOWS_LTM_DMI … re16Ltm=1 … queue=attempted`, porównać oba zestawy DMI, jasny/ciemny fragment i płynność po skoku światła. Po wyłączeniu sprawdzić powrót do natywnych tablic i po ponownej sesji brak raportów podmiany. `queue=attempted` opisuje próbę, ponieważ zwrot writera nie rozróżnia sukcesu pełnego zapisu od częściowego błędu.

## 5. Limit ekspozycji stilla przodu

**Przyczyna.** W G2 przód uzyskał 66 000 µs, a limit fizyczny przekazany do AEC wynosił ok. 110 963 µs. Ograniczała go więc gałąź VF oryginalnego solvera. Serializator frontowego DCC `0x45ddc4` zwraca `iExpTimeUpperLimit_VideoVF=66`, `iExpTimeUpperLimit_Still=133` dla `0006/05` i `200` dla `FE9B/05`. Replay `0x48cc5c` zarejestrował wybór slotu VF w etapie 0, inną ścieżkę 72 ms w etapie 2 i właściwą ścieżkę automatycznego stilla w etapie 5 przez `+0x228` i `+0x2b8`. [Dekodowanie fabrycznych danych](../../../camera-re5-20261130/sections/front.md)

**Zmiana.** `persist.vendor.camera.talkman.re16.frontstill=0` jest wartością domyślną, 1 wybiera 133 ms, 2 wybiera udokumentowany limit FE9B 200 ms. Wartość 2 zmienia limit, używając reszty dotychczas załadowanego strojenia `0006`. Przy `windowsae=2` i zbliżeniu VF do limitu osobne połączenie z workerem liczy wariant still na tych samych statystykach. Wynik może zostać użyty przez HAL3 tylko dla przedniego automatycznego żądania BLOB ze znacznikiem STILL_CAPTURE, z wyłączonym lock i ZSL. HAL sprawdza EV, wiek próbki, czas konfiguracji strumienia oraz limity urządzenia. Dłuższy czas i ISO są przekazywane w jednym żądaniu z wymaganym marginesem FLL. Kolejne żądanie z brakującymi ustawieniami wznawia auto AE. Pliki `windows_aec/{aec_live.c,aec_protocol.h,original_aec_engine.h,front_still.h}`, `windows_awb/original_awb_worker.c`, `QCamera2/HAL3/QCamera3HWI.{cpp,h}`.

**Offline.** `PASS front still: 133/200 ms caps, active stream, EV and 250 ms sample deadline`. W replayu przyciemnionych statystyk BG/BHIST oryginalny solver wybrał 66 000 µs w VF oraz 128 473 i 156 834 µs w stillu z limitami 133 i 200 ms. Test sprawdził też powrót limitu VF do 66 000 µs.

**Telefon.** B na statywie, przedni aparat skierowany w tę samą planszę co G2. Porównać 0/1/2, tę samą korektę EV i zapisać JPEG oraz odpowiadający mu RAW. Szukać `RE16_FRONT_STILL_SOLVER statsFrame=… capUs=133000/200000 timeUs=… iso=…`, `RE16_FRONT_STILL_REQUEST frame=… exposureNs=…` oraz czasu tego samego frame w CaptureResult, metadanych ARC i rejestrach `0x0202/03`, `0x0340/41`. Po zdjęciu podgląd powinien wrócić do maksimum 66 ms. Scena A kontroluje przypadek dostatecznego światła. Ryzyka to opóźnienie przełączenia AE i przyjęcia nastawy przez Clarka, rozmycie ruchu i niepotwierdzona zgodność mapowania ISO/gainu z Windows. Sam log żądania nie potwierdza fizycznej ekspozycji lub powiązania RAW/JPEG. Żądania ZSL, wideo i brak aktualnej próbki używają zwykłego toru.

## 6. CPP WNR przodu

**Przyczyna.** Kod Ducati podaje cztery nazwy dostawcy `ov5693_cpp_*`. Unicorn wywołał frontowy provider Windows `0x402138 → op 0x72 → 0x402540`. Otrzymał 0x884c B z `0x449ca8`, SHA-256 `c1a677823e8cbdccb9590272239a989f1558807c87111135d6af93c2f338a722`, identyczny blok CPP dla przodu i tyłu. W czterech ELF Clarka otwarto `load_chromatix()`. Liczba różniących się bajtów w wykorzystywanych polach WNR wynosi 0 w preview, 466 w video, 524 w snapshot i 524 w liveshot.

**Zmiana.** `persist.vendor.camera.talkman.re16.frontcpp=1` podmienia sześć wierszy WNR z tego samego zweryfikowanego bloku. Domyślne 0 zachowuje cały payload dawcy. Modyfikacja dotyczy HW420, obejmuje Y/Cb/Cr i zachowuje sterowanie ASF oraz pozostałe regiony dawcy. Pliki `vendor/msft/talkman/{Android.mk,talkman-camera-xml.mk,talkman_cpp_chromatix.c}`. Cztery moduły kompilowane zastępują odpowiednie wpisy kopiowania prebuiltów w produkcie.

**Offline.** `PASS Ducati op=0x72: 0x884c bytes, common Windows CPP block`. `PASS WNR: 18 triggers, Windows HW420 vs Clark noise, weights and thresholds`. Dwanaście prób hosta dla czterech wrapperów potwierdziło bajtowy zakres zmian przy wyłączonym i włączonym propie. Regresja 12 ról tylnych również przeszła.

**Telefon.** B dla szumu chromy i faktury przy stałym ISO, A przy niskim ISO. Porównać przednie wideo i natywny JPEG. `TALKMAN_CPP_PROFILE ov5693/video re16Asf=0 re16Wnr=1 trigger=aec_gain`, analogicznie dla pozostałych ról. Odświeżyć proces kamery między 0 i 1 ze względu na `pthread_once`. Dla preview oczekiwana jest zgodność wierszy WNR i brak zmiany obrazu od tego przełącznika. Ryzyko pozostaje w frontendowych progach włączenia i skalowaniu Clarka. ARC obrabia RAW własnym torem.

## Kompilacja i weryfikacja

`m -j12` przerwało przed kompilacją podczas tworzenia gniazda logującego `out/.path_interposer_log`.

```text
Failed to listen for path logs: listen unix out/.path_interposer_log: setsockopt: operation not permitted
m exit=1
```

Odświeżyłem graf Make przez bezpośrednie wywołanie Kati z istniejącymi danymi Soong, aby nowe moduły OV5693 miały reguły. Następnie Ninja pod `out/.lock` zbudował HAL3, workera AWB, mosty AF/AEC, AWB, LSC i gamma, skopiował prebuilt LTM44 i zainstalował 16 wrapperów CPP. W pełnym logu Kati znajdują się ostrzeżenia istniejącego drzewa dotyczące m.in. `LOCAL_COPY_HEADERS` i podwójnych reguł GNSS. [Skrypt](build-p2-ninja.sh) · [Kati i 105 kroków Ninja](build-kati-ninja-4.log) · [Build końcowy](build-final.log) · [Wyjście m](build-m-final.log)

```text
[86/105] Install: out/target/product/talkman/vendor/lib/libchromatix_ov5693_cpp_liveshot.so
[89/105] Install: out/target/product/talkman/vendor/lib/libchromatix_ov5693_cpp_snapshot.so
[91/105] Install: out/target/product/talkman/vendor/lib/libchromatix_ov5693_cpp_preview.so
[93/105] Install: out/target/product/talkman/vendor/lib/libchromatix_ov5693_cpp_video.so
[105/105] Install: out/target/product/talkman/vendor/bin/talkman-stock-awbd
Kati/Ninja exit=0
[5/6] Install: out/target/product/talkman/vendor/lib/libtalkman_windows_af.so
Kati/Ninja exit=0
```

Kopia LTM44 w `out/target/product/talkman/vendor/lib` ma ten sam SHA-256 co zmodyfikowany prebuilt, zawiera zależność `libtalkman_windows_gamma.so` i odwołania do trzech hooków obecnych w zbudowanej bibliotece. Wszystkie bieżące testy uruchamia `bash camera-re16-20261211/rear-fix/codex-p2/run-checks.sh`. Wynik końcowy to `Tests exit=0`. [Pełne wyjście testów](tests.log)

Prace wykonane bez ADB, flashowania, commitów i zmian w `publish-prep/`. Wyniki sprzętowe pochodzą z archiwalnych Q0–Q3 i G2. Zmiany P2 wymagają dopiero prób na scenach A–C.
