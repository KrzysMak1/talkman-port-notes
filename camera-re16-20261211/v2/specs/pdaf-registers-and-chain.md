# Specyfikacja v2 — PDAF IMX230: rejestry DCC, orientacja `0x0101` i łańcuch Windows

## 1. Podsumowanie i poziom dowodów
- **Twierdzenie v1 #2 („10 brakujących rejestrów PDAF”) — WYCOFANE (PROVEN):** Pełny diff `0AEACA05.dcc` blok `0x0000` (392 unikalne rejestry) vs `libmmcamera_mot_imx230.so` (`init[0..1]`, `mode_0`, `mode_2`; skrypt [diff_imx230_dcc_vs_clark.py](../scripts/diff_imx230_dcc_vs_clark.py)) dowodzi, że wszystkie 10 rejestrów wskazanych przez v1 (`0x7300=00`, `0x3198=0f`, `0x31a0..a3={04,03,02,01}`, `0x31a8=18`, `0x31e0=03`, `0x31e1=ff`, `0x31e4=02`) **już są zapisywane z identycznymi wartościami przez Clarka**.
- **Brak biasu/offsetu w oprogramowaniu Windows — PROVEN:** Emulacja `qccamrearsensor:0x40ec80` + `LumiaDeviceMFT:0x1003d874` ([test_v2_af_posture_pdaf.py](../tests/test_v2_af_posture_pdaf.py)) oraz pełny trace `0x10032804 -> 0x10032514 -> 0x1003d32c -> 0x1003d874 -> qccamcore:0x493188 -> 0x4f1dd4` dowodzą, że łańcuch Windows zeruje 48 offsetów afinicznych (`0x10032804`), nie stosuje żadnej mapy gain/SPC ani odejmowania stałego offsetu (`+80..+95`). Stały offset i słabe nachylenie `dW/dDAC` muszą wynikać ze stanu rejestrów sensora IMX230 / orientacji / geometrii ROI.

## 2. Rzeczywiste różnice rejestrów IMX230 (Windows vs Android)

### 2.1. `0x0101` (`IMAGE_ORIENTATION`) — **PROVEN (główna rozbieżność)**
- **Windows:** `qccamrearsensor_primarySMIApp8992.sys:0x00411064` (`0x41109a: movw r1, #0x101`) zapisuje **`0x0101 = 0x03`** (H-mirror + V-flip → układ Bayer **BGGR**), czytane z rejestru `RFC\Rotation\FlipMirror = 1` w `0x00408528` (`0x408528 -> 0x407554 -> 0x40c5b0 -> 0x411064`), potwierdzone sprzętowo (`SessionOrientationReadback = 3`).
- **Android (`android-19`):** Nigdy nie zapisuje `0x0101` — sensor działa w domyślnym **`0x00`** (brak odbicia, **RGGB**, potwierdzone przez `windows_arc/talkman_icaros_dng.c:80`).
- **Skutek (STRONG):**
  1. NIPS `qccamcore:0x004f1dd4` wyznacza `target_dac = current_dac - min_defocus`. Dla obiektu bliżej (`target > current`, bo makro = 1190, dal = 901) faza musi być **ujemna**. W realnych logach `R15-dcc12-distance` przy zbliżeniu faza rosła dodatnio (`+46..+68 -> +100..+108`) — **odwrócony znak**, zgodny z odbiciem poziomym (`0x0101` bit 0)!
  2. Brak `0x0101 = 0x03` obraca o 180° siatkę 16×12 względem fabrycznej mapy nachyleń 8×6 z NVM (typ 1, 48 BE U16) i może zamieniać pary L/R pikseli fazowych w silniku on-chip IMX230.

