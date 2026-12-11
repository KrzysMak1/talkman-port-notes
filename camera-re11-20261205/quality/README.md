# Lumia 950 — audyt jakości i przenośności v21 → v22

Zakres to Talkman RM-1104, RM-1105 i RM-1118. Punktem odniesienia jest zapisany v21 oraz nakładki re8–re10 odczytane z drzewa. [OWN-PROVEN] oznacza wynik z własnego kodu, pliku, replay albo telefonu. [INFERRED] oznacza wniosek do sprawdzenia. [EXTERNAL-ONLY] oznacza wskazówkę z lokalnej kopii zewnętrznego projektu.

## Ustalenia zapisane podczas audytu

| Plik / linia | Problem | Waga | Poprawka / dowód |
|---|---|---|---|
| re10/modes, `winmodes.c:model_fll` | Obliczenie diagnostyczne bierze wysokość, VT, LL i minima z założonego profilu | Wysoka | 10 usuwa kalkulację z aktywnej biblioteki. 11 odczytuje identyfikator z magistrali po uruchomieniu strumienia. Lokalny dekoder wybiera DCC o zmierzonym ID i rewizji. |
| `windows_color/windows_color_bridge.c:70` | Własna tabela CCM wymaga zgodnej pary NVM i DCC | Wysoka | 12 sprawdza długość i tożsamość obu wejść. Przy braku zgodności zostaje natywna macierz. Sprawdzenie aktualności NVM względem fizycznego modułu pozostaje osobne. |
| `QCamera2/HAL3/QCamera3HWI.cpp:3580,6984–7005` | HAL używał innej interpretacji wartości ASF/WNR niż detail2 | Średnia | 13 przyjmuje dokładne `1` i `2`, wycisza konkurujące strojenie krawędzi. |
| re9 flash2/03 i toneidx2/01, `windows_aec/aec_live.c:271–279` | Obie łaty zastępują wybór gałęzi w tym samym bloku | Wysoka | 14 jest wariantem flash2/03 po toneidx2/01. |
| `windows_af/af_live_bridge.c:165,476` | Przeliczona pozycja Clark mogła uzbroić fazowy ruch mimo braku potwierdzonego DAC | Wysoka | 15 wymaga potwierdzenia położenia dla nowej ścieżki fazowej. |

Katalog przełączników i źródeł jest w [PROPERTIES.md](PROPERTIES.md) oraz [properties.tsv](properties.tsv). Wyniki ścisłego sprawdzania kolejności są w [evidence/patch-matrix.txt](evidence/patch-matrix.txt).

[OWN-PROVEN] Smoke v21 zapisał 7 z 8 ujęć. Brak pliku dotyczył lampy AUTO. Dla PDAF pojawiło się `PDAF_DIVERT used=0 usable=0`. Dla ARC pojawił się fallback T20 przy braku próbki. [smoke v21](../../camera-12l-20261129/smoke-v21/smoke.md) · [ROM v21](../../rom-current-20261124/ROM-12L-v21/README.md)

[OWN-PROVEN] Własne DCC `0AEACA05` ma blok `0xFF02` pod `0xB8F` dla 4992×3744 i LL 6024. Brak zapisu 0x0340 w dekodowanym profilu. Kandydat 4:3 Clark i odczyt FLL to osobne dowody. [odczyt DCC](evidence/dcc-eaca05.txt)


## Przyczyny i granice dowodów

- **[OWN-PROVEN]** Sterownik Windows tyłu czyta SMIA pod VA 0x417A6C–0x417AD6. Rejestry 0000/0002 naszej sztuki dały EACA/050A na tyle i 2140/000A na przodzie. Nazwa DCC składa się z producenta, modelu i rewizji. ID 0230 z rejestru 0016 dopasowuje sterownik IMX230. DCC EACA05/EACA01 i 214000/214001 mają własne identyfikatory od bajtu 8. Parsery OTP Windows VA 0x4192D4 i 0x4192F4 z odczytów właściciela dały odpowiednio 1932 i 1780 B, bajtowo zgodne z dawnym replayem. [Tył OTP](../../camera-feature-restore/rear-nvm-readonly/events.json) · [Przód SMIA](../../camera-feature-restore/front-smia-readonly/register-words.json) · [Replay](evidence/offline.txt)
- **[OWN-PROVEN]** Odcisk ABI Clark identyfikuje dawcę biblioteki. Odcisk NVM identyfikuje plik. Oba pozostają takie same po przełożeniu biblioteki i plików do innego telefonu. **[INFERRED]** Główne ryzyko przenoszenia v21 wynika z braku powiązania tych danych z fizycznym modułem w każdej ścieżce. Nie pakować NVM ani wygenerowanych z niego plików tej sztuki do innych telefonów.
- **[OWN-PROVEN]** Lampa AUTO v21: START i timeout w logcat 33096/34129, późny Starting PreFlash w 34159. Aplikacja porzuca żądanie przed still. JPEG v19 bez guarda ma EXIF Flash 16 i bit FIRED=0. Własne DFC 06002000+0x4EE i FE000700+0x1B5 dostarczają różne czasy sekwencji do replay ARM32. Własny qccamflash8992.sys pod offsetem 0x571C–0x5740 sprawdza adresy i pod VA 0x4063B0–0x4063D8 potwierdza ID 16. **[INFERRED]** Powód spóźnienia wymaga powiązania START→urgent→total i pomiaru optycznego. [Flash2, własne logi i replay](../../camera-re9-20261204/flash2/README.md) · [V19](../../camera-12l-20261129/all-fixes-v19-20261203/README.md)
- **[OWN-PROVEN]** W logcat 45529–45750 jest osiem pustych divertów, a dmesg v21 pokazuje konfigurację CID dla DT36. **[INFERRED]** Sensor mógł wysyłać inny pakiet lub nic, a routing lub kolejka mogły nie dostarczyć danych. Rejestry, liczniki CSID i bufory RDI rozróżnią te warianty. Ruch fazowy wymaga jeszcze potwierdzenia znaku i skali DAC. [PDAF2](../../camera-re9-20261204/pdaf2/README.md) · [PDAF wszystkich trybów](../../camera-re10-20261204/pdafall/README.md)
- **[OWN-PROVEN]** Temperatura v21 miała pięć jawnych fallbacków T20 i jeden odczyt użyty przez ARC, 41°C w logcat 28604, ok. 60 ms przed RAW. Włączenie samplera samo nie gwarantuje kolejnych próbek. Temp2 przenosi próbkowanie do okresowego userspace. Temp2/03 usuwa włączenie samplera jądra w init. [Log v21](../../camera-12l-20261129/smoke-v21/logcat.txt) · [Temp2](../../camera-re9-20261204/temp2/README.md)
- **[EXTERNAL-ONLY]** DPCM jako fabryczny wybór dla poszczególnych żądań, TNR „nigdy” i poziomy optyczne Hill 2/7 pochodzą z analiz i pomiarów społeczności. **[OWN-PROVEN]** Nasze DCC pozwala porównać okna oraz RAW10/DPCM. WinISP zawiera kod konfigurujący Temporal BF (VA 0x410AB2). DFC daje czasy i żądane moce. Te dowody nie określają stanu TNR w poszczególnych ścieżkach Windows, prądu diod ani wyboru trybu dla każdej sztuki. Front VS6955 z Citymana ma zgodny identyfikator profilu 214000 i skrót DCC według źródeł. Zgodność całego modułu i jego kalibracji wymaga pomiaru. [Kopie lokalne](../../camera-community-refs-20261204/README.md) · [Opracowanie źródeł](../../camera-parity-20261113/full-plan/ZRODLA-ZEWNETRZNE-APARAT-20261204.md) · [Frontcol](../../camera-re10-20261204/frontcol/README.md) · [Blacklevel](../../camera-re10-20261204/blacklevel/README.md)

