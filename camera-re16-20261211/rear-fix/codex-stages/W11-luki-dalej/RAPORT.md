# W11 · zgodność aparatu z Windows
Codex (W11) · 21.12.2026

Brak poprzedniego PLAN i RAPORT. Odczytano BRIEF, UWAGI-RECENZJI, LOCKS (brak zajętych plików), LUKI, audyt i procedurę W9, wynik W10, DO-TESTOW oraz README emulatora. Graphify z katalogu projekt, kolejno 12810, 145016 i 76282 węzły. Domyślny wskazał windows_arc, windows_aec i QCamera3HWI, pełny wskazał archiwalny kontroler E1. Bazą aplikacji jest kopia W10. [Plan i zakres luk](PLAN.md) zapisano przed zmianami w kodzie.

## Recenzja R1, R2 i R6 · polityka W9

HAL3/talkman_arc_hal.cpp callService (762–771) łączy się z /data/vendor/camera/windows-arc.sock przez SOCK_SEQPACKET. talkman_icarosd.c:680–693 nasłuchuje na nim oraz na abstrakcyjnym gnieździe aplikacji. security/selinux/hooks.c:1137 klasyfikuje PF_UNIX SEQPACKET jako unix_stream_socket. Zostawiono connectto. publishSample używa niezależnego DGRAM. [Test starej polityki](logs/red-policy) odtworzył brak write do pliku gniazda. Dodano typ talkman_arc_socket z przejściem tylko dla tej nazwy. W Y2-worker1.logcat.txt AVC 456 (PID 7610) to execmem, 461/462 to zapis i odczyt memfd arc-live-win-lsc. gamma/test_icaros_math.c map_extra/protect_extra przełącza prywatne strony RW na RX i odrzuca W+X. Włączono self:process execmem dla wspólnej domeny demona i jego pomocników oraz własny tmpfs_domain. Nie otwarto całego tmpfs ani default_prop (457–459). Test libsepol, secilc, checkseapp i checkfc w logs/policy-test, te same 11 naruszeń co W7.

Worker N5 korzysta z EGL poza ekranem, GPU i ION. E8 otwiera JPEG. Menedżer czyta meminfo i termikę, temperaturę sensora przez O_RDONLY, ustawia arcboost. Brak dowodu potrzeby sys_nice, klienta binder/allocator, zapisu sysfs, video_device, debugfs_kgsl, persist_camera_file, perf_prop i camera_data_file:sock_file. Nie rozszerzono tych uprawnień. Zależności sterownika do potwierdzenia w enforcing. Usunięto restorecon z post-fs i poprawiono komentarz file_contexts.

## R3–4 · instalacja

W9 jeszcze niewdrożony. Poprawiono bezpośrednio deploy W9, modules.sha256 i zależności W10. W9 zachowuje trzy oryginalne ELF, W10 oba ELF i APK 9666. Pełne kopie poprzednich plików w orig/. Cztery odciski z out w logs/platform. Przed poprawką błąd mv zostawiał pierwszy plik zmieniony (logs/red-transfer). Teraz każda operacja ma zweryfikowaną kopię hosta, seria mv działa w jednej powłoce ze sprzątaniem i cofnięciem po błędzie, bez stop/start usług. Po restarcie osobna kontrola, w tym restorecon na zapisywalnym vendor przy starej etykiecie. Siedem zmian nazw nie jest atomową operacją systemu plików. Przy utracie zasilania obowiązuje kontrola całego zestawu przed restartem według [README W9](../W9-czas-analyzer/deploy/README.md). Próby tylko na kopii bez prawdziwego transportu.

## R5, R7, R10 · ścieżka v10

[Odtworzono błąd W10](logs/red-native). Po niepowodzeniu obliczeń z RAW dopuszczona jest mapa HAL tylko dla zweryfikowanego history i tej samej kamery oraz dokładnego raw_ns. Bez bieżącej mapy live. Status 1001 oznacza check=9, 1002 brak LSC. [ASan/UBSan](logs/review) porównuje 884 floaty przez memfd, v1/v10 i obie kamery, odrzuca inną kamerę i różnicę 1 ns. [Test N6](logs/native) obejmuje również ET, ISO, VFE i fired. Ograniczono odczyty meminfo w talkmanZslAppLag do jednego na sekundę, także dla odmowy, bez zmiany progu i bez zmian przy alokowaniu slotów HAL. To naprawy W10 za istniejącym zslapp=0, bez wpływu na domyślną ścieżkę. Buforowanie oznacza do sekundy zwłoki reakcji na presję pamięci.

## R8, R9 i R11 · aplikacja 9667

Na kopii W10 ograniczono przypisanie zwykłego RAW w sesji ZSL do zgodnego SENSOR_TIMESTAMP. Późny bufor po timeout bez onCaptureStarted jest zamykany bez pobrania wyniku zdjęcia. Przy utraconej próbce FnF wymaga czasu. [Test kontrolera](logs/controller) wykonuje wycięte metody Java z atrapami Androida, w tym brak callbacku i godzinę uśpienia. Osobno historia i zwalnianie zasobów. Progi 100 ms, 1,5 s i 10 s oznaczone jako NIE 1:1 z Windows.

