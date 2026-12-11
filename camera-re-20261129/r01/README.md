# R01 · gamma, kontrast i LTM w RM-1104

Windows używa kilku krzywych o różnych odbiorcach. Statyczna gamma Chromatix jest wejściem konfiguratora VFE. Gamma NIPS jest funkcją klatki i stanu automatyki. ARC oblicza gammę i kontrast ponownie z RAW dla JPEG. Poniższe pomiary dotyczą wskazanych danych, instrukcji i plików. Kolejność etapów oraz wynik optyczny całego toru wymagają pomiarów na urządzeniu.

## DCC i wejście autotunera

`decode.py` czyta katalog DCC (nagłówek BE, licznik LE pod `0x34`, wpisy `>HI` od `0x38`). Dekoduje 18 podbloków `0006` w każdym profilu. Każdy ma nagłówek `<BHB` za czterobajtowym nagłówkiem bloku. Offsety, rozmiary, wersje i skróty wszystkich rekordów są w `curves.json → dcc`. `replay.py` uruchamia konwersję Windows `0x482848` i sprawdza wybór każdego indeksu przez `0x4B699C` na obu modułach. W każdym `0006` znaleziono jedno wystąpienie połączonych wektorów AG/DG z runtime.

| DCC | `0006` od offsetu | Podblok tonalny v0 | Wektor AG od offsetu | Wektor DG od offsetu |
|---|---:|---:|---|---|
| `0AEACA05.dcc` tył | `0x2A1AD` | Typ `0x0F`, `0x2EA92`, 970 B | `0x2EDA9`, 42/45/45/45 | `0x2EDAD`, 45/45/47/50/65/70 |
| `0A214000.dcc` przód | `0x11B0` | Typ `0x0F`, `0xBD06`, 920 B | `0xC013`, 45/45/45/45 | `0xC017`, 45/45/60/65 |

Kroki AG Q8 dla obu to 256/512/1024/2048. Kroki DG Q8 dla tyłu to 256/512/1024/2048/4096/8192, dla przodu 256/512/768/1024. W obiekcie `wynik_482848+0x500` liczniki AG/DG są pod `+0x1C/+0x4C`, wskaźniki kroków `uint16 LE` pod `+0x20/+0x50`, wskaźniki indeksów `uint8` pod `+0x64/+0x68`. Dla DG > 256 oryginalny wybór używa tablicy DG, w pozostałych przypadkach AG. Serializator `0x46370C` na obiekcie parsera `+0x510` daje też pola półtonów, świateł, cieni, klipowania, jasności, YBoost i saturacji. Eksport obejmuje nazwane pola tylnego `0006` oraz porównawczego `FE9B`. Wyniki nazwanego serializatora pochodzą z przypiętych dekodów poprzedniej sesji. Związek wektorów gamma z surowym podblokiem sprawdzono w tej sesji dla obu DCC.

`FE9B` ma własne nastawy. Przykładowo w tylnym dekodzie AG gamma to 42/42/42/42. Tylny `FE9C` leży pod `0x19C5` (163 021 B). Poprzedni dekoder Icaros wiąże go z profilem DNG/ARC. Nie należy podłączać jego bajtów do gamma44 ani zastępować nimi podbloku `0006`. Plik `parameters-fe9c.json` zawiera metadane próby parsera i pustą listę pól. Bieżący eksport zachowuje te granice. Tylny `FE9D` pod `0x29692` (2843 B) jest źródłem konfiguracji dodatkowej obejmującej progi HDR/LLF. W przednim archiwalnym `0A214000.dcc` katalog nie ma FE9C ani FE9D. Dowód dla przedniego FE9D w poprzednim badaniu dotyczy pakietu fabrycznego przedniego modułu, którego używa port ARC.

## Gamma w podglądzie i filmie

Łańcuch zgodny z oryginalnym kodem ARM `qccamcore8992.sys`:

1. `0x48BBA8` przetwarza wejście z normalizacji statystyk `{flaga z CStatistics+0x6E, AG z +0x4C, DG z +0x50}` oraz nastawy `CSettings+0x140` (EV pod `+0x150`). Kontrolka czasu jest odczytywana z runtime `0x495E10 + pole 0x24`. Liczby 0 i 255 w testach są wartościami przykładowymi. `0x4B6A30/0x4B6AC4` tworzą krzywą NIPS zależną od stanu i historii. Dowód matematyki nie przypisuje tych wartości wszystkim trybom na telefonie.
2. `0x48F41C` bierze opis mono `{0,256,8,ptr}`. Daje 256 punktów WB16 przez `b*257` (lut od `T3AResults+0x27E`).
3. Generator `0x4810F0` (Icaros odpowiednik `0x10202758`), blok sprzętu `0x1030000F`, używa `(b*257)>>4` dla każdego kanału. Deskryptor ma 5 słów `{1,dirty,0x1040001A,0x1050000E,0xC00}`, wskaźnik pod `+0x80`. Każdy kanał ma rozstaw 512 słów U16, 256 próbek ważnych.
4. Packer `0x52C77C` zapisuje 256 słów U32 na kanał. Baza 12-bitowa i różnica do kolejnej próbki ograniczona do [−2048,2047] przesunięta o 12 bitów. Ostatnia różnica używa następnego punktu 4096. Test referencyjny wcześniejszej sesji wykazał zgodność 663 552 B z packerem Androida. W bieżącej sesji dekoder zweryfikował wszystkie 432 rekordy temporalne (trzy kanały VFE w każdym).

**Statyczna gałąź fabryczna.** Oba sterowniki sensorów zwracają blok 0xE854 B wersji 0x0304 z VA `0x4524F8`, offset pliku `0x502F8`. Trzy zestawy po 3×512 U16 mają bazy `+0x4234/+0x4E34/+0x5A34` od nagłówka, czyli odpowiednio `+0x4228/+0x4E28/+0x5A28` od wskaźnika raw. `0x52C308` bierze co drugą próbkę, a na końcu próbkę 511. Dwa przebiegi uśredniania czytają oba sąsiednie punkty z poprzedniego bufora. `0x52C4E0` przy przełączniku 0 bierze indeks ekspozycji z AEC i wybiera kolejno slot 2 do 118, przejście 2→0 do 157, slot 0 do 354, przejście 0→1 do 394, potem slot 1. Dekoder odtworzył wszystkie 26 112 próbek U16 z 34 wyników oryginalnego kodu oraz ich pakowanie. Referencja używa ID `0x4002000A`; wariant `0x60000000` ma osobną ścieżkę konwersji.

**Android 19.** Sprawdzone dziewięć ELF używa bazy plikowej `0x3004`. `gamma44_init_config` pod `0x2818` czyta te same offsety zestawów. `gamma44_get_downsampled_table` pod `0x2CF4` bierze końcową próbkę 510 i modyfikuje bufor w miejscu. Oba przebiegi używają zaktualizowanego lewego sąsiada. Odtworzenie tej różnicy zweryfikowano przez wykonanie oryginalnego ELF w 36 przypadkach, 18 432 zgodne bajty. Tylko `ov5693_video` ma wszystkie 4608 surowych punktów statycznych równe Windows. Po downsamplingu ma 1959/2304 różnych punktów, do 19 kodów VFE12. W tylnych `snapshot` i `default_video` każdy zestaw zawiera po 765/768 różnych punktów, maksymalnie odpowiednio 269 i 438 kodów. To różnica między tablicami bazowymi w tych profilach, przed ewentualnym zastąpieniem krzywej przez most gamma.

Hash bieżącego `libmmcamera_isp_gamma44.so` jest równy archiwalnemu portowi `gamma/libmmcamera_isp_gamma44.so`. W `windows_gamma_bridge.c:106–176` istniejący most rozpoznaje profil i sesję, dobiera ocenę NIPS ze zgodnym gainem, pakuje VFE12, kolejkowuje i publikuje zgodne punkty Camera2. Archiwalny pomiar zwykłego Auto wykazał 100% zakolejkowanych krzywych po ok. 0,5 s rozruchu w badanych trybach. Ręczny tonemap, część ręcznych nastaw ekspozycji, lampa i tryby specjalne zachowują własne ścieżki. Brakuje potwierdzenia związku numeru źródłowego z klatką optyczną po zastosowaniu LUT.