## Audyt obszarów i nakładek

Ścieżki bez prefiksu dotyczą android-19/device/msft/talkman/camera. Numery odnoszą się do v21, a symbole w patchach do ich baz wskazanych w opisie.

| Obszar, plik / linia lub symbol | Problem i dowód | Waga | Poprawka, fallback lub pomiar |
|---|---|---|---|
| Sensor / sensors/imx230_long_exposure/imx230_longexp_wrapper.c:230,310–355 | [OWN-PROVEN] Filtr deskryptora i powiązanie z konkretnym ELF rozpoznają wariant Clark. Zgodność fizycznego modułu i strojenia przy tym samym deskryptorze jest osobna. | Wysoka | 11 rejestruje producenta, model i rewizję na aktywnym kliencie. Nieznany ABI zachowuje oryginalny descriptor. Na niezmierzonej rewizji kontrola z longexp=0 i winmodes=0. |
| Sensor / re10 modes winmodes.c:model_fll, winmodes_policy.h | [OWN-PROVEN] Diagnostyczny FLL przypisywał LL/VT i minima do sztywnych numerów DCC. Clark i Windows używają innych trybów i timingów. | Wysoka | 10 usuwa wielkość z logu i podaje rzeczywisty deskryptor Clark. 11 + dekoder czytają faktyczny profil oraz rejestry. Produkcyjny DPCM i zapis FLL wymagają zgodnego DCC, całej topologii i odczytu limitów. |
| Sensor / sensors/ducati/ducati_lib.c:1–29,237, ducati_dcc_tables.h | [OWN-PROVEN] Kody sterujące 214000/214001 to dane profilu modułu. Sterownik wiąże model 2140. Inny die/producent/rev może wymagać innego profilu. | Średnia | Próba 11 i DCC per ID. Przy braku potwierdzonego zestawu zostawić profil bazowy tej płyty. 214001 dekoduje się jako DCC, lecz parser OTP tej rewizji wymaga walidacji. |
| AE / windows_aec/aec_live.c:271–280, re9 flash2/03 + toneidx2/01 | [OWN-PROVEN] Nakładające się hunk i flapping routingu AIS Auto. | Wysoka | 14 po toneidx2 zastępuje flash2/03. Flashnative=1 oddaje zgodny tylny Auto/On, a 0 zachowuje dotychczasowe warunki. |
| AE / windows_aec/original_aec_engine.h:34, re8 gainstats aec_live.c, re9 tone_shadow.h i windows_awb | [OWN-PROVEN] Windows składa sensor DG i ISP DG w deskryptorze. Offsety Clark i SOF VFE nie dowodzą domeny pomiaru BG/BHIST Androida. | Średnia | Gainstats odrzuca zły program/klatkę i wygasza odpowiedź do Clark. Toneidx2 cieniowany, bez publikacji bez wiarygodnej korelacji. Próba krokowa z wingainstatsdiag, ispackdiag, wintoneidxdiag. |
| AF / windows_af/af_live_bridge.c:165,219,282,476, original_af_engine.h:22–25 | [OWN-PROVEN] Zakres DAC 621–1481, interpolacja pozycji Clark i FNV właściciela. Interpolacja mogła służyć jako punkt początkowy aktuacji fazowej. | Wysoka | 15 oddziela pozycję zastępczą od zgodnego DAC, unieważnia na fallbacku, nieudanej odpowiedzi i początku sensora. Podmiana kalibracji i zakresu dla innych sztuk wymaga odczytu NVM i testu ACK. |
| AF / re9 pdaf2 + re10 pdafall imx230_longexp_wrapper.c, af_pdaf_wire.h | [OWN-PROVEN] Pdafall rozszerza tablice sześciu trybów w sprawdzonym ABI Clark, wyłącza fazę w 4. [INFERRED] Rozmiar pustego divertu nie ustala geometrii próbki. | Wysoka | Zachowano priorytet pdafall i diagnostykę odczytu. Do czasu potwierdzenia próbek i znaku porównywać przy pdafmotor=0. W razie niestabilności 0 dla pdafall, pdafbottom i natywnego PDAF. |
| AF / windows_af/af_live_bridge.c (OIS i postawa), re5 kernel OIS | [OWN-PROVEN] Tryby 4/5/6 odebrane poprawnie na tej sztuce. Polaryzacja i osie posture niepotwierdzone. | Średnia | Na innym module sprawdzić model aktuatora i ruch ręczny bez fazy. Próba orientacji z afposture=shadow. |
| Gamma/LTM / windows_gamma/windows_gamma_bridge.c:33,75–84,143, windows_ltm_hook.c:56, re8 toneidx i re9 toneidx2 | [OWN-PROVEN] Odciski dawców Clark oraz tablice wybranych profili Windows. Tabela i proxy AG nie określają indeksu oryginalnego solvera. | Średnia | Native dla obcego ABI. Re8 zachowuje proxy przy braku aktualnej próbki. Shadow z dopasowaniem SOF oraz statystyk. |
| CCM/LSC / windows_color/windows_color_bridge.c:70–104, windows_lsc/native_lsc_worker.c:118–135, full_wb_worker.c:55, re8 colour3 i re10 frontcol | [OWN-PROVEN] Worker wymaga FNV pary właściciela i oczekiwanego CCT. Stara tabela CCM sprawdzała tylko odciski zapisane we własnym nagłówku. Odcisk chromatix nie określa DCC modułu. | Wysoka | 12 sprawdza DCC oraz NVM na obu ścieżkach owner CCM. Przy odrzuceniu zostaje dotychczasowa próba workera, dopasowana tabela bazowa lub Clark. Diagnostyki re8/re10 rozróżniają full/response/table. Na nowej rewizji potrzebna walidacja OTP i osobnego profilu. |
| BLC/BPC / windows_lsc/linear_isp_bridge.c, re10 blacklevel isp_ioctl_observer.c | [OWN-PROVEN] Front 66 przy 256/256 w v21, 64 dla niektórych par. Dynamiczne parametry są odrębne od statycznego RAW metadata. Powiązanie z rejestrem i klatką wymaga obserwacji. | Średnia | Blacklevel/01 obserwuje program i odcisk krzywej. /02 mierzy stan TNR w boot. Zachowano profil bazowy i fallback workera. |
| ARC / windows_arc/talkman_icarosd.c:89,191–193,268–269,309, re9 temp2 | [OWN-PROVEN] Nazwy DCC/NVM/factory i obie geometrie są z góry znane. Droga stock po wyłączeniu sensortemp startuje osobnym ELF. | Wysoka | Przed opt-in ARC zweryfikować DCC i OTP tej sztuki. Na innej sztuce wyłączyć ARC w UI do czasu potwierdzenia ABI workerów z jej danymi. Aplikacja zachowuje zwykły JPEG przy fallbacku. |
| Temp / sensor_ack, re9 temp2/01–03 | [OWN-PROVEN] Odczyt okresowy 013A jest zależny od chwili startu, zasilania i właściciela fd. Fallback T20 wystąpił w v21. | Średnia | Sampler jądra OFF. Temp2 serializuje odczyt, sprawdza strumień i dopasowuje próbki do RAW. Przy braku próbki jawne T20. Potrzebny nowy worker ARM32. |
| HAL3 / QCamera2/HAL3/QCamera3HWI.cpp:3580,6984–7005, re8 detail2 i eiswarp | [OWN-PROVEN] Detail2 przyjmuje także 2, a blokada HAL poprzednio tylko 1. Rozmiary EIS z testów są ważne przy zgodnej sesji wideo i deklarowanych marginesach. | Średnia | 13 koryguje bramki ASF/WNR. EIS zachowuje filtr sesji i C2D. Próby 0/1/2 oraz DIS/EIS2 i zarejestrowany margines. |
| HAL3 / QCamera2/HAL3/talkman_noise_model.h:4–24, QCamera3HWI.cpp:5959,5979 | [OWN-PROVEN] NoiseProfile jednej sztuki był wybierany bezwarunkowo według numeru. Dane pochodzą z jej RAW16. | Wysoka | 16 dodaje opt-in i wymaga pary plików obu kamer wybranej według pozycji. Brak lub różnica daje współczynniki capability HAL. Odcisk liczy się raz przy otwarciu, z odrzuceniem FIFO i symlinków również na ścieżce DNG. |
| Aparat / CameraController2.java:329,8773, LumiaWindowsArc.java:818, flash2/01–02 | [OWN-PROVEN] Guard v21 może przerwać zdjęcie Auto przed still. Stan Camera2 sam nie mierzy LED. | Wysoka | Flash2/01 wprowadza pojedynczy ograniczony fallback dla zgodnego stanu AE. /02 wiąże żądania z wynikiem. Brak START total lub poprawnych klatek nadal oznacza abort. |
| Kernel / msm_sensor.c, msm_isp_axi_util.c, msm_csid.c, msm_cpp.c | [OWN-PROVEN] Flagi obserwacji dodają odczyty podczas aktywnego strumienia i ślad deskryptora CPP. Warianty cfg PDAF zmieniają routing. | Średnia | Osobny boot. Próby z jedną zmienną, cfg22=0 na start, ruch fazowy OFF, sampler temp OFF. |
| Kernel/DT/flash / msm_flash.c, talkman_hill.inc i common/talkman-camera.dtsi, re10 hill i hill2 | [OWN-PROVEN] v21 używa GPIO12, oba poziomy uruchamiają wyjście. Hill2 dodaje odczyt ID i warunki gotowości. [EXTERNAL-ONLY] Kolor diod i ustawienia mocy dawcy nie kalibrują naszej lampy. | Wysoka | Osobny zestaw, domyślnie blokada Hill, przed uzbrojeniem rzeczywisty ID i pomiar od poziomu 1. Zachować ścieżkę GPIO przy innym ID/danych, bez ustawiania per-unit prądu z tej sztuki. |
| Licencje / powyższe pliki, generatory, dowody | Nagłówki Linux, CAF i OpenCamera zachowane. Własne pliki i wygenerowane tabele często bez jawnego SPDX. | Średnia | Pochodzenie niżej. Licencje własnych dodatków i prywatnych danych wymagają decyzji właściciela przed publikacją. Brak nowych plików skopiowanych z zewnętrznych klonów. |
| Testy / re8–re10, quality | [OWN-PROVEN] Testy projektów opierają się na ELF v21 i lokalnych pomiarach. Pokrycie wszystkich RM wymaga drugiej sztuki i rzeczywistego odczytu. | Średnia | Test offline sprawdza pełny stos główny, pojedyncze kompilacje i replay bramek. Osobny Hill ma odrębne warunki integracji. |

