# W7 — integracja łatek W6

Codex (W7), 20.12.2026. Przy starcie brak PLAN.md i RAPORT.md, wolne blokady. Sprawdzono grafy domyślny, źródłowy i pełny, dokumentację W1 i W6. Baza boot W1 potwierdzona SHA-256.

## 1. Jądro
Odwrotny dry-run łatki W1 bez fuzz potwierdził bazę. Zachowano oryginały w orig/. Oryginalny tests/cci_shift.py z W6 odtworzył usterkę. Jego wersja w tests/ W7 kompiluje pętlę bezpośrednio z kopii i bieżącego msm_sensor.c. Wynik PASS dla 0–7 z obu kamer. Zgodnie z imx230_longexp_wrapper.c:183 tylko tył dekoduje 0x3028 zamiast 0x3100. Parametr talkman_cci_ack_stamp pozostaje wyłączony. Dopasowanie do SOF N+2 nadal **NIE 1:1 z Windows**.

Pod blokadą .android-build.lock uruchomiono build-host/run-ubuntu -C android-19 /bin/bash z pełną ścieżką scripts/kernel.sh, następnie bash scripts/pack.sh. GCC 4.9, mmo_defconfig, wariant hill zgodnie z W1. Kontrolne przepakowanie E7 zgodne bajtowo. .config, Module.symvers, UTS_RELEASE i DTB hill identyczne z W1. Obraz 10 375 168 B przy partycji 35 651 584 B. Logi kernel.log i pack.log. Punkt powrotu to boot W1 <SHA>, nie wcześniejsza kopia z katalogu phone-backup W1.

## 2. SELinux
Źródła w device/msft/talkman/sepolicy. Dwa nowe pliki lumia_camera_app.te i mac_permissions.xml nie występowały w zamrożonym grafie. scripts/policy.sh pod flock odczytuje polecenia Ninja z out/combined-lineage_talkman.ninja, dopisuje te dwa wejścia do m4 i insertkeys.py oraz kieruje wyniki do build/policy. Ninja 11/11, bez Soong i bez podmiany wspólnego out. Przy późniejszej pełnej budowie ROM trzeba odświeżyć graf Kati, by uwzględniał te pliki.

tests/policy.sh porównuje reguły i miejsca naruszeń neverallow. W obu wariantach rygorystyczny secilc odmawia linkowania, dokładnie 11 tych samych naruszeń, bez nowych (logs/neverallow-{W1,W7}.rules). Wariant userdebug jak w grafie z -N oraz checkseapp przeszły. Powtórny link na zainstalowanych składnikach out w kolejności z grafu dał identyczne precompiled_sepolicy. Certyfikat i nazwa pakietu wybierają seinfo lumia_camera i domenę lumia_camera_app z untrusted_app_all oraz levelFrom=all. Po scaleniu dokładnie jedna nowa reguła w vendor_mac_permissions.xml, pozostali wystawcy bez zmian. Platforma i system_ext mają zgodne sumy polityk i mapowań. Zmieniają się cztery pliki vendor, w tym vendor_seapp_contexts i vendor_sepolicy.cil. Genfs pozwala wykorzystać istniejące prawa camera do sysfs_camera. Uprawnienie connectto obejmuje gniazda domeny camera, nie ogranicza się do nazwy talkman_arc. Nie dodano vendor_default_prop ani default_prop. Weryfikacja rzeczywistej domeny i AVC pozostaje na telefon.

## 3. APK
Kopia źródeł W1 w build/opencamera, łatka W6 bez fuzz i manifest 9665 / 1.56.2-lumia.49-re16-w7. Gradle offline zatrzymał się na FileLockContentionHandler (brak wildcard IP, logs/gradle.log). Zastosowano build przyrostowy scripts/apk.sh pod flock. JDK 17 i obraz modułów Android 36 z cache, kompilacja zmienionej klasy i jej klas wewnętrznych, D8 z AGP 8.13.2, scalenie z niezmienionymi archiwami DEX W1 i bibliotekami, ponowne utworzenie profili ART przez profgen, aapt2 ze stabilnymi ID i manifestem wydania W1 po zmianie wersji, zasoby W1, zipalign. Nie zmieniano bazowego prebuilt ani katalogu W1. Przy kontroli wersji klas wykryto różnicę domyślnego celu Java w pierwszej próbie ręcznej. Finalne klasy mają jak W1 wersję 61.0. Zmiana w javap i dexdump XML ograniczona do prywatnej stałej ARC_V6_WIDTH_MASK=127, bit 6 width nadal daje 128, bez zmiany ABI. Porównanie manifestu po normalizacji wersji przeszło. JUnit 167/167 i LumiaFocusMetricTest PASS, logs/unit.log. Podpis wyłącznie przez sign-apk-re16.py z plikiem hasła, apksigner verify v2 i v3, SHA-256 certyfikatu 25b90711c47a4da53101b253406d3757e59f204064d3059db9df0fbb8d3d03c4.

