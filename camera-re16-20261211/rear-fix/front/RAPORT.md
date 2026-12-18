# Przedni aparat (Ducati 0x2140, ARC) - F1/F2/F3, raport z pracy offline (12.12.2026)

Nie zmieniono żadnego pliku w drzewie `android-19` (katalog `orig/` pusty - nic nie wymagało kopii). Brak telefonu, brak builda jądra,
brak builda userspace (żaden moduł nie zmieniony), bez commitów.

## F3 - `camif error status: 0xa28`  (pewność: mechanizm wysoka, strona dummy średnio-wysoka)
Przyczyna: sensor dokleja do każdej linii CSI 8 pikseli dummy (SMIA: `0x0042=0x5a28` widoczne 2592, `0x0044=0x2008` dummy 8, `0x0046=0x1003`
3 linie embedded). CAMIF ma `pixels_per_line=2592` (`0x300=07980a20`), a w `CAMIF_STATUS 0x31C` liczy 2600 = 0xa28 (dolne 16 bit = piksele w linii;
górne = linie, tył miał `0xbbe0000` = 3006). Tryb binned: 1296+8=1304. Błąd jest na każdej klatce - jądro drukuje tylko pierwszy i co setny
(`msm_isp_process_error_info`; odstęp logów = 100 klatek dokładnie). Obraz jest poprawny (okno 0..2591 leży przed dummy); skutek to wyłącznie
pętla błędu w IRQ co klatkę.
Fix (łatka jądra, NIE budowana): `03-camif-front-line-pad.patch` - parametr modułu `camif_front_line_pad` (domyślnie 0). Dla szerokości
2592/1296 (okno od 0, last_pixel+1==ppl) dodaje N px do `0x300`; okno 0x304/0x308 bez zmian. `patch --dry-run` na `kernel/mmo/msm8994`: OK.
Dlaczego nie userspace (mode.width=2600 + crops right=8 jak tył): crops czyta zamknięty kod Clarka i HAL3 (Codex), zmiana mode.width zmienia rozmiar RAW
dla ARC (musi być 2592x1944) - bez telefonu zbyt ryzykowne.
Test na telefonie (po zbudowaniu jądra z łatką): `echo 8 > /sys/module/<moduł z msm_isp44>/parameters/camif_front_line_pad` (lub parametr kernel cmdline),
uruchom aparat przedni. Oczekiwane: w `dmesg` brak `msm_vfe44_process_error_status: camif error status: 0xa28`; dump `0x2f4+0x30` pokazuje `0x300=07980a28`;
obraz bez zmian. Gdyby pojawił się inny kod błędu lub przesunięcie obrazu - ustawić 0 (powrót do stanu obecnego). Ryzyko: jeśli dummy są PRZED
pikselami widocznymi, okno trzeba przesunąć (first/last +8) - wtedy obraz byłby przesunięty o 8 px; dlatego prop domyślnie 0.

## F2 - niedoświetlenie (pewność: średnia; to głównie scena + limity zgodne z Windows, nie błąd)
Dowody: G2 `ORIGINAL_AEC_SOLVER` timeUs=66000 AG=2048 DG=512 maxUs=110963; to dokładnie limity DCC Windows dla viewfindera (66 ms, AG<=8x,
sensor DG 512; stopka ISO fabrycznego 1760). Biblioteka ducati tnie DG do 511 (0x200 daje czarny RAW). Surowy sygnał ARC: G2
`ARC_RAW_SIGNAL mean=76 per_exposure=1.44` vs H1 `mean=123.7 per_exposure=2.93` - scena w G2 była ok. 2x ciemniejsza przy tym samym AG; tył przy ISO160
1/30 s jest po prostu przy innej scenie/czułości. Realna luka względem Windows: zdjęcie przednie w Windows ma do 133 ms (200 ms z FE9B), a
nasz still dziedziczy 66 ms z podglądu - osobny tryb AEC dla stilla wymaga zmian w windows_aec/HAL3 (poza zakresem; nie tykano).
Fix: brak (nie jest to błąd limitów). Test: ta sama scena G2 przy jaśniejszym świetle - powinno dać H1-podobne wartości; log
`ORIGINAL_AEC_SOLVER` pokaże timeUs<66000 i AG/DG poniżej limitów.