**Otwarte warunki uniwersalności.** W v21 brakuje zweryfikowanego runtime'owego powiązania fizycznego OTP z plikiem zainstalowanym w /data/vendor/camera we wszystkich konsumentach. Ochrony 12/16 porównują pliki, więc skopiowana w całości para właściciela może nadal przejść. Dla innych rewizji pozostają do potwierdzenia profil i ABI workerów. 11 i narzędzia DCC/OTP dostarczają diagnostykę do rozstrzygnięcia tych luk. Format provisioning i ABI zamkniętych workerów pozostają takie jak w bazie.

## Złożenie v22 i przełączniki

| Follow-up | Baza i włączenie w v22 |
|---|---|
| [10 modes](patches/10-modes-dcc-params.patch) | Po modes/01. Ustawić persist.camera.talkman.winmodes=1, domyślnie 0. Źródłowa otoczka, longexp=1. |
| [11 boot / ID](patches/11-boot-modes-identity.patch) | Po modes/02 w osobnym boot. Próbę uzbraja talkman_winmodes_trace=1 w sysfs, domyślnie 0. Brak podpinania źródła obrazu i brak zapisu I²C. |
| [12 CCM](patches/12-color-owner-file-guard.patch) | Działa tylko w istniejącej ścieżce wincolor=1, domyślnie 0. Zachować frontcol/01 i colour3/01 do pomiaru. |
| [13 HAL3 CPP](patches/13-detail2-hal-modes.patch) | Z detail2/01. Ustawić winasf=2 oraz winwnr=2, domyślnie 0. Zachować detail=0, sharpeniso=0 i cppreproc=0 ze względu na konflikt i regresję JPEG. |
| [14 flash2](patches/14-flash2-aec-on-toneidx2.patch) | Po toneidx2/01, zastępuje flash2/03. Flashnative=1, domyślnie 0. Nadal wdrożyć flash2/01 i /02 z przełącznikami śladu i fallbacku. |
| [15 PDAF](patches/15-pdaf-confirmed-lens.patch) | Stosuje się do v21 i po pdaf2/pdafall. Wpływa na ruch przy pdafmotor=1. Domyślna 0. Oprogramowanie odbiera zgodny DAC, a położenie fizyczne należy sprawdzić w próbie. |
| [16 HAL3 NoiseProfile](patches/16-hal-owner-noise-guard.patch) | persist.camera.talkman.ownernoise=1 dla zweryfikowanych danych tej sztuki, domyślnie 0. Odczyt przy otwarciu HAL. Przy 0 albo braku zgodnych plików zostaje model z capability HAL, który w v21 może mieć zerową składową szumu. |

