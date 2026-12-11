# Lumia 950 RM-1104 · ton i kolor · ROM v17

Przygotowałem trzy łaty oraz dwa opcjonalne ELF ARM32 do obrazu laboratoryjnego. Gamma bazowa korzysta z indeksu AEC, LTM z siły obliczanej podczas pracy, a próba nasycenia obejmuje wspólną składową YBoost. Selektywna regulacja koloru skóry i potwierdzenie zastosowania krzywych na fizycznej klatce pozostają otwarte. Pracę wykonano offline, z zapisem wyłącznie w tym katalogu.

## PROVEN

### Gamma

- Windows `qccamcore8992.sys` wykonuje `0x48BBA8 → 0x48F41C → 0x4810F0`, offsety plikowe `0x8AFA8/0x8E81C/0x804F0`. Wejścia obejmują AG/DG Q8, flagę normalizacji statystyk, EV z ustawień i kontrolkę czasową. Stan należy do instancji adaptera. Windows skaluje U8 do WB16 przez 257 i do VFE12 przez przesunięcie o cztery. Powtórzyłem 432 przypadki z historią. Każdy wynik 1792 B dał ten sam SHA-256 co oryginalna referencja. Port v17 już podaje AG/DG z zakwalifikowanego programu ekspozycji oraz BG/BHIST z numerem klatki. Aktywna ścieżka NIPS ma EV 0, kontrolkę czasową 0 i własny stan sesji. [R01](../../camera-re-20261129/r01/README.md) · [Replay](evidence/replay.json)
- Statyczne krzywe obu sensorów pochodzą z Chromatix od pliku `0x502F8`. WinCore `0x52C308/0x52C4E0/0x52C77C` pobiera indeks AEC z metody wirtualnej `+0x9C`. Slot 2 obejmuje indeks do 118, przejście do slotu 0 trwa do 157, slot 0 do 354, przejście do slotu 1 do 394, następnie obowiązuje slot 1. Selektor C porównałem z wykonaniem oryginału na obu sensorach, 34 × 1536 B. Powtórzyłem też 36 testów downsamplingu Gamma44. [Replay](evidence/replay.json)
- W Clark `libmmcamera2_stats_modules.so` log od `0x25120` identyfikuje `stats_update_t+0xA0` jako SOF, `+0x34` jako `exp_idx`, a `+4` jako `real_gain`. Gamma44 odbiera te dane przez `event+0x14` w `gamma44_stats_aec_update` pod `0x2ADC`. Nowy punkt zaczepienia zapisuje wynik pod bieżącym kontekstem i sesją. Gammy NIPS i bazowa nadal trafiają do istniejącego packera i kolejki DMI. [Odczyt Clark](evidence/android-aec-selected.asm) · [Gamma44](evidence/android-gamma44.asm) · [Układ ELF](evidence/isp-hooks.json)

### LTM

- WinCore `0x526014/0x5265C0/0x5267F0`, plik `0x125414/0x1259C0/0x125BF0`. A/B mają GTS 256/320, progi gain 461–4096 Q8 i ograniczenia różnicy indeksu 5 i 20. Windows miesza GTS po wadze, wybiera minimum z czynnika gain i zmiany indeksu, mnoży przez GTS/256, a przy liczniku co najmniej 20 i braku zbieżności stosuje `0,1 × nowa + 0,9 × poprzednia`. Różnica indeksów działa, gdy poprzedni indeks jest dodatni. Dla wag A 1/0,5/0 w 108 przypadkach otrzymałem identyczne słowo float32 siły i 82 944 identyczne bajty MC/SC/SS. [Instrukcje](evidence/windows-tone.asm) · [Replay](evidence/replay.json)
- Windows ma SC pod plikiem `0x1DC748`, Clark pod `0x8B50`. Różni się 64/64 słów. Clark AEC `0x2AD8` wykonuje dotychczasową logikę `0x2F5C` z buforem AEC pod `private+0x2A14`. Zapisywacz DMI od `0x3594` czyta MC/SC/SS pod `+0x50/+0x250/+0x350`. Skrócona gałąź po piątej klatce pomija m.in. SS. Hook wybiera pełny zapis na czas próby i powrotu do danych Clark. Używa natywnej kolejki, obsługi błędów i adresowania banków. [Clark LTM44](evidence/android-ltm44.asm) · [Dane i offsety R01](../../camera-re-20261129/r01/curves.json)

