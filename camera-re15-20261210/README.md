# RE15 — PDAF w natywnym wizjerze DCC 12 (10.12.2026)

## Diagnoza (z logów v27, `camera-re14-20261210/phone/C27-pdaf-transport.*`)

Bufor fazy NIE był pusty. `PDAF2_DIVERT … mapped=1`, a zrzut `PDAF2_RDI` klatek 3/4 ma 2496 bajtów danych
(jedna linia o szerokości wyjścia DCC 12). `used=0` w logu to tylko skutek odrzucenia przez walidator
(`bytesused=0` jest normalne także w działającym v25, gdzie `used=965 usable=1`).

Dwie przyczyny:

1. **Format: RAW8 zamiast RAW10.** Przy `0112=0a08` (DPCM 10→8) sensor wysyła linię PD (CID1/DT 0x36)
   też 8-bitowo: nagłówek `00 15 55 55`, komórki po 4 bajty (`00 80 15 55`). W RAW10 (v25) jest
   `00 15 55 55 55` + grupy 5-bajtowe. Brakuje tylko bajtu LSB (zawsze 0x55), którego dekoder i tak nie
   używa — bajty 0..3 są identyczne. Walidator `af_pd_rdi_groups_valid` wymagał 5-bajtowych grup → `usable=0`.
2. **Wszystkie 192 komórki nieważne** (kod fazy 0x200 = −512, ufność 0) w obu zrzuconych klatkach.
   ROI PD z modelu RE14 dla DCC 12: `3150..3156 = (0, 0, 156, 156)`. Tablice Clark (Qualcomm/Moto) mają
   zawsze krok wielokrotnością 8 (320; 280 w trybach skalowanych 0,875) i początek wielokrotnością 4
   (112/88/224; 92/192), a współrzędne są w układzie wyjścia trybu (tryb 3: x0=92 centruje 16×280 w 4664).
   Hipoteza: krok 156 (nie /8) i/lub początek 0 unieważniają okna. **Niepotwierdzone** — wymaga testu.

Rejestry bloku Windows DCC 12 (`0AEACA05.dcc` @0x135d) porównane z DCC 3/5/2/11: wszystkie poza
`3006/31e0/6914/0114/0220` (identyczne we wszystkich trybach) są już łączone przez `native_dcc_register`.

## Poprawka — `patches/04-pdaf-raw8-roi-align.patch`

- `af_pdaf.h`: `af_pd_rdi_compact_stride()` rozpoznaje grupy 5 B (RAW10) i 4 B (RAW8), oba dają ten sam
  4-bajtowy format kompaktowy; `af_pd_rdi_compact()` korzysta z niej. `af_pd_compact_census()` liczy
  komórki z fazą i z ufnością ≥230 (diagnostyka).
- `af_pdaf.h`: krok siatki PD wyrównany do 8, początek do 4. Nowe ROI (wyjście trybu):
  DCC 2 `112,16,320,248` · DCC 3 `0,0,312,312` · DCC 11 `56,32,160,120` · DCC 12 `32,24,152,152`.
  Ta sama funkcja zasila zapis rejestrów w sensorze i mapowanie komórek w AF — spójne.
- `af_measure_event.h`: `PDAF_DIVERT … stride=4|5 phased=N confident=M`.

Tryb legacy (Clark, RAW10) bez zmian: RAW10 sprawdzany pierwszy, 5 prawdziwych zrzutów RDI z v22 przechodzi.

## Weryfikacja offline

`tests/offline.sh` — PASS: polityka/geometria (nowe asercje wyrównania), dane z telefonu C27 klatka 3
(stride=4, phased=0 — zgodne z obserwacją), RAW8≡RAW10 po kompaktowaniu, odrzucanie uciętych/zepsutych linii,
emulacja ARM32 programu sensora na ELF Clark z nowymi wartościami `3150..3156`, 5 starych zrzutów RDI,
składnia ARM32, łańcuch łatek 01+02+03+04.

Zbudowane (`m libtalkman_windows_af libmmcamera_mot_imx230_longexp talkman-stock-afd`):
`out/target/product/talkman/vendor/lib/{libtalkman_windows_af,libmmcamera_mot_imx230_longexp}.so`.

## Test na telefonie (do zrobienia, po zgodzie właściciela)

Setprop `nativepdaf=1 pdaf=1 pdafrdi=1 pdafmotor=0 pdafdiag=1`, restart usług aparatu, wizjer >15 s.
Oczekiwane: `PDAF_DIVERT … usable=1 stride=4 phased>0`. Jeśli `phased=0` nadal — ROI to nie przyczyna;
następny krok: ROI w układzie przed binningiem (×2) albo pełne Windows 112/88/320 względem matrycy.
Potem `pdafmotor=1`: cel daleko → mniejsze DAC.

