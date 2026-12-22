# W5 — AF i ekspozycja w ciemniejszej scenie

Codex (W5), 20.12.2026. Praca lokalna, bez telefonu.

## Plan i kryteria

1. Zweryfikować gałąź startu i ponowienia CAF w ARM, DCC i Run3A. Oddzielić w logu polecenia NIPS, ACK, stabilizację silnika i skan portu.
2. Odtworzyć błąd testem hosta, uzupełnić ślad AF/AE, skorygować wejścia CAF za domyślnie wyłączonym propem. Sprawdzić brak zmiany przy 0, tryby, brak danych oraz wyjście z oczekiwania.
3. Zbudować moduły pod blokadą, sprawdzić regresje i wdrożenie na atrapie, zapisać sumy, procedurę A/B i ograniczenia.

## 0. Windows — analiza przed zmianą kodu

Lokalne eksporty Ghidry w `decomp/`, odczyt Thumb-2 i Unicorn ścieżka A. Przeszedłem przez przetwarzanie statystyk, maszynę CAF i jej dwie decyzje o ruchu. W tabeli adresy bez nazwy modułu dotyczą qccamcore8992.sys, linie portu sprzed W5 w kopiach `orig/`.

| Windows (adres, warunek, stałe) | Port (plik:linia) i wniosek |
|---|---|
| `0x4960f0` ustawia +a6, zeruje m.in. dla +37/+3a, braku +ac, braku +4 lub (+b2 i +44=0). `0x452100` przekazuje +a6 do `0x48b500`. `0x4e53bc` w stanie 0 może wejść w 10 przy aktywnym wejściu. | `windows_af/af_live_bridge.c:632,702`, `original_af_worker.c:355`. BEGIN konfiguruje okno (command 1, active=0), klatka BF ma active=1. Brak dowodu na obowiązkowe N klatek settled przed BEGIN. |
| `0x48eea0` sign-extend AE+40 do CResults+48, `0x48eec0` +3a → +42. `0x4526a8..0x4526e6` → +193c/+193a. `0x48b60a → 0x4b5bc4 → 0x4e536c → 0x4e53bc → 0x4e56bc`. W stanie 10 po odliczeniu +28 (zwykle 1 foto, 2 video, dodatkowo zmiana ROI), dla CAF `converged || abs(distance)<19` pozwala przejść do dalszego szukania. Obie gałęzie `0x4e57cc..e2` i `0x4e5834..4a`. Cel PDAF może być wpisany wcześniej (+38). | `windows_aec/original_aec_engine.h:315` zachowuje 116 B, `aec_live.c:661` podaje settled, lecz `windows_af/original_af_ae.h:36–53` zeruje distance. To otwiera tę bramkę nawet przy settled=0. Nazwy potwierdzają ciągi `0x578958/0x57898c`. Nie jest to globalna blokada ruchu ani startu CAF. |
| `0x53ae60` w `0x53af7c–84` kopiuje tryb AF do ustawień +bc i config +44. `0x48f160` zapisuje publiczny status do CResults+b4c. `0x4960f0(config,CResults+8) → 0x4962b8`, w VF przy +37=0, +44=1 i statusie 2 lub 3 gałąź `0x4962ea–316` ustawia +38 i zeruje +a4. Run3A w. 191–214 pomija wtedy krok `0x4891b0`. | Wcześniej `aec_live.c:295` kolejkował poprawne statystyki niezależnie od CAF. Po W5 `af_live_bridge.c:326–330,780` i `aec_live.c:129–144,342–348,627` stosują tę zależność do świeżej, aktywnej ścieżki Windows. Nie jest to blokada przy stanie 1 ani 6. |
| Tylny 0AEACA05, parser `0x49b348`, CTuning `0x482848` (6, 0x21, NVM), AF +1f8, AEC +4. Po `0x48b200/0x48b310` Unicorn odczytuje z obiektu CAF +60/64/68/6c cztery floaty 0,30/0,50/0,10/0,50. | `original_af_engine.h:28–59`. Ten sam konstruktor, kalibracja 621/901/1190/1300/1481. To wynik inicjalizacji, bez przypisywania stałych do niezweryfikowanych bajtów DCC. |
| `0x4e3fd4 → 0x4f26f0` bierze RGB, projekcje H/V, filtr pięciopunktowy, porównuje 0 z 2 i z zapamiętaną referencją, `0x4f2fcc` szuka maksimum w ±10 **procentach** długości. `0x4e41ec` sprawdza +1c >0,83 **lub** ruch krótki < progu foto/wideo. W 19 wynik dodatni pozwala na 10, w 10 ujemny przy CAF wraca do 19. | `original_af_worker.c:353–355,189–219`, `af_live_bridge.c:334–335,673–706`. Ten sam ARM. Włączenie cafrgb daje płaszczyzny +110. Kolejne próbki silnika nie zawsze odpowiadają kolejnym SOF (cafbusy wyłączony). |
| `0x4e4274` dla foto poza skanem wymaga ruchu długiego ≤0,50, +30 ≥0,7 i modułu wyniku z historii fazy **≤50** (odrzuca >50, odwrotnie niż skrót w starej specyfikacji). Dla video bez testu 50. W skanie limit ruchu ×2. `0x4e5afc` w 30 odświeża odniesienie przy liczniku 0 lub 3 zależnie od flagi, przy zmianie ROI lub utracie któregoś warunku może przejść w 19. | `original_af_worker.c:355`. Wewnętrzne stany 10/19/30 są inne niż publiczne 1/6. Nie ma podstaw do dopisywania progu lux ani traktowania każdego 6→1 jako rozpoznania nowej sceny. |
| `0x4b6318` przygotowuje BF, `0x4f33f8/0x4f4814` analizują przy aktywnym wejściu i wolnym silniku. `LumiaDeviceMFT:0x1001ea38` woła dekoder PDAF `0x10032514`, ustawia busy=100 przy niezgodności lub indeksie <2. | `original_af_engine.h:65–91`, `original_af_worker.c:282–294,317–355`. BF, RGB i faza są różnymi wejściami. Osobny skan Androida używa Σsharp/Σsum (`af_flat_guard.h:94–109`), co kompensuje wspólny mnożnik, lecz nie gwarantuje odporności na szum, clipping i zmianę SNR. |
| `0x4891b0` z historią AEC, `0x48ee84` rozdział gainu, `0x539028/0x5392ea` zdjęcie pending po >10. `qccamisp8992.sys:0x417f70 → 0x425dc4` przełącza bank LA40 (0x104 B, +63c). | `windows_aec/original_aec_engine.h:282–315`, `aec_live.c:273–294`, `gain_stats.h:15–106`. Filtr trzech identycznych programów to warunek portu. Watchdog jest opcjonalny. LA40 nie jest bramką AF. |

