# ROM v22 · producent indeksu tonalnego WinCore

[Łata diagnostyczna 01-wintoneidx-shadow.patch](patches/01-wintoneidx-shadow.patch) uruchamia w istniejącym workerze oryginalny konwerter BG, obliczenie indeksu i zapis historii WinCore. Przelicza każdy zaakceptowany program sensora na kandydacki wiersz i loguje dwa warianty indeksu. Do uruchomienia pomiaru ustaw `persist.camera.talkman.wintoneidx=1` i `persist.camera.talkman.wintoneidxdiag=1`. Obie wartości są domyślnie wyłączone w kodzie. Do zwykłego obrazu v22 ustaw `wintoneidx=1`, a `wintoneidxdiag=0`; drugą właściwość włączaj na czas próby.

**Wynik dla v22.** Odbiorniki re8 nadal używają proxy Clark. Powiązanie programu z fizyczną klatką BG oraz wybór aktywnego wiersza w odpowiednim trybie Windows pozostają nieustalone. Z tego powodu łata nie eksportuje jeszcze `talkman_windows_aec_tone_sample_v1`. Kontrakt re8 wymaga indeksu z właściwych wejść WinCore, a także gain i stanu zbieżności z tej samej generacji. Implementacja ścieżki 2 nie rozwiązałaby luk w wejściach. Eksperyment zachowuje oryginalne obliczenie ze ścieżki 1.

## PROVEN