## Przegląd (agent reviewer, Sonnet)

Brak błędów krytycznych; detekcja kroku bezpieczna (brak odczytu poza buforem). Uwagi: zmiana ROI obejmuje też
DCC 2 i 11 (DCC 3 bez zmian) — natywny PDAF nie był na nich jeszcze testowany na telefonie, więc nic działającego
nie psuje, ale A/B na DCC 2 przy teście zdjęcia. Obie biblioteki (sensor i AF) wgrywać RAZEM — inaczej rejestry
ROI i mapowanie komórek rozjadą się. Test samodzielny bez `C27_FRAME3_HEX` — dodano asercję.

## Test 1 na telefonie (R15-dcc12, 16:21, biblioteki wgrane push na v27)

Kopie oryginałów v27: `phone/backup-v27/`. Skrypt: `phone/run-test.sh NAZWA [s]`.
- **Poprawka formatu potwierdzona:** `PDAF_DIVERT … used=772 usable=1 rdi=1 stride=4` od klatki 3, obraz DCC 12
  bez błędów CAMIF/IOMMU.
- `phased=0..1 confident=0` — ale scena CIEMNA: wizjer czarny, AE na maksimum (66,7 ms, wzmocnienie 32×).
  Faza w ciemności jest nieważna z natury → test ROI nierozstrzygnięty. Powtórzyć przy oświetlonej, teksturowanej scenie.

## Test 2 — oświetlona scena (pokój przez drzwi, ~1–3 m), 16:30–16:40

Uwaga do procedury: przed restartem usuwać też `talkman-native-preview.pending` (inaczej native_guard
fałszywie wpisuje `.failed` i wizjer wraca do Res 0) — poprawione w `phone/run-test.sh`.

| Przebieg | Tryb | stride | pola z fazą (/192) | pewne ≥230 |
|---|---|---|---|---|
| R15-dcc12-light | DCC 12 (Res 8), motor=0 | 4 | 52–54 | 1 |
| R15-legacy-light | Res 0 RAW10 (pdafall=1), ta sama scena | 5 | 45–50 | 3–5 |

- **PDAF w DCC 12 działa** na poziomie zbliżonym do trybu klasycznego (pewnych pól mniej — binning).
  `PDAF_SHADOW layout=6` dociera do workera AF. Pole środkowe na tej scenie nieważne (`centerPhase=-512`).
- **Hipoteza ROI rozstrzygnięta tylko częściowo:** z wyrównanym ROI faza jest ważna; czy stary krok 156
  też by działał — nie sprawdzono (test 1 był w ciemności).
- **pdafmotor=1 w DCC 12** (R15-dcc12-motor, powtórka R15-dcc12-motor-repeat — wynik powtarzalny):
  faza przesuwa obiektyw w stronę dali 901 → 811/783 → ~745–760 DAC, ale `minDefocus` zostaje +85…+140
  zamiast spaść do ~0, `confidenceCells` tylko 1–2; obraz na zrzucie wyraźnie nieostry. Defocus prawie nie
  zmienia się mimo ruchu o ~150 DAC → podejrzenie: przelicznik faza→defocus (nachylenia z NVM / kalibracja
  Clark) nie pasuje do trybu binned (inna skala fazy przy 2×2) albo do pozycji komórek w DCC 12.
- Próba porównania motor w Res 0 nieudana: przy `pdafall=1` własny tor fazy do silnika jest zablokowany
  (zgodnie z RE10), więc brak `PDAF_NIPS` — do porównania potrzebny inny wariant.

**Stan telefonu po teście:** nowe biblioteki zostają (przy wyłączonych propach zachowanie = v27);
`nativepdaf/pdaf/pdafrdi/pdafmotor=0`, `nativepreview=dpcm`, `pdafdiag=1` (jak przed testem). `/vendor` rw do restartu.

## Następny krok

Skala defocus w DCC 12: zrzucić pełne siatki (faza/ufność per pole) w 2–3 pozycjach obiektywu na stałej scenie
(ręczne DAC), wyznaczyć nachylenie faza/DAC dla binned i porównać z nachyleniami z NVM (`af_pd_windows_vectors_at`,
`af_pd_limit_vectors_at`). Scena testowa: płaski, teksturowany cel na środku kadru (gazeta) w 0,5 m i 3 m.

## Pomiar skali defocus (16:37–16:50)