**Emulacja.** `tests/windows.py`, `logs/windows.log`. Dla ośmiu wartości lux z AEDARK 13–26 i syntetycznego BF bez fazy na 901 DAC, distance=0 i 18 przy converged=0 dały 10,10,11,19,10,10,11,19. Przy ±19 pozostało 10 przez wszystkie osiem wejść. Przy 19 i converged=1 przejście wróciło. Osobna pętla AEC na syntetycznym skoku 130→12, opóźnienie trzech próbek, daje od klatki 6 trzy razy 9807 µs ×1, distance −90, potem AG Q8 298,390,533,…2048, potem DG 264…297. Klatka 23 ma −19, 24 ma −17 przy nadal zerowej zbieżności. Po rozjaśnieniu w 26 ponownie trzy niezmienione nastawy. To obserwacja dynamiki dla konkretnej historii, nie uniwersalny licznik ani dowód jednej stałej histerezy. Brakuje oryginalnego BG/BHIST/BF z sesji i obrazu optycznego. SDK x86 nie ma sterowników Lumii.

**Ruch i harmonogram VF.** `tests/motion.py`, `logs/motion.log`. Dwa bufory po cztery wyniki. Po ustawieniu referencji przez `0x4f2b34` na syntetycznej teksturze 64×48 dwukrotne ściemnienie dało przez cztery wejścia long=0. Przesunięcie wzoru o cztery kolumny dało kolejno 1, 1,25, 1,5625. Krótka historia miała nadal niezerowy wynik. To przykład odporności na zmianę skali RGB, bez gwarancji dla szumu, defokusu czy przesterowania. Przy podobieństwie 0,82 ruch 0,29 przechodzi i 0,31 odpada, przy 0,84 przechodzi też 0,31. Pięć prób długiego ruchu i stabilności dało 0/1/0/1/0. Wszystkie 18 par tryb 0–2 × status 1–6 przeszło przez oryginalny zapis AFResults i automat VF. Tylko pary (1,2) i (1,3) wyłączyły AEC. W trybie 0 wyłączony AF.