Przy SENSOR_INFO_TIMESTAMP_SOURCE_REALTIME przeliczane są zarówno spust, jak i data EXIF według elapsedRealtimeNanos. W obecnym QCamera3HWI.cpp:5475 jest UNKNOWN. Jedynie na ścieżce z prywatnym tagiem Talkmana przyjęto dotychczasowe nanoTime na podstawie msm_isp_get_timestamp (ktime_get_ts → buf_time) i CLOCK_MONOTONIC w HAL. Brak gwarancji dla pośrednich operacji zamkniętego Clarka. Wymaga porównania po wybudzeniu. Nie zmieniano jądra. Budowa z użyciem lokalnych klas W1 jak w W10, podpis sign-apk-re16.py, v2/v3 oraz certyfikat 25b90711…03c4, 167 testów JUnit i próba ostrości OK. [Wynik](logs/apk-summary).

## 14a · gain i macierz w starszej ścieżce winsat

W windows_color_bridge.c aktywne tylko przy winsat=1, vibrance=0 i yboost=0, z oryginalnym wzmocnieniem. Nowy persist.vendor.camera.talkman.re16.satq8=1 (domyślnie 0) pobiera ucięty iloczyn i zachowuje bazową macierz RGB w state+0xcec także bez srgb. [Test](tests/sat.py) kompiluje fragmenty rzeczywistej ścieżki, podstawia odczyt właściwości i porównuje z R1 obu wywołań 0x100ce068 w pełnym CalculateVibranceStrength Icaros 0x100cf1e8 w Unicorn. Wcześniej 484/1027 różnic Q8 na kamerę, obecnie zero. Przy wyłączonym propie ponownie 484 różnice i poprzednie bajty macierzy. To oddzielny test niezmienności 36 B CCM, nie porównanie metadanych Androida z Windows. [Wynik](logs/sat). Mnożenie RGB przed gammą nadal **NIE 1:1 z Windows**. Nie dotyczy włączonego YBoost.

## 14b · pełny etap Vibrance na CPU

F7 porównywał wynik po własnym dodatkowym mnożniku. W11 uruchamia w Unicorn funkcję nadrzędną Icaros 0x1013bc84 dla formatu 0x16. Po dwóch memmove i 0x1013bd28 funkcja wraca bez skalowania nasycenia. Wskaźniki tabel YBoost w 0x100b22d6 i 0x100ea444 potwierdzają obecność danych, nie miejsce ich użycia. Nie przypisuję tym tablicom nieudowodnionej kolejności.

Nowy persist.vendor.camera.talkman.re16.vibcpu=1 (domyślnie 0) z yboost=1 daje wyjście tej funkcji bez dodatkowego mnożnika F7. [Próba przed zmianą](logs/red-vib), [wynik po zmianie](logs/vib). 14 × 65 536 par UV, 1 835 008 B, zero różnic przy 2048, 2049, 4096, 4097, 8193, 16384, 32768 Q8 na obu kalibracjach. Dla dziewięciu zestawów poprzednio po 130 560 różnych bajtów. W teście 0 → 1 → 0 zachowano starszy wynik, padding i Y. Stuby alokacji, zwolnienia i memmove, logika obliczeń z ARM. **NIE 1:1 z Windows** dla położenia w HAL3, estymaty gain i całego toru, w tym ewentualnego odrębnego etapu YBoost. Nie jest to dowód, że wariant CPU jest aktywny w telefonie z Windows.

## 7, 8, 12, 25 · preset AWB w obliczeniu LSC z RAW

Śledzenie R5 ujawniło rozjazd. Worker dostaje Settings.AwbMode (talkman_icaros_worker.c:445), a arc_windows_lsc.inc przez zerowanie struktury podawał AUTO do original_awb_engine.h. W qccamcore8992.sys, 00452100_nips_run3a.c:131, instrukcje przy 0x45237e przekazują ustawienia +0xac w R2 do 0x4977b8. Przy presecie 3 na A [wcześniej odczytano 0](logs/red-awb).

Nowy persist.vendor.camera.talkman.re16.arclscwb=1 (domyślnie 0) dotyczy obliczenia siatki z RAW przy aktywnym rekordzie N6, dla zgodnych kamery, czasu, flagi WB i identycznego presetu 1–4 w pakiecie W8, bez mocy błysku. Brak wejść zachowuje AUTO. Nie zmieniono wyboru mapy, trybu 5 ani WB ręcznego. [Test](tests/awb.py) uruchamia binarny kod demona ARM z symbolami, RAW A i FA, syntetyczny rekord i preset. Porównuje go z przebiegiem przy wyłączonym propie i podaniu presetu wprost na wejściu oryginalnego solvera. [Zgodność 8/8 siatek po 3536 B](logs/awb), różnica 1 ns, różny preset, AUTO i 5 dają poprzedni wynik. Dowód dotyczy przeniesienia trybu i obliczeń, nie dostępności rekordu w sesji telefonu ani wyboru presetu przez UI Windows.

