# W9 · Czas zdjęcia i Analyzer
Codex (W9) · 20.12.2026

Na starcie tylko BRIEF i codex-loop.log, brak aktywnych blokad. Przeczytano W8, mapę i opis emulatora. Punktem odniesienia jest pełny obraz A, sesja N5/W2 i ścieżka ARM. SDK x86 nie ma sterowników aparatu.

## 1. Rozpoznanie
graphify query z projekt kolejno domyślny, -src i -full (logs/graph*.log, 12810/145016/76282 węzły), potem wyszukiwanie w źródłach. N5/W2 już otwiera sesję na OPEN, wykonuje HasPipe i trzyma kontekst EGL. HAL3 zgłasza ważne metadane do talkmanArcHeartbeat, ale pierwsza wiadomość czeka 60 s. Planowana zmiana wyśle ją od razu przy włączonym rozgrzaniu. Rejestr programu należy do wątku EGL. Nie ma potrzeby renderowania próbnego RAW. N5 podaje syntetyczne VmRSS=143360 kB, dlatego test W9 czyta rzeczywisty RSS hosta.

## 2. Próba przed zmianami
logs/red.log, tryb 10, oryginalny ELF W1/N6. Wynik F1b zgodny, test braku linkowań w Feed nie przeszedł (22). Zebrano pary identyfikatorów VS/PS z gs w chwili rysowania. 15266 wywołań g_call, 10606 glFramebufferTexture2D. W każdym draw mostek przypina 8 slotów, w tym także puste. Settery gs nie dotykają GL, ale robią pełną wymianę przez zmienne warunkowe z wątkiem EGL. Zbadam skrócenie obu operacji przy zachowaniu tej samej blokady i kolejności.

## 3. Wznowienie 21.12 · Codex (W9)
Po limicie kod i ELF wciąż identyczne z orig/. Oznaczenie wykonania w PLAN dotyczyło niedokończonego kroku, skorygowano je do czasu testu. Zachowano obie czerwone próby i dopiski Opusa w kolejce. Ponowiono trzy grafy (logs/resume*). Wdrożenie W8 przez Opusa daje już bazę z workerem, ale ponowne OPEN nadal kosztuje 22 linkowania. Dodatkowy zakres MLS po W7 wymaga rozdzielenia serwera od domeny camera.

## 4. Próby po wznowieniu
* W7 ma allow dla camera, ale przy różnych poziomach private/mls:37 wymaga atrybutu po jednej ze stron. W9 wydziela domenę talkman_arc i typ pliku talkman_arc_exec, aktualizuje rc i file_contexts. Pierwsze secilc i checkseapp dały te same 11 naruszeń co W7 (logs/policy.log). Trwa próba na skompilowanej polityce.
* logs/hal-red.log potwierdza przyjęcie nieparzystej szerokości. Po poprawce testy parzystości, pierwszego heartbeat i kopiowania Y/UV przechodzą. Syntetyczny RAW 5344×3744 z kwadratem 800×800, zoom 2×, ARM i llvmpipe. Bez korekty LowRes 1920×1080 rozciąga do 576×462 (logs/lowres-red.log). Przez 1920×1344 z centralnym wycinkiem 1080 wierszy dostajemy 576×576 (logs/lowres.log). To **NIE 1:1 z Windows** dla pośredniego rozmiaru, tylko dla 16:9 przy aktywnym arcwinscale. Inne proporcje bez zmiany. ARC_APPLIED rozróżnia geometrię LowRes i okno W6.
* Pierwsze rozgrzanie dało 22 + 1 linkowań (logs/duplicate-red.log). logs/dups.log wskazuje dwa VS o identycznym DXBC 8384730198210527. GL 3 i 16, pierwszy draw z PS 19 używa 16. Zmieniono wyszukiwanie na ostatni żywy obiekt. Ponowienie dla czterech kombinacji w toku.