- **Przyczyna braku próbki.** Aktualny worker prowadzi AEC NIPS przez `0x488524 → 0x4891B0`. Replay ośmiu lokalnych żądań re8 porównał po 244 B odpowiedzi z archiwum. W tej ścieżce nie było wywołań publikatora indeksu WinCore. Pole AWB `LuxLevelFloat` i AE20 należą do innej osi. Przełącznik re8 sam nie może uruchomić źródła Windows. [Analiza i replay re8](../../camera-re8-20261203/toneidx/README.md)
- **Minimalny stan obliczenia.** W `qccamcore8992.sys` funkcja `0x64054C` (plik `0x22854C`) czyta regionalne Y pod `qc+0x8144`, liczbę regionów pod `+0x8E48`, cel U8 pod `+0x745`, bieżący wiersz pod `+0x7A4`, znacznik klatki pod `+0x8998` i pierścień pod `+0x18`. Dla dodatniego celu liczy `max(0, F32(base) + log10f(F32(target)/max(1,mean)) / 0x1.a4a672p-7f)`. Oryginał zwraca F32 w S0. Wywołujący zapisuje F32 pod `+0x80E0`, a publikator w `0x544DD6` (plik `0x1441D6`) obcina do I32. Nie widać górnego obcięcia do 393. [Disassembly](evidence/wincore-core.asm)
- **BG → luma.** `0x63CFB8` (plik `0x224FB8`) wywołuje `0x63C9E8` (plik `0x2249E8`) dla zwykłej gałęzi BG. `0x649132` (plik `0x231132`) ustawia liczbę regionów na 256. Na siatce Clark 64×48 oryginalny konwerter scala bloki 4×3, uzupełnia brakujące liczniki kodem 255 i tworzy całkowite Y z wagami 612, 1202 i 233, z przesunięciem o 11. Zielone składowe są uśredniane z obcięciem po osobnym dzieleniu sum przez liczniki. Kanały Clark R/B/Gr/Gb trafiają do slotów R/Gr/B/Gb konwertera. Porównanie różnych wartości w czterech kanałach i niepełnych liczników odróżnia efekt przestawienia R lub B. Inna gałąź `0x63C93A–0x63C952` kopiuje już gotowe 256 wartości. BHIST nadal wchodzi do NIPS i zostaje w zrzucie AEC. Oryginalny konwerter użyty w próbie czyta BG. [Gałęzie wejść](evidence/wincore-inputs.asm) · [Konwerter](../../camera-re8-20261203/toneidx/build/bg-to-luma.asm) · [Replay](evidence/replay.json)
- **Tabela i tryb.** W obu prywatnych obrazach sensorów nagłówek Chromatix jest pod offsetem `0x502F8`. Cel spod `+0xC07C` to 50. Wiersze od `+0x7E38` są identyczne bajtowo, po 8 B, 394 sztuki. Wiersz 0 to (gain Q8 256, 1 linia), wiersz 393 to (12800, 2116). WinCore może ograniczyć liczbę aktywnych wierszy mimo identycznego Chromatix. Replay `0x649410` (plik `0x231410`), uruchomiony z limitem `qc+0x3388=7680`, daje dla argumentów Q8 `7680/7680 → 308`, `7680/3840 → 394`, `3840/3840 → 394`. Zatrzymano skutki procedury podrzędnej `0x6498F4`; porównano limit i kopię całej tabeli. Ścieżka ustawiania wiersza `0x645D24` (plik `0x22DD24`) wywołuje `0x6454CC`, która korzysta również z pól zakresu, stanu kontrolera i skalowania. Sama zgodność Chromatix przedniego wideo Androida z dawcą nie ustala aktywnego wiersza. [Replay](evidence/replay.json) · [Ustawianie osi](evidence/wincore-axis.asm)
- **Historia.** Writer `0x6447F4` (plik `0x22C7F4`) ma 10 wpisów po 16 B. Zapisuje wiersz, znacznik, różnicę wiersza i pole `qc+0xC`, a indeks używa tylko znacznika i wiersza. W zwykłej ścieżce zapis następuje po obliczeniu indeksu i aktualizacji ekspozycji (`0x6453D4` i `0x6454AE`, plik `0x22D3D4` i `0x22D4AE`). Z opóźnieniem 3 funkcja wybiera ostatni wpis o znaczniku ≤ `uint32(frame−3)`; bez wpisu wybiera bieżący wiersz. [Writer](evidence/wincore-core.asm) · [Kolejność](../../camera-re8-20261203/toneidx/build/details.asm)
- **Rozbieżność osi NIPS i WinCore.** W v21 log 1695 podaje `sourceFrame=4 nativeFrame=5 lines=6574 gain=32`, a 1696 potwierdza przygotowanie nastawy 6574 linii, AG 8× i DG ISP 4×. Iloczyn żądania to 53 854 208 Q8·linii. Maksimum pełnej tabeli dawcy to 27 084 800 Q8·linii. Wiersz równy temu żądaniu nie istnieje w surowej osi dawcy nawet przy porównaniu samych iloczynów w tych jednostkach. Są też zdarzenia `12→12` i `12→13` dla tego samego wyniku AEC. SOF konsumenta i klatka statystyk producenta bywają różne. To logi żądania/obserwacji, a przypisanie fizycznej ekspozycji do BG wymaga dalszego pomiaru. [Log v21](../../camera-12l-20261129/smoke-v21/logcat.txt:1695)
- **Granica ACK.** Most AWB porównuje pełne bajty tablicy z udanym zapisem sensora i podaje ją do AEC wraz z najnowszym BG/BHIST. ACK wskazuje udany zapis, a obserwator ISP raportuje poddanie nastawy i zdarzenie interfejsu. Gainstats re8 ma dodatkowy filtr trzech stabilnych obserwacji programów. Żaden z tych znaczników nie identyfikuje fizycznej klatki zastosowania. [Gainstats](../../camera-re8-20261203/gainstats/README.md) · [Mapa zdarzeń ISP](../../camera-parity-20261113/full-plan/isp-frame-events-20261116/integrated/final-notes.md)

## INFERRED · działanie i ryzyko

