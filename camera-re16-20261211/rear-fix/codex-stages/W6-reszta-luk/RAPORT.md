# Lumia 950 – W6, 20.12.2026 · Codex (W6)

## 1. CDS i N1
Po wznowieniu brakowało raportu. Zachowano PLAN, orig, test i build z pierwszej sesji. W3 wykazał problem w Clark CPP (0x7d62 i 0x18c08), X6h i zrzut tnrwin-artefakty. W HAL3 konfiguracja od nowa zeruje mTalkmanTnrActive, ustawia go tylko re16.tnrwin=1 (dom. 0). Sam bit 0x20000 w persist.camera.hal3.prv.feature nie zmienia CDS. To poprawka izolacji W3, **NIE 1:1 z Windows**. tests/cds.py kompiluje blok HAL i sprawdza cztery kombinacje. logs/build-1.log – Ninja, 5/5, camera.msm8992.so. N1 sprawdza tylny snapshot jak W3, reszta still bez zmian, zintegrowany kod HAL zamiast ponownego nakładania łatki i 26 sum (gamma z W1, snapshot z W3). logs/n1-current.log PASS, Unicorn i host. Na telefonie scena A, ruch ręki i szew UV, re16.tnrdiag=1, porównać RE16_TNR_DIAG cfg/first_req/parm/meta przy 0/1 i po ponownym otwarciu.

## 4. Wdrażanie
W2 i W3 omijały kontrolę bazy po pierwszej kopii. Teraz sprawdzają bazę także wtedy (FORCE pozostał jawnym wyjątkiem wdrożenia), rollback weryfikuje manifest kopii i bieżący plik. Przed mv sprawdzamy SHA pliku tymczasowego. EXIT, INT i TERM uruchamiają sprzątanie i próbę wznowienia usług przy błędzie w trybie restart. To nie jest transakcja wieloplikowa. Po utracie łączności potrzebna jest kontrola usług i ewentualny rollback. tests/transport.py – najpierw reprodukcja pozostałości W2, potem PASS W2/W3/W6 przy awarii push, złym SHA, nieznanej bazie ze starą kopią, powtórzeniu i rollback. Tylko lokalny model. Bez nowego propa.

## 2–3. Sprawdzenie śladów telefonu (zakres N, bez edycji modułów N)
Pierwotne zera dotyczą 17.12 (F1 P1, A:788, C:1129, FA:1106). F1 sprawdza data_offset, unieważnia cache dla samych zer i ogranicza WB-only do tego samego fd/sensora/sesji. W X*, AFZOOM i AEDARK 19.12 jest 788 wpisów RE16_SRGB_IOCTL, 0 zerowych tripletów, 743 razy 7f0. Wymaga telefonu – dla ustalenia wejścia Clarka powtórzyć A z quietpreview=0, winsrgb=1, srgb=0/1 i porównać WIN_SRGB_IOCTL z RE16_SRGB_OFFSETS_SKIP. Źródło Clarka zamiast CCM+0x10..18 (0x46e674 → 0x5234fc), **NIE 1:1 z Windows**.
AFZOOM:4824 to mm-camera-CORE aec_set_parameters przy konfiguracji 1440×1080, jeszcze przed zmianami zoomu (11042–11227). Ten sam komunikat X1:1106 bez zoomu. Nie stanowi dowodu, że Windows AEC dostaje błędną siatkę. aec_live.c:179–188 wyłącza dane twarzy przy dodatkowym PP. Do potwierdzenia na urządzeniu – porównać SOF BG/BE, VFE, PP, op21 i zmianę AE na jasnym celu przed i po zoomie. Brak danych do sztucznego wpisania geometrii do bloba.