Uruchomienie głównego v22: stos re8, następnie re9 z wyłączeniem flash2/03, następnie re10 poza hill i hill2, następnie 10–16. Oddzielić patche kernela podczas pakowania boot, zachowując ich względne bazy. EIS wymaga zarówno biblioteki i HAL z /01, jak i zmiany integracji demona /90. Temp2/03 nakłada się na /90 w obu kolejnościach. Zależności właściwości i według której rundy ustawić każdą wartość są w [katalogu](PROPERTIES.md).

Macierz używa ścisłego dry-run względem aktualnego v21 i kopii v21 z rodzicem. Następnie sprawdza każdą parę wspólnych plików w obu kolejnościach i porównuje wynik. Follow-upy 10/11/14 wymagają rodziców, więc próba ich nałożenia przed rodzicem celowo kończy się odmową. Flash2/03 i toneidx2/01 są sprzeczne w obie strony. 13/16 i obie łaty HAL re8/re9 dają identyczne bajty w obu porządkach. 15 składa się w obie strony z pdaf2. [Macierz z logami błędów](evidence/patch-matrix.txt)

Osobny Hill: surowy hill/02 koliduje z modes i pdafall w wrapperze oraz Android.mk. Korzystać z istniejącego rebase po głównym stosie, zgodnie z kolejnością z testu Hill2: hill/01, hill2/01 dla boot, hill/02 z pominięciem dwóch sekcji imx230_long_exposure, wskazana łata rebase, następnie hill2/02. Macierz odtwarza tę ścieżkę i testuje również położenie obu łat boot przed głównym stosem. Główny zestaw zachowuje hillflash=0. [Rebase projektu](../../android-19-port/v22-integracja/hill-02-wrapper-mk-po-stosie.patch) · [Runda Hill2](../../camera-re10-20261204/hill2/README.md)

## Plan telefonu dla Claude

