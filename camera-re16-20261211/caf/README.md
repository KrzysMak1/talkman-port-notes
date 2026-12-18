# Pętla CAF (Lumia 950, Windows AF na Androidzie) — poprawka

Łatka: `patches/01-caf-loop.patch` (`diff -ruN orig src`, dotyka tylko `src/`).
Zmienione pliki: `af_live_bridge.c`, `original_af_worker.c`, `original_af_rgb.h`, `af_protocol.h`.
`patches/00-codex-partial.patch` to niedokończona wersja poprzedniego wykonawcy (zachowana tylko historycznie).

## Objaw
Log `logs/C1-caf.logcat.txt` (scena statyczna, 30 s): `state=1 → 2 → 6 → NATIVE_CAF_RETRIGGER`
w pętli co ~6 klatek, 186 retriggerów na 187 ruchów (`ORIGINAL_LENS_ACK`), soczewka dryfuje 886..922.

## Przyczyna — dwa niezależne błędy

### Błąd 1: klatki z czasu ruchu soczewki są wyrzucane (mostek)
* `NATIVE_CAF_RETRIGGER` to tylko log (`orig/af_live_bridge.c:253`); decyzję podejmuje silnik NIPS
  (kod Windows) na podstawie wejść z mostka.
* `move()` ustawia `s->settling` i uzbraja bramkę klatek (`orig/af_live_bridge.c:244-245`).
  `motor_ready` (`orig/af_live_bridge.c:481-482`) jest fałszem w czasie settling lub dopóki
  `af_lens_frame_accept()` odrzuca pierwsze klatki po ACK (`persist.camera.talkman.afframe=1` jest włączone).
* Klatka z `!motor_ready` trafia w gałąź `orig/af_live_bridge.c:484` (`if(!window_ready||!motor_ready||!new_frame)`)
  i jest **wyrzucana** (tylko `publish(…,3)`), silnik jej nigdy nie widzi. Windows przekazuje
  takie klatki z `busy=1` (`CStatistics+0x2e0`, `original_af_worker.c:211`), więc historia RGB
  (`0x004f26f0`, pierścień średniego przesunięcia) i FV (`0x004e41ec`) rejestrują ruch własnej
  soczewki spójnie z jej fazą ruchu. Bez tego silnik widzi ruch soczewki jako skok sceny.
* Dodatkowo pole motion było nadpisywane: `orig/original_af_worker.c:209-210` zapisuje do `CSettings+0x110`,
  a `0x48d610` natychmiast nadpisuje to z `CSettings+0x358` (spec `v2/specs/af-posture-esp-and-tapaf.md:24`).

### Błąd 2: wejście RGB do NIPS to bufor samych zer
* `orig/original_af_rgb.h:18` (i `orig/original_af_worker.c:33`) czyta płaszczyzny z `statistics+0x12c`.
* Dowód z logu: `ORIGINAL_AF_RGB … grid=64x48 normalizedFnv=02b7edc5` — identyczny skrót w każdej klatce
  (`logs/C1-caf.logcat.txt:1566…1811`; wszystkie 8 zalogowanych wpisów). FNV-1a (32 bit) bufora samych zer
  o rozmiarze `64*48*3 = 9216` bajtów daje **dokładnie `02b7edc5`** (policzone: `python3`, `h=(h^0)*16777619`).
  To samo potwierdzają starsze zrzuty z telefonu
  (`camera-parity-20261113/full-plan/af-rgb/live/afrgb-realRGB15A-*.bin`: 3 płaszczyzny × 3072 B, wszystkie zerowe).
* Który bufor jest wypełniony? Dekompilacja `decomp/qccamcore8992.sys/00493368_nips_bg_norm1.c:82-89`:
  `0x493368` (CopyAndConvertSumNumGrid) zapisuje znormalizowane R/G/B do `statistics+0x110/0x114/0x118`.
  `0x4943e8` (GetAFInputData, `…/004943e8_nips_stats_dg_apply.c:59-61`) przekazuje do wejścia AF
  inne wskaźniki: `+0x12c/+0x130/+0x134` (→ `input+0x50..0x58`). Ten drugi zestaw w tym porcie nikt nie wypełnia
  (u Windows wypełnia go dalszy etap AWB/CCM, którego tu nie uruchamiamy).