## 5. Sterowanie i zamykanie
N5/W2 z arcworker=1 otwiera kontekst po OPEN i wykonuje HasPipe. W9 przy arcprewarm=1 przyspiesza pierwszy HEARTBEAT do pierwszej ważnej klatki metadanych poza flush. Następne wracają do rytmu co 60 s. Rodzic nie czeka na EGL. Na istniejącym gnieździe SOCK_SEQPACKET kolejkowane jest najwyżej jedno udane polecenie PREWARM (v1, bit 9, 168 B, bez fd) na PID w aktywnej sesji. Listener istnieje przed fork. Brak wiadomości lub brak pary zostawia zwykłą ścieżkę leniwą. Zdjęcie zlecone podczas rozgrzania może czekać na jego resztę. Obie opcje domyślnie 0, odczyt na start procesu. Prefiks persist.vendor.camera.talkman.re16.

Worker buduje 22 pary przez ten sam g_program i na tym samym wątku EGL. Nie karmi silnika próbnym RAW. Rejestr wskazuje żywe obiekty shaderów i usuwa je przy g_destroy. Po CLOSE działa dotychczasowe SHUTDOWN i SIGTERM, flaga przerwania sprawdzana między linkowaniami. Zachowano limit oczekiwania N5 i izolację procesów. logs/arc-10stop.log wstrzykuje flagę podczas siódmego linkowania, zero zadań, kontrola alokacji po zamknięciu. tests/manager.py rozszerza F11 o deskryptory socketpair, wysłanie polecenia, podwójny heartbeat i rzeczywisty proces potomny zakończony przy CLOSE. Pierwotnie powtórzenie wysyłało dodatkową wiadomość (logs/manager-red.log). Testy 00daemon i 10daemon uruchamiają w Unicorn pętlę ARM z podstawionymi wywołaniami gniazd, dwiema wiadomościami i SHUTDOWN. Osobno sprawdzono HAL, zarządcę i workera. Brakuje równoczesnej próby z Androidem i sterownikiem.

## 6. SELinux
W7 i W9 zbadano przez sepol_compute_av_reason z libsepol AOSP, nie tylko przez tekst reguły. logs/mls.log, dokładne s0:c95,c256,c512,c768 z Y2-worker1. W7 connectto do camera odmowa reason=2 (ograniczenie), W9 do talkman_arc zgoda reason=0, nadal odmowa do camera i dla zwykłego untrusted_app do talkman_arc. vendor_default_prop nadal niedostępny. mlstrustedsubject dodano tylko nowej domenie usługi i jej dziedziczącym procesom. Bez nadania zaufania klientowi, kamerze systemowej lub HAL. Przydział przez init, domena klienta, checkfc, checkseapp, sygnatariusze i sumy mapowań sprawdzone. Polityka userdebug zbudowana z -N jak W7. Rygorystyczny przebieg secilc nadal zgłasza 11 tych samych naruszeń, porównano reguły, nie tylko liczbę. Nie jest to dowód gotowości całego systemu do enforcing. W zapisanych Y2 są też osobne AVC execmem, tmpfs i default_prop. W9 nie otwiera tych uprawnień.

## 7. Koszt Feed i wynik A/B

**Punkt odniesienia telefonu.** W8 miał 8 RE16_ARC_TIME, mediany Feed 4298,232 ms i link 365,093 ms. Nowsze, już dostępne lokalnie [Y2-worker1–3](../../../phone/w20-results.txt) Opusa po W8 to trzy różne PID, zawsze job=1, compiles=0 i links=22. Z pełnych logcat, a nie uciętych linii w podsumowaniu, Feed wyniósł 3244,569 / 3191,519 / 3329,572 ms. Mediany wynoszą 3244,569 ms dla Feed, 3414,275 ms dla zadania i 3468 ms dla ARC_REQUEST. Temperatury 34, 35 i 36 °C, boost=1. VmRSS z READY 25992 / 25964 / 26020 KiB, z JOB 128492 / 128500 / 128500 KiB. Wartość ok. 90 MB z zestawienia pamięci po zdjęciu nie jest tym samym pomiarem. W Y2 arcdiag=0, brak czasu linkowań. Nie odejmować 365 ms ze starszej serii.