Komendy poniżej uruchamia właściciel po wgraniu właściwych komponentów v22. Na RM-1104 wykonać pełną macierz. Na RM-1105 i RM-1118 zaczynać od pomiaru ID i bez modułowych ścieżek Windows wymagających danych właściciela. Użyć właściwego obrazu dla danej płyty, osobno zanotować RM, boot, SHA blobów i fizyczne moduły. Zapisać pliki wyłącznie w **DCIM/LumiaCameraTest**. W Aparacie wybrać ten folder, Camera2, wyłączony SAF i zapis source frames OFF. Przed każdym startem wybrać ustawienia sceny przewidziane w tabeli. Zachować przełączniki bez zmian między pomiarami innych parametrów.

### Przygotowanie i log z każdej sceny

```bash
SERIAL=<SERIAL>
Q=camera-re11-20261205/quality
D="$Q/phone/$(date +%Y%m%d-%H%M%S)"
mkdir -p "$D"
umask 077
A() { adb -s "$SERIAL" "$@"; }
P=org.lineageos.lumiacamera
C="$P/net.sourceforge.opencamera.MainActivity"
S=/sys/module/msm_sensor/parameters
CS=/sys/module/msm_csid/parameters
AX=/sys/module/msm_isp_axi_util/parameters
CPP=/sys/module/msm_cpp/parameters
A root
A wait-for-device
A shell 'id; getprop ro.product.device; getprop ro.boot.hardware; getprop ro.build.fingerprint; cat /proc/sys/kernel/random/boot_id' > "$D/device.txt"
A shell dumpsys package "$P" > "$D/apk.txt"
A shell 'mkdir -p /sdcard/DCIM/LumiaCameraTest && test ! -L /sdcard/DCIM/LumiaCameraTest'
A shell getprop > "$D/props.before"
A shell "cat '$S/talkman_sensor_temp'"
# Oczekiwane N albo 0. Jeżeli Y, zanotuj usterkę init i ustaw 0 do testu.
A shell "echo 0 > '$S/talkman_sensor_temp'"
A shell 'sha256sum /vendor/etc/camera/windows-rear.dcc /vendor/etc/camera/windows-front.dcc /vendor/lib/libmmcamera_mot_imx230_longexp.so /vendor/lib/libtalkman_windows_af.so /vendor/bin/talkman-icaros-temp-gpu' > "$D/vendor.sha256"
: > "$D/restore-props.tsv"
: > "$D/restore-sysfs.tsv"
prop() {
  local key=$1 value=$2 old
  if ! awk -F '\t' -v k="$key" '$1==k{found=1} END{exit !found}' "$D/restore-props.tsv"; then
    old=$(A shell getprop "$key" | tr -d '\r')
    printf '%s\t%s\n' "$key" "$old" >> "$D/restore-props.tsv"
  fi
  A shell setprop "$key" "'$value'"
}
cfg() { prop "persist.camera.talkman.$1" "$2"; }
sys() {
  local node=$1 value=$2 old
  if ! awk -F '\t' -v n="$node" '$1==n{found=1} END{exit !found}' "$D/restore-sysfs.tsv"; then
    old=$(A shell "cat '$node'" | tr -d '\r')
    test -n "$old" || return 1
    printf '%s\t%s\n' "$node" "$old" >> "$D/restore-sysfs.tsv"
  fi
  A shell "echo '$value' > '$node'"
}
stopcam() { A shell "am force-stop '$P'; stop cameraserver; stop qcamerasvr"; }
restart() {
  stopcam
  A shell 'start qcamerasvr; sleep 2; start cameraserver'
}
start_phase() {
  local label=$1
  restart
  A shell getprop > "$D/$label.props"
  A shell dmesg > "$D/$label.dmesg.before"
  A shell 'date +%s; cat /proc/uptime; pidof mm-qcamera-daemon' > "$D/$label.time"
  A logcat -b main -b system -b crash -v threadtime -T 1 > "$D/$label.logcat" &
  LOGPID=$!
  A shell log -t QUALITY_START "$label"
  A shell am start -W -n "$C"
}
end_phase() {
  local label=$1
  A shell log -t QUALITY_END "$label"
  A shell dmesg > "$D/$label.dmesg"
  A shell 'ls -lt /sdcard/DCIM/LumiaCameraTest' > "$D/$label.files"
  A shell dumpsys media.camera > "$D/$label.camera"
  kill "$LOGPID"
  wait "$LOGPID" 2>/dev/null || true
  A shell am force-stop "$P"
}
```

Dla każdego wiersza po konfiguracji wywołaj `start_phase <etykieta>`, wykonaj opisane akcje, zaczekaj na zapis, wywołaj `end_phase <etykieta>`. Zrób trzy powtórzenia każdej strony w tabelach A/B. Zanotuj nazwy plików, ISO, czas, FPS, wynik AF, EXIF Flash, liczbę błędów i czas zapisu. Zbierz logi bez czyszczenia bufora dmesg. Do analizy używaj różnicy względem pliku .before oraz ram czasowych QUALITY_START/END. Każdą dodatkową właściwość ustaw przez powyższe funkcje, by zachować wartość wejściową. Przy bieżącym zdjęciu nie restartuj procesu przed zakończeniem zapisu.