## 1. Rozdzielenie objawów

- `phone/AEDARK-20261219.logcat.txt` w. 2836–3076 pokazują narastanie ET i gainu, niespójny z nimi ISO oraz BEGIN w. 2976. Pierwsze przyjęte BF w. 3129, odczyty AE w. 3109–3337, lux w. 3146–3404. **13 ponowień w całym logu**, w tym 7 przed pierwszym SETTLED (28,32,34,37,42,49,65), jedno po nim (83), pięć po drugim BEGIN (298,306,310,313,335). SETTLED w. 4244 to zakończenie oczekiwania na soczewkę, nie settled AEC.
- W. 2837 route=native reason=5 (brak świeżej odpowiedzi), bez SOLVER/APPLIED i bez przejścia na original. Wszystkie próbki WIN_GAIN_STATS (np. 3500,3887,4353) mają digitalQ8=0, unsettled. `wingainstatswd` puste. Przy zmiennym ISP nie przechodzi filtr programu, więc windowsae=2 nie gwarantuje pracy solvera. Nie włączam automatycznie watchdogu co 11. klatkę. Przy 15 FPS interwał 733 ms przekracza ważność wyniku ok. 317 ms i grozi przełączaniem źródeł. Brak dowodu, że migał sam solver Windows, tryb nocny, FLL albo limit aeclong (>65515 linii, tutaj początkowo 1987–3312). Dmesg nie daje zsynchronizowanego pomiaru jasności.
- **Odtworzony mechanizm restartu**. Po stanie 4 port wymusza własny CAF_SWEEP (4396–4845, 7117–7571). Oba skany 901→1190 odrzucone, powrót na 953/951. Po reset_af() `original_af_worker.c:379–406` zwraca okno konstruktora bez normalnego przebiegu BEGIN. Klatki 134 i 393 dostają 1×1 (w. 4847 i 7574), dla tych generacji licznik (w. 5069 i 7709) 37632 zamiast 1168128. Poprawna kontrola geometrii odrzuca BF, w. 5758 watchdog po 6 s, w. 6013 nowy BEGIN. To osobny problem od wcześniejszej zmienności 1↔6.
- YBoost działa w HAL3 na podglądzie po statystykach (`QCamera2/HAL3/QCamera3Channel.cpp:593–625`). Wiersze 3075/3095/3110 dla klatek 10–12 mają totalQ8 332/389/486, później 3271 przy 130. Może modulować widoczną jasność, nie przepisuje wejścia Bayer BF. LA40 w logu NOSOURCE przy SOF 214 (w. 5653), brak ACTIVE. Same propy nie dowodzą aktywności. Nie ma pomiaru amplitudy migania, porównanie wymaga próby A/B.

## 2. Diagnostyka

`persist.camera.talkman.afdiag=1` działa niezależnie od W5. Każdy tylny SOF przy aktywnym windowsae dostaje NATIVE_AEC_SOF oraz RE16_AF_AE_SOF (route, numer źródłowy, cel, dystans, ważność, nominalny FLL), także kolejne WIN_GAIN_STATS i ORIGINAL_AEC_APPLIED. RE16_AF_BF rejestruje również odrzucone wejścia aktywnego AF, generację, FV, DAC, ACK i czas ostatniej próbki AE. RE16_AF_AE_INPUT i RE16_AF_NIPS łączyć po frame i seq. Drugi zawiera lux, measured, stan wewnętrzny po kroku, licznik, oba wyniki RGB, progi, podobieństwo BF, stabilność, akcję i cel ARM przed ewentualną ingerencją skanu. Dla measured=0 lux=300 jest domyślny. Przy braku BF/RGB nie powstaje nowy wynik NIPS. Faktyczny ruch potwierdza dopiero ORIGINAL_LENS_ACK. Nie mylić numerów SOF i statystyk. Pełny ślad może zmieniać obciążenie.

## 3. Zmiana za persist.vendor.camera.talkman.re16.afaedark=1 (domyślnie 0)