## LTM

Zwykła gałąź `ConfigureLTM → 0x526014/0x5265C0/0x5267F0` czyta od początku Chromatix. A ma GTS 256 (Q8 = 1), B ma 320 (1,25), flaga B ustawiona, waga A 1,0. Oba rekordy mają w Q8 wzmocnienie 461–4096 i progi zmiany indeksu luksów 5–20. Po mieszaniu siła wynosi `GTS/256 * min(f_gain,f_delta_lux)`; współczynnik gain może przekroczyć 1 poniżej dolnego progu. Po ≥20 klatkach przy braku zbieżności AEC używa filtra 0,1 nowej wartości + 0,9 poprzedniej. Pierwsza klatka używa czynnika luksów 1. Wejściowe RGB→Y to 0,299/0,587/0,114/0/0,7/32, odpowiednio kody 306/601/117/0/358/128. Geometria podstawowa używa `ceil(W/12),ceil(H/9)`, a odwrotności w sprzęcie `floor(32768/cell)&0x7FF`. Wykonanie ARM testuje wagi rekordów, geometrię, flagę platformy i LUT. Pełne wartości w [curves.json](curves.json) i [replay.json](replay.json).

| LUT | Windows `qccamcore8992.sys`, offset pliku | Android `libmmcamera_isp_ltm44.so`, offset pliku | Zgodne słowa |
|---|---:|---:|---:|
| mc | `0x1DCC20` | `0x874C` | 65/65 |
| ms | `0x1DCAD8` | `0x8A50` | 64/64 |
| sc | `0x1DC748` | `0x8B50` | 0/64 |
| ss | `0x1DC990` | `0x8D50` | 65/65 |
| mask | `0x1DC848` | `0x824C` | 64/64 |
| weight (flaga 0 / ≠0) | `0x1DC948 / 0x1DCBD8` | `0x81BC / 0x8204` | 18/18 w obu |

MC i SS są mieszane z siłą, zaokrąglane i pakowane jako baza 12-bitowa i różnica 11-bitowa na pozycjach 12–22 (odrębny format od gamma). MS, SC, mask i wagi są gotowe. Bieżący `android-19` ma LTM wyłączone w tylnym snapshot i snapshot_night. Pięć tylnych profili wideo ma aktywne A, GTS A/B 160/240 i gain 384–2048 Q8, progi 5–20. Przedni `ov5693_video` ma rekordy identyczne z fabrycznym Windowsem, `ov5693_snapshot` wyłączone A i B. Aktualne trzy pliki tylnego wariantu różnią się od przygotowanych plików z 23.11, co potwierdzają SHA-256 w [porównaniu](../evidence/binary-hashes.txt).

## ARC i pomiar z klatki zdjęcia

Ponowny dekod 128 plików JPEG z archiwum potwierdził wszystkie eksportowane pola krzywych z obu ścieżek. Offsety plikowe i skróty każdego źródła są w [evidence/makernotes.json](../evidence/makernotes.json). Ścieżka `AWB.Results/*` na najwyższym poziomie opisuje JPEG ARC, `DNG/MakerNote::AWB.Results/*` opisuje 3A klatki przechwycenia. Różnią się GammaLUT i ContrastLUTY w 128/128, ContrastLUTUV w 127/128 i ContrastBoostGain w 69/128. Każda tablica LUT w tych parach ma 256 punktów. Dotychczasowa symulacja złożenia Gamma→ContrastY daje ok. 12 kodów 8-bit różnicy przy szarości 18% (mediana). To rekonstrukcja z metadanych. Wizjer, VFE i gotowy JPEG wymagają porównania optycznego.