| Etykieta i ustawienia | Scena | Kryterium w logu |
|---|---|---|
| ID-A, `cfg winmodes 0; cfg pdafmotor 0; sys "$S/talkman_winmodes_trace" 1` | Zimny start tylnego wizjera 4:3 przez 10 s, JPEG+DNG, JPEG 16:9. Potem otwórz przód, 10 s, zdjęcie 4:3. Bez HDR i lampy. | Brak WINMODES_PICK z nowej ścieżki. WINMODES_ID osobno dla mot_imx230 i ducati. W naszej sztuce oczekiwane 0AEACA05 i 0A214000. Rear WINMODES_I2C z maską valid, FLL/LL, formatem i binningiem. Zapisz status=unavailable jako brak odczytu. |
| ID-B, `cfg winmodes 1` | Powtórz A, następnie 1080p30 przez 10 s, stop i zdjęcie 4:3. Powtórz 4K30 i najwyższe dostępne HFR jako oddzielne sesje. | WINMODES_PICK z deskryptorem i dcc_hint. Porównaj z I²C i New Res ID. Nie traktuj dcc_hint jako identyfikacji fizycznej. Brak fll_model. Dla trybu 0 spodziewaj się w znanym stosie 5344×3744 i LL 6024, a przy braku zgodności rozdziel wynik według rzeczywistego deskryptora i odczytu. Przy HFR lub RAW wymagającym pełnego pola utrzymana ścieżka natywna. |
| AF-A/B, `cfg pdafprobe 1; cfg pdafdiag 1; cfg pdaf 1; cfg pdafmotor 0; cfg pdafbottom 1; prop persist.camera.pdaf.enable 1`, pdafall=0/1 | Statyw, kontrastowa ukośna krawędź na 0,30 m i 5 m, powtórz zdjęcia 4:3/16:9 i wideo 1080p30. Po kolei uzbrój w sysfs ślady talkman_pdaf_trace, talkman_pdaf_csid_trace i talkman_pdaf_rdi_trace przy zatrzymanym aparacie. Zacznij cfg22=0. | B: PDAFALL_TABLE rc=0 phase_mask=0x6f, PDAF2_I2C, PDAFALL_CSID/RDI, PDAF_DIVERT. Porównaj przyrost pakietów, błędy CSID/CAMIF, used/usable i rozmiar. Jeśli dalej 0, nie testuj ruchu. Jeśli pojawią się prawidłowe próbki, potwierdź kierunek na znanej zmianie ostrości w PDAF_SHADOW, czas pary z BF i kalibrację NVM. Wtedy osobna para z pdafmotor=1 sprawdza, że PDAF_MOTOR występuje dopiero po ACK dla zgodnego DAC. |
| CPP-A/B/C, winasf i winwnr = 0/1/2, detail=0, sharpeniso=0, cppreproc=0, winblack=1 | Nieruchoma karta z detalem i pole szarości, RAW+JPEG dla ISO 100, 800 i 1600 przy tej samej jasności klatki z korektą czasu. Jasne i ciemne 1080p po 10 s. | TALKMAN_CPP_RESULT przy 1 i 2, porównanie miary krawędzi i szumu w AB Kit. Winblack w logcat rejestruje program BPC i linear, sysfs talkman_cpp_tnr_trace=1 na czas jednej pary pokazuje stan Temporal BF w dmesg. Zgodność słów ioctl nie zastępuje readback. |
| COLOR-A/B, winfrontcolour=0/1, wincolourdiag=1, wincolor=1, winlsc=1 | Na obu kamerach szara karta i twarz, oddzielnie światło dzienne i 3000–4000 K. 10 s stabilizacji, AWB Auto i osobny przebieg z WB lock, RAW+JPEG. | WIN_OWNER_CCM dcc=1 nvm=1 w znanym profilu. WIN_FRONT_COLOUR_WINDOWS / CCM / BLC, rozróżnij źródła full-awb/response/table. Zgodne AG/DG, still i awbHash. Zaklasyfikuj ARC_APPLIED i ARC_FALLBACK. W A/B sam przełącznik logowania zachowuje decyzje algorytmu. |
| NOISE-A/B, ownernoise=0/1 | RAW+JPEG obu kamer dla dwóch wartości ISO w tej samej scenie. Po weryfikacji OTP opisanej niżej. | Przy 0 ścieżka capability. Przy 1 TALKMAN_NOISE_PROFILE profile=0 tył, 1 przód i odczyt DNG NoiseProfile. Na sztuce z inną parą danych profile=-1. Dla próby odrzucenia użyć sztuki lub obrazu bez provisioningu danych właściciela. |
| TONE-A/B, wintoneidx i wingainstats zmieniaj osobno 0/1, wintoneidxdiag=1, wingainstatsdiag=1, ispackdiag=1, windowsae=2, wingainsplit=1 | Auto AE, szara plansza i punkt światła. Podczas tylnego podglądu zmień poziom światła skokowo w obie strony co 5 s i zrób JPEG po stabilizacji. Bez lampy, HDR i blokady AE. | WIN_GAIN_STATS_SAMPLE/STATS oraz WIN_TONE_SOF, WIN_TONE_SHADOW, WIN_TONE_STATS_JOIN. Dopasuj po sesji, generacji, ramce i czasie. Przy rozjeździe nie promować indeksu do sterowania. Dokładna próba dodatkowa w re9 toneidx2. |
| TEMP-A/B, sensortemp=0/1, arcpipe=analyzer, arc_inputs=1 | Tył, zimne otwarcie, zdjęcie po 0,5 s, po 5 s i po 30 s. Zamknij aplikację, uruchom ponownie, powtórz 5 s, potem HDR i FnF osobno. | W B SENSOR_TEMP_START mode=periodic i SENSOR_TEMP_READ status, kadencja co najmniej 1 s. ARC_SENSOR_TEMP frame i wynik vs czas RAW. N lub 0 w talkman_sensor_temp. Brak ważnej próbki daje T20. Nie zaliczać testu na podstawie pojedynczego ENABLE. |
| EIS-A/B, wineis=1, wineisclark=1, wineiswarp=0/1 | Ten sam ruch na prowadnicy, 1080p30 10 s, stabilizacja wideo ON, potem OFF jako kontrola. | WINEIS_CONFIG/GEOMETRY i APPLY tylko dla faktycznego streamu VIDEO z EIS2, zgodną sesją, marginesem i macierzą dla danej klatki. FALLBACK z przyczyną akceptowalny przy braku warunku. Sprawdź dropy, rolkę, crop, powrót do zdjęć. |
| FLASH-A/B/C, flashtrace=1, flash_trace=1, flash_guard=1, winflash=1. A flashnative=0/fallback=0, B 1/0, C 1/1 | Statyw, jasna i ciemna scena z kartą 1 m oraz świecącym tłem. Standard JPEG, EV0, AF auto, najpierw lampa OFF, potem AUTO, potem ON. Osobno powtórz scenę AUTO z ręcznym focusem. Przy C powtórz FnF. Zarejestruj diodę i scenę drugą kamerą w trybie szybkiego filmu. | TALKMAN_FLASH_CAP, TALKMAN_FLASH_SUBMIT od START do CANCEL i TALKMAN_FLASH_URGENT, LUMIA_FLASH_START/RESULT, AIS Starting PreFlash i Starting Strobe. W B/C przy zgodnym Auto/On ORIGINAL_AEC_ROUTE reason=6. Sprawdź dopasowany ID, przejście AE=5, trzy stabilne klatki, czas i EXIF. Jedno dodatkowe żądanie przy spełnionych warunkach C. Bez impulsu optycznego oznacz tylko zapis pliku. |