Przy BEGIN zwykłego CAF tyłu, runmode=1 bez ROI, biblioteka przekazuje bit 256 w command 1, worker wyłącza dodatkowy skan portu na tę sesję CAF. Rozmiary v4/v5 bez zmian, oba moduły instalować razem. Nie wyłącza oryginalnego skanowania Windows. Obejmuje również jasny podgląd w tym trybie — reset po własnym skanie wystawia błędne okno niezależnie od oświetlenia. Możliwa utrata ratunkowego doostrzania przy płaskim FV. Bez ingerencji w kod HAL3, TNR, jądro, APK, EEPROM i strojenie AE.

Dla ważnej próbki używam sign-extend AE+40 z ostatniego zastosowanego wyniku o zgodnej sesji, epoce, generacji, ET, Q8 i settled (do 200 ms, bez czekania na mutex AE). Samo pole oraz decyzja ARM są zgodne z Windows. Asynchroniczne przypisanie do BF nie dowodzi fizycznej klatki. Przy braku dopasowania, ciemnym wejściu (ET × gain ≥50 ms) i settled=0 wartość sterująca +19 zamyka porównanie w stanie 10. W logu source=native-wait oznacza **próg zastępczy, nie pomiar**. Otwarcie przy settled, sześciu różnych próbkach w ±5% względem pierwszej lub po 1 s ciągłej niestabilności. Po timeout czekanie wyłączone do ponownej zbieżności lub wyjścia z ciemnego zakresu. Brak świeżego AE nie blokuje AF. Blokada CAF, tap i wideo poza tą korektą. Nie zatrzymuję całego silnika, historii RGB ani ACK.

**NIE 1:1 z Windows** — wybór ścieżki, przypisanie próbek i brama zastępcza. Pierwsze uruchomienie testu przed implementacją w logs/red.log, następnie host odtworzył osiem próbek i oba rozrzuty z logu. Wpływ na miganie pozostaje do sprawdzenia.

**Sprzężenie CAF → AE.** W5 przekazuje stan przyjętej klatki CAF bez czekania na blokadę AE. Dla 2/3 opuszcza wysłanie następnych statystyk do solvera Windows. Ostatni pomiar wciąż musi być ważny. Port wymaga windowsae=2, tylnego podglądu, tego samego identyfikatora sesji, klatki 1–4 po BF, wieku statusu i bezpiecznego SOF do 150 ms oraz odpowiedzi AE do 120 ms. Wyłączenia obejmują stan ręczny, EV, blokadę, LED, brak świeżej odpowiedzi i sterowanie natywne. Historia gain_stats pracuje dalej. Nie przedłużam ważności wyniku ani nie anuluję obliczenia już w toku. RE16_AF_AE_HOLD przy afdiag wskazuje wyłącznie pominiętą wysyłkę. Przy reason=5 jak w AEDARK nie powinno go być. Warunek statusu pochodzi z ARM, ograniczenia i kolejność asynchroniczna są **NIE 1:1 z Windows**.

**Replay hosta.** Test czyta oryginalny log, sprawdza pozycję z ostatniego ACK dla wszystkich 13 ponowień, osiem par ET/gain oraz 18 zapisanych punktów FV. Przed skanem odtwarza syntetycznie rozrzut, zakres i liczbę odwiedzin, w skanie powtarza zalogowaną średnią dla każdej próbki punktu. Przy 0 dwa odrzucone maksima na skraju, powroty i dwa żądania RESET_ENGINE. Przy 1 brak obu wymuszeń i resetów. Dodatkowo odrzucenie rzeczywistej niezgodności licznika 1×1 w teście mostka. To weryfikuje przyczynę restartu po skanie. Nie pozwala określić, ile z 13 wcześniejszych przejść pozostanie na urządzeniu.

## 4. Build, testy i paczka

Z katalogu roboczego. Skrypt budowania sam zakłada blokadę `.android-build.lock` na pełne wywołanie run-ubuntu. Pierwsze `bash "$W/build.sh" m` zakończyło się na `listen unix out/.path_interposer_log: setsockopt: operation not permitted` (logs/build-m.log). Zastosowałem bezpośrednio istniejący graf `out/combined-lineage_talkman.ninja` jak w F11. Oba cele ARM32 zbudowane, ostatni przebieg 10/10 w logs/build-final.log.