## F1 - zły balans bieli w G2 (czerwony ~0: ściana 18/89/88 vs H1 82/99/85)  (pewność przyczyny: NISKA - offline nierozstrzygalne)
Ustalone: oba zdjęcia to ten sam tor ARC (Analyzer pipe, własny AWB/CCM z RAW, `arcawb=0`); podgląd AWB nie trafia do stilla. Wejścia ARC: G2 ISO800
AG=2048 DG=511 (cap), H1 ISO664 AG=2048 DG=424; sygnał RAW powyżej pedestału 76 vs 124 (10 bit) - czyli pedestał (64) nie dusi całego sygnału.
Miniatury: drewno pudełka ma podobny kolor w obu, różni się tylko ściana (G2 nasycony turkus vs H1 blady błękit) - to wygląda na silne
wzmocnienie chromy/saturacji w ciemniejszej scenie z czerwonym kanałem ściętym do zera, nie na globalny błąd bieli.
Sprawdzone i odrzucone jako przyczyna: błędy ABI preview AWB (F-number w exposure[0], controls[0]=1, controls[1]) są prawdziwe w kodzie
(`original_awb_engine.h:64-70`, `windows_awb_bridge.c:231`), ale istnieje już prop `persist.vendor.camera.talkman.re16.awb=1` (controls 0/1) i test Q1 na tylnym aparacie
dał zmiany ±1 - nie tłumaczy to 64 jednostek w kanale R na stillu ARC. Nie zmieniano domyślnych wartości.
Nierozstrzygnięte offline: czy czerwony jest ścięty już w RAW (offset czerni/DG=511 w kanale R), czy w ARC (AWB/CCM/saturacja).
Dodano narzędzie diagnostyczne `arc_packet_stats.py` (przetestowane na syntetycznym pakiecie): średnia nad pedestałem i % próbek
<= pedestał dla 4 faz Bayera z `/data/vendor/camera/arc-dump-front.packet`.
Test na telefonie (jedno zdjęcie, ta sama ciemna scena co G2): `setprop persist.camera.talkman.arcdump 1`, `setprop persist.camera.talkman.wincolourdiag 1`,
zrób zdjęcie, `adb pull /data/vendor/camera/arc-dump-front.packet`, `python3 arc_packet_stats.py arc-dump-front.packet`.
Interpretacja: faza R średnia ~0 i wysoki % <= pedestał -> problem na wejściu (offset czerni / DG cap w sensorze -> poprawka w sensors/ducati: niższy DG,
wyższy AG nie jest możliwy bo AG<=8x - wtedy dłuższy czas). Wszystkie fazy sensowne -> błąd w ARC/CCM (logi `WIN_FRONT_COLOUR_CCM`/`WIN_FRONT_COLOUR_WINDOWS`:
awbHash, CCT, AG/DG; porównać CCT G2 vs H1). Dodatkowo test A/B preview: `setprop persist.vendor.camera.talkman.re16.awb 1`.

## Pliki
- `$WORK/camera-re16-20261211/rear-fix/front/03-camif-front-line-pad.patch` (łatka jądra, dry-run OK, niebudowana)
- `$WORK/camera-re16-20261211/rear-fix/front/arc_packet_stats.py` (diagnostyka offline)
- Drzewo `android-19`: bez zmian; `graphify update .` i build modułów nie były potrzebne.
## Ryzyka
Łatka F3 niezweryfikowana na sprzęcie (kolejność dummy); F1 bez przyczyny źródłowej; F2 bez zmiany - realna luka (still 133 ms) wymaga osobnej pracy w AEC/HAL3.