Proces `Run3AAndLSCA` dostaje statystyki zdjęcia i liczy własne AWB, gammę i kontrast. Eksport nie zakłada, że zapisany LUT Y/UV jest rejestrem LTM. Oś kontrastu na żywo, dokładny konsument po stronie VFE, etap pozycjonowania względem LTM oraz sprzętowe nadpisania efektów wymagają dalszego śledzenia. Żaden z tych braków nie jest powodem do dodawania gamma do gotowego JPEG po ARC.

## Dokładne mapowanie do plików Androida

Ścieżki niżej są względne do `android-19`, a ścieżki runtime do `/vendor`. Dane ze znanym ABI i proponowane warunki podłączenia są wskazane osobno.

| Zakres | Dane do przekazania | Docelowy konsument / plik źródłowy | Warunek zastosowania i dowód do zebrania |
|---|---|---|---|
| Gamma NIPS zwykłe Auto | Oryginalne `RGB_VFE12` z workera, kanał 256 punktów, prawidłowy AG/DG/EV/stan | `device/msft/talkman/camera/windows_awb/original_awb_engine.h` i `windows_gamma/windows_gamma_bridge.c`; runtime `lib/libmmcamera_isp_gamma44.so` | Most już istnieje. Rozszerzać tryb po dowodzie wejść i dopasowaniu ACK do klatki, zachować priorytet tonemap Camera2 i natywny fallback. |
| Bazowa gamma Windows | Trzy tabele U16 od `0x502F8+{0x4234,0x4E34,0x5A34}` do `libchromatix_…so` pod `0x3004+{0x4234,0x4E34,0x5A34}`. Przełożenie pakietu danych potwierdzone dla sprawdzonych ABI 0x0304 | `vendor/msft/talkman/proprietary/vendor/lib/libchromatix_mot_imx230_{snapshot,default_video}.so`, z przodu `libchromatix_ov5693_{snapshot,video}.so`; w tym wariancie zmienić też `gamma44` | Dla zgodnego wyniku potrzeba równocześnie downsamplingu Windows i jego selektora indeksu ekspozycji. Tryby nocne/4K/HFR/iHDR mają osobne ELF według XML. Wykonać próby osobno; tryby z inną semantyką AEC nie mają jeszcze zatwierdzonego przełożenia progów. |
| LTM, dane | Kopiować LE U32 flagi, F32 wagi i pierwsze `0x34` B A/B pod offsety ELF `0x114A0/0x114CC/0x117B0/0x114D4`. SC to 64 U32 pod `0x8B50` | Dwa tylne profile powyżej i `vendor/msft/talkman/proprietary/vendor/lib/libmmcamera_isp_ltm44.so` | Istniejący wariant próbny z 23.11 robi wskazaną zmianę danych. SC używa wspólnego modułu i wymaga próby obu kamer. Semantyka ostatnich `0x60` B rekordów pozostaje otwarta. |
| LTM, algorytm | Dwa rekordy, oryginalny gain, różnica indeksu luksów, flaga zbieżności, licznik i historia siły. Kody tabel i zasięg geometryczny według standardowej gałęzi | `libmmcamera_isp_ltm44.so`, punkty `0x324C` inicjalizacja, `0x2F5C` siła Androida, `0x287C` pakowanie | Przygotowany wariant z 23.11 nadal używa algorytmu Androida. Osobny port musi odtworzyć `min`, filtr czasowy oraz kolejność obliczeń. Odtworzyć te same przejścia indeksu w emulatorze, potem porównać wynik na sensorze. |
| ARC i lokalny kontrast zdjęcia | Natural/FE9D, same-frame RAW, gain ISP/sensora, ekspozycja, ISO, temperatura modułu, EV i top-level wynik ARC | `camera/windows_arc/talkman_icarosd.c`, dane `etc/camera/windows-factory-{rear,front}.bin`, aplikacja `LumiaWindowsArc.java` | Rejestrować wejścia i wynik z tego samego RAW; sprawdzić matrycę wariantów ARC i zachowanie fallbacku. Przepływ kontrastu Y/UV wizjera wymaga osobnej analizy. |

Niepewność dotyczy trybu i klatki, a także ścieżek specjalnych Windows. Konkretne próby do zamknięcia zakresu są w [README sesji](../README.md) i [liście luk](../gap-list.md).