**Obraz i ślad.** [tests/profile_arc.py](tests/profile_arc.py) używa ELF ARM, Unicorn, oryginalnego Icaros i Mesa llvmpipe z wyłączonym dyskowym cache. Wejście A z F1b, DCC i NVM tyłu, ET 32048 µs, AG 558, DG i ISP 256 Q8 oraz LSC 17×13. Każdy z ośmiu wyników porównano bajtowo z tą samą referencją, 30011904 B NV12, SHA-256 `<SHA256>`. Osobna próba [series](logs/series.log) przy arcwin1to1=1 porównała W9 11 bezpośrednio z oryginalnym ELF sprzed W9. Zgodne A oraz FA → FB → FA z podmianą RAW i LSC przodu, ISO 108 i 400. W --batch numer sesji w READY jest zawsze 0, dla przodu podstawiono pliki przodu i sprawdzono przetwarzanie 2592×1944. Nie testuje to przełączania fizycznych matryc.

**Czasy hosta.** Wariant oznacza kolejno arcprewarm i arcfeedopt. Jedna sesja na wiersz, dwa zdjęcia. [Macierz](logs/matrix.log), [wyliczenia](logs/costs.log), logi arc-00, arc-10, arc-01 i arc-11. Czas Feed z workera, RSS odczytany przez test z /proc/self/status procesu emulatora w chwili raportowania przez workera. Inne próby F11/N6 series zachowują sztuczne RSS i nie są źródłem tych wartości.

| Wariant | Linki przed / w 1. / w 2. | Feed 1 / 2 w ms | RSS po zadaniach w KiB |
|---|---|---|---|
| 00 | 0 / 22 / 0 | 18242 / 17761 | 575276 / 671816 |
| 10 | 22 / 0 / 0 | 18250 / 17716 | 568824 / 665416 |
| 01 | 0 / 22 / 0 | 17278 / 16748 | 575244 / 671824 |
| 11 | 22 / 0 / 0 | 17053 / 16503 | 569220 / 665760 |

W 10 rozgrzanie zajęło 20,008 ms, RSS 250476 → 263104 KiB (+12628). W 11 odpowiednio 20,504 ms i 250616 → 263328 KiB (+12712). Proces hosta zawiera też Python, kod emulowany, bufory testu i llvmpipe. Między zdjęciami jego RSS rośnie o ok. 94 MiB również w 00. Licznik prywatnych alokacji silnika po obu zdjęciach A wynosi 22068722 B, po zamknięciu 492 B. Nie jest to dowód braku wycieku w sterowniku. Samo rozgrzanie usunęło linkowania z Feed, a zmierzony czas pierwszego Feed w 10 nawet nieznacznie wzrósł. Zysku na Adreno nie ustalono.

**Które etapy pochodzą z Windows.** Icaros 0x100b899c, rejestr 0x10196b64. Test sprawdza każdą parę identyfikatora PS i viewportu oraz odczyty względem W8. Bez różnic w 1314 draw na zadanie, w tym Bicubic 335×235, 47 pasów 5344×96, ChromaSubsample 2672×40, wieloskalowy Haar, bilateralny, InverseHaar i konwersja NV12. Układ wybrał kod ARM z tymi wejściami. Nie ma śladu D3D z identycznego ujęcia na fizycznym Windows. Odczyt obejmuje 47 par Y 5344×96 i UV 2672×48, nominalnie 36168192 B z marginesami. Mostek zamienia CopyResource na glReadPixels do PBO, a Map czeka na dane przez glMapBufferRange. Nie skracano marginesów, nie zmieniano formatu ani liczby odczytów, zero glFinish.

**Różnica portu.** D3D11 jest tłumaczone na GLES. Wcześniej także zwykły zapis stanu gs wymagał synchronicznego wywołania wątku EGL. arcfeedopt przenosi wyłącznie settery bez GL na wątek wywołujący, nadal z g_call_lock i bez łączenia ani przestawiania operacji. Po pomiarze [pierwszej wersji](logs/cs-red.log) uwzględniono także 706 + 706 ustawień CS SRV/UAV. Rysowanie, alokacje, kopiowanie i mapowanie pozostają na EGL. Przy przypinaniu FBO aktualizowane są aktywne sloty oraz odpinane te, które przestały być aktywne. Pierwsze wywołanie sprawdza osiem slotów. Nie zakłada się trwałości nazw usuniętych tekstur. Zmiany dotyczą prywatnej kopii nagłówka przygotowanej tylko podczas budowy workera N5.