Po każdym ryzykownym A/B powróć do wartości bazowych przed następną parą. W przypadku utraty podglądu wyłącz pdafmotor, pdafall, pdafbottom i persist.camera.pdaf.enable, następnie restart. Dla testów szczegółowych użyj istniejącego AB Kit i planów rund zamiast przepisywać selekcji scen. [AB Kit](../../camera-re7-20261203/abkit/README.md) · [Toneidx2](../../camera-re9-20261204/toneidx2/README.md) · [Lampa](../../camera-re9-20261204/flash2/README.md) · [EIS](../../camera-re8-20261203/eiswarp/README.md) · [Blacklevel/TNR](../../camera-re10-20261204/blacklevel/README.md)

### Tożsamość OTP i zamknięcie próby

Z dmesg z obu ID uruchom dekoder DCC z bloku niżej. W przypadku znanego ID użyj fabrycznego odczytu OTP tej sztuki. Zapisany odczyt RM-1104 ze starej sesji można wykorzystać wyłącznie, gdy moduły tej sztuki nie były wymieniane. Dla nowego ID zachowaj dmesg i dopasowany DCC z Windows, wstrzymaj profil owner do potwierdzenia długości i schematu OTP.

Jeśli trzeba powtórzyć odczyt na <SERIAL> i wskazanych rewizjach, użyj istniejących czytników w osobnej sesji serwisowej. Wymagają narzędzi już użytych przy pierwszym odczycie, bez aktywnych klientów kamery. Polecenia w pierwszych dwóch liniach mają dać przednią nazwę ducati i pustą listę Active Camera Clients. Tylna próba wymaga dostępnych trzech plików debugfs. Gdy któregoś z tych warunków brakuje, zapisz wynik jako „brak świeżej akwizycji”. Wykonaj odczyt na sprawdzonym obrazie serwisowym danej płyty.

```bash
A shell am force-stop "$P"
A shell 'cat /sys/class/video4linux/v4l-subdev16/name; dumpsys media.camera'
A shell 'ls -l /sys/kernel/debug/talkman-cci-scan/power /sys/kernel/debug/talkman-cci-scan/i2c /sys/kernel/debug/talkman-cci-scan/ois'
mkdir -p "$D/otp/private"
cp camera-feature-restore/read-rear-nvm.py "$D/otp/"
cp camera-lsc-20261105/{run_front_nvm_reader.py,read-front-nvm} "$D/otp/"
A shell mkdir -p /data/local/tmp/talkman-stock-lsc-nov05
python3 -B "$D/otp/read-rear-nvm.py" > "$D/rear.otp.log" &&
  cat "$D/otp/rear-nvm-readonly"/page-*.bin > "$D/rear.otp"
python3 -B "$D/otp/run_front_nvm_reader.py" pages > "$D/front.otp.log"
python3 -B - "$D" <<'PY'
import json
from pathlib import Path
import sys
d = Path(sys.argv[1])
r = json.loads((d / "otp/private/front-nvm-pages.json").read_text())
assert r["exit_code"] == 0 and r["boot_unchanged"]
lines = r["output"].splitlines()
assert any(line.startswith("FRONT_NVM_VALID pages=11 ") for line in lines)
blob, = [bytes.fromhex(line.split("=", 1)[1]) for line in lines
         if line.startswith("FRONT_NVM_HEX=")]
assert len(blob) == 704
(d / "front.otp").write_bytes(blob)
PY
```

```bash
python3 -B "$Q/tools/dcc_readback.py" --dmesg "$D/ID-A.dmesg" > "$D/modes.tsv"
A exec-out cat /data/vendor/camera/windows-owner-parsed-nvm.bin > "$D/rear.installed"
A exec-out cat /data/vendor/camera/windows-owner-front-parsed-nvm.bin > "$D/front.installed"
A exec-out cat /vendor/etc/camera/windows-rear.dcc > "$D/rear.installed.dcc"
A exec-out cat /vendor/etc/camera/windows-front.dcc > "$D/front.installed.dcc"
# Po zapisaniu prywatnego rear.otp/front.otp dla tej sztuki.
python3 -B "$Q/tools/nvm_readback.py" --identity 0AEACA05 --otp "$D/rear.otp" --installed-nvm "$D/rear.installed" --installed-dcc "$D/rear.installed.dcc"
python3 -B "$Q/tools/nvm_readback.py" --identity 0A214000 --otp "$D/front.otp" --installed-nvm "$D/front.installed" --installed-dcc "$D/front.installed.dcc"
# Przywróć dokładne poprzednie wartości wszystkich użytych kluczy.
stopcam
while IFS=$'\t' read -r key value; do A shell setprop "$key" "'$value'"; done < "$D/restore-props.tsv"
while IFS=$'\t' read -r node value; do
  case "$value" in Y) value=1;; N) value=0;; esac
  A shell "echo '$value' > '$node'"
done < "$D/restore-sysfs.tsv"
A shell "echo 0 > '$S/talkman_sensor_temp'; start qcamerasvr; sleep 2; start cameraserver"
```

