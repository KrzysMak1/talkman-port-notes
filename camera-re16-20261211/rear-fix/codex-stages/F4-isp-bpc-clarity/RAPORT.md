# F4 · ISP BPC44 i Clarity, 18.12.2026

## 1. BPC44, luka 20

Opis „tylko obserwator” był nieaktualny. P3 podmienia 56 B Chromatix od +0x3c98 i sąsiedni BCC w snapshot/default_video. SMIApp 0x502f8 + 0x3c98, FNV e6b4f93a, gain 4,0–4,2, Fmin 32, Fmax 96→64, pary 20/2 ×4. To parametry ISP. DCC 0006/09 (0x2d497, qccamcore 0x45f684) dotyczy oddzielnego DPC. Komunikat „No defective pixels set by sensor event” dotyczy listy ABCC. W phone/scene-1213/R04-bpc44.logcat.txt w. 1254, 1593 i 1937 już widać odpowiednio 00004020, 00006020 i 00005620 z końcówką 00205002/01405002/00005002. Zbiorczy sukces listy nie mówi, czy blok był włączony.

W Windows qccamcore 0x52ae4c → 0x52b2d8 → 0x52b3ec (gain) → 0x52b4dc i qccamisp 0x419c70 dają cztery słowa VFE44. W Clark libmmcamera_isp_bpc44.so+0x12f4 ID=3, deskryptor +0x1f10. Unicorn uruchamia libmmcamera2_isp_modules.so+0x16fdc do +0x17276, dla ID 3 gałąź +0x1709a i +0x1724e daje MASK 0x440/1/0 lub 1. Nie ma dowodu, że Clark zawsze wyłączał BPC.

F4 dołącza MASK 0x440/1/1 do kopii listy z dokładnie jednym prawidłowym zapisem 0x444..450. Reszta rejestru demosaic bez zmian. Warunki to persist.vendor.camera.talkman.re16.bpc44=1 (domyślnie 0, restart usług po zmianie z uwagi na pthread_once P3), rozpoznany tylny profil, niezerowa sesja, pełny odcisk bloku Windows i zgodne słowa. Brak danych pozostawia oryginał. Działa też przy quietpreview. Nie wymusza bitu w późniejszych osobnych komendach wyłączających. **NIE 1:1 z Windows**. Zgodne pakowanie, interpolację w czasie wykonuje Clark. Lista nie niesie ID sesji. F4 wymaga, by aktywne konteksty Gamma44 wskazywały tę samą sesję tyłu z profilem Windows. Test dwóch sesji wykrył ryzyko nadpisania ID, po poprawce konflikt blokuje maskę, a zniszczenie kontekstu usuwa jego stan. Bez osobnej mapy wad ABCC i bez zmiany HDR, RAW, ARC.

Test hosta przed zmianą nie znalazł maski. Po zmianie 33/33 pakietów WinCore → WinISP (sweep Fmax, nie symulacja AEC), trzy zgodne z R04, negatywne testy deskryptora i sesji oraz niezależny replay Clarka przeszły. Build przez Ninja, moduł vendor/lib/libtalkman_windows_gamma.so. Wymaga istniejących libchromatix_mot_imx230_snapshot.so (c137826e215ea529) i default_video (04dc1c8d337a66f0).

Telefon, SCENA-TESTOWA A i B, AUTO tył, statyw, ekspozycja stała w obrębie pary, winblack=1, quietpreview=0, bpc44=0/1 po restarcie. Zebrać po pięć ciemnych klatek, YUV podglądu, wideo, DNG kontrolnie, logcat z gain, SOF i aktualizacją VFE. Przy 1 oczekiwane RE16_BPC44_IOCTL fd=… session=… mask440=1 words=00004020/00205002/01405002/00005002 rc=0 w B i początek 00006020 w A, przy 0 i na przodzie brak tego tagu. Porównać liczbę stałych odstających pikseli (>8 MAD w ≥4/5 klatek) i drobny druk. Sprawdzić przełączenia kamer oraz odczyt 0x440 po aktualizacji, jeśli dostępny. Wynik ioctl nie potwierdza działania na matrycy.

## 2. E6 Clarity, luka 14

Wcześniejszy opis P4 pomijał przeliczenie procentów w wywołującym. DCC 0006/0f, windows-rear.dcc 0x2ea92+930 i windows-front.dcc 0xbd06+888 dają 30 oraz 40/50. Icaros 0x1017191e–0x1017193a przelicza amount na floor(30×256/100)=76. Funkcja 0x10171e48 ustawia przez 0x10181a5c **11 stałych**, w tym 76/256 i minWei równe floor(255×procent/100)/256, czyli 102/256 lub 127/256. Nie liczy pikseli i nie pobiera prostokątów twarzy. Część pikselowa jest w DXBC 24e6f5488bcb14c0, powiązanym z VS 20927479d7298353. Zob. icaros-gpu/glsl oraz [tył, w. 36 i 247–248](logs/pass-A.log) i [przód](logs/pass-FA.log).