## 4. Wznowienie i kontrola paczki
Codex (W7), 20.12.2026. Zachowano ukończone punkty 1–3, istniejące blokady, orig/, build/ i deploy/. Przy wznowieniu ponownie sprawdzono grafy w kolejności z CLAUDE.md. Zastany logs/transport.log potwierdza pierwszą próbę na modelu. Do domknięcia pozostały kontrola warunków powrotu po przerwaniu, ponowienie testów, procedura i wpisy wspólne. W kolejce istnieje już wiersz W7 w toku, zostanie zaktualizowany bez duplikatu.

Sześć sum z deploy/new.sha256 oraz SHA bazowego APK i boot W1 zgodne. Test regresyjny w logs/transport-before.log wykazał, że po błędzie SHA po mv znacznik pending pozwalał odtworzyć partycję nawet przy nieznanym boot, choć dd jeszcze nie wystartował. Skrypt rozróżnia teraz podmianę polityk i trwający zapis boot. Przy nieznanej sumie wymaga znacznika writing-boot oraz zgodnej końcówki poza obrazem, przed zapisem ponawia odczyt i sprawdza niezmienność. Test odmowy obcego boot, uszkodzenia końcówki, awarii zapisu i odtworzenia pełnej partycji przeszedł razem z dotychczasowymi próbami (logs/transport-resume.log). Symulacja plikowa, bez komunikacji z urządzeniem.

Uwaga dla Opusa — cmdline W1/E7 zawiera androidboot.selinux=permissive. Zachowano je zgodnie z briefem. Sprawdzić faktyczny tryb getenforce, nie uznawać testu Permissive za potwierdzenie Enforcing. Liczniki sekwencji biblioteki i jądra są niezależne, zatem do porównania potrzebne są również parametry tego samego zapisu i czas.

## 5. Pierwszy odbiór i przegląd
Dodano run-checks.sh pod flock, PROCEDURA-TESTU.md i deploy/check-phone.py do analizy zrzutów. Pierwsze pełne uruchomienie rc=0 w logs/checks-first.log, w tym trzy regresje COMMON. Przegląd wskazał dwa przypadki wymagające dodatkowych testów. Przy writing-boot obcy obraz mógł mieć tę samą końcówkę partycji, a przy pending nie sprawdzano innych plików vendor poza uszkodzonym. Trwa zawężanie tych wyjątków do rzeczywiście rozpoczętych zapisów.

Odtworzono obie błędne akceptacje przed poprawką (logs/review-boot-before.log i review-vendor-before.log). Po poprawce ze znacznikiem writing-boot sprawdzane są końcówka i bloki 4096 B względem W1/W7. Przyjęto tolerancję jednego uszkodzonego bloku wyłącznie w przerwanym zapisie. To ograniczenie procedury odzyskiwania, **NIE 1:1 z Windows**. Większe uszkodzenie wymaga ręcznej diagnozy. Dla każdej polityki wymagany jest SHA W7, w trakcie operacji dopuszczalny jest też SHA bazy lub niepotwierdzony jeszcze mv tej konkretnej ścieżki. Testy logs/review-transport.log rc=0 obejmują obcy E7 ze zgodnym ogonem, zmianę innego pliku vendor, przerwany zapis po 600 blokach i uszkodzenie odczytu. W toku ponowna pełna weryfikacja.

## 6. Zestaw dla Opusa
Na bazie W1 kolejność **W2 → W3 → W6 → W4 → W7**. W4 zawiera W5. [Paczka](deploy/README.md) zawiera komplet sześciu plików. Ścieżki czterech plików vendor w files.txt, ich oczekiwane wersje w base.sha256. prereq.sha256 sprawdza trzy moduły W6 i dwa W4. Z system i system_ext nie trzeba przenosić żadnego zmienionego pliku. Zawartość [new.sha256](deploy/new.sha256) względem deploy/new/ podano poniżej.

