# W4 — AF nie działa przy zoomie (tap-AF i CAF odrzucane: `reason=viewport`), zdjęcie z zoomem nieostre

Wykonawca: Sonnet w agy (claude-sonnet-5-5-high; Neon ma 0% limitu do 23:04 i 10% tygodnia), podpis „Sonnet-agy (W4)”.
Równolegle trwają W2 (worker/ZSL, pliki `windows_arc/*`, `HAL3/talkman_arc_hal.cpp`) i W3 (TNR) — **nie dotykaj ich plików**;
W4 ogranicza się do `android-19/device/msft/talkman/camera/windows_af/**` (i ewentualnie `QCamera2/HAL3/TalkmanWindowsSizes.h` /
ROI-map tylko po zablokowaniu w `rear-fix/LOCKS.md` i sprawdzeniu, że W2/W3 ich nie trzymają).
Katalog roboczy: $WORK. Zasady: `../../COMMON.md`, build tylko pod
`flock $WORK/.android-build.lock`, bez adb/telefonu (testuje Opus), bez commitów, nie cofać F1–F11/N1–N6b/W1.
Graf: z $PROJECT `graphify def/callers` przed grep. Emulacja Windows: patrz pamięć „windows-emulation-tools” (Unicorn / QEMU SDK).

## Objaw (właściciel) i dowód z telefonu 19.12 22:10–22:12 (`camera-re16-20261211/phone/AFZOOM-20261219.logcat.txt`, zdjęcia `AFZOOM-IMG_*.jpg`)
- Przy zoomie AF „próbuje”, ale zostawia rozmazany obraz; fragment z zoomem jest mniej ostry niż ten sam fragment bez zoomu z tej samej odległości.
- 1×: `ORIGINAL_AF_BEGIN mode=single … touch=1` działa.
- Po zoomie (2,1×, ARC `window=[1488,984][3856,2760]`): `ORIGINAL_AF_CROP enabled=0 video=1 crop=1092/819/2808/2106 pp=6/4/1427/1070 out=1440/1080`,
  potem każdy tap: `ORIGINAL_AF_BEGIN_REFUSED mode=single reason=viewport … full=0 cropped=0 roiOk=1 roiActive=1 roi=1993/1908/508/622 sensor=4992x3744`
  i `NATIVE_AF_REQUEST … crop=1092/819/2808/2106 pp=116/84/1206/910 out=1440/1080`; CAF też `BEGIN_REFUSED … reason=viewport`.
  Soczewka zostaje w pozycji z 1× → nieostro. Dodatkowo `NATIVE_AF_BF_RETRY … expected=1x1` i `aec_set_parameters: invalid crop info, can not handle zoom`.
- Propy: `afregions=1`, `afvideocaf=1`, `windowsaf=1`, `windowscaf=1`, `re16.videocropaf=1`, `re16.nativemodes=1`.
- Przyczyna w kodzie: `windows_af/af_live_bridge.c:487` — `cropped` wymaga `pp_origin_zero` i `pp == output`; przy zoomie Clark dokłada przycięcie PP
  (niezerowy początek), więc `cropped=0` → `af_view_supported()` (l.127) fałsz → odmowa (l.354, 656). `video_crop` (l.492) obejmuje tylko CAF bez dotyku.

## Do zrobienia
1. Ustal, jak Windows robi AF przy zoomie cyfrowym (okno AF w układzie sensora po złożeniu crop VFE + crop PP / `SCALER_CROP_REGION`;
   `qccamisp`/`LumiaDeviceMFT`/`qccamcore` — okno dotyku 20%×35% widoku, okno CAF 55%×55%). Złóż viewport efektywny = crop VFE ∘ crop PP
   w układzie sensora i pozwól AF (single, tap, CAF) mierzyć w tym oknie. ROI dotyku mapuj przez ten sam złożony crop.
2. Sprawdź siatkę statystyk BF/BG przy przyciętym widoku (`BF_RETRY expected=1x1`) i `AEC invalid crop info` — napraw, jeśli to część
   problemu (jeśli AEC to blob Qualcomma — opisz, nie patchuj binariów).
3. Za nowym propem `persist.vendor.camera.talkman.re16.afzoom` (dom. 0) — przy 0 bez zmian. Oznacz heurystyki „NIE 1:1 z Windows” + LUKI.md.
4. Testy hosta: replay sekwencji z logu (crop/pp/out z powyższych linii) → viewport i ROI w sensorze poprawne, `af_view_supported` prawda,
   brak odmowy; 1× bez zmian; regresje istniejących testów AF (F-etapy AF, `windows_af` tests).
5. Build `libtalkman_windows_af.so` (i co jeszcze konieczne), `W4/modules.sha256`, `W4/run-checks.sh`, mini-paczka `W4/deploy/` jak W1
   (tylko zmienione pliki, bez boot/APK, kopia z telefonu, SHA, restart usług, `rollback.sh`, test na sucho, `LUMIA=<PHONE-IP>:5555`).
6. `W4/PROCEDURA-TESTU.md`: tap-AF przy 1×, 2×, 4× na tekście z tej samej odległości; oczekiwane logi; kryterium (ostrość fragmentu przy zoomie
   ≥ tego samego fragmentu z 1× powiększonego).
Wyjście: `W4/RAPORT.md` po polsku, wiersz W4 w `KOLEJKA-1do1.md`, blokady zwolnione, na końcu **„STAN ETAPU W4: zakończony offline”**.