Po odjęciu środka UV (0,413187 i 0,611477) shader obraca i skaluje współrzędne współczynnikami 0,375 i −0,3125. Kwadrat odległości poza asymetryczną strefą skóry daje wagę ograniczoną do [minWei,1]. Niech B będzie rozmyciem Y jądrem [1,2,1] w obu osiach /16, G interpolowaną siatką jasności, m=0,50012213. Shader ogranicza do [0,1] wynik Y + 2×amount×waga×(m−|B−m|)×(B−G). Zmienia kontrast lokalny głównie w półtonach.

**NIE 1:1 z Windows**. Oryginał potwierdzono w ARC, brak dowodu na jego uruchamianie w wizjerze W10M. W HAL3 przy persist.vendor.camera.talkman.re16.clarity=1 (domyślnie 0) QCamera3RegularChannel podaje GLES3 wyłącznie wychodzący podgląd IMPLEMENTATION_DEFINED NV12 VENUS. Wizjer nie dostaje tekstury statystyk ARC. Zamiast niej pierwszy przebieg szacuje G w 72×54 R8 z 8×8 próbek biliniowych na komórkę całej klatki. Drugi stosuje wzór do NV12 po ISP, z interpolacją chromy, czterema próbkami biliniowymi Y i kwantyzacją do 8 bitów. Zapis tylko widocznego Y po udanym odczycie GPU, przed bufRelease. UV, padding, strumień kodera, RAW, callback NV21 i ARC pozostają poza zapisem. To synchroniczny transfer przez pamięć hosta. Koszt wymaga pomiaru na Adreno. Nieobsługiwany rozmiar (m.in. szerokość niepodzielna przez 4 lub wymiar >4096), niezgodny układ, błąd invalidacji lub niedostępny EGL pozostawiają oryginalną klatkę.

R04-bpc44.logcat.txt w. 284, 880 i 915 potwierdza legacy/0 isRemote? 0 w cameraserver i wyjście 1440×1080. Dotychczas w vendor_sepolicy brakowało dostępu cameraserver do KGSL. Dodana pojedyncza reguła dla gpu_device, jak w legacy QCOM. Uprawnienie procesu jest stałe, wywołanie GLES zależy od propa. Test polityki sprawdza dokładną różnicę względem kopii sprzed F4.

**Weryfikacja**. [run-checks.sh](run-checks.sh) uruchamia w Unicorn oryginalny fragment od 0x1017191e oraz Analyzer ARM na zapisanych RAW A i FA z 17.12 przez loader F1b i Mesa. Przechwytuje wejścia, stałe, transformację VS i wyjście pierwszego pasa Clarity (draw 15). Zgodność 11/11 float bitowo dla obu kamer. Wzór NumPy z oryginalną siatką 72×54 R16 i Y/UV sprzed draw 15 różni się od wyjścia FP16 o <1/2048 na 513024 i 248832 pikselach, MAE 0,000177 i 0,000150. Osobno produkcyjny GLES na wycinkach zapisanych NV12 F1b A i FA-fixed, z odtworzonym paddingiem VENUS, względem niezależnej realizacji **tej samej heurystyki**. Na 1440×1080 i 720×406 maksimum 1 kod Y, MAE 0,0293 i 0,0334 kodu, zmieniono 651807 i 128706 pikseli. Odtworzenie powtarzalne, test braku EGL, krótkiego bufora, niezgodnego offsetu, ID i szerokości, UV i padding bez zmian. Nie oznacza to błędu jednego kodu względem zdjęcia Windows.

**Telefon**. A, C i B według SCENA-TESTOWA.md, oba aparaty, statyw, AUTO bez lampy. Porównać clarity=0/1, pozostałe propy bez zmian. Zachować PNG, NV12 wizjera, nagranie, DNG i logcat z AVC, pomiar FPS i temperatury przez 60 s. Przy 1 oczekiwane RE16_CLARITY camera=0 frame=… size=1440x1080 stride=1536 applied=1 grid=72x54 amount=76 inv=0 clean=0 us=… i analogicznie camera=1. Przy 0 brak tagu. Sprawdzić detal druku i tkaniny, skórę, halo, szum, cienie i płynność, przełączenia kamer oraz start/stop wideo. Oddzielić czas kompilacji od kolejnych klatek. Zbadać applied=0, skip=layout, clean≠0, AVC i opóźnienia powyżej budżetu klatki. Moduły do próby w tabeli niżej.

## Build, moduły i regresje