```text
<SHA>  boot.img
f42bf4ef645a4588794ad63820ec9c2b6e52135842664965b544297903275934  Aparat-Lumia-9665-w7.apk
be6e9170266c7e2ff8947b26b9164a157f042fce8291103f1d809f89e8042241  vendor/etc/selinux/precompiled_sepolicy
4567c44cba417e1d444db95981b5d2f1b8771b789c27fa8c225c09d382029880  vendor/etc/selinux/vendor_mac_permissions.xml
a8c257f13d07ff0294690eed5a91ba301ba6e35a9740c62233cfe5247c11a0aa  vendor/etc/selinux/vendor_seapp_contexts
1d4897d41ab22302dfceb36641f26efdcdccb8d3061feacac31d6c6183fb9a96  vendor/etc/selinux/vendor_sepolicy.cil
```

deploy.sh oraz rollback.sh używają transfer.sh. Weryfikacja obejmuje pełny odczyt mmcblk0p37, zgodność kopii z urządzeniem i sumami, komplet plików przed pierwszym mv oraz SHA po każdej podmianie. Nie ma obejścia FORCE. Błąd stop nie blokuje operacji. Po błędzie SHA po mv skrypt wypisuje instrukcję powrotu, nie uruchamia usług ani rebootu. APK jest sprawdzane po instalacji po sumie całego base.apk, downgrade z kopii wymaga obsługi install -r -d na userdebug. Powrót odtwarza stan sprzed W7, pozostawia moduły W6 i W4. Skrypty nie ustawiają propów. Należy zachować kompletny katalog z kopią tego telefonu.

[Procedura testu](PROCEDURA-TESTU.md) obejmuje ps -Z, seinfo, getenforce, AVC X1, zdjęcie ARC oraz czas zapisu w tej samej sesji. check-phone.py analizuje zapisane na hoście wyniki, bez łączenia się z telefonem. Test syntetyczny odrzuca m.in. obcą domenę, sam proces pomocniczy, brak shift, niezgodne AG, DG, liczbę linii, rejestrów i czas. Pomiar na urządzeniu, faktyczne AVC, możliwość downgrade, uruchomienie jądra i jakość zdjęcia pozostają do sprawdzenia. W7 nie potwierdza pełnej zgodności aparatu 1:1 z Windows.

## 7. Środowisko i powtarzalność
`bash run-checks.sh` z katalogu W7 używa flock na $WORK/.android-build.lock. Nie wywołuje Soong, nie podpisuje ponownie ani nie łączy się z urządzeniem. Test transportu kopiuje samą dystrybucję bez kopii urządzenia i korzysta wyłącznie z modelu systemu plików w katalogu tymczasowym. Kopie współdzielonych źródeł i dokumentów zapisano w orig/. Dwa nowe pliki SELinux nie miały poprzedników.

Aktualizacja centralnych grafów poza work/ nie była możliwa w piaskownicy tylko do odczytu (logs/graph-update.log i graph-src.log). Lokalne grafy w build/graphify-out i build/graphify-out-src odświeżono z katalogu projektu. Wyniki w logs/graph-local-final.log i graph-src-local.log. Graf źródeł ma ostrzeżenia ekstraktora, dlatego zgodność zmian potwierdzają również odwrotne próby wszystkich trzech łatek bez fuzz oraz testy skompilowanych artefaktów.

## 8. Odbiór końcowy
Pełny przebieg po poprawkach zakończony kodem 0, [logs/checks-final.log](logs/checks-final.log), ostatni wiersz `PASS W7 offline`. Potwierdzono sumy 6/6 plików W7 i 5/5 wymaganych modułów W6/W4, źródła wszystkich trzech łatek, test W6 i test zintegrowanego dekodera, CCI obu kamer, domyślne wyłączenie znacznika, ramdysk, nagłówek poza rozmiarem jądra, DTB i ABI. Dodatkowo objdump -d -r dla 52 obiektów camera_v2 bez zbiorczych built-in.o dał tylko jedną różnicę względem W1 w sensor/msm_sensor.o (logs/objects.log). Ponownie potwierdzono checkseapp, link userdebug, identyczne 11 naruszeń neverallow w trybie rygorystycznym, podpis v2/v3, certyfikat, wersję, ABI DEX, 167/167 JUnit i LumiaFocusMetricTest. Symulacja wdrożenia i powrotu oraz codex-p2, neon-p3 i front-colour-start przeszły. Odnośniki i składnię przykładów sprawdzono lokalnie.

Zaktualizowano istniejący wiersz W7 i testy odłożone w KOLEJKA-1do1.md oraz dodano uzupełnienie w neon-p3/LUKI.md. Bez rzeczywistego adb, fastboot, operacji na telefonie i commitów.

Codex (W7)

STAN ETAPU W7: zakończony offline