## 5 i 7. Pamięć, wydajność i wyniki W2–W5
X8a-worker1: RE16_ARC_WORKER_SKIP oraz FALLBACK errno=22. W2 dodał estymację 3.10, priorytet v2 przy obu propach i RE16_ZSL_SESSION. Na X1 w. 3033/3764/4797/5251 czasy wynoszą 2808 + 5245 + 2199 ms. tests/timing.py i logs/timing.txt – 25 ujęć, mediany od press do kolejki 2772 ms, do ARC_APPLIED kolejne 5537 ms (sam Analyzer 5270 ms), do saved kolejne 2059 ms, łącznie 10368 ms. To znacznik skryptu, nie czas fsync. Mediany liczone oddzielnie. Brak podstaw do przypisywania całych 10 s enkoderowi. init.talkman.camera.rc:35–47 ogranicza qcamerasvr do 0–2, re16.camcpu=1 z vendor.camera.talkman.streaming=1 już rozszerza do 0–2,4–5. Worker i qcamerasvr są różnymi procesami. Bez zmiany limitów termicznych i wzoru W2 przed pomiarem LMK (zgodnie z briefem). Testy urządzenia w kolejce.

## 6. SELinux
X1:597–598 AVC vendor_default_prop w AsyncTask, 3769–3771 vendor_talkman_camera_prop w ImageSaver. Osobno connectto do camera (abstrakcyjne talkman_arc, w1-results.txt:4). pending/selinux-lumia.patch dla android-19 selekcjonuje certyfikat publiczny z APK 9664 (25b90711…03c4) oraz org.lineageos.lumiacamera, zachowuje untrusted_app_all i levelFrom=all. Pozwala tej domenie na connectto do domeny camera, użycie przekazanych fd przez camera i odczyt typu właściwości aparatu (m.in. arcfast). SELinux nie rozróżnia tu nazw abstrakcyjnych gniazd domeny. Nie przyznano dostępu do vendor_default_prop ani default_prop – ślad nie wskazuje konkretnego klucza. tests/policy.sh sprawdza certyfikat, łatkę i kompilację reguł z vendor_policy.conf. Łatka poza paczką, wymaga pełnej integracji ROM z mac_permissions, seapp, neverallow i testem enforcing. Bez zmian klucza, APK i aktywnej polityki.

## 8. Klatka, temperatura i EXIF
* libtalkman_sensor_ack.so – re16.ccistamp=1 (dom. 0) odczytuje eksport W1 po udanym zapisie poza ack_guard. Warunki to pełny zestaw, ten sam sensor, niezerowa sekwencja, zgodne AG/DG, linie i shift oraz czas wewnątrz tego ioctl. Bez stempla, przy błędzie i po zmianie generacji pozostają zabezpieczenia użytkowe. Nie jest to odczyt CSI Embedded Data. N+2 nadal **NIE 1:1 z Windows**. tests/cci.c oraz F3 front.sh z FA, RAW i DNG, logs/f3.log.
* camera.msm8992.so – ZSL bez trybu historycznego pozostawiał tryb lampy bieżącego JPEG. Korekta błędnego przypisania bez nowego propa, tylko po udanym ZSL. OFF/READY jak v2 0x10, AUTO 0x18 zachowane. tests/flash.py czerwony przed, zielony po. tests/hal.sh sprawdza też przesunięcie +100 RAW/metadata, 15 s stabilnej AE i brak EXIF przez lokalne socketpair z SCM_RIGHTS.
* talkman-icarosd – re16.tempconnect=1 (0) z arcwin1to1=1 na tyle wybiera historię względem RAW po connect (warm-up do 10 s), przed boostem, retry ≤1 s i wspólny deadline, odbiorca czeka 5 s. Wersja wyłączona zachowuje kolejność N6b. Test F11 z kontrolowanym przejściem 23→44°C, timeout i błędna sekwencja, logs/temp.log. Sysfs bez czasu pozostaje przybliżeniem, **NIE 1:1 z Windows**.
* APK W1 LumiaWindowsArc.java:351 – 127 jest prawidłowe dla siedmiu bitów width v6 (talkman_icarosd.c:767). Bit 6 po przesunięciu daje 128. Nie poszerzam maski o niezdefiniowane bity. Łatka porządkuje nazwy, bez zmiany ABI.
* logs/build-8.log – Ninja 15/15 pod flock. Trzy moduły ARM32, paczka przyjmuje W3 HAL, W2 icarosd i W1 ACK lub bieżące W6. Bez boot i APK.