- Kandydat wybiera wiersz o najmniejszej różnicy iloczynu `gainQ8 × coarseLines` na pełnej tabeli dawcy. Przy równym iloczynie preferuje dokładną parę, w pozostałych remisach zachowuje pierwszy wiersz. Korzysta z `statistics.analog_q8 × statistics.digital_q8 >> 8`, więc obejmuje kompensację re8 gainstats, kiedy jest dostępna. Tryb, zegar, linie i składowe gain pozostają w logu. Różne czasy jednej linii, aktywne limity FPS, kwantyzacja, granice tabeli i dziedzina tapu dają możliwe przesunięcie indeksu. Do algorytmu diagnostycznego nie wprowadzono osobnej korekty tych zjawisk.
- `indexNow` używa wiersza programu obserwowanego przy BG. `indexLag3` podaje ten sam stan do oryginalnego wyszukiwania z pierścieniem, znakując wpisy numerem obserwacji BG. Prawdziwy writer Windows zapisuje historię w domenie własnych decyzji ekspozycji. Opóźnienie na wejściu już opatrzonym aktualnym ACK mogłoby zostać policzone drugi raz. Porównanie obu hipotez ujawnia rozjazd bez prowadzenia niezależnej pętli AE. Przerwa w numeracji, zmiana epoki, sesji lub generacji zerują pierścień. Pomiar obejmuje zwykły Auto; blokada AE, EV ≠ 0, ROI twarzy oraz integracja z przesunięciem są pomijane. Gdy lampa blokuje dostarczanie żądań, następna próbka zaczyna pierścień od nowa po luce.
- Diagnostyka działa po wysłaniu zwykłej odpowiedzi NIPS. Dodatkowy koszt to stan ok. 36 KiB na aktywnego klienta AEC, dodatkowy przebieg BG w workerze i częstsze logowanie. Dłuższy czas obsługi może przesunąć kolejne odpowiedzi. Porównaj zużycie czasu i liczbę fallbacków w A/B przy identycznym kadrze. Kod nie zmienia formatu IPC, programowania sensora ani kolejki DMI.
- Raport społeczności o wyborze trybu W10M na żądanie i osobnym wyliczaniu FLL wskazuje, że tag trybu Androida czy rozmiar wyjściowego zdjęcia sam nie wystarczy do doboru osi. W kodzie wykorzystano dane z lokalnych plików Windows i istniejące narzędzia portu. [Lokalne źródła zewnętrzne](../../camera-parity-20261113/full-plan/ZRODLA-ZEWNETRZNE-APARAT-20261204.md)

## Łata i weryfikacja offline

```bash
D=camera-re9-20261204/toneidx2
bash "$D/tests/offline.sh"
```

- Próba `patch -p1 --dry-run --fuzz=0` przeszła na bieżącym v21 oraz na kopii po nałożeniu wszystkich sześciu plików łat re8 z `detail2/eiswarp/toneidx/colour3/gainstats`. Po nałożeniu na kopię v21 pliki porównano z `src/`. Skompilowano po trzy jednostki ARM32 dla obu wariantów. Test hosta obejmuje kwantyzację gain, dokładną parę w remisie, przekroczenie zakresu, pierścień, lukę, zmianę generacji i zawinięcie numeru. [Wynik poleceń](evidence/offline.txt)
- Unicorn sprawdził 40 przypadków na sensor, w tym 36 syntetycznych i cztery z archiwalnym BG. Archiwa zachowują czas ekspozycji i gain, ale nie mają pełnej tablicy programu V2. W tych ośmiu przypadkach linie wyliczono z czasu i zegara. Macierz obejmuje ciemność i nasycenie, gain Q8 wokół 461 i 4096, zawinięcie pierścienia, opóźnienie 3 i luki. Zgodne jest 81 920 B regionalnych Y. Skompilowany adapter ARM32 wywołał te same funkcje w tym samym mapowaniu PE w 80 przypadkach. Porównano oba słowa F32, wybrany wiersz i stan pierścienia. W 60 z 80 przypadków oba warianty I32 różnią się w tej macierzy. Bloki funkcji w istniejącym wsadzie mappera i oryginalnym PE porównano bajtowo. Z re8 użyto również ścieżki publikacji CAEC w Unicornie. [Replay](evidence/replay.json)

## Próba na telefonie po wgraniu

Polecenia poniżej są dla właściciela. Przygotuj v22 z tą łatą, łatami re8 i hookami Gamma44/LTM44 zgodnie z [re8 toneidx](../../camera-re8-20261203/toneidx/README.md). Ustaw zapis bez SAF do **DCIM/LumiaCameraTest** przed otwarciem sceny. Wszystkie JPEG, DNG i MP4 z prób zapisuj w tym folderze. Serię zaczynaj z AE/AWB Auto, EV 0, AF bez śledzenia twarzy, lampą i Rich wyłączonymi oraz zoomem 1×. Wideo 1080p30. Wyłącz ARC dla porównań JPEG. Zapisz mieszankę ustawień przed zmianami.

### 1. Kontrola A/B i priorytetów