### Nasycenie i CCM

- `0006/0x0F` w tylnym `0AEACA05.dcc` zaczyna się w pliku `0x2EA92`, w przednim `0A214000.dcc` w `0xBD06`. Serializator WinCore `0x46370C`, plik `0x62B0C`, udostępnia oba wektory Vibrance i trzy wektory YBoost. Oba sensory mają osiem węzłów Vibrance rosnących potęgami dwóch od 256 do 32768. Kody ogólne to 35/35/35/35/40/30/20/10, kody skóry 15/15/15/15/15/10/10/10. W każdym profilu trzy wiersze ciemny/średni/jasny są identyczne. Z tyłu mają 128/128/128/128/128/128/108/88 dla węzłów 256/512/1024/2048/4096/8192/16384/32768. Z przodu 128/128/128/128/118/108 dla 256/512/1024/2048/3072/4096. Progi YBoost to 15 i 220. [Eksport tyłu](../../windows-rear-camera-20261030/parser-port/parameters-0006.json) · [Eksport przodu](../../camera-resume-20261104/front-color/front-parameters-0006.json)
- Po obliczeniach NIPS wywołanie `0x452B96` przekazuje deskryptor kontrastu z `CResults+0x1A6C` do `0x48F1B8`, plik `0x8E5B8`. Funkcja wpisuje Y do `AWB+0x738` i UV do `AWB+0x938`. Wygładza oba LUT wewnątrz przedziału ograniczonego krańcami wejściowej Y. Dla UV porównałem 512 B ze średnią o promieniu do 14, zwężaną przy krańcach. Serializator `0x469BD4` pobiera 256 U16 z `+0x8D8` względem bazy użytej przez writer. Makernote ma osobny UV ARC JPEG i 3A. Ponowny dekod 128 par dał 127 różnic. Mediana zakresu kodów to 243–269 dla JPEG i 243–270 dla 3A, wobec neutralnego 256 z konstruktora. [Wywołanie NIPS](evidence/nips-tonal-tail.asm) · [Konwersja](evidence/windows-contrast-convert.asm) · [Serializacja](evidence/windows-color-consumers.asm) · [Pomiary](evidence/color-metadata.json)
- WinCore `0x48FEF8 → 0x490204` wystawia dwie macierze Q14. Caller `0x452476…0x4524E2` kopiuje dziewięć współczynników z `wynik+4/+44` do `CResults+0x68C/+0x6B4` w tej samej kolejności. Makernote nazywa je `SRGBMatrix` i `plainSRGBMatrix`. Różnią się w 128/128 wyników ARC i 120/128 wyników 3A. Konsument statystyk Windows od `0x4954C4` używa plain warunkowo, a od `0x495564` czyta SRGB do innej ścieżki. Poprzedni replay producenta i serializatora potwierdził oba pola w 16 przypadkach. [Kod Windows](evidence/windows-color-consumers.asm) · [Replay macierzy](../../camera-parity-20261113/full-plan/wb-components/verification.json)
- `windows_lsc/original_color_math.h` już zwraca dokładnie `wynik+44` przy pełnym AWB. Most `windows_color` przekazuje plain do ISP40 i publikuje ją przez natywną ścieżkę metadanych. Android osobno przesyła wzmocnienia WB, a ARC liczy własny kolor z RAW. Zachowałem wybór macierzy. Podmiana na pełną SRGB wymaga wiarygodnego przypisania obu transformacji do toru z aktywnym WB Clark. [Transport kolorów](../../android-19/device/msft/talkman/camera/windows_lsc/README.md)

## INFERRED i ryzyko