## Zestaw po W10 i weryfikacja końcowa

[Instrukcja dla Opusa](deploy/README.md) i [dodatkowe pomiary](PROCEDURA-TESTU.md). Obowiązuje kolejność W8 → poprawiony W9 z kontrolą po restarcie → W10 z przeliczonym prereq → W11. W9 przy podmianie zachowuje dla demona vendor_file, rozpoznawany przez W7. Przy koniecznej zmianie etykiety po załadowaniu nowej polityki kod 7 wymaga ponownego restartu. Kod 8 przerywa przy pozostałym .w9.old lub niepotwierdzonym odtworzeniu. W9 i W10 nie były wgrywane w ramach W11.

Wszystkie budowy pod blokadą $WORK/.android-build.lock. Istniejący graf out/combined-lineage_talkman.ninja, bez regeneracji Soong. [Init i konteksty](scripts-init.sh), [polityka](scripts/policy.py) przez scripts/policy.sh. Jak w W7 i W9 uzupełniono listy wejść zamrożonego grafu o lumia_camera_app.te i mac_permissions.xml. Wynik w build/policy W11, pliki archiwalne w build/policy W9 pozostawione jako zapis poprzedniego stanu. Wcześniejsze skrypty porównujące z tamtym katalogiem lub poprzednim out nie są testem obecnego zestawu. Weryfikacja paczek w [tests/chain.sh](tests/chain.sh) i [tests/policy.sh](tests/policy.sh). Zbieżność 11 bazowych naruszeń neverallow sprawdzona z regułami W7, linkowanie jak w bazie z -N. Nie jest to czysta polityka bez naruszeń.

[build.sh](build.sh) buduje trzy cele ARM32, [log](logs/ninja) oraz [dodatkowa przebudowa demona](logs/ninja-awb). [build-apk.sh](build-apk.sh) buduje i podpisuje aplikację. [package.sh](package.sh) składa paczkę z out oraz podpisanej APK. [Sumy bazowe](deploy/base.sha256), [10 zależności](deploy/prereq.sha256), [pełne sumy wyniku](deploy/new.sha256).

|Plik|SHA-256, początek|
|---|---|
|camera.msm8992.so|9d2c294a2864|
|talkman-icarosd|bf5621d44397|
|libtalkman_windows_color.so|a6fdcfaa7b80|
|Aparat-Lumia-9667-w11.apk|b76165251876|

[run-checks.sh](run-checks.sh) zakończony z kodem 0, [pełne podsumowanie](logs/checks). Java kontra qccamisp 0x40cb70 w [150/150 przypadkach](logs/arm-test.log). Dodatkowo JUnit 167/167, próba ostrości, APK v2/v3, zgodność 3 ELF z out, [HAL NV12](logs/route.log), kontrola historii, FD, polityki, init i [ciągłości SHA](logs/chain.log). Własne próby transportu na lokalnych katalogach z podmienionym transportem przed uruchomieniem kopii skryptów. [W9](logs/transfer9.log) 16, [W10](logs/transfer10.log) 14, [W11](logs/transport.log) 14 scenariuszy, w tym odmowa instalacji przy cofnięciu, wznowienie i kontrola obcej APK. Regresje codex-p2, neon-p3, front-colour-start i oba szybkie zestawy manager i hal W9 przeszły. Symulacja powłoki nie sprawdza realnego remount, atrybutów SELinux ani awarii zasilania.

[Delta Androida](android-w11.patch) względem orig/ i [delta aplikacji](opencamera-w11.patch) względem build/opencamera W10. [Odtworzono](logs/patches) 9 i 4 pliki na kopiach, bez tolerancji kontekstu, porównano bajty. Kopie wcześniejszych wersji plików współdzielonych w orig/ według shared.txt. W deploy/new są wyłącznie cztery wymienione pliki. Materiały Microsoftu, NVM i dekompilacje pozostały lokalnie.

## Granice wyniku

Nie ma dowodu zgodności całego zdjęcia 1:1. Zachowano wyłączenie wszystkich nowych opcji i wcześniejsze ustawienia W8–W10. Na urządzeniu pozostają m.in. potwierdzenie działania w enforcing, rzeczywiste zegary i kolejność buforów Camera2, dane Clark i tor optyczny. HAL w QCamera3HWI.cpp:7049–7066 żąda mapy dla pełnego RAW, ale publikacja przy 2341 wymaga obecności mapy 17×13 w metadanych. Brak takiej mapy nie może zostać zastąpiony nowszą klatką. Pozostałe warunki rozstrzygnięcia opisano w PLAN oraz procedurze. Bez telefonu, adb, fastboot, zmian w kernel/**, modyfikacji limitów lampy, hill_nvm_force i commitów.

Zaktualizowano [LUKI](../../neon-p3/LUKI.md#w11) i [kolejkę](../../../KOLEJKA-1do1.md). Usunięto 23 własne wpisy blokad. LOCKS.md zgodny z kopią początkową.

Codex (W11)

STAN ETAPU W11: zakończony offline