```bash
D=camera-re9-20261204/toneidx2
PY=windows-ref-tools/venv/bin/python
phone() { adb -s <SERIAL> "$@"; }
phone root
phone wait-for-device
phone shell 'test "$(id -u)" = 0 && test "$(getprop ro.product.device)" = talkman'
phone shell 'test ! -L /sdcard/DCIM && test ! -L /sdcard/DCIM/LumiaCameraTest && mkdir -p /sdcard/DCIM/LumiaCameraTest'
mkdir -p "$D/telefon"
phone shell getprop > "$D/telefon/properties.txt"
phone shell 'sha256sum /vendor/bin/talkman-stock-awbd /vendor/lib/libtalkman_windows_af.so /vendor/lib/libtalkman_windows_awb.so /vendor/lib/libtalkman_windows_gamma.so /vendor/lib/libmmcamera_isp_gamma44.so /vendor/lib/libmmcamera_isp_ltm44.so /vendor/etc/camera/windows-iq-mapped.bin' > "$D/telefon/hashes.txt"
old_diag=$(phone shell getprop persist.camera.talkman.wintoneidxdiag | tr -d '\r')
phone shell setprop persist.camera.talkman.wintoneidxdiag 1
"$PY" -B "$D/tools/ab_toneidx2.py" run tone --case rampa-0-jpg --case rampa-1-jpg \
  --case rampa-0-mp4 --case rampa-1-mp4 --case skok-tyl --variant B --variant A1
"$PY" -B "$D/tools/ab_toneidx2.py" run tone --case rampa-0-jpg \
  --variant G137 --variant G374 --variant NOAEC --variant NIPS --count 1
phone shell "setprop persist.camera.talkman.wintoneidxdiag '$old_diag'"
```

Zestaw re7 automatycznie wykonuje bazę A, restartuje `qcamerasvr` między wariantami, zapisuje logi i przywraca preferencje oraz właściwości, którymi zarządza. Po przerwaniu przywracania użyj `"$PY" -B "$D/tools/ab_toneidx2.py" restore "$SESSION"`, gdzie `SESSION` to katalog podany przez zestaw, i osobno przywróć `wintoneidxdiag`.

- Rampa obu sensorów. Statyw, klin szarości, ciemne pole z fakturą i jasne pole. Pięć stopni jasności po 3 s, potem powrót. Obejmij oświetlenie dzienne i scenę ciemną. W foto dodatkowo powtórz tył 4:3 i 16:9. W wideo potwierdź tryb pomiarem zegara z logu.
- W A/A1 brak `WIN_TONE_SHADOW`, w B spodziewaj się `WIN_TONE_STATS_JOIN`, `WIN_TONE_SHADOW` i `WIN_TONE_SOF` dla zwykłego Auto przy działającym NIPS. Gdy sesja przerywa strumień statystyk, szukaj przyczyny w `ORIGINAL_AEC_ROUTE`, `WIN_GAIN_STATS` i dmesg. Przy dostępnej gałęzi gamma/LTM w B oczekuj `indexSource=clark windowsSourceFrame=0`. W aktywnym torze NIPS szukaj `CONSUMED_ORIGINAL_GAMMA`. W wymuszonych G137 i G374 szukaj `WINDOWS_BASE_GAMMA fixtureIndex=137/374`.
- Po zmianie tył → przód → tył i foto → wideo → foto sprawdź nową sesję/epokę i początkowe `delayFrame=0`. Powtórz przy zablokowanym AE, EV +1, ręcznym ISO/czasie i przy zapłonie lampy, następnie wróć do Auto. Zablokowane i odrzucone żądania nie powinny tworzyć próbek. `route=0` w `WIN_TONE_SOF` oznacza wybraną trasę NIPS, a `statsFrame` mówi, który wynik był w danym zdarzeniu do dyspozycji.

### 2. Zrzuty wejścia i skoków do powiązania klatek

