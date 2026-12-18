# E6b-flash-calib · LUKA 29 · kalibracja lampy 3-LED „Hill" z Windows 10 Mobile (talkman / RM-1104)

Wykonawca: Sonnet (Opus nie użyty; bez podagentów). Praca offline: bez adb/telefonu/flashowania/commitów. E1–E6 i `rear-fix/deploy-*` tylko do odczytu;
jedyna zmiana poza katalogiem etapu to wiersz 29 w `rear-fix/neon-p3/LUKI.md` (kopia: `orig/LUKI.md`). Mapa rejestrów Hill: od hraj9258 (E6), nie odtwarzana.
Materiał pochodny od Microsoft (`inputs/`, `ghidra/`, `evidence/`) jest tylko lokalny (`LOCAL-ONLY.md`, `.gitignore`); w repozytorium zostają wartości, własny emulator i łatka.

## 0. Wynik w pigułce

| Pytanie z briefu | Odpowiedź |
|---|---|
| Jak Windows koduje prąd w 02–04? | **Pola rozdzielone**: bity [7:5] = poziom TORCH (0..7), bity [4:0] = prąd BŁYSKU w krokach 50 mA. Torch Windows pisze `0xC0` (poziom 6, licznik 0), błysk pisze sam licznik 0..0x18 (poziom 0). Sprzeczność „mA/50 vs [7:5]" z E6 znika: obie obserwacje były prawdziwe, ale dotyczyły różnych trybów. Dowód: sekcja 2. |
| Czy moc 0..100 skaluje prąd? | **Nie.** Moc służy tylko do rozstrzygnięcia „>0 = włącz / ≤0 = OFF". Prąd = (mA z algorytmu B z NVM ukł. Hill)/50, obcięty budżetem baterii. |
| Co 1:1 mogę dać do wariantu E6? | Torch Windows (`02..04=0xC0`, `05=0x19`, `08=0x06`) i pełną sekwencję błysku (`05=0xD9`, licznik, `06`, `07`, `08=0xE7`) jako **opcjonalne** profile generatora DTB (`TALKMAN_HILL_PROFILE`), domyślnie wyłączone. |
| Czego nie ma | Prądy mA na LED dla Twojego egzemplarza (algorytm B + NVM Hill niezrzucone), wzór progu AUTO, parametry red-eye, zweryfikowana sprzętowo semantyka pola [4:0] (tryb `08=0xE7`). |

## 1. Metoda i dowody

* Plik: `qccamflash8992.sys` z MainOS (`windows-display-20261125/36.MainOS.ntfs`), SHA-256 `33d5fd3c…a379`, identyczny z `local-resources/extracted/windows-camera-flash/` (sprawdzone). ImageBase 0x400000, ARM Thumb-2.
* Ghidra 12.2 headless: projekt `ghidra/proj` (327 funkcji, `ghidra/flash_all_decomp.c`; skrypty `ghidra/scripts/ExportAll.java`, `ExportAt.java`). Poprawka punktu wyjścia: funkcja SetFlash zaczyna się w **0x409b10** (Ghidra widziała tylko ogon od 0x409c8c), a `0x409a00` to **torch/assist**, nie „INIT".
* **Emulacja** (Unicorn 2.1, A15+VFP): `scripts/hill_emu.py` wykonuje ORYGINALNY kod; podmienione tylko I2C (0x405888/0x4059c8/0x405958), log, zegar, alokacja, fuel gauge, import jądra (IAT -> atrapy, `__chkstk` poprawnie). Magazyn `0x406c9c`, kolejka/commit rejestrów `0x405aac/0x405b34`, walidatory i budżet to oryginalny kod. Wyniki: `calib/hill-grid.json` (1176 wejść SetFlash + torch + budżet + flaga błędu), `calib/hill-thermal.json`, `calib/hill-windows.json|md`.
* Wywołanie SetFlash ustalone na dispatcherze `0x4053a4` (uruchomionym w emulacji z atrapami slotów): `f(1, tryb=2|3, faza=2|3|4, moc, czas_µs, p[0xb], p[0xc], p[0xa])`; faza 2 = preflash nr 1, 3 = kolejne preflashe, **4 = main flash** (stan 3 w żądaniu).

## 2. Rozstrzygnięcie kodowania prądu (rejestry 02–08)

Ścieżka błysku `0x409b10` (emulacja, B = 800/800/800 mA, tryb 2, czas 40 ms): `02=03=04=0x10`, `05=0xD9`, `06=0x06`, `07=0x0B`, `08=0xE7`. Ślad:

1. `0x40859c`: prąd kanału = `NVM_B_mA / 0x32` (50), brak przesunięć i masek; przy fladze błędu 0x1b skalowanie z `0x4086b8`. Wyniki 3 bajtów → `0x405aac(2|3|4, bajt)`.
2. `0x405aac/0x405b34` zapisują te bajty **bez transformacji** jednym ciągiem 02..08 (`0x4059c8`); rejestry 0x1e/0x1f/0x20 w Windows to magazyn telemetrii `0x406c9c` (nie I2C).
3. Limit `0x408504`: ≤0x18 na LED, ≤0x30 łącznie (≤1200 mA / ≤2400 mA), inaczej zapis nie następuje (zweryfikowane: 25/0/0 i 17/17/17 odrzucone).
4. Torch/assist `0x409a00` (moc>0): `02=03=04=0xC0` → **poziom 6 w bitach [7:5]**, `05=0x19`, `06=07=0`, `08=0x06`; to dokładnie kodowanie z pomiarów hraj9258, więc torch nie jest „mA/50".
5. Flash zapisuje licznik (bity [4:0]) przy poziomie 0; hraj9258 zmierzył, że w torch (`08=0x06`) wartości 0..0x18 to poziom 0 = ciemno, a w trybie flash z `08=0x07`/`05=0x19` wartości `0x18`/`0x0d` kończyły się powrotem do standby `0x03` (interpretacja: poziom 0 = brak prądu, układ odmawia błysku). Zgodne z tym, że Windows używa innych bitów trybu (`05=0xD9`, `08=0xE7`) – hipoteza, nie pomiar.
6. Niezależnie: zachowana kopia biblioteki hraj9258 (`camera-community-refs-20261204/hraj9258_android_device_msft_talkman/camera/sensors/imx230/flash_lib_hill.c`, komentarz „SPLIT FIELDS") dochodzi do tego samego rozkładu pól i pisze, że przy zapełnionym liczniku błysk „zapada się" po ~15 ms (zapad VPH). **Uwaga:** ta biblioteka zapisuje też rejestry układu 0x1e–0x20 (= licznik·5); w Windows to magazyn sterownika, nie I2C → prawdopodobny błąd dekodowania po stronie hraj9258 (nasz wariant E6 tej biblioteki nie używa).

Status: **kod Windows = potwierdzony emulacją; sprzętowa semantyka licznika w trybie `0xE7` = nie zweryfikowana tu ani na sprzęcie.**

### Pełna tabela rejestrów (Windows)

| Rejestr | Torch/assist (0x409a00) | Blysk (0x409b10) |
|---|---|---|
| 02/03/04 | `0xC0` ×3 | licznik LED = `mA/50` (B-struct +0x9c→02, +0xa0→03, +0x98→04), po budżecie baterii |
| 05 | `0x19` | `0xD9` (z dispatchera; `0x19/0xD9/0x99` dla L0=0/1/2 w ścieżce testowej IOCTL 0x26) |
| 06 | `0` | preflash nr 1: `0x58` (lub `0x60/0x68` wg rejestru `RFF\Module` 0x25/0x26) + stopień 0/2/4/6; main flash: sam stopień. Stopień wg sumy: ≤1750 mA→0, ≤1900→2, ≤2050→4, wyżej→6; suma ≤250 mA→0 |
| 07 | `0` | `(ms−4)/4+1`, `ms<5`→0, max `0x1f`; `ms` = żądany czas + 4 ms |
| 08 | `0x06` (OFF: `0x03`) | `0xE7` (`0x07` po fladze błędu 0x1b; moc ≤0: `0x03`) |

Normalizacja czasu (`0x408474`): tryb normalny −1/>80 ms→80 ms, <4 ms→4 ms; HighPower: −1→**odrzucone**, >40 ms→40 ms, <4 ms→4 ms; potem +4 ms. Zgodne z DFC `06002000.dfc` sekcja 7 (limity 80000/40000 µs). Tryb HighPower zmienia **tylko** limit czasu, nie prąd.

## 3. Pozostałe parametry sterownika (wartości z emulacji/dekompilacji)

* **Budżet baterii** (`0x40967c/0x409838`, próbki z fuel gauge w preflashu): moc wejściowa = suma·50 mA·1,1 (klasa platformy 0x14 = MSM8992 – wnioskowane z tablicy SoC 0xfb i testu 0x14/0x15 przy starcie, nie odczytane z HW) albo ·4/3; limit 4400 (4600 przy pełnej historii 20 próbek); maks. obciążenie historii ≥5000 mA → **błysk zablokowany**; tuż po starcie bez historii → fallback **≈250–300 mA łącznie** (limit 250 mA, zaokrąglenie do licznika; emulacja: 02=03=04=0x02 z żądanych 3×0x10); przekroczenie → proporcjonalne zmniejszenie (3×0x10 przy historii 3000 mA → 3×0x0A).
* **Termika** (`0x406b1c`, wywołanie `(420, 14000)`): przeciekające wiadro; każde zdarzenie (preflash lub main) +420 ms, wyciek 1:1 z czasem, blokada >14,8 s, kara +1,6 s. Emulacja: seria co 0,25 s blokuje po 24 zdjęciach, co 0,5 s po 40, ≥1 s nigdy. **E6 ma 800/1600 ms, czyli znacznie ostrzej niż Windows – zostawić.**
* **Rejestr**: sterownik czyta tylko `\Registry\Machine\Software\OEM\MMO\Camera\RFF` (`Module`, `PMICType`, `CustomSetting1`); **klucza RFF nie ma w obrazie** (są Barc, FFC, RFC, tertiary, TFF) → `Module`=0 → baza `0x58`. `qcFlash/qcFlashTertiary`: puste `Parameters`.
* **INF**: brak (DriverStore w MainOS pusty); obok `.sys` leżą `06002000.dfc` (Hill) i `FE000700.dfc` (PMIC).
* **ACPI** (PLAT, `DSDT` 172 416 B QCOMM + `SSDT` MMO 4736 B, wyciągnięte z oryginalnego obrazu; `inputs/acpi/`): `FLSH` = `QCOM244B`, `_UID 0x19`, `_DEP` CAMF/CAMS/PEP0, **`_CRS` puste** (brak I2C/GPIO/prądów/limitów; adres 0x60 i piny są zaszyte w sterowniku); `FLHT` (`QCOM244C`) ma 4 GPIO przez PM02 (IR/tertiary). Żadnych parametrów prąd/czas/termika w ACPI.
* **DFC `06002000.dfc`** (nazwa z ID układu: `reg0&0xF`=6 → „06", dalej stałe „00" i „2000"): widmo LED (400 punktów u16, szczyt 32768), tabela 100 słów 1000…40000 (krok 400), rekordy (1,10,100,80000)/(2,14,100,40000), słowa (275,1600,60,128,…,256), (40,67,75,54). Użycie tag 5/8/9 w qccamcore: **nierozstrzygnięte**.

## 4. NVM (pkt 4)

* NVM lampy to **64 B w układzie Hill** (4 strony×16 B), nie NVM modułu kamery. Odczyt `0x408878`: `08=0x05` → `0a=start`, `0b=koniec` (0x10..0x1f, 0x20..0x2f, 0x30..0x3f, 0x40..0x4f) → `0d=0xA7` → poll `0x0e` (bit3=zajęty, bity[2:0]=błąd) → odczyt 16 B od rej. 0x10 → na końcu `08=0x03` (sekwencja zapisów zweryfikowana w emulacji).
* Zawartość: widma 3 LED (`part_spectrum`) i parametry na LED; nibble `bajt[1]&0xF == 4` wymagane. Gdy odczyt zawiedzie, sterownik używa **wbudowanego domyślnego NVM** (`0x408dec`, hex w `calib/hill-nvm-default.json`).
* NVM sensora właściciela (768 B, `camera-feature-restore/rear-nvm-readonly`) **nie jest czytany przez sterownik lampy** i nie zawiera sekcji kalibracji lampy. NVM Hill właściciela nigdy nie został zrzucony (Clark v21 szuka `/pds/camera/ledcal/rear` → ENOENT). **Tego nie da się wyciągnąć offline.** Bezpieczny krok sprzętowy, jeśli właściciel zechce: odczyt jak wyżej (to zapisy do rejestrów komend 08/0a/0b/0d, nie do prądów LED; Windows robi to przy każdym starcie) – decyzja właściciela, nie wykonane.
* **Algorytm B** (0x42ba28 konstruktor, 0x42c034 7 KB, 0x41338c 13,6 KB, rozwiązanie 0x42dcfc): optymalizator widmowy (siatka 21³ poziomów prądu, 401 próbek 380–780 nm), z widm NVM wylicza prądy 3 LED i (RG,BG). W emulacji inicjalizacja przechodzi (≈100 s, log „initialized B algorithm"), ale tablice wyników (B+0x5c) zostają puste, więc 0x42dcfc nie zwraca prądów → **mieszanka CCT i prądy mA/LED nie odtworzone**. Wniosek architektoniczny: preflash i main flash używają TYCH SAMYCH prądów B (moc % nie skaluje); różnica to czas impulsu i liczba/zachowanie klatek.

## 5. Tuning i logika w qccamcore (pkt 3 i 5, na podstawie dekompilacji i DCC właściciela)

* **DCC tył** (`0006-hardware_configuration.bin`): `iFlashUseThreshold=250`, `iFlashDesaturationStrength=0`, `iFlashColorFaultDesaturationStrength=0`, `iNVMSensFlashCorrection=[255,0]`; czasy ekspozycji AEC (still 300 ms, sports 66, static 500, night 1000), `iNoiseSafeAG 1024/2048`, `iMaxFeasibleAG_Still 2048`, `iBlurSafe 50/50/40`. Odczyt: NIPS `0x45e4a0`, ELFS Set/GetFlashUseThreshold `0x53ec8c/0x53ecf8`, AWB `0x54361c`.
* **AUTO**: decyzja `bFlashRequired` (NIPS AEC) i `aec_process_strobe_needed` `0x63cef0`; w ELFS `0x53a238` stan cooldown wymusza OFF. Wzór, w który wchodzi próg 250, **nie wyprowadzony**.
* **Preflash**: `OnStartPreflash 0x41638c`, `OnStartOfFrame 0x415500` (stan 2 → `0x416148` dla LED typu 3/4, `0x416280` dla typu 2); AEC zbiera ramki LED OFF/ON (`CAECFlash 0x54a660/0x54a798/0x54a840`); „LED pre-flash timeout" `0x64469c` gdy luma nie ustabilizuje się (próg `1,5·x+3` na liczniku oczekiwania; x z `0x63c0ec`, znaczenie pól niepewne).
* **Synchronizacja z klatką**: rdzeń daje sterownikowi tabelę „QC flash bracketing" (IOCTL 0xf, 0x230 B; `GetFlashBracketingInfo 0x41fac4`: `nTotalDelay`, `nVFEFramesToSkip`, `nFlashFramesOn`), sterownik wstawia polecenia LED do kolejki asynchronicznej sensora per klatka (`InsertBrackettingMultiAsyncCmds`) i przełącza ON/OFF w callbacku SOF (`0x40502c`). Błysk jest więc **synchronizowany klatkowo z kolejką sensora**, nie czasem ioctl.
* **Red-eye**: `RunSnapShotFlashRedEyeReduction 0x41e2dc` – z tuningu AEC (+0x65d8 wł., +0x65dc liczba, +0x65e8 czas ON, +0x65e0 czas OFF) wykonuje (liczba+1) impulsów LED ON/OFF, na końcu 300 ms. Wartości tuningu właściciela nie wyciągnięte (pola bez nazw w zrzucie `parser-port`).
* **Wynik do AWB**: KMD zwraca (RG,BG) mieszanki w SetFlashResults (B+0xa4/0xa8, `0x409dc0` case 5); rdzeń: `R.AWB.FlashImpact/FlashRG/FlashBG 0x447cf8`, LSC `NumberOfFlashLSCTables`, `scoreFlash 0x46a574`. Stosunek preflash/main i tablice ekspozycji z lampą (`FrameTable.FlashEnabled/FlashEvShift` `0x4c0bdc`) – lokalizacja podana, wartości nie wyciągnięte.

## 6. Propozycja zastąpienia poziomów E6 wartościami Windows (łatka, domyślnie bez zmian)

`patches/01-hill-dtb-windows-profiles.patch` (na `arch/arm64/boot/dts/mmo/compat/make-talkman-hill-dtb.py`; kopia przed edycją `orig/compat/`; zmodyfikowany plik `build/compat/`). Dry-run `patch -p1` OK.

| Zmienna | Wartość | Skutek |
|---|---|---|
| (brak) lub `TALKMAN_HILL_PROFILE=levels` | **domyślnie** | wynik **bajt w bajt = DTB E6** (SHA `598bd41d…9812`, sprawdzone `cmp`) |
| `TALKMAN_HILL_PROFILE=windows-torch` | wymaga `TALKMAN_HILL_WINDOWS_ACK=1` | LOW = torch Windows: `02..04=0xC0`, `05=0x19`, `06=07=0`, `08=0x06` (poziom 6) |
| `TALKMAN_HILL_PROFILE=windows-flash` | wymaga ACK; `TALKMAN_HILL_FLASH_COUNT` (1..24, suma ≤48, domyślnie 1), `TALKMAN_HILL_FLASH_MS` (5..127, domyślnie 8) | HIGH = `02..04=licznik`, `05=0xD9`, `06`=stopień, `07`=kod z ms, `08=0xE7` |

Przykładowe wygenerowane DTB (tylko do inspekcji, **nie do wgrania**): `build/hill-win-torch.dtb`, `build/hill-win-flash-c1.dtb` (1/1/1, 50 mA/LED, 8 ms), `build/hill-win-flash-c16.dtb` (3×0x10 – maksimum Windows, tylko ilustracja), `SHA256SUMS` w `build/`.

Dlaczego łatka jest na poziomie generatora DTB, a nie parametr modułu: zmiana runtime wymagałaby edycji `msm_flash_hill.c`/`hill.c` (E6, poza zakresem). Ograniczenie interlocków: tabele DT trafiają do układu **verbatim** – `hill.max_level` (domyślnie 1) i `hill_cap()` dotyczą klasy LED i subdev grupy 11 (`hill.c`, `hill_fill`), a **nie** tabel `qcom,flash-*-setting` subdev grupy 16 (`msm_flash_hill.c`: brak `hill_cap`). Chroni je wyłącznie `hill_stage` (LOW=1, HIGH=2), watchdog 60 s i budżet 800/1600 ms. Dlatego generator wymaga jawnego ACK i odrzuca wartości powyżej limitów Windows.

### Ostrzeżenia bezpieczeństwa (jawnie)

1. **Torch Windows (poziom 6) przekracza poziomy uznane w E6 za najniższe bezpieczne (1, 2) i torch hraj9258 (4).** Względna jasność poziomu 6 nie była mierzona (hraj: poziom 0/1/2/4/7 = 3292/197/127/77/20 linii AEC). Prądu w mA nikt nie zna.
2. **Błysk Windows:** semantyka sprzętowa licznika (`08=0xE7`, `05=0xD9`) nieznana; nominalnie 50 mA/krok, do 1200 mA/LED i 2400 mA łącznie z akumulatora — to zapad zasilania (hraj9258: błysk przerywa się ~15 ms) i ryzyko dla diod bez limitowania prądu. Windows chroni się budżetem baterii (tuż po starcie ≈250–300 mA łącznie) i sondą VPH w preflashu; **E6 tego nie ma** (otwarta pętla).
3. Brak sprzętowego auto-off (E6) – timer `07` w trybie flash nie jest wiarygodny wg hraj9258; nie polegać na nim.
4. Domyślne poziomy wariantu **nie zostały podniesione**; nic w domyślnym buildzie (jądro, DTB, ROM) nie zmieniło się.

### Drabina weryfikacji sprzętowej (propozycja dla właściciela, NIE wykonana)

A. Odczyt ID (jak w E6, procedura kroku 3, bez zapisów prądu). B. Torch E6 poziom 1 (bez zmian). C. `windows-flash` COUNT=1 (150 mA łącznie), 8 ms: fotodioda + zasilacz z limitem, odczyt `08` i `0x0c`; kryterium: czy świeci i czy `08` wraca do `0x03`. D. COUNT 2→4→8 (≤1200 mA łącznie) z pomiarem VPH i temperatury; **nie przekraczać 600 mA łącznie bez danych termicznych**. E. Dopiero potem rozważyć odczyt NVM (zapisy 08/0a/0b/0d) i B-prądy.

## 7. Plan kroków 4–6 w oparciu o te dane

* **Krok 4 (kalibracja LOW/HIGH):** (1) pomiar własny mA↔poziom torch (1..7) i mA↔licznik 1..8 na fotodiodzie/zasilaczu z limitem — dopiero to zamieni „poziomy" w mA; (2) jeśli zgoda: zrzut NVM Hill (protokół w sekcji 4) i odtworzenie algorytmu B (potrzebny większy wysiłek RE: 0x42c034/0x41338c; patrz niżej), co daje prądy 3 LED dla egzemplarza; (3) do czasu pomiaru zostają poziomy 1/2 i budżet 800/1600 ms.
* **Krok 5 (synchronizacja z ekspozycją):** wzorować na Windows: nie „HIGH w ioctl", tylko polecenie LED osadzone w kolejce per-klatka sensora i zdarzeniu SOF (`40502c`, bracketing `0x41fac4`); zmierzyć w naszym stosie `nTotalDelay/nVFEFramesToSkip/nFlashFramesOn` odpowiedniki (SOF/AIS) i ustawić okno = 1 klatka. Wymaga wspólnej osi czasu CCI/GPIO12/fotodioda/SOF (już w procedurze E6).
* **Krok 6 (AE/AWB z lampą):** dane: `iFlashUseThreshold=250` (progi AUTO), preflash nr 1 z sondą baterii i rozwiązaniem B, (RG,BG) mieszanki do AWB (`FlashRG/BG`), LSC flash. Najpierw rozszyfrować: wzór progu AUTO (NIPS), tablice `FrameTable.FlashEvShift`, tuning red-eye, wagi LSC flash — wszystko wskazane adresami w sekcji 5; potem przeniesienie jako opcjonalne propy `re16.*`.

## 8. Co 1:1 z Windows, a co NIE (aktualizacja LUKI.md, luka 29)

| 1:1 (kod i wartości z emulacji) | NIE 1:1 / niepewne |
|---|---|
| tabela rejestrów torch i błysku, limity 0x18/0x30, krok 50 mA, kody czasu, normalizacja czasu, stopnie `06`, baza `0x58`, budżet baterii (250 mA po starcie), termika 420 ms/14,8 s, protokół NVM, nazwa DFC, brak parametrów w rejestrze/ACPI | poziomy E6 1/2 (torch Windows = poziom 6), `hill_dt_only`, bramki `hill_stage`, watchdogi, budżet 800/1600 ms (ostrzej niż Windows), HIGH w E6 = torch; prądy mA/LED i widma (algorytm B/NVM), semantyka licznika sprzętowo, AUTO, red-eye, preflash/main stosunek w AEC, synchronizacja SOF |

## 9. Testy i artefakty

* `run-checks.sh` (E6b): **9/9 PASS** (`logs/run-checks.out`): SHA sterownika, emulacja (torch, OFF, limity, preflash `0x5E`, flaga błędu), spójność JSON/siatki, patch dry-run, DTB domyślne = E6 bajt w bajt, interlock ACK, limity generatora, tabele wygenerowane, E6 nienaruszone.
* Regresje (`LC_ALL=C.UTF-8`, po zmianie LUKI.md): `E6-hill-flash` **PASS** (ALL E6 CHECKS PASSED), `codex-p2` PASS, `neon-p3` PASS, `front-colour-start` PASS (`logs/regress-*.log`).
* Artefakty: `calib/hill-windows.json|md`, `calib/hill-grid.json`, `calib/hill-thermal.json`, `calib/hill-nvm-default.json`, `patches/01-…patch`, `build/*.dtb` + `SHA256SUMS`, `scripts/{hill_emu,run_grid,run_thermal,build_tables,disarm}.py`, `ghidra/*`, `inputs/{qccamflash8992.sys,qccamcore8992.sys,acpi/}` (lokalnie), `orig/{LUKI.md,compat/}`.
* Odtworzenie: `. scripts/env.sh; python3 scripts/run_grid.py; python3 scripts/run_thermal.py; python3 scripts/build_tables.py; bash run-checks.sh`.

## 10. Czego nie udało się i dlaczego

1. Prądy mA/LED mieszanki: algorytm B nie odtworzony (wielostopniowy solver ~30 KB: 0x40e9d4…0x428514, 0x42c034, 0x41338c; wymaga dalszego RE; emulacja inicjalizuje obiekt, lecz LUT B+0x5c zostaje pusty) + brak NVM Hill właściciela (hardware, nie offline).
2. Wzór progu AUTO, parametry red-eye, tablice ekspozycji z lampą, CCT/gainy WB dla mieszanek, stosunek preflash/main w AEC: lokalizacje podane, wartości/wzory nie wyprowadzone (rdzeń qccamcore jest bardzo duży; ograniczony czas etapu).
3. Weryfikacja sprzętowa pola [4:0]: poza zakresem (offline).
4. INF: brak w MainOS; ACPI nie zawiera parametrów lampy.

## STAN ETAPU: zakończony (zakres: kodowanie prądu i parametry sterownika rozstrzygnięte; niedokończone: algorytm B/prądy mA, AUTO/red-eye/tuning AEC-AWB z lampą, test sprzętowy)