| Pierwszy Feed | 00 | 11 |
|---|---:|---:|
| g_call | 15266 | 4102 |
| pthread_cond_wait | 34349 | 12021 |
| glFramebufferTexture2D | 10606 | 2147 |
| Łączny czas wywołań przypinania na hoście | 70,401 ms | 16,389 ms |
| Łączny czas 1314 wywołań draw na hoście | 713,528 ms | 696,427 ms |
| 94 glReadPixels / 94 glMapBufferRange | 7,808 / 3,697 ms | 7,815 / 3,814 ms |
| 12 pthread_create / 12 setpriority w emulatorze | 0,042 / 0,011 ms | 0,040 / 0,011 ms |

Źródło to czas importów z obsługą emulatora. Osobne logi arc-00rpc i arc-11rpc mierzą od wejścia do powrotu g_call. [Tabela dla 22 programów i operacji](logs/costs.log) pokazuje m.in. 47 kopii 26,747 / 26,709 ms, 120 HaarThreshold 122,143 / 114,812 ms oraz 150 InverseHaar 144,993 / 129,975 ms. Po przeniesieniu setterów oczekiwanie przypada na inne wywołania, np. 1283 Map 594,826 → 3610,192 ms i BayerBlur 133,829 → 1500,123 ms. Map obejmuje też bufory stałych. Przedziały zawierają czas innych wątków, nie wolno sumować ich jako czasu GPU. Zera czasu przy licznikach hooków wejścia w surowym logu oznaczają brak pomiaru czasu w tym punkcie.

W każdym Feed Windows tworzy 9 wątków 0x101af959 i 3 wątki 0x1019fbb1. SetThreadPriority 10 × 0 i 2 × −1. win32_posix_private.h mapuje je na odłączane pthread, czeka na tid i ustawia nice odpowiednio 0 i 1. To nie odtwarza planisty Windows. Emulator ma VCOMP_THREADS=1, nie mierzy migracji rdzeni. Bez zmian harmonogramu, taktowań, boost, progów RAM i termiki. Czas, reguła pierwszych metadanych po OPEN, lista par dla tej wersji silnika, D3D11 → GLES, priorytety i odczyty są **NIE 1:1 z Windows**. Dowód zgodności dotyczy bajtów na sprawdzonych wejściach.

## 8. Audyt luk po W8

[Procedura pomiarowa](PROCEDURA-TESTU.md) obejmuje wszystkie grupy z PLAN W8, ustawienia, sygnały i kryteria. Sprawdzono ponownie, które decyzje można odtworzyć bez telefonu.