Nowa diagnostyka w workerze (`original_af_worker.c`, prop `persist.camera.talkman.pdafgrid=1`): pełna siatka
772 B + DAC w każdej klatce, w 2 częściach (`__android_log_print` obcina wiersz do 1024 znaków — pierwsza
wersja dawała obcięte, „stałe” pola-artefakty). Narzędzia: `tests/grids_from_log.py`, `tests/pd_slope.c`.
Worker `talkman-stock-afd` wgrany (backup v27 w `phone/backup-v27/`) — teraz wszystkie 3 binarki spójne.

- **R15-dcc12-grid-motor** (pdafmotor=1, obiektyw 718–784 i 901 DAC, 606 klatek): faza pól prawie nie zależy
  od DAC — ważone nachylenie d(defocus)/d(DAC) = **0,05** (powinno być 1,0); faza stale dodatnia +30…+130
  w całym kadrze → worker ciągle widzi „jedź w dal” → obiektyw ucieka ku ~620–750 i obraz jest nieostry.
- Przy CAF (887–936 DAC) nachylenie też ~0 (−0,04), ale zakres za mały, by coś przesądzić.
- **W żadnym trybie (także RAW10 / v25) nie zmierzono dotąd, czy faza reaguje na ruch obiektywu** — v25 C:
  faza nie docierała do workera. Dekodowanie pola fazy (`p1<<2|p2>>6`) pochodzi z RE Windows, niezweryfikowane
  na żywych danych. W trybie klasycznym z `pdafall=1` próbki fazy nie trafiają do workera (blokada RE10),
  więc siatek RAW10 do porównania brak.
- **Nowy błąd:** dotknięcie ekranu (tap AF, `NATIVE_AF_REQUEST mode=2`) w DCC 12 zatrzymuje Windows AF do
  końca sesji (R15-dcc12-sweep). W trybie klasycznym tap działa, ale przemiatanie i tak tylko 830–960 DAC.

Następny pomiar: obiektyw w miejscu (motor=0), zmiana ODLEGŁOŚCI sceny (blisko ~20 cm / ~1 m / daleko >4 m)
— faza musi wyraźnie zmienić wartość i znak. Jeśli nie zmieni — dekodowanie fazy albo konfiguracja PD w sensorze
jest błędna (wtedy RE formatu z Windows `0x1c22`/Sony od nowa).

## Test odległości sceny (16:44–16:47, R15-dcc12-distance, zrzuty `phone/dist/`)

Obiektyw ~890–930 DAC (motor=0). Właściciel: pokój 1–3 m → bliżej → monitory ~0,5 m. Mediana fazy pól z
ufnością ≥60, okna 5 s: pokój ~46–68, pod koniec (monitory blisko) ~100–108; p10 czasem ujemne, ale mediana
**zawsze dodatnia**. Oczekiwane: przy obiektywie ustawionym na ~0,5–1 m scena daleka i bliska dają przeciwne
znaki. Jest stały dodatni offset ~+50…+100 i słaba (raczej odwrócona) reakcja na odległość.

**Wniosek:** to nie jest kwestia skali. Dekodowanie pola fazy (`phase = p1<<2 | p2>>6`, ±512) albo jego
znaczenie przy binningu jest błędne (offset/znak/zakres bitów). Następna runda: RE formatu PD z Windows
(parser Clark `0x1c22..0x1c34`, Sony EACA `0x40ecc2`) i porównanie z surowymi bajtami z tego testu
(`R15-dcc12-distance.logcat.txt`, siatki w 2 częściach) — dopasować dekodowanie tak, by znak zmieniał się z odległością.

Stan telefonu: propy PDAF i `pdafgrid` = 0; 3 nowe binarki zostają (przy wyłączonych propach bez wpływu).

## Analiza statyczna formatu fazy (agent advanced-developer, `RE-pd-format.md`)

**Dekodowanie poprawne** (~95%): conf=p0, faza=sign10(p1<<2|p2>>6) w 1/16 px, −512 = nieważne; p2[5:0]=0x15,
p3=0x55, p4=0x55 to wypełnienie. Windows (`0x40EC80` repack, MFT `0x100325E4` dekoder) i stock Clark (`0x1C22`)
liczą tak samo, bez offsetu. W danych: faza o wysokiej ufności ~+80…+95 zarówno w DCC 12, jak i w RAW10 —
stały dodatni offset niewyjaśniony statycznie. Potrzebny test na żywo: statyczne przemiatanie 620–1000 DAC
(`pdafsweep`, mamy), płaski teksturowany cel, DCC 12 i RAW10 — szukać przejścia przez zero i nachylenia ~0,6–1.

Stan telefonu: wszystkie propy PDAF/pdafgrid/pdafsweep = 0.