* Emulacja oryginału (Unicorn, `tests/pe_unicorn.py`, skrypt jednorazowy, ponownie uruchomiony): po `0x493368`
  płaszczyzny `+0x110` są niezerowe (`[20,21,22,23] [95,…] [50,…]`), płaszczyzny `+0x12c` pozostają zerowe,
  FNV zerowych = `02b7edc5`, FNV płaszczyzn `+0x110` ≠ `02b7edc5`. Wniosek: twierdzenie „0x110 zamiast 0x12c”
  **potwierdzone**. Skutek: historia ruchu RGB w CAF jest stale zerowa, więc silnik nie ma prawdziwej informacji o scenie.

> Uwaga: związek przyczynowy „błąd 1/2 → retrigger” wynika z RE i jest spójny z logiem, ale ostateczne
> potwierdzenie da dopiero test na telefonie (patrz „Oczekiwane logi”).

## Co zmieniono

| Zmiana | Plik | Domyślnie |
|---|---|---|
| Prop `persist.camera.talkman.cafbusy=1`: w CAF klatki w czasie ruchu soczewki są przekazywane do silnika z `busy=1` zamiast być wyrzucane; wynik stanu z takiej klatki nie jest publikowany (zostaje `publish(…,3)`), ruch soczewki z klatki busy nie jest wykonywany (logowane), terminal 4/5 z klatki busy jest odroczony do klatki settled; busy nie odnawia watchdogu (`>90` kolejnych busy → `restore("CAF-motor-not-ready")`); PDAF nie jest doklejany do klatki busy (`af_live_bridge.c:183`). | `af_live_bridge.c` | **wyłączone** |
| Prop `persist.camera.talkman.cafrgb=1`: w CAF wejście RGB silnika pochodzi z płaszczyzn `+0x110` (wypełnianych przez `0x493368`) zamiast pustych `+0x12c`: skrót `normalizedFnv` i zrzut `afrgbcap` liczone z `+0x110`, a po `GetAFInputData` wskaźniki `input+0x50` są podmienione na `+0x110` (jednostkowe wzmocnienia kolorów, bez AWB/CCM). Nowy bit protokołu `TALKMAN_AF_CAF_RGB=128` (tylko CAF, `command==2`, `mode==1`, wymaga ładunku RGB). | `af_live_bridge.c`, `af_protocol.h`, `original_af_rgb.h`, `original_af_worker.c` | **wyłączone** |
| Motion w CAF (`mode==1`) trafia do pól źródłowych `CSettings+0x358/0x368` (flaga + xyz), a nie do pól pochodnych nadpisywanych przez `0x48d610`; `af_posture_write_settings` pomijane w CAF (robi to teraz ta sama pętla, wynik identyczny dla live accel). Dla `mode!=1` (AF single) kod bez zmian. | `original_af_worker.c:245` | zawsze (tylko CAF) |
| Log diagnostyczny `ORIGINAL_CAF_RETRIGGER` (przyczyna: `motion`/`fv`/`motion+fv`/`unknown`, `busy`, `rgbMotion`, `rgbLimit`, `fvSimilarity`, `lux`): wykonywany w workerze przy przejściu stan 6 → 1/2; tylko przy `persist.camera.talkman.afdiag=1`, wszystkie wskaźniki sprawdzane na NULL i zakres pierścienia (zły układ = brak logu, nie crash). | `original_af_worker.c:178` | tylko `afdiag=1` |
| `ORIGINAL_CAF_BUSY` (z `afdiag=1`) loguje także `action/target` żądane przez silnik w klatce busy. | `af_live_bridge.c:556` | tylko `afdiag=1` |

Rozdzielenie propów: oba są opt-in (`af_opt_in`: wartość dokładnie `"1"`) i niezależne, więc można testować na telefonie
`cafbusy` osobno, `cafrgb` osobno i razem (`adb shell setprop persist.camera.talkman.cafbusy 1`, potem restart aparatu).
Ustawiane są w `begin()` wyłącznie dla CAF (`caf&&…`), więc **AF single (mode=single) przy domyślnych propach i przy
`cafbusy=1/cafrgb=1` działa bez zmian** (`q.busy` pozostaje 0, brak flagi 128, ścieżka `+0x12c`, `mode!=1` w kodzie motion).
Przy `cafbusy=0` ścieżka mostka jest bitowo ta sama (w `:509` `motor_ready` jest wtedy zawsze prawdą).