Po kontroli A/B wykonaj osobny przebieg na każdą konfigurację tył foto 4:3, tył foto 16:9, tył film 1080p30, przód foto i przód film 1080p30. Jedna próbka to start wizjera, pojedynczy skok, a następnie powtórka z odwróconym skokiem i nowym restartem demona. Dla każdej próby zostaw w centrum matową, nienasyconą kartę z jednolitym stałym oświetleniem. Zmieniaj jasność drugiego pola zajmującego dużą część kadru, żeby sprowokować reakcję AE bez zmiany oświetlenia karty. Ustaw skok tuż po starcie podglądu, tak by zmieścić się w pierwszych 32 odpowiedziach AEC. W osobnej serii zrób skoki przez okolice gain Q8 461 i 4096 oraz przez tylny próg AG 8×. Dobierz poziomy i potwierdź w logu, które progi osiągnięto.

```bash
# Powtórz blok z innym TAG i stroną CAM. Tryb wybierz w UI przed skokiem.
TAG=rear43-up
CAM=0
M="$D/telefon/$TAG"
P=persist.camera.talkman
mkdir -p "$M/captures"
keys=(wintoneidx wintoneidxdiag aecprobe ackdiag ispackdiag wingainstatsdiag framediag)
for key in "${keys[@]}"; do
  phone shell getprop "$P.$key" | tr -d '\r' > "$M/old-$key"
done
restore_tone_trial() {
  phone shell am force-stop org.lineageos.lumiacamera
  for key in "${keys[@]}"; do
    value=$(cat "$M/old-$key")
    phone shell "setprop $P.$key '$value'"
  done
}
logger_pid=
trap 'if [[ -n "$logger_pid" ]]; then kill "$logger_pid" 2>/dev/null || true; fi; restore_tone_trial' EXIT
phone shell am force-stop org.lineageos.lumiacamera
phone shell 'ls -1 /data/vendor/camera/aec-original-*.bin 2>/dev/null || true' | tr -d '\r' | LC_ALL=C sort > "$M/before"
phone shell dmesg > "$M/dmesg-before.txt"
phone shell "setprop $P.wintoneidx 1; setprop $P.wintoneidxdiag 1; setprop $P.aecprobe 6; setprop $P.ackdiag 1; setprop $P.ispackdiag 1; setprop $P.wingainstatsdiag 1; setprop $P.framediag $TAG"
old_pid=$(phone shell pidof mm-qcamera-daemon | tr -d '\r')
phone shell setprop ctl.restart qcamerasvr
for attempt in {1..20}; do
  pid=$(phone shell pidof mm-qcamera-daemon | tr -d '\r')
  [[ -n "$pid" && "$pid" != "$old_pid" ]] && break
  sleep .5
done
[[ -n "$pid" && "$pid" != "$old_pid" ]] || exit 1
adb -s <SERIAL> logcat -T 1 -v threadtime -b main -b system -b crash > "$M/logcat.txt" &
logger_pid=$!
phone shell log -t TalkmanToneTrial "BEGIN-$TAG"
phone shell am start -W --ei android.intent.extras.CAMERA_FACING "$CAM" \
  -n org.lineageos.lumiacamera/net.sourceforge.opencamera.MainActivity
# Wykonaj skok, zweryfikuj kadr oraz folder w UI i zapisz próbne ujęcie/klip.
read -r -p "Po zakończeniu sceny naciśnij Enter "
phone shell am force-stop org.lineageos.lumiacamera
phone shell log -t TalkmanToneTrial "END-$TAG"
sleep 1
kill "$logger_pid"
wait "$logger_pid" || true
logger_pid=
phone shell dmesg > "$M/dmesg-after.txt"
phone shell 'ls -1 /data/vendor/camera/aec-original-*.bin 2>/dev/null || true' | tr -d '\r' | LC_ALL=C sort > "$M/after"
LC_ALL=C comm -13 "$M/before" "$M/after" | while IFS= read -r path; do
  phone pull "$path" "$M/captures/"
done
rg 'TalkmanToneTrial|WIN_TONE_|ORIGINAL_AEC_(CAPTURE|APPLIED|ROUTE)|KERNEL_WRITE_SUCCESS|WIN_GAIN_STATS|ISP_(PROGRAM|FRAME_EVENT)|FRAME_(META|RAW)|indexSource=|Fatal signal|UNSUPPORTED ORIGINAL IMPORT' "$M/logcat.txt" > "$M/markers.txt"
rg -i 'camif|csid|vfe|iommu|overflow' "$M/dmesg-after.txt" > "$M/kernel-markers.txt" || true
"$PY" -B "$D/tools/replay.py" "$M"/captures/*.bin > "$M/replay.json"
restore_tone_trial
trap - EXIT
```