```bash
W=camera-re16-20261211/rear-fix/codex-stages/W5-af-ae-ciemno
bash "$W/build.sh" ninja
bash "$W/package.sh"
CHECK_BUILD=1 bash "$W/run-checks.sh"
```

`modules.sha256` względem `android-19/out/target/product/talkman/` oraz `deploy/new/`

```text
fa2b8e2c9608756fbe42c750debc563b8a0b181e4bfaf4f5c04636dc380109d2  vendor/lib/libtalkman_windows_af.so
89a3f6dfcca363638b3ad0844b6cdb9fd2a3894c22c8193c16ae6a9973113b1d  vendor/bin/talkman-stock-afd
```

`CHECK_BUILD=1 bash "$W/run-checks.sh"` zakończone kodem 0. Zwykłe uruchomienie sprawdza zamrożoną paczkę również po późniejszych zmianach w out. Wariant z CHECK_BUILD sprawdza dodatkowo zgodność z out i oba symbole sprzężenia w bibliotece przed strip. Host, ARM, ELF, SHA, atrapa wdrożenia i powrotu, codex-p2, neon-p3, front-colour-start i E3-af-awb-lsc przeszły. Ślady w `logs/run-checks.log` i osobnych logach regresji. Test powłoki w prywatnym katalogu zastępuje nazwę programu do komunikacji z telefonem atrapą. Sprawdza obcy plik, błędną sumę przesłanej kopii przed zatrzymaniem usług, ponowienie bez kolejnego zapisu, zachowanie kopii W1, jej uszkodzenie i powrót do W1. Nie sprawdza rzeczywistych uprawnień, SELinux ani rozruchu usług na urządzeniu.

Do instalacji wyłącznie para z `deploy/new`. Skrypty zakładają wersję W1 tych dwóch plików lub wznowienie własnego wdrożenia ze sprawdzoną kopią W1 w `deploy/phone-backup`. W przypadku innej wersji przerwać i porównać zmiany, szczególnie po W4. Nie instalować starej biblioteki pod nowszy AF. Podmiana jest osobna dla każdego pliku przy zatrzymanych usługach. Przy przerwaniu po pierwszej zmianie nazwy ponowić ten sam skrypt z tego samego katalogu lub użyć rollback. Bez boot, APK, zmian jądra i pozostałych modułów. Materiały Microsoft i dekompilacje pozostały lokalnie poza paczką.

## Test odłożony dla Opusa i właściciela

Poniższe polecenia są instrukcją na później. Nie wykonywałem ich. Najpierw zamknąć aparat, sprawdzić bazę W1, zachować kopię i wybrać tył, tryb zdjęcia, CAF bez dotyku, EV 0, automatyczne ISO i czas, lampa wyłączona. W `phone/AEDARK-20261219.props.txt` są m.in. `persist.camera.talkman.` z windowsaf=1, windowscaf=1, windowsae=2, afregions=1, cafrgb=1, cafsweep=1, wingainstats=1, nativemodes=1, puste cafbusy i wingainstatswd. W grupie `persist.vendor.camera.talkman.re16.` wartości yboost, la40frame i nativemodes wynoszą 1. Porównać bieżące propy z tym plikiem i odnotować różnice. Nie przywracać hurtowo starego zestawu.

```bash
W=camera-re16-20261211/rear-fix/codex-stages/W5-af-ae-ciemno
export LUMIA=<PHONE-IP>:5555
bash "$W/deploy/deploy.sh" || exit 1
dev=(adb -s "$LUMIA")
dest="camera-re16-20261211/phone/W5-$(date +%Y%m%d-%H%M%S)"
mkdir -p "$dest"
"${dev[@]}" shell getprop > "$dest/before.props.txt"
prop=persist.vendor.camera.talkman.re16.afaedark
diag=persist.camera.talkman.afdiag
oldw=$("${dev[@]}" shell getprop "$prop" | tr -d '\r')
oldd=$("${dev[@]}" shell getprop "$diag" | tr -d '\r')
start_trial() {
  f="$dest/$1"
  "${dev[@]}" shell "setprop $prop $2 && setprop $diag 1" || return 1
  "${dev[@]}" shell getprop > "$f.props.txt"
  "${dev[@]}" shell date > "$f.clock.txt"
  "${dev[@]}" logcat -b all -v threadtime -T 1 > "$f.logcat.txt" &
  logpid=$!
}
end_trial() {
  "${dev[@]}" shell dmesg > "$f.dmesg.txt"
  kill "$logpid"
  wait "$logpid" || true
}
start_trial B0 0
```