## Oczekiwane logi na telefonie
Ustawienia: `afdiag=1 afframe=1 afvideocaf` bez zmian; `cafbusy=1`, a w drugim przebiegu dodatkowo `cafrgb=1`.

* `cafbusy=1`: pojawiają się `ORIGINAL_CAF_BUSY frame=… busy=1 state=…` (kilka na każdy ruch soczewki, ~2/ruch przy
  `settling_ms=0` i bramce klatek); `ORIGINAL_CAF_RETRIGGER … busy=0` zamiast bezgłośnych retriggerów;
  **wyraźnie mniej `NATIVE_CAF_RETRIGGER`** (cel: dużo mniej niż 186/30 s na statycznej scenie).
* `cafrgb=1`: `ORIGINAL_AF_RGB … normalizedFnv=` **różne od `02b7edc5`** i zmieniające się z klatką; `rgbMotion` w
  `ORIGINAL_CAF_RETRIGGER` niezerowe (przy `cafrgb=0` ~0).
* Sukces: przy zmianie sceny (np. przesłonięcie obiektywu / zmiana odległości) CAF robi **prawdziwy przebieg
  szukania**: seria kroków `state=2` w jednym kierunku (nie ±18 wokół jednego DAC), zakres DAC wychodzący poza 886..922
  (w tap AF scena zbiegała do 1081–1152), potem `state=4` (focused) i długi `state=6` bez retriggera.
* Regresja: `ORIGINAL_AF_STATE mode=single` bez zmian (zbieżność w ~1,5 s do 1081–1152).

## Ryzyka
* `cafrgb`: płaszczyzny `+0x110` to wyniki pośrednie `0x493368` bez AWB/CCM. Windows podaje tu dane z dalszego etapu
  (`+0x12c`), więc wartości mogą różnić się skalą; silnik CAF liczy ruch/stabilność z jasności
  (`0.299 R + 0.578 G + 0.114 B`, `0x4f26f0`) — wpływ na progi `rgbLimit` do sprawdzenia w logu. Układ pamięci
  `+0x110` jako płaszczyzn 8-bit zweryfikowany tylko emulacją, nie na telefonie.
* `cafbusy`: silnik dostaje klatki busy, ale mostek nie wykonuje ruchu, który silnik zażąda w takiej klatce
  (`action/target` logowane jako `dropped`). Jeśli silnik zażąda ruchu na busy, ruch przepada do następnej klatki settled;
  brak testu na urządzeniu. Terminal 4/5 z klatki busy jest odraczany (`pending_terminal`), a przy braku blokady
  (`caf_locked=0`) ustawiany jako `caf_terminal` po pierwszej klatce settled — ścieżka rzadko ćwiczona.
* Ruch soczewki jest nadal rejestrowany przez silnik jako zmiana sceny w RGB; `busy=1` sygnalizuje tylko, że klatka
  pochodzi z czasu ruchu. Czy to wystarczy do zatrzymania pętli, rozstrzygnie test (hipoteza RE, nie dowód).
* `ORIGINAL_CAF_RETRIGGER`: offsety (`adapter+4 → +4/+8`, `caf+0x18/0x1c/0x60/0x68`, `rgb+0x18`, pierścień `+0xc/+0x10`)
  wzięte z dekompilacji `0x4e41ec`/`0x4f26f0`, ale nie z wykonania na urządzeniu; warunek stanu (`sm+0x30==10`, `sm+0x34==0x13`)
  jest heurystyką, przy niezgodności powód = `unknown`.
* Zmiana motion w CAF dotyczy też `flags&16` (`motion[1]`, `CSettings+0x368`); mostek tego dziś nie ustawia.
* Wymagane parowanie helper + worker (zmiana wire: nowy bit flagi 128, protokół bez zmiany wersji).
* Nie budowano Androida; zweryfikowano tylko składnię hostowym `cc -m32` i emulacją `0x493368`/`0x4943e8`.