- `exp_idx` Clark jest roboczym odpowiednikiem indeksu Windows. Osie zależą od strojenia. Most wymaga aktualnego AEC w tej samej sesji, niezerowego SOF, zwykłego trybu tonemap i zgodności aktualnej pary AG/DG z gain AEC w granicach ±6,25%. Okno ważności to 250 ms. SOF źródła statystyk oraz zgodność gain pozwalają kontrolować wejście. Opóźnienie między AEC, kolejką DMI, IRQ i fizyczną klatką pozostaje do zmierzenia. Ryzyko to skok jasności przy przejściu między slotami lub trybami.
- LTM używa indeksu Clark i iloczynu AG×DG. Licznik obejmuje świeże, zakwalifikowane aktualizacje. Stan zeruje się przy stream-off, zmianie sesji/profilu i po utracie aktualnego AEC. Zliczanie zdarzeń i proxy indeksu są decyzjami portu. Eksperyment obejmuje dwa profile tylne z dostawcą `winltm`. Może zmienić rozruch kontrastu i zwiększyć ruch DMI. Diagnostyka czytana z prywatnego cache po powrocie z writera może pokazać dane Clark, bo podmiana dotyczy danych kopiowanych w trakcie wywołania.
- `winsat` interpretuje YBoost jako współczynnik Q7 i interpoluje liniowo w całkowitym gain. Nakłada wspólną skalę na plain CCM, zachowując nominalną luminancję BT.601 i neutralną oś. To ograniczony odpowiednik tej składowej. Windows tworzy zależny od sceny LUT UV. Próba może osłabić chromę już skorygowaną przez Clark lub fabryczny solver koloru. Vibrance i SkinVibrance wymagają selekcji po odcieniu i nasyceniu, której pojedyncza macierz nie obsługuje. Fizyczny konsument LUT UV w wizjerze i funkcja maski skóry pozostają nieustalone.
- `originalWB=1` potwierdza preferowaną drogę macierzy z pełnym AWB. `AWBframe` jest klatką statystyk. Fizyczną kolejność pełnej SRGB, plain i gain WB w torze Clark oraz moment przejścia profil wizjer/snapshot trzeba sprawdzić optycznie. ZSL może korzystać ze wspólnej ścieżki wizjera.

## Łaty i włączenie

| Łata | Właściwość | Wymagania i zakres |
|---|---|---|
| [01 · gamma](patches/01-gamma-aec.patch) | `persist.camera.talkman.wingammaauto=1` | Opcjonalny Gamma44 z `build/isp/` i nowy `libtalkman_windows_gamma.so`. Poprawna temporalna gamma ma pierwszeństwo. Jawny `wingammabase=0…1000` nadal wygrywa w gałęzi bazowej. `wingammabase=-1` dopuszcza indeks AEC. |
| [02 · LTM](patches/02-ltm.patch) | `persist.camera.talkman.winltmalgo=1` | Nagłówek z łaty 01, opcjonalny LTM44, nowy most gamma i istniejące `persist.camera.talkman.winltm=1`. Restart `qcamerasvr` w każdej fazie A/B, ponieważ dostawca ładuje konfigurację przez `pthread_once`. |
| [03 · YBoost](patches/03-yboost-saturation.patch) | `persist.camera.talkman.winsat=1` | Istniejące `wincolor=1`, `ownercolor=1` i ważna dynamiczna odpowiedź koloru. Przy współczynniku równym 1 ścieżka pomija korektę. |
| CCM | istniejące `wincolor` i `ownercolor` | Most już wybiera plain dla sprzętu z osobnym WB. Nie dodałem przełącznika `winccm`. |

Wszystkie nowe właściwości są domyślnie wyłączone. Łaty są tekstowe, a kopie źródeł są w [src](src/). Warianty binarne buduje lokalny [generator](tools/build_isp_hooks.py) z przypiętych SHA-256 prebuiltów v17. Do obrazu laboratoryjnego podstaw pliki z `build/isp/` jako `/vendor/lib/libmmcamera_isp_gamma44.so` i `/vendor/lib/libmmcamera_isp_ltm44.so` wraz z odpowiadającymi mostami z łatek. Recepta v17 nadal wskazuje swoje obecne prebuilty. Unicorn zweryfikował skoki Thumb, argumenty, prologi i powrót do natywnych wejść. Sekcje kodu poza nowymi wejściami, PLT, dane stałe, unwind i dotychczasowe trampoliny gamma porównałem bajtowo. Start dynamicznego loadera w `qcamerasvr` podlega próbie A0. [ABI i sumy ELF](evidence/isp-hooks.json)

## Weryfikacja offline

```bash
bash camera-re4-20261130/tone/tests/native.sh
python3 -B camera-re4-20261130/tone/tools/make_patches.py
```

Pojedyncze źródła C skompilowano dla ARM32 z lokalnego sysrootu. Trzy łaty przeszły `patch -p1 --dry-run --fuzz=0` na bieżącym drzewie, a zastosowanie na osobnej kopii dało te same bajty co `src`. [Wyniki](evidence/test-results.txt) · [Kontrola łatek](evidence/patch-check.txt)

[Dokładny plan A/B na telefon](telefon-AB.md)