### 2.2. Niewpisywane rejestry z DCC blok `0x0000` (brak w Clark `init` ani `mode_0/2`) — **PROVEN**
| Rejestr(y) | Wartość Windows (`0AEACA05.dcc`) | Wartość Clark (`init` / `mode_0,2`) | Kontekst / rola na IMX230 |
|---|---|---|---|
| `0x3a27..0x3a2e` | `01, 01, 00, 01, 01, 01, 00, 00` | **BRAK** | Leżą dokładnie w środku bloku okna odczytu/binningu/PD `0x3a21..0x3a39` (`0x3a23..26` = pre-bin X × post-bin Y, `0x3a2f..36` = pełne okno crop = `0x0344..0x034b`, `0x3a38` = binning 0/1/2). |
| `0x3000`, `0x3001` | `0x64` (po `0x74`), `0x01` | `0x74`, `0x00` (w `mode_0/2`) | Różne wartości trybowe w przestrzeni kontrolnej `0x30xx`. |
| `0x3004`, `0x3050`, `0x30a2` | `0x00`, `0x00`, `0x00` | **BRAK** | Rejestry kontrolne Sony `0x30xx` (reset/timing/interfejs). |
| `0x6902`, `0x6914`, `0x6915` | `0x00`, `0x01`, `0x01` | **BRAK** | **`0x6914` przełącza się synchronicznie z `0x31e0`!** W trybach `0xff00..0xff10` (`0x31e0=0x03`) jest `0x6914=0x01`; w jedynym trybie `0xff11` (`0x31e0=0x3f`) jest `0x6914=0x00`. `winmodes_native.inc:100-108` nie kopiuje `0x6914`. |
| `0x507f`, `0x50b8..50bb`, `0x4f61/65/79/7d` | `01`; `02,01,03,00`; `70×4` | **BRAK** | Wewnętrzne rejestry strojenia sensora z bloku `0x0000`. |
| `0x0b00/02/05/06/0a` | `00, 00, 01, 01, 00` | **BRAK** | SMIA++ shading/DPC (`0x0b00=0` LSC off, `0x0b05=1`, `0x0b06=1` korekcja defektów). |

### 2.3. Nadmiarowe rejestry PD zapisywane TYLKO przez Clarka (brak w Windows DCC) — **PROVEN**
- `0x31a4 = 0x03`, `0x31a5 = 0xe8` (= 1000), `0x31a6 = 0x00`, `0x31a7 = 0x46` (= 70), `0x31ac = 0x00`, `0x31ad = 0x00`, `0x31ae = 0x00` — leżą w bloku silnika PDAF `0x31a0..0x31af`, obecne w `Clark init[1]`, całkowicie nieobecne w Windows `0AEACA05.dcc` i `qccamrearsensor`!
- Pełny skan `movw` w `qccamrearsensor_primarySMIApp8992.sys` (53 trafienia dla `0x0101`/`0x3xxx`/`0x7xxx`) potwierdza, że kod sterownika Windows poza `0x417028` (`0x31b0`, `0x3150..3158`, `0x31b4`) i parserem `0x3123` (`0x412186`) nie zapisuje żadnych innych rejestrów PDAF.
- `0x004192d4` (`rear_get_parsed_nvm`) nie wykonuje żadnych zapisów I2C; na tym egzemplarzu `nvm[1]=0x1a, nvm[2]=0x08` (bit `0x10` NVM-config-table = 0).

## 3. Współrzędne komórek PD i `controls & 2` w `windows_af/`
- **`AF_PD_LAYOUT_WIDE` (+504 px Y i limit 3008):** **NAPRAWIONE** w aktualnym drzewie (`windows_af/af_pdaf.h:349-350,367`), potwierdzone w [test_v2_af_posture_pdaf.py](../tests/test_v2_af_posture_pdaf.py).
- **`AF_PD_LAYOUT_FULL` (4992×3744 z `windowsgeometry=1`):** **NIESPÓJNOŚĆ (STRONG)** — `af_pdaf.h:364-369` nie dodaje originu cropu `(176, 136)` z `0x0344/0x0346` w trybie pełnoklatkowym `4992×3744` (`FULL` używa `x0=112, y0=88` bez `+176/+136`). Uwaga: dla surowego Clark Res 0 (`5344×4016`, bez cropu) offset wynosi `(0, 0)` — korekta `(+176, +136)` dotyczy wyłącznie trybu z cropem `4992×3744` (`0xff02`/`0xff08`).
- **`controls & 2` (`FullPress`):** **TW. v1 ODRZUCONE (PROVEN)** — `qccamcore:0x4526e6..0x45271a` (zweryfikowane w Unicorn `[1C]`) ustawia wzajemnie wykluczające się bajty: `[+0x20]=(stage==1)` HalfPress, `[+0x21]=(stage==2)` FullPress, `[+0x22]=(stage==5)` VideoCapture. W CAF bit 1 nie jest ustawiany; w aktualnym drzewie `af_caf_controls.h:11-14` utrzymuje spójne `controls = 0` lub `4` między `begin()` i `process()`.
- **Otwarte pytanie (HYPOTHESIS):** W trybie 2×2 binned DCC 12 Windows wpisuje `0x3a23/24 = 4992` (pre-bin X) i `0x3a25/26 = 1872` (post-bin Y), podczas gdy `af_pdaf.h:82-91` ustawia `0x3150/54` (`x0=56, dx=160`) w jednostkach post-bin X. Wymaga testu sprzętowego z `pdafgrid=1`.