### Uzupełnienie do 6 i 8
Test polityki rozszerzono o version_policy 32.0, secilc i checkseapp na lokalnych plikach platformy, system_ext i vendor. W logs/policy-check.log link jak w grafie userdebug i selektor seapp przechodzą. Oddzielny link z kontrolą neverallow wykazuje **11 istniejących naruszeń** w bazie oraz te same 11 po zmianie (m.in. init, GPS, camera vendor_file, sysfs_cpu_scaling_min_freq). Skrypt porównuje reguły i odrzuca różnice. To ograniczenie obecnego ROM. Nie wyłączono żadnych dodatkowych reguł w urządzeniu. Plik logs/policy.log zachowuje diagnostykę rygorystycznej próby. Bez testu scalania mac_permissions w pełnym obrazie ani potwierdzenia tożsamości procesu po instalacji.

Raport W1, wiersz 41, potwierdza zastosowanie łatki N6. Jej dekoder CCI czyta shift pod 0x3100, natomiast imx230_longexp_wrapper.c:183 i ack_decode używają 0x3028. Dla shift > 0 fałszywe zero uniemożliwia dopasowanie. pending/cci-imx230-shift.patch poprawia dekoder tylko dla tyłu na bazie W1. tests/cci_shift.py odtwarza błąd na wyodrębnionej pętli z N6, nakłada łatkę bez fuzz i kompiluje warianty 0–7 dla obu kamer. Nie zmieniano drzewa jądra, nie budowano boot. Do tego czasu bez zgodności shift zostaje czas użytkowy. Na urządzeniu potrzebne są jednocześnie parametr W1 talkman_cci_ack_stamp, dostęp do sysfs i re16.ccistamp=1. Sprawdzić timeUs w TalkmanSensorACK przy persist.camera.talkman.ackdiag=1 oraz porównać z mono_ns / 1000 z tej samej sekwencji.

## 9. Kadr JPEG HAL3 i tryby matrycy
Przed W6 talkmanArcApply odrzucał wszystkie zdjęcia z zoomem przy wejściu HAL3. Za persist.vendor.camera.talkman.re16.halarczoom=1 (dom. 0) korzysta z przeliczenia cropu na active array i reguły W1 LumiaWindowsArc.java:1002–1025. Tylko tył, pełny RAW 5344×3744 z tej ekspozycji, środek, znany format oraz skala do 4× z tolerancją zaokrąglenia. Dla zoomu nadal wykluczone ZSL. Błędne dane, przesunięcie środka o ponad dwa piksele, obcy format lub brak RAW pozostawiają natywny JPEG. Zwykłe powiązanie RAW sprawdza teraz również kamerę. W teście dwóch sensorów o tym samym czasie poprzednia wersja wzięła przód dla żądania tyłu. Ten jednoznaczny błąd przypisania naprawiono niezależnie od propa. Test skrajnego cropu 4×3744 ujawnił też błędne 1×, usunięte przez sprawdzenie proporcji.

| AFZOOM 19.12, wiersz | Skala APK | Okno od lewego górnego rogu do prawego dolnego (bez niego) |
|---|---|---|
| 10050 | 1 | [176,0]–[5168,3744) |
| 16820 | 2,108108 | [1488,984]–[3856,2760) |
| 22076 | 3,9914713 | [2046,1402]–[3296,2340) |

tests/zoom.py odtwarza okna dla zrekonstruowanych cropów 4:3 i osobno sprawdza 16:9. tests/hal.sh testuje także 20 MP, SCM_RIGHTS, kadr 2×, Y i UV w 640×480 na syntetycznym wyjściu ARC. To nie jest pomiar metadanych z nowego HAL. **NIE 1:1 z Windows** – skalowanie dwuliniowe i zaokrąglenie portu zamiast pełnego Arc.Scaler.Config / 007_Scaler. Zmiana dotyczy klienta JPEG HAL, osobna ścieżka APK z jawnym RAW pozostaje bez zmian.

N2, replay ARM 0x411f7c i FindSensorMode 0x4049a4 z 0AEACA05.dcc w logs/audit-check.log. Windows udostępnia 17/18 trybów, pomija 0xff11. W VF przełącza DCC 11→16 dla 16:9 i 12→17 dla 4:3. Port N2 ma dziesięć slotów Clarka dobieranych przy konfiguracji. Zmiana w locie wymaga zatrzymania strumienia, potwierdzenia trybu sensora, CSI, CAMIF, DPCM, opróżnienia buforów i odtworzenia sesji wraz z AF. Sama zamiana prostokąta tego nie realizuje. Wymaga telefonu i śladu pierwszego SOF po przełączeniu. Nie dodano przełącznika pozorującego zmianę trybu.