Każdy zrzut musi mieć `ORIGINAL_AEC_CAPTURE complete=1` i 129 040 B. `yFNV`, `indexNow`, `indexLag3` mają odpowiadać replayowi dla tych samych wejść i odtworzonego pierścienia. Po luce potwierdź faktyczną kolejność żądań z `statsUs`. Sprawdź przyrost błędów między zrzutami dmesg. v21 ma referencyjne błędy CAMIF `0xa28`, więc porównuj scenę i tryb z bazą. [Dmesg v21](../../camera-12l-20261129/smoke-v21/dmesg.txt:6603)

### 3. Kryterium rozstrzygnięcia i publikacji

1. Połącz `WIN_TONE_STATS_JOIN` z `WIN_TONE_SHADOW` po PID, profilu, sesji, `statsFrame` i `programUs`. Powiąż ACK po generacji, sekwencji, czasie i FNV. Przy tylnym gainstats zestaw `statsDG` z `WIN_GAIN_STATS` po tej samej sesji i klatce. Sprawdź kolejność `ackUs`, `submitUs`, `kernelMonoUs` i `statsUs`, a nie tylko zgodność numerów.
2. Przy DNG przypisz `FRAME_RAW` do `FRAME_META` po numerze żądania oraz timestampach bufora. Oblicz medianę czarno-skorygowanej karty na RAW i zestaw ją z czasem oraz gainem w stabilnych odcinkach. Z szeregów BG/BHIST wokół skoku wyznacz pierwszą trwałą zmianę dla każdego tapu. Sprawdź oba kierunki oraz wideo i foto. Potwierdzeniem opóźnienia jest powtarzalny skok powiązany z konkretnym programem, gdy ET, AG i DG są rozróżnialne, a karta pozostaje nienasycona. Zgodność samej kolejki lub równoczesne, nierozdzielone zmiany parametrów dają wynik nierozstrzygnięty. Brak `FRAME_RAW` w trybie oznacz jako brak tej kontroli. [Wcześniejsza mapa RAW i metadanych](../../camera-parity-20261113/full-plan/isp-prestats-20261116/frame-map/verification.json)
3. Dla przyszłego eksportu dopasuj `WIN_TONE_SOF` do logu DMI po profilu, sesji, epoce i `aecSof`. Przypisz `source_frame` z BG, z którego wynik faktycznie wyliczono. `delayFrame` identyfikuje historyczny wiersz i może być inny niż `source_frame`. Zmierz `sofObserveUs − statsUs` i odrzuć wyniki starsze niż 250 ms zgodnie z re8. Po zmianie sesji, trybu, blokady lub powrocie z lampy sprawdź, czy stare SOF nie dostają poprzedniej próbki. Oczekiwany marker po wdrożeniu zweryfikowanego producenta to `indexSource=windows windowsSourceFrame=<statsFrame>`; przy braku aktualnej próbki wraca `indexSource=clark`.
4. Android rozstrzyga powiązanie programu z BG w portowanej ścieżce. Rozstrzygnięcie parytetu Windows wymaga lokalnej referencji W10M dla tych samych scen i trybów. Przechwyć deskryptor `qc+0x89AC` z BG przed `0x63C9E8`, 256 Y po konwersji, zegar/długość linii/FLL i rzeczywisty gain, zakres `qc+0x2A8` i wiersze z `*[qc+0x2A4]` po `0x649410`, wiersz `+0x7A4` przed `0x64054C`, znaczniki z `+0x8998` przy odczycie i przy zapisie `0x6447F4`, F32 z `+0x80E0` i publikowany I32 oraz gain/count/settled z wyjścia CAEC. Porównaj osobno dla obu modułów i trybów. Jeśli widać różne indeksy dla tej samej pary ekspozycji, rekonstrukcja wymaga dodatkowego stanu WinCore. Jeśli tap i oś są zgodne, a opóźnienie wiąże konkretne bufory, można użyć zweryfikowanego wiersza i historii w eksporcie re8. Same dane z adb nie mogą udowodnić tuningu trybu Windows.