* 9, 10, 32. W zapisanym w20-biurko.txt przy 2,07× ostrość bazowa 0,47, afzoom 4,59, pierwszy afwinbf 1,90, powtórki afwinbf 4,62 i 4,90. Przy 3,99× odpowiednio 0,26 / 2,15 / 2,08. Nie ma podstaw do zmiany okna na podstawie pojedynczego gorszego kadru. W w20-polmrok.txt przy gain około 21× z afaedark=0 wahania 10,5 i 10,1%, z 1 spadły do 1,2 i 0,9%. Potwierdza to korzyść w tej scenie. Powtórzone W5 windows.py i motion.py nie ustalają brakującego AE+40, echa BF z EIS ani opóźnienia optyki.
* 1–8, 11, 12, 25, 30. [W8 pending](logs/w8pending.log) ponownie 579/579 z ARM. Przy stałym programie zmiana odczytu ET o 1 zmienia wynik. Bez Embedded Data, rzeczywistego PIX, fired i SOF nie można przypisać zastosowania programu. Nie odzyskano również ciągu wejść BG/BE, twarzy po PP ani LSC każdej ekspozycji z DCC12, HDR/FnF/LLF. FA → FB → FA wyklucza zmianę obrazu przez W9 dla tych zadanych danych, nie weryfikuje pomiaru siatki.
* 13–20. YBoost wyklucza próbę vibstep z W8. Kolor gotowego zdjęcia nie daje wartości R16 sprzed Clarity ani stanu WB40/CC40. Nadal brak wspólnego śladu YUV przed enkoderem, aktywnego banku DMI i efektywnego gain. Nie znaleziono nowego źródła settings+0x70 dla ToneIdx. Nie podstawiano results+8+0x738 za dane wejściowe.
* 21–24. [W8 limits](logs/w8limits.log) ponownie 20/20 decyzji ASF. Granica jest znana, ale brak aktualnej skali strumienia przy zapisie tabel Clarka i 24 B ruchu TNR. Wybór przy stałej skali zmieniłby również inne strumienie. Nie połączono tych tabel z CMCD.
* 25, 32. Lukę rozciągania 16:9 odtworzono i skorygowano w §4. Powtórzony Unicorn ConfigureArc [W8](logs/w8scaler.log) potwierdza pary wymiarów i ZoomFactor, nie narzuca identycznego cropu na obu platformach. Dodatkowy rozmiar i wycinek W9 są regułą portu, bez drugiej interpolacji. Test dotyczy HAL3 v4. Port zachowuje W8 dla 4:3, gdzie proporcje obrazu wymagają osobnej kontroli na planszy.
* 27–35. Brak przypisania CSI/CAMIF i DPCM po zmianie DCC, wspólnego ruchu gyro i kadru, sparowanego pomiaru DNG w funkcji ISO i temperatury, odpowiedzi OIS, potwierdzenia czasu i światła impulsu oraz pierwszych klatek i obciążenia obu klastrów. Próba E7 z 20.12 nie dostarcza wszystkich tych danych. Start i czas zdjęcia mierzyć oddzielnie. Pozostałe granice pozostają **NIE 1:1 z Windows**.

## 9. Budowa, sprawdzenie i powrót

[build-all.sh](build-all.sh) korzysta z .android-build.lock. Worker przez istniejący skrypt N5 i clang ARM, potem [Ninja](build.sh) z grafu out/combined-lineage_talkman.ninja, dodatkowo out/.lock. Polityka przez [odtworzenie krawędzi Ninja W7](scripts/policy.py) do build/policy, bez zastąpienia systemowej polityki w out. W logach ostrzeżenia nsjail. Wyniki w logs/ninja*.log i logs/rebuild*. Ponowienie odtworzyło wszystkie siedem sum z logs/pre-rebuild.sha256.

[run-checks.sh](run-checks.sh) wykonano częściami. [--core](logs/core.log) przeszedł, w tym 13 grup [regresji](logs/regress.log), ASan/UBSan HAL i zarządcy, secilc, checkseapp, checkfc, host_init_verifier i libsepol. Oddzielnie przeszły [macierz ARM](logs/matrix.log), tests/costs.py i tests/series.sh. Dla gniazd testy lokalne F11 i W6 używają socketpair, podstawionego connect i write zamiast send. Nie wykonano prawdziwego bind i połączenia procesów telefonu. W [próbie transportu](logs/transport.log) 11/11 przypadków, skrypt na osobnej kopii z transportem zastąpionym przed uruchomieniem. Kontrola odmów, błędu przesyłania, zatrzymania usług, częściowej podmiany i wznowienia, powtórki, uszkodzenia kopii oraz powrotu bez new/.

[Paczka po W8](deploy/README.md), [sumy](modules.sha256), [oddzielne pliki SELinux i init](deploy/policy.sha256). Trzy ELF32 ARM, dwa pliki polityki i dwa pliki tekstowe. Przy wdrożeniu wymagany restart oraz sprawdzenie rzeczywistego typu pliku demona, zwłaszcza przy /vendor tylko do odczytu. Baza vendor_file_contexts z lokalnego out wymaga zgodności na telefonie. Nie restartować z częściowo podmienioną polityką. Bez telefonu, adb, fastboot, zmian kernel/**, boot, APK i commitów. Grafy odczytano z projekt, katalogi grafów poza zapisywalną częścią piaskownicy. Materiały Microsoftu i dekompilacje pozostały lokalnie.

Codex (W9) · 21.12.2026

STAN ETAPU W9: zakończony offline