## 10. EIS i raportowanie
Sprawdzono rzeczywisty adapter P3 i tabelę qccamavs8992.sys 0x4a8244. 720p → 1408×792, 1080p → 2112×1188. Przy re16.eis=1 są już obsłużone held=1 jak w 0x5578f8, vm=0,025 i 24/30/60 fps. Test P3 4A/4B przeszedł. W QCamera3HWI.cpp:1737–1755 i 2721–2749 wybór zależy od konfiguracji i pierwszego żądania. Brak sterowania Camera2 i potwierdzenia przekształcenia dla każdej klatki. Pozostawiono OFF w charakterystykach i wynikach (3936, 5526). Deklaracja ON oparta tylko na propie byłaby błędna. **NIE 1:1 z Windows** – potwierdzenie osi, synchronizacji żyroskopu i rzeczywistego kadru wymaga telefonu.

## 11. Historia 3A, start, AF, DNG i ARC
* L1–5. N6 w Unicorn porównał podział gain 0x48ee84 (56/56) i ISOValue 0x48aaf6 (76/76, w tym 4 MakerNote). Testy E3 i N6 sprawdzają sensor DG, pomyłki sesji, lampę, zmianę ekspozycji i świeżość danych. Powiązanie zapisu z klatką na podstawie SOF pozostaje **NIE 1:1 z Windows**. Dla twarzy przy dodatkowym PP brak potwierdzonego wspólnego układu op21 i BG/BE. Zachowano odrzucanie niepewnego ROI. Rozstrzygnie je dopiero ślad twarz, statystyki i kadr z jednej sekwencji.
* L6–8, 11–12, 25. W N6 dobór najnowszego rekordu v2, LSC 17×13 i ścieżki A/FA sprawdzono przy prawidłowych i brakujących wejściach. Samo działanie solvera AWB 0x4977b8 i Icaros 0x10102f42 nie dowodzi zgodności historii, etapu still i DCC12. Zastępowanie brakujących danych mapą z innej klatki zafałszowałoby test. Potrzebne A→B→A, flash, EV i ręczne WB z identyfikatorem RAW. Przy HDR/FnF/LLF pozostaje weryfikacja czasu i metadanych każdej składowej.
* L9–10, 31–32. W4/W5, E3, front-colour-start i replay AF obejmują 6 dotknięć, reset, nieaktualne wyniki, blokadę i 13 powtórzeń skanu w ciemności. W5 usuwa w replay dwa resety. W4 zawiera W5. Filtry startu, opóźnienie przejęcia i CAF po zmianie cropu są **NIE 1:1 z Windows**. Brak optycznego pomiaru ostrości i pierwszych klatek po ponownym otwarciu, więc bez zmiany progów.
* L28 i 30. F3 front.sh odtwarza FA, 3300 punktów neutralnych, 13 572 bajty OpcodeList2 względem Icaros, niezmienione próbki, odrzucenie złego DG, brakującej i starej siatki. N6 testuje dekodowanie DPCM, przód z bazą ISO 100 i LSC. Rzeczywiste BlackLevel, NoiseProfile oraz zafarb po zmianie sensora wymagają pary DNG/JPEG z telefonu w kilku temperaturach i ISO. Nie wyprowadzano kalibracji drugiego egzemplarza z danych pierwszego.

## 12. ISP oraz uzupełnienie 2–3
Nie było raportu ani paczki w W6/neon przy weryfikacji. Codex (W6) sprawdził ślady i działanie aktualnych modułów niezależnie, bez edycji windows_gamma, windows_color ani windows_aec. Brak potwierdzonego błędu wymagającego poprawki w tych katalogach. W szczególności AEDARK:2468 powtarza pojedynczy komunikat konfiguracji Clarka. Sama linia nie identyfikuje źródła statystyk po zoomie.