Oczekiwane NVM_VERIFY installed=match installed_dcc=match. Niezgodność wskazuje błędny provisioning lub inną sztukę. Zachować surowe prywatne pomiary w katalogu lokalnym. Zgłosić oba ID, wynik zgodności, stan parsera, źródło kalibracji, różnicę w markerach, nazwy ujęć oraz przyczynę fallbacku. [Czytnik tyłu](../../camera-feature-restore/read-rear-nvm.py) · [Czytnik przodu](../../camera-lsc-20261105/run_front_nvm_reader.py)

Dla osobnego Hill wykonać [plan Hill2](../../camera-re10-20261204/hill2/README.md#próba-dla-claude) po serii FLASH bez Hill. Wymaga boot i vendor z zestawu, pozytywnego odczytu ID 0x16, próby odmowy przy wstrzymanej konfiguracji i ręcznej kontroli jasności poziomu 1 przed danymi tej sztuki. Porównać prąd/długość i optyczny LOW/HIGH przy tym samym żądaniu Auto, stabilizację AE i metadane. Przy braku ID/READY zachować właściwy legacy boot/GPIO.

## Weryfikacja offline i pochodzenie

```bash
Q=camera-re11-20261205/quality
bash "$Q/tests/offline.sh"
python3 -B "$Q/tools/properties.py"
python3 -B "$Q/tools/patch_matrix.py"
```

Jednostki ARM32 HAL, color bridge, AEC, AF i selektor Clark oraz AArch64 msm_sensor kompiluje się pojedynczo na zapisanych flagach. Test replay używa istniejącej sondy ARM32 re10 i własnego selektora Clark. Sprawdza OFF, ABI, geometrię, RAW/HFR/PDAF i warunek zachowania FLL. Pozostałe próby obejmują bramki wywołań, brak/zły plik, przypadki zakończenia ścieżki, oba parsery fabrycznego OTP, ścisły dry-run i regenerację katalogu. Zależności w android-19/out są wejściem tylko do odczytu. [Pełny log](evidence/offline.txt) · [Ścisłe nakładanie](evidence/patch-matrix.txt) · [Tabela katalogu](properties.tsv)

| Plik | Pochodzenie / licencja |
|---|---|
| winmodes.c | Lokalny re10/modes, polityka i ABI z własnego replay Clark. Nowy komentarz o źródle. Lokalny kod bez jawnego SPDX. |
| msm_sensor.c | Linux/Qualcomm MSM, zachowany nagłówek GPL w źródle. Lokalna diagnostyka identity na podstawie własnego disassembly SMIApp. |
| windows_color_bridge.c | Lokalny most Lumia i lokalne odciski konsumenta. Własny kod bez jawnego SPDX. |
| color_calibration_file.h | Własna walidacja wejścia do istniejącego formatu FNV-1a. Bez zewnętrznego kodu. |
| QCamera3HWI.cpp | Qualcomm/CAF, oryginalny nagłówek BSD. Lokalne zmiany HAL 13/16. |
| QCamera3HWI.h | Qualcomm/CAF, oryginalny nagłówek BSD. Lokalne pole stanu HAL. |
| talkman_dng_profile.h | Lokalny adapter DNG z własnych wyników Windows, odciski z lokalnych danych. Zachowane komentarze o źródle profilu. |
| talkman_noise_model.h | Lokalny pomiar RAW16 jednej sztuki, dane i pochodzenie opisane w nagłówku. Ochrona 16 własna. |
| aec_live.c | Lokalny most oraz gałęzie re9 shadow/flash2. Konstrukcja 14 zachowuje kod obu oryginalnych nakładek. |
| af_live_bridge.c | Lokalny adapter Clark/Windows AF. Bramkowanie 15 własne, na podstawie istniejącego protokołu. |
| dcc_readback.py | Lokalny wrapper istniejącego dekodera camera-re-20261129/r01/decode.py, dane wyłącznie z lokalnego Windows. |
| nvm_readback.py | Lokalny wrapper istniejących harnessów camera-resume-20261104/nvm/decode_original_nvm.py i camera-lsc-20261105/parse_front_owner_nvm.py, prywatny Unicorn replay. |
| properties.py, property-notes.tsv | Lokalny generator i opis. Dane z bieżących plików, diffów i napisów ELF oraz getprop v21. |
| patch_matrix.py | Lokalna macierz. Rozdzielenie hill/02 oparte na lokalnym integratorze re10/hill2 i wcześniejszym rebase projektu. |
| offline.sh, compile.py, gates.py, calibration_file.c | Własne harnessy, ponowne użycie istniejącego replay selektora re10 i flag z aktualnego out. |

Łaty referencyjne zachowują własne nagłówki i tabele autorów. Kredyty wcześniejszych nakładek Hill zawierają hraj9258 i giannoccarol w osobnym zestawie GPL-2.0, wg zestawienia hill2. Raporty ET-dev-ops i materiał Cityman służyły jako wskazówki do porównań z danymi właściciela. Własne dodatki bez jawnej licencji oraz komponenty i dane Windows nadal wymagają osobnego przeglądu przed publikacją. [Kredyty Hill2](../../camera-re10-20261204/hill2/README.md#pochodzenie-licencje-i-autorzy)