Kopie zmienianych plików są w orig/ ze ścieżkami od work. Nowy nagłówek HAL3 to talkman_clarity.h. Żadnych zmian w APK, jądrze ani domyślnych propach. [build.sh](build.sh) używa m -j12 dla lineage_talkman-userdebug. [Soong nie utworzył gniazda](logs/m-all.log) (setsockopt EPERM), więc użyłem bash build.sh ninja z istniejącym grafem. [Polityka i neverallow](logs/ninja3.log), [HAL](logs/ninja4.log), [gamma](logs/ninja5.log) przeszły. [Powtórka](logs/ninja-final.log) bez zadań. [SHA-256](modules.sha256), poniżej pierwsze 16 znaków.

| Plik od katalogu produktu talkman | SHA-256 | Punkt |
|---|---|---|
| vendor/lib/libtalkman_windows_gamma.so | ffc317653192811d | BPC44 |
| vendor/lib/hw/camera.msm8992.so | 8a0294f678035af9 | Clarity |
| vendor/etc/selinux/vendor_sepolicy.cil | 8e341fa2dc183fab | Clarity |
| vendor/etc/selinux/precompiled_sepolicy | cc0108bc595aab3a | Clarity |

[Wyniki F4](logs/verified-hal.log) · rc=0. Test metody HAL3 na hoście z atrapami Android/ION obejmuje brak propa, wartości 0, 10, 1, zmianę na 0, brak bufora, niezgodną trasę, złą geometrię i błąd invalidacji. GPU Mesa. Osobno run-checks.sh kompiluje rzeczywisty wrapper P3 i callback Gamma44 z oboma profilami, sprawdza flagę i czas życia sesji. Odczyt pamięci w teście listy VFE przez adapter hosta F1. Nie jest to pomiar sprzętu.

[Regresje](logs/regress.log) · codex-p2, neon-p3, front-colour-start, F1 i F1b rc=0. Nie zmieniałem skryptów poprzednich etapów. [test-prior.sh](test-prior.sh) zawiera jawne powtórki kontroli archiwalnych z nowymi wartościami, [log](logs/prior-final.log).

- [F2](logs/F2-poziom1.log) rc=1 tylko na test-artifacts.py:22, który dopuszcza względem E8 wyłącznie zmianę F2. Pozostałe testy przeszły. Sprawdziłem, że po odjęciu dokładnie jednej reguły KGSL polityka jest identyczna z kopią sprzed F4, a test artefaktów F2 kończy się powodzeniem.
- [F3 przed zmianą](logs/F3-before.log) rc=0, [po zmianie](logs/F3-direct.log) rc=1 dokładnie na dwóch SHA bibliotek zmienionych w F4. Z tymczasowym manifestem (4 oryginalne SHA F3 i 2 F4) całe F3 rc=0, w tym ponowne rendery A/FA z identycznymi SHA NV12 i DNG 991/991.
- [E5](logs/E5-la40-color.log) rc=1 w srgb-offsets-test i la40-consumer-test. W piaskownicy process_vm_readv dla własnego procesu zwraca EPERM. [Pełna powtórka z adapterem F1b](logs/E5-host.log) rc=0, w tym MICOPT i sRGB. Adapter odczytuje /proc/self/mem wyłącznie w dwóch testach hosta.
- [E8](logs/E8.log) rc=1. Skrypt porównuje źródło i binarium icarosd z wersją sprzed F3, a polityki SELinux z wersją sprzed F2 i F4. Przeszły kompilacja hosta, ASan/UBSan, blokady oraz kontrola wyników JUnit 167/167. Test komunikacji nie wystartował. [Pomiar](logs/host-limits.log) wykazał SIGSYS (−31) dla 32-bitowego demona i niezależnie EPERM przy bind AF_UNIX.
- Zgodnie z COMMON [filtr F1b](logs/archives-excluded.log) zatrzymał przed odczytem trzy porównania z rear-fix/deploy-*, jedno w E8 i dwa w [E7](logs/E7.log). Stąd także rc=1 w zagnieżdżonym E7. [Osobne kontrole lokalne](logs/baselines.log) potwierdziły cztery reguły dodane w E8 względem kopii z telefonu, SHA lokalnego boot.img, zgodność ramdisk i parametrów oraz jądra Hill z kompilacją E7.

## STAN ETAPU: zakończony offline

Obie funkcje są domyślnie wyłączone. **NIE 1:1 z Windows** z powodu interpolacji progów przez Clarka oraz przybliżonej siatki jasności Clarity w podglądzie. Pełna regresja E8 pozostaje niezaliczona. Skuteczność BPC44 na matrycy, obraz wizjera i koszt GPU na Adreno wymagają telefonu. Obie próby wpisano do „Testów odłożonych” w KOLEJKA-1do1.md. Bez ADB, flashowania i commitów.