| Luki | Weryfikacja i granica offline |
|---|---|
| 13–14 | X3c capQ8=8189 jak 0x538884, F7 potwierdza ograniczenie do 0xfff Q7. tests/phone.py kompiluje warunki produkcyjne i sprawdza 16 kombinacji. YBoost wyklucza Vibrance, ltmwin wyklucza ltmhw. SCE40 przy chromaoff nie wyłącza aktywnego Vibrance. logs/isp-check.log zawiera 64 przypadki obserwatora i próby PIX. Kolejność YBoost, aproksymacja ISO oraz wejście offsetów Clarka są **NIE 1:1 z Windows**. |
| 15–18 | Kontrole P2/P3, F7 i N1 potwierdzają ścieżki gamma, LTM i warunki trybu. Wyłączenie LTM w zwykłym VF wynika z 0x4747e0 i 0x52e64a. ToneIdx ma znaczenie w torze Windows AE z ważnym rekordem. Bez niego nie ma podstawy do wpisania stałego indeksu. Zatrzaśnięcie wszystkich banków LTM w odpowiednim SOF wymaga urządzenia. |
| 19–20 | F7 sprawdza IPC 544 B, SOF, czas i DMI LA40 bez zastępczej krzywej. F4 testuje 33 pakiety BPC. N1 sprawdza profile obu sensorów i rozdzielenie bitów BPC/BCC/ABF w 0x440. Dynamiczne progi 0x476b08 i 0x471500 nadal zależą od przypisania gain do klatki. Brak sprzętowego odczytu aktywnego banku i zsynchronizowanej rampy gain. **NIE 1:1 z Windows**. |
| Kolor wideo | 0x471788 daje osobne przestrzenie dla VF i wideo. W Clark chroma_enhan40 jest przed rozdziałem. Globalne BT.709 limited zmieniłoby także VF BT.601 full. Wymaga porównania barw przed enkoderem i po dekodowaniu oraz sprawdzenia zakresu i znaczników wideo. |

## 13. CPP, DPCM, OIS, lampa, wideo i czas
* L21–24. F5 i N1 sprawdzają role Clarka i 16 profili CPP, także ASF/WNR przodu. Oryginały 0x46d9bc, 0x475664 i 0x46fd48. Sześć węzłów gain, kwantyzacja WNR, brak 24 B parametrów ruchu TNR i nieznany stan TNR w Windows VF pozostają **NIE 1:1 z Windows**. CMCD 0x449cdc ma odrębną ścieżkę, przeniesienie sigmy wprost do CPP byłoby błędem. F4 odtwarza przebieg Clarity nr 15 z A i FA, a zgodność na ruchomym obrazie, przy wysokim gain i po zmianie DPCM wymaga testu optycznego.
* L29 i OIS. F6 odtwarza qccamflash 0x409dc0, miks AWB, echo, STOP i progi AUTO 392/393. F9 – red-eye, bloki OIS 0x0014–19 w 0AEACA05.dcc i ślady trybów 1/4/5/6. Nie ma informacji o rzeczywistym impulsie Hill, czasie odcięcia, ruchu optyki i stanie standby po zamknięciu. Bez zmiany prądów, automatyki czerwonych oczu i domyślnych ustawień OIS.
* L26, 33–35. W V01/V02 start wideo trwał ok. 1,16 s. Pozostają konfiguracja sesji i enkodera. videostart, quietpreview i camcpu to istniejące optymalizacje portu, **NIE 1:1 z Windows**. Podział czasu zdjęcia w pkt 7. Brak pomiaru pracy ciepłego workera W2 i obciążenia obu klastrów po zmianie cpuset. Nie podnoszono limitów termicznych.

## 14. Decyzje właściciela
Pozostawiono bez zmian trwałe ustawienia produkcyjne, Living Images i zwiększanie prądów LED (KOLEJKA 5, 23, 20). Paczka nie zapisuje propów. Ograniczenia sprzętowe i zgody na testy pozostają w kolejce.

## Odbiór offline i wdrożenie