Po każdym start_trial otworzyć aplikację od nowa i sprawdzić świeży ORIGINAL_AF_BEGIN. Naładowany telefon na ładowarce i statywie, pionowo, 40–60 cm od tablicy z drobnym drukiem, szarością i fakturą według `SCENA-TESTOWA.md`. Bez migającego źródła. Zacząć w B od nieruchomej ciemnej sceny przez 30 s, bez dotyku i spustu. Nagrać ekran zewnętrzną kamerą z ręczną ekspozycją, zaznaczyć chwile mignięć według zegara telefonu. W czasie podglądu zapisać zrzuty, np. `"${dev[@]}" exec-out screencap -p > "$f-10s.png"` oraz analogicznie po 25 s. Na końcu wykonać zdjęcie z EXIF, zamknąć aparat i wywołać `end_trial`. Powtórzyć identycznie z `start_trial B1 1`, następnie `start_trial B0powt 0`. Zawsze kończyć przez `end_trial`. Nie zmieniać propu przy otwartym CAF, ponieważ wybór następuje w BEGIN. Nie czyścić wspólnych buforów logcat.

1. W kolejnych parach 0/1 sprawdzić A → B → A samym światłem, bez przesuwania celu, potem C z jasną lampą i cieniem. W D gładka ściana, następnie przedmiot 15–20 cm i odległe tło. Sprawdzić reakcję na realną zmianę odległości, przydatność dodatkowego skanu w jasnej scenie, tap, blokadę, wideo, ponowne otwarcie i przód. Osobno powtórzyć B bez diagnostyki dla oceny FPS.
2. Przy 0 brak RE16_AF_AE_DARK, zachowany dotychczasowy CAF_SWEEP_ARMED przy cafsweep=1. Przy 1 oczekiwać RE16_AF_AE_DARK preview=1 sweep=0. Dla tej sesji nie powinno być skanu portu, przejścia po nim do 1×1, pętli WAIT_ORIGINAL_WINDOW i RESTORE_NATIVE z powodu SOF-no-progress-watchdog. Przy narastającej ekspozycji oczekiwane source=native-wait i distance=19, potem native-open lub native-timeout. Przy dopasowaniu źródła Windows sprawdzić znak i wartość distance. Przy polu fields=0 brak świeżego pomiaru. Nie wymagać zera ponowień, zwłaszcza w D.
3. Zestawić dla każdego przebiegu czas do ostrego druku, liczbę ponowień, zakres i kierunki ACK, zmiany BF, short/long i progów z RE16_AF_NIPS, ET × gain, ISO, settled, route, FPS i jasność stałego pola szarego z nagrania. Porównać pierwsze 2 s i kolejne 28 s osobno. Przy utrzymaniu migania wykonać w B dodatkowe pary przy stałym W5, najpierw tylko `persist.vendor.camera.talkman.re16.yboost` 1→0→1, potem tylko `persist.vendor.camera.talkman.re16.la40frame` 1→0→1. Po każdej zmianie nowa sesja, potwierdzić RE16_YBOOST applied i RE16_LA40_BIND/ACTIVE lub NOSOURCE. Nie przypisywać LA40 efektu bez aktywnego źródła. Zachować pełne logi, dmesg, zrzuty, film i JPEG. Przy błędach usług, AVC, utracie reakcji CAF lub pogorszeniu ostrości wycofać zmianę.
4. Po zamknięciu aparatu przywrócić początkowe wartości także dla dodatkowych prób według before.props.txt. Powrót do ustawień W5 i diagnostyki sprzed próby oraz opcjonalne cofnięcie obu plików do W1 obsługują polecenia poniżej. Pusta wartość oznacza wyłączony prop.

```bash
"${dev[@]}" shell "setprop $prop '$oldw' && setprop $diag '$oldd'"
# Tylko przy powrocie do modułów W1
bash "$W/deploy/rollback.sh"
```

Codex (W5). Zakończona część offline. Ocena jasności i skuteczności optycznej wymaga powyższego porównania.

STAN ETAPU W5: zakończony offline