Wznowiono z istniejących plików. Graf źródeł i wyszukiwanie punktów wejścia zapisano w logs/graph*.txt. Kopie 15 zmienianych plików współdzielonych są w orig/. Nowy nagłówek sensor_ack/cci_stamp.h nie miał wcześniejszej wersji. Build przez build.sh pod flock $WORK/.android-build.lock wykorzystuje out/combined-lineage_talkman.ninja. Końcowa przebudowa 10/10 w logs/build-final.log, ponowienie bez pracy w logs/build-verify.log. package.sh przygotował [mini-paczkę z instrukcją dla Opusa](deploy/README.md). Pełne sumy w [modules.sha256](modules.sha256) są identyczne z deploy/new.sha256, zweryfikowane osobno w out i w paczce.

| Moduł ARM32 | Początek SHA-256 | Zmiana |
|---|---|---|
| camera.msm8992.so | 9e27f6a4da6b70ae | CDS, identyfikacja RAW, EXIF ZSL, opcjonalne kadrowanie rear JPEG |
| talkman-icarosd | 0d339d97c89e0e5e | opcjonalny wybór temperatury po połączeniu |
| libtalkman_sensor_ack.so | 39632ea915514095 | opcjonalny odczyt czasu CCI |

W6 stosować po W1 → W2 → W3. W4 zawiera W5 i dostarcza osobną parę AF. Wszystkie trzy nowe właściwości re16 domyślnie 0. Szczegóły prób i wycofania w [kolejce](../../../KOLEJKA-1do1.md) i instrukcji paczki. Skrypty W6 sprawdzają komplet przesłanych plików przed pierwszą podmianą. tests/transport.py odtworzył także przywrócenie HAL mimo usunięcia jego wiersza z manifestu kopii (logs/backup-before.log). W2/W3/W6 sprawdzają teraz każdy przywracany plik. Testy z brakującym wierszem, uszkodzonym transferem, odmową ostatniego push W6, nieznaną bazą i zmianą kolejności przeszły. Po ostatniej zmianie uruchomiono ponownie oba oryginalne dry-run W2 i W3 (logs/transport-w2-final.log i transport-w3-final.log).

### Powtórzenie i zakres testów

Uruchomienie `bash run-checks.sh` łączy dwie sprawdzone części. W tej sesji uruchomiono je osobno jako `bash run-checks.sh --core` i `bash tests/regress.sh`. Wyniki końcowe znajdują się w logs/core-final.log oraz logs/regress.log. Wcześniejsze pliki z nieudanych prób służą do porównania, w szczególności F7 odwoływał się do starszego obrazu źródeł sprzed integracji W1.

* W6, N1, P3 EIS, N2, F3–F7 i F9 przeszły w zakresie opisanym powyżej. tests/audit.sh i tests/isp.sh uruchamiają wybrane testy funkcjonalne tych etapów. W F7 użyto obecnego obserwatora W1. Sprawdzono N1 względem 26 sum, w tym dwóch późniejszych wydań.
* N5/N6 oraz W2/W3 przeszły w dostępnym zakresie. Stare manifesty pozostały zachowane. tests/regress.sh porównuje aktualny produkt z ostatnim manifestem dla danej ścieżki, a historyczne paczki sprawdza osobno. W1 przetestowano na tymczasowej kopii dystrybucji bez istniejącego phone-backup. Oryginalna kopia urządzenia pozostała na miejscu. W4/W5 przeszły, w tym codex-p2, neon-p3, front-colour-start i E3.
* Ograniczenie piaskownicy w logs/bind.log – AF_UNIX bind zwraca EPERM. **Pominięto trzy różne testy demona** test_daemon_e2e.py, test_n6b_daemon_dynamic.py i test_w2_daemon_meminfo310.py. Skrypt wypisuje SKIP przy każdym dotkniętym zestawie i uruchomi te testy na hoście z działającym bind. HAL N6b i zarządca F11 korzystały z lokalnych socketpair, w modelu odpowiedź przez write. Działały ASan/UBSan, bez LeakSanitizer. Nie potwierdzono pełnego cyklu demona z rzeczywistym nasłuchem.
* Bez połączenia z telefonem, instalacji, commitów, zmian w kernel/** i bez przebudowy APK ani boot. Trzy łatki w pending/ nie są częścią deploy. Odbiór offline nie rozstrzyga jakości optycznej, czasu po rozgrzaniu, LMK, egzekwowania SELinux ani zgodności pełnego toru 1:1 z Windows.

Codex (W6)

STAN ETAPU W6: zakończony offline
