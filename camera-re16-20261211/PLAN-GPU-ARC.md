# Plan: GPU dla analizy i renderu Rich Capture (ARC/Icaros), luka A3

Data: 17.12.2026. Autor: architekt (plan, bez zmian w kodzie). Oznaczenia: **FAKT** = sprawdzone w kodzie, plikach lub logach (podana ścieżka); **HIPOTEZA** = nie zmierzone ani nie udowodnione, wymaga pomiaru.

---

## STRESZCZENIE (dla właściciela)

**Najważniejsze: luka A3 w dokumencie `ROZNICE-APARAT-vs-WINDOWS.md` jest błędnie opisana. GPU już u nas działa.**

- Oryginalny kod Icaros w workerze dostaje od nas atrapę Direct3D 11, która tłumaczy jego polecenia na GPU Adreno przez OpenGL ES. Napisaliśmy to 19.11.2026 (`gamma/private_d3d11_gles.h`, 538 linii) razem z tłumaczeniem 57 oryginalnych shaderów Microsoftu na GLSL (narzędzie HLSLcc, licencja MIT). Wpis w `progress.md` (19.11, pkt 10) opisuje czasy: analiza zdjęcia 13 s (sam CPU) -> 7,5 s (CPU z wątkami) -> 5,0 s (GPU).
- Worker, który dziś robi zdjęcie tyłem (`talkman-icaros-analyzer`, to dowiązanie do `talkman-icaros-gpu`, oraz nowszy `talkman-icaros-direct-analyzer`), zawiera tę warstwę GPU (w plikach binarnych są napisy `D3D11_GLES`, `EGL ES`, `Arc.GpuAlgPipe`). Jest to dokładnie ten potok, który Windows zapisuje w każdym zdjęciu (`Analyzer_Gpu`).
- Wniosek: **nie ma czego "przywracać"**. Wszystkie warianty z zadania, które budują warstwę D3D od zera (DXVK, vkd3d, WineD3D, Mesa), nie mają sensu, bo ta warstwa istnieje i działa, a wymienione projekty są niewykonalne na tym sprzęcie (patrz Opcje).
- Czas zdjęcia (13,6 do 19,3 s do pliku, 6 do 8 s do powrotu podglądu) w niewielkiej części wynika z workera ARC (3,6 do 7,4 s). Reszta to czekanie na RAW, lampa/precapture, konwersje w aplikacji i zapis. Nawet idealny worker nie da "<1 s" jak w Windows, bo Windows po prostu kończy zadanie w tle (to luki A1, A2 i A4).
- Co faktycznie zostaje do zrobienia w obszarze GPU/ARC: (1) zmierzyć, jaka część czasu workera to GPU, a jaka CPU i narzut startu; (2) usunąć koszt zimnego startu (kompilacja shaderów i tworzenie EGL przy każdym zdjęciu); (3) opcjonalnie rozgrzewać kolejny worker z wyprzedzeniem; (4) ograniczyć marnowanie CPU (kręcenie w pętli wątków OpenMP, taktowanie).

| | |
|---|---|
| **Nakład** | E9a 1 dzień (pomiar, w tym jedna sesja z telefonem); E9b 1 do 2 dni; E9c 3 do 5 dni; E9d 1 do 2 dni. Razem około 6 do 10 dni pracy agentów. |
| **Zysk** | **HIPOTEZA**: 0,5 do 1,5 s z ok. 3,6 do 5 s czasu workera Analyzer (zimny start), więcej przy wyłączeniu nadmiarowego CPU i throttlingu. Zysk w czasie "do kolejnego zdjęcia" dopiero w połączeniu z A1/A2/E8. |
| **Zgodność z Windows** | Wszystkie zalecane etapy zachowują wynik **bit w bit** względem dzisiejszego workera (nie zmieniają algorytmu ani shaderów). Test akceptacji to identyczny skrót NV12. |
| **Ryzyko** | Niskie do średniego. Główne: ciepło i RAM przy rozgrzanym workerze, pamięć podręczna binariów shaderów związana ze sterownikiem, brak źródeł workera w drzewie ROM. Nic nieodwracalnego (wszystko za propami, `/vendor` pełny, instalatory z kopią i rollbackiem). |
| **Rekomendacja** | Wariant D: "GPU zostaje, redukcja narzutu" (E9a, E9b, E9d, potem E9c razem z A2). Nie budować nowej warstwy D3D i nie przepisywać kerneli na OpenCL/RenderScript. |

---

## 1. Kontekst: jak to działa dziś (FAKTY)

### 1.1 Łańcuch uruchomienia

1. Aplikacja (`LumiaWindowsArc.java`) lub HAL wysyła paczkę RAW (memfd) do `talkman-icarosd` (`camera/windows_arc/talkman_icarosd.c`, serwis init `talkman-icarosd.rc`, domena SELinux `camera`).
2. Demon dla każdego żądania robi `fork()` i `execl()` workera (`talkman_icarosd.c` ok. linii 328 i 388-392; limit 30 s dla 1 klatki, 240 s dla wieloklatkowych). Worker dostaje: obraz `windows-icaros-mapped.bin` (zrzut Icaros.dll z pamięci Windows, 3,3 MB), `windows-crt-mapped.bin` (msvcr120.dll, 0,7 MB), DCC, NVM, plik fabryczny FE9D oraz wejścia jako `/proc/self/fd/N`.
3. Wybór workera (stałe w `talkman_icarosd.c` linie 151-199): Analyzer = `/vendor/bin/talkman-icaros-analyzer`; HDR = `-hdr`; FnF = `-fnf`. W `Android.mk` te trzy nazwy to dowiązania do jednego pliku `rom/talkman-icaros-gpu`. Przy `arcdirect`/`arclsc`/`arcwin3a` jest używany `talkman-icaros-direct-analyzer` (też GPU, z wyjściem prosto do memfd i siatką LSC). `talkman-icaros-arc` (`ARC_EXE`, ścieżka `--raw-file`) to starszy worker "Default" z napisem `D3D11CreateDevice`, ale bez `D3D11_GLES` (**FAKT** z `strings`); to jedyny wariant bez GPU i nie jest drogą zwykłego zdjęcia z Aparatu.
4. Worker jest **natywnym procesem ARM32 Androida**, który mapuje oryginalne DLL-e Windows (kod ARM Thumb-2 wykonuje się wprost na CPU, bez emulacji). Brakujące API Windows są dostarczone przez prywatne nakładki: `gamma/win32_posix_private.h`, `private_crt_memory.h` (alokator), `private_vcomp.h` (zespół OpenMP), `private_d3d11.h` i `private_d3d11_gles.h`. Główny plik harnessu: `camera-parity-20261113/full-plan/hdr-framework/test_hdr_framework.c`, nakładka GPU: `talkman_icaros_gpu.c` (wybiera potok Analyzer/HDR/FnF po nazwie pliku).

### 1.2 Importy Icaros.dll (sprawdzone narzędziem `scripts/arm-call.sh Icaros.dll --imports`, 101 importów)

- Z **d3d11.dll tylko `D3D11CreateDevice`**. Nie ma DXGI, Direct2D, WIC ani d3dcompiler. Shadery są więc wbudowane jako gotowy DXBC (skompilowany HLSL), nic nie jest kompilowane w locie, a bufor obrazu przechodzi przez własne obiekty D3D (tekstury, widoki SRV/RTV/UAV).
- MSVCR120 (CRT), kilkanaście `api-ms-win-core-*` (czas, wątki, sekcje krytyczne, pliki), VCOMP120 (OpenMP: `_vcomp_fork`, `omp_*`).

### 1.3 Co robi nasza atrapa D3D11 -> GLES (`gamma/private_d3d11_gles.h`)

- EGL pbuffer + kontekst GLES (żądanie 3.2; **HIPOTEZA**: Adreno 418 w tym sterowniku może zgłaszać 3.1, bez znaczenia, bo użyto tylko elementów 3.1), jeden wątek GL, wywołania D3D z innych wątków Icaros są przekazywane synchronicznie (RPC pod mutexem).
- Obsługa: tekstury 2D w 12 formatach (RGBA32F/16F/16, RG, R8/R16/R32F...), NV12 jako dwie płaszczyzny, SRV/RTV/UAV, próbniki, układy wejściowe, `DrawIndexed`, `Dispatch` (compute), `Map/Unmap` z asynchronicznym odczytem przez PBO, przepakowanie stałych buforów D3D na std140, `CopyResource/CopySubresourceRegion/UpdateSubresource`, `ClearRenderTargetView`.
- **Niezaimplementowane**: mieszanie kolorów (`blend enable requested, not implemented` kończy się błędem); `GenerateMips`, `ResolveSubresource`, geometria/tessellacja (nie występują w shaderach, patrz niżej).
- Shadery: `icaros-gpu/extract_dxbc.py` wyciąga bloki `DXBC` z Icaros.dll, `translate.cpp` tłumaczy je offline HLSLcc (rev `3ea1fcd6`, `work/third_party/HLSLcc`, MIT) na GLSL ES 3.10, `gen_table.py` generuje `gamma/icaros_shaders_gles.h`. W trakcie pracy shader jest znajdowany po SHA-256 bajtkodu, który Icaros przekazuje do `CreatePixelShader`, **nic nie jest podmieniane**.
- Inwentarz shaderów (**FAKT**, `icaros-gpu/dxbc/index.json`): 107 wystąpień bloków DXBC, **57 unikalnych**: 81 pixel shaderów SM4.0, 24 vertex shadery SM4.0, **2 compute shadery SM5.0** (`07b2eeda73b41082`, 79 linii GLSL i `9c92444d9a48a8cc`, 25 linii). Praktycznie wszystko to **przebiegi pixel-shaderowe** (pełnoekranowe trójkąty, wyjście do tekstur), nie compute. Największy PS ma ok. 160 linii GLSL. Formaty tekstur: float16/float32/uint16/uint8 oraz NV12.
- Brak pamięci podręcznej binariów programów: w pliku nie ma `glProgramBinary`/`glGetProgramBinary`; shadery są kompilowane przy każdym `CreateShader` (linia 278), a programy linkowane leniwie przy pierwszym rysowaniu (`g_program`, limit 64).
- Wbudowane narzędzia profilowe: `TALKMAN_D3D11_TRACE=1` (log), `=2` (średnia z rzędu środkowego każdego celu), `=3` (czas wątku GL na wywołanie D3D, `D3D11_GLES_PROFILE`, `CALLER_WAIT`, `DRAWSPLIT prepare_ms/draw_ms`). Demon kieruje stdout/stderr workera na `/dev/null` (`talkman_icarosd.c` ok. linii 337), więc **w produkcji tych pomiarów nie ma**; w logach projektu nie znalazłem ani jednego wyniku `D3D11_GLES_PROFILE`/`DRAWSPLIT`.

### 1.4 Wymiary i wyniki pomiarów

| Źródło | Wynik |
|---|---|
| `progress.md` 19.11 (ta sama RAW) | Analyzer CPU 13 s -> CPU z VCOMP 7,5 s -> **Analyzer_Gpu 5,0 s**; HDR 95 -> 21 -> 12,4 s; FnF 31 -> 8,4 s (GPU) |
| `camera-re11.../speed2/phone/20261206-095305/service.log` | Analyzer 3,6 do 3,8 s (`REPLY ... elapsed_ms`), FnF 7,0 do 8,6 s, HDR 14,5 do 15,3 s (próbka temperatury sensora IMX230 41 do 42 °C, ROM v22) |
| `E4-speed-cpu/RAPORT.md` (13.12, 13 prób) | worker Analyzer 4,79 do 7,45 s; CPU użytkownika 4,09 do 6,14 s, **jądro 1,76 do 3,52 s (30 do 36% czasu CPU)**; CPU/ściana 1,22 do 1,30; czas CPU rośnie o 65% dla tej samej pracy (hipoteza throttlingu) |
| `speed2/phone/.../Natural.log` (worker HDR z pomiarem etapów) | pe_crt_map 0,04 do 0,11 s; engine_init **0,41 do 0,72 s**; wczytanie i skrót paczek 0,45 do 0,9 s; **feed klatek 2,2 do 6,7 s, a czas CPU 5,1 do 10,6 s przy czasie ściennym 2,2 do 6,7 s** (wielokrotność, czyli wątki OpenMP zużywają kilka rdzeni) |

Wnioski ostrożne: (1) największa część czasu to praca wewnątrz Icaros (`feed`), a nie start; (2) start (PE, kalibracje, engine_init z EGL i shaderami) to ok. 0,5 do 0,9 s na zdjęcie, **HIPOTEZA**; (3) duży udział czasu jądra (30 do 36%) wskazuje na koszt stron pamięci, mmap/mprotect strzeżonej sterty, odczyty z GPU (kgsl) i kopie 30 MB; (4) powtarzalność pomiarów jest zaburzona temperaturą, więc każda ocena wymaga serii z kontrolą taktowania.

### 1.5 Co NIE jest ustalone (HIPOTEZY)

- Jaka część 3,6 do 5 s Analyzera to GPU (rysowanie, odczyt z GPU), a jaka kernele CPU Icaros (w repozytorium istnieją oryginalne CPU-wzorce `bm3d`, `detail`, `sharpen`, `gamma`, `math`, więc **część potoku Analyzer_Gpu jest na CPU także w Windows**, jak opisuje `gamma/CONTINUATION.md`).
- Ile trwa ten sam Analyzer_Gpu w Windows (brak śladu czasowego; E4 raport: "Brakuje zsynchronizowanego śladu Windows").
- Czy wyjścia GPU z Adreno przez GLES są zgodne co do bitu z Adreno przez D3D w Windows (nie mamy wyniku GPU z Windows, tylko pełne pary Windows RAW+JPEG z `camera-parity-20261113/full-plan/raw-captures/public-DNG-original-rear16`, więc zgodność tego węzła porównujemy z CPU-wzorcem i z końcowym JPEG, nie z wynikiem pośrednim GPU).
- Poprawka dla wymiarów z zadania: **SoC to MSM8992 (Snapdragon 808) i GPU Adreno 418, nie 430**. Źródło: `vulkan/README.md`, `device.mk`, `private_d3d11_gles.h`.

### 1.6 Stan sprzętu i sterownika (FAKT)

- Vulkan: Adreno 418, `apiVersion 1.0.49`, instancja 1.1 zwraca `VK_ERROR_INCOMPATIBLE_DRIVER` (`vulkan/README.md`, `vintf-plan.txt`). Brak AHardwareBuffer w tym sterowniku. W ROM wyłączony (`ro.hwui.use_vulkan` nieustawione).
- OpenCL: `vendor/lib/libOpenCL.so` jest w `proprietary-blobs.txt` (linia 493) i w `vendor/msft/talkman/proprietary/vendor/lib/`. Wersja OpenCL i działanie w procesie `camera` **niezbadane** (HIPOTEZA: embedded profile 1.1/1.2).
- RenderScript: `libRSDriver_adreno.so`, `librs_adreno.so`, `libllvm-*`, `libCB.so` obecne. RenderScript jest przestarzałe od Androida 12 (HIPOTEZA co do wsparcia w LOS 19.1, nie sprawdzałem).
- `/vendor` jest praktycznie pełny (`progress.md` 19.11 pkt 10): nowe pliki wgrywać z deletem i weryfikacją sha256, pamięć podręczną trzymać w `/data`.
- **Źródła workera nie są w drzewie ROM**: w `device/msft/talkman/camera/windows_arc/rom/` leżą tylko gotowe binaria (`talkman-icaros-gpu`, `-direct-analyzer`, `-hdr-pair`, `-temp-gpu`, `-arc`). Źródła są rozproszone po katalogach rund (`camera-parity-20261113/full-plan/hdr-framework`, `camera-re9-20261204/temp2`, `E1-arc-still/build-direct-analyzer.sh`, który łata kopie w locie). To ryzyko odtwarzalności i warunek wstępny każdego etapu poniżej.

---

## 2. Opcje (ocena wariantów z zadania, plus wariant faktyczny)

### Opcja A. Nowa implementacja d3d11 nad Vulkan lub GLES (DXVK, vkd3d-proton, WineD3D, Mesa)

| Projekt | Ocena |
|---|---|
| **DXVK** (zlib) | **Niewykonalne.** Wymaga Vulkan 1.1 lub nowszego i sporo rozszerzeń; Adreno 418 daje 1.0.49. DXVK jest zbudowany jako DLL Windows i działa na Wine (ntdll/kernel32), a my mamy własne minimalne środowisko PE bez Wine; docelowo x86/x86_64, nie ARM32 Androida. |
| **vkd3d / vkd3d-proton** (LGPL-2.1) | Jak wyżej (D3D12 i Vulkan 1.1+). Warto jedynie `vkd3d-shader` jako **narzędzie offline** DXBC -> SPIR-V, gdyby kiedykolwiek powstał backend Vulkan; do GLES nie pasuje. |
| **WineD3D** (LGPL-2.1) | Wymagałby całego Wine (kilkaset tysięcy linii) na ARM32 Androidzie; D3D11 w WineD3D działa przez GL desktopowy 4.x, nie GLES. Nakład i ryzyko nieproporcjonalne, wynik gorszy od tego, co już mamy. |
| **Mesa Freedreno/Turnip** (MIT) | Turnip (Vulkan) obsługuje tylko Adreno 6xx i nowsze; a4xx ma w Mesie tylko sterownik OpenGL (Freedreno) i wymaga jądra DRM/msm, którego nasze jądro 3.x Qualcomma nie używa. Zastępowałoby działający sterownik Adreno gorszym i bez zysku. (Wiedza ogólna, **do weryfikacji**.) |

Wniosek: żaden z tych projektów nie jest potrzebny ani możliwy. **Roli "d3d11 nad GLES" nie ma już kto implementować, bo to jest zrobione** (`private_d3d11_gles.h`). Licencje: HLSLcc (MIT) jest już użyty, nasz kod nie dziedziczy LGPL, żadnych nowych zależności nie dodajemy.

### Opcja B. Offline: wyciągnięcie DXBC, translacja do GLSL/SPIR-V, własny mały backend

To jest dokładnie to, co **już zrobiono** (`extract_dxbc.py`, `translate.cpp`, `gen_table.py`, `private_d3d11_gles.h`). Możliwe rozszerzenie: drugi backend Vulkan 1.0 (DXBC -> SPIR-V przez vkd3d-shader). Nie zalecane teraz: ten sam sterownik, ta sama GPU, brak dowodu, że narzut leży w GLES; Vulkan 1.0.49 na Adreno 418 jest mało sprawdzony (zrobiono tylko testy rysowania i kopiowania w `vulkan/`).

### Opcja C. Przepisanie gorących kroków na OpenCL/RenderScript

- **NIE 1:1 z Windows.** Windows uruchamia na CPU (Icaros, ARM Thumb-2, OpenMP) te kroki, które na GPU nie są; zastąpienie ich własnym kodem zmienia kolejność działań zmiennoprzecinkowych i wyniki. Wymaga też nowych testów PSNR, bo nie ma bitowego odniesienia.
- Odbiega od celu projektu (1:1). Jeśli kiedykolwiek, to jako **osobny, domyślnie wyłączony tryb "szybki"** po pełnym pomiarze, z progiem PSNR (propozycja: Y >= 60 dB, maks. różnica <= 1 LSB w 8 bitach; próg do uzgodnienia z właścicielem).
- Dowód potrzeby: dziś nie wiemy, które kroki są gorące (patrz 1.5). Bez tego to zgadywanie.

### Opcja D (rekomendowana). GPU zostaje; zmniejszamy narzut wokół niego

1. Zmierzyć dokładny podział czasu (GPU, CPU, start, jądro) na prawdziwym telefonie dla dokładnie tej samej RAW.
2. Zimny start: pamięć podręczna binariów programów GL (`glProgramBinary`) w `/data`, usunięcie zbędnej pracy diagnostycznej (haszowanie paczek, jeśli jest w produkcyjnym workerze).
3. Rozgrzewanie z wyprzedzeniem: po zakończeniu zdjęcia (lub przy starcie podglądu) demon startuje **jednorazowego** workera, który wykonuje mapowanie PE, wczytanie kalibracji i `engine_init` z EGL, po czym blokuje się na łączu w oczekiwaniu na paczkę. Zachowuje to zasadę "świeży proces na zdjęcie" (brak narastania stanu, izolacja błędów, powód z komentarza w `talkman_icarosd.c`), a ukrywa zimny start. To pierwszy krok do A2 (stały worker).
4. CPU: ograniczyć aktywne oczekiwanie w `private_vcomp.h` (kręcenie w pętli zamiast futex po krótkim czasie), ustawić powinowactwo do rdzeni A57 (4 i 5) dla workera i wątku GL, rozważyć podbicie taktowania na czas zdjęcia przez istniejący HAL zasilania (`power/HintConfig.*` ma kontrolę `gpu_*_pwrlevel` i boost).
5. Bez zmiany algorytmu, shaderów i wyjścia; test akceptacji: identyczny skrót wyjścia NV12.

### Opcja E. Zostawić CPU (bez GPU) + NEON/wątki

Odrzucone: wg własnych pomiarów GPU jest szybsze od najlepszego CPU o ok. 33% (5,0 wobec 7,5 s) i wierniejsze Windows (`Analyzer_Gpu`, 110 z 110 zdjęć Windows w próbie, `scene-fixes/RAPORT.md`). Kernele Icaros są już skompilowane przez Microsoft z instrukcjami ARM/NEON; "NEON" oznaczałoby przepisanie ich, czyli to samo co opcja C.

---

## 3. Rekomendacja

**Opcja D.** Uzasadnienie: (1) GPU w ścieżce Icaros już jest i zgadza się z potokiem Windows, więc nie ma zysku w jego powtórnym wdrażaniu; (2) wszystkie etapy D zachowują wynik bit w bit, więc są zgodne z celem 1:1 i dają się zweryfikować prostym skrótem; (3) główny wyrażony brak w porównaniu z Windows to architektura (stały proces w tle, ZSL, sprzętowy JPEG), nie obecność GPU; (4) najtańszy wymierny zysk to koszt zimnego startu i marnowane cykle CPU, które można zmierzyć i usunąć bez zmiany wyniku; (5) decyzję o dalszych krokach (opcja C) odkładamy do czasu pomiaru podziału czasu.

**Wymagana poprawka dokumentacji** (propozycja dla koordynatora, nie zmieniałem plików): wiersz A3 w `ROZNICE-APARAT-vs-WINDOWS.md` i opis "Zdjęcie Rich Capture" w `RAPORT-STANU-APARATU-20261214.md` mają mówić: "analiza ARC na GPU (D3D11 -> GLES, shadery oryginalne), CZĘŚCIOWO; narzut zimnego startu i CPU nie zmierzony". Wiersz 26 w `LUKI.md` już poprawnie wspomina `D3D11_GLES` jako zimny start.

---

## 4. Plan etapów (E9...)

Wspólne zasady dla wszystkich etapów (jak `rear-fix/codex-stages/COMMON.md`): każda zmiana za propem `persist.vendor.camera.talkman.re16.<nazwa>` (domyślnie 0), kopie plików do `orig/` etapu, RAPORT.md na bieżąco, aktualizacja `LUKI.md`, regresje `codex-p2`, `neon-p3`, `front-colour-start` muszą przejść, narzędzia Windows bez telefonu: `w10m-emulator-20261214/README.md` (ścieżka A Unicorn: `run-camera.sh`, `scripts/arm-call.sh`; ścieżka B SDK x86 w QEMU, tylko UI/system, bez Icaros). Operacje na telefonie (wgrywanie, pomiary) wykonuje koordynator lub właściciel, nie wykonawcy offline.

### E9a. Porządek źródeł i pomiar podziału czasu (warunek wstępny)

- **Cel:** (1) jedno miejsce w drzewie na źródła workera GPU, odtwarzalna budowa tych samych binariów (skróty z `rom/`); (2) prawdziwy podział czasu Analyzer_Gpu: GPU / CPU / start / jądro.
- **Wejścia:** `camera-parity-20261113/full-plan/hdr-framework/{test_hdr_framework.c,talkman_icaros_gpu.c}`, `gamma/{private_d3d11_gles.h,private_vcomp.h,private_crt_memory.h,win32_posix_private.h,icaros_shaders_gles.h,sha256_private.h}`, `camera-re9-20261204/temp2/...`, `E1-arc-still/build-direct-analyzer.sh`, `arc-service-9641-20261122/build.py`, gotowe `rom/*`.
- **Praca offline:** (a) skrypt budujący `talkman-icaros-gpu` i `-direct-analyzer` z jednego miejsca; test: wynik rozkłada się bajtowo identycznie jak `rom/*` lub różnice wyjaśnione; (b) klasyfikacja 57 shaderów (stały wejściowy układ, wejścia/wyjścia, formaty) z `icaros-gpu/glsl/*.bind`, żeby wiedzieć, jakie przebiegi to są (demosaic, ton, skalowanie itd., na podstawie nazw rejestrów i formatów); (c) wersja workera z pomiarem (`TALKMAN_D3D11_TRACE=3` plus znaczniki etapów jak `ARC_BENCH` z `speed2`), ale **bez haszowania paczek** i bez zmian wyniku.
- **Praca z telefonem (koordynator):** powtarzalny odtwarzacz: zapisana paczka (`persist.camera.talkman.arcdump`, `/data/vendor/camera/arc-dump-rear.packet`) uruchamiana ręcznie przez `adb shell` z `TALKMAN_D3D11_TRACE=3`; 10 uruchomień z chłodzeniem między próbami; zapis `scaling_cur_freq`, temperatury, `/proc/<pid>/task/*/stat`, `strace -c` lub `simpleperf` (jeśli dostępne) dla czasu jądra; zajętość GPU (`/sys/class/kgsl/kgsl-3d0/gpubusy`).
- **Akceptacja:** raport z podziałem czasu (mediana i p90), lista 5 najdroższych wywołań D3D/GL i 5 największych składników czasu jądra; hipotezy z 1.4 potwierdzone lub obalone; stały skrót wyjścia NV12 w 10 uruchomieniach (test determinizmu GPU: jeśli różne, to etapy E9b i dalsze nie mogą używać skrótu jako testu akceptacji i trzeba wprowadzić próg PSNR).
- **Weryfikacja:** `sha256sum` NV12 (10/10 identycznych), tabela etapów, porównanie z `ARC_STAGE worker_ms user_us sys_us`.
- **Wykonawca:** część offline Sonnet (`developer`), pomiary na telefonie: koordynator. Codex niepotrzebny.
- **Zależności:** brak (może ruszyć od razu). Niezależne od E8, ale pomiar końcowy czasu zdjęcia (od migawki do pliku) trzeba po zakończeniu E8 powtórzyć.

### E9b. Zimny start: pamięć podręczna binariów shaderów i zbędny narzut

**F3 · [pomiar offline](rear-fix/codex-stages/F3-dng-pomiar/RAPORT.md)** Mediany z 10 uruchomień FA/A. 30 kompilacji + 22 linkowania zajęły 26,58/26,91 ms, EGL 27,63/28,75 ms. NV12 zgodny z F1b w 20/20 prób. W osobnej próbie na każdą kamerę Mesa zgłosiła jeden format binarny. Do końca init wykonano 30 kompilacji i 0 linkowań. Wszystkie 22 programy podlinkowano później. Mierzyć cache także po init i sprawdzić formaty na Adreno.

- **Cel:** skrócić `engine_init` i pierwsze rysowania przez zapisanie linkowanych programów GL (`glGetProgramBinary`/`glProgramBinary`, rozszerzenie rdzenia ES 3.0) w pliku w `/data/vendor/camera/...`, kluczowanym sumą SHA-256 źródła GLSL i napisami `GL_RENDERER`, `GL_VERSION`; unieważnianie przy zmianie sterownika; opcjonalnie rozgrzanie wszystkich 57 shaderów na raz. Do tego usunięcie lub zbramkowanie diagnostyki w produkcyjnym workerze (hash, zrzuty) o ile E9a to potwierdzi.
- **Pliki:** `private_d3d11_gles.h` (linie 278, 333-337, 419), harness, `sepolicy/hal_camera.te` (zapis do katalogu pamięci podręcznej), propy.
- **Zależności:** E9a (kolejność i pomiar bazowy). Wymaga potwierdzenia, że sterownik wspiera `GL_NUM_PROGRAM_BINARY_FORMATS > 0` (sprawdza E9a).
- **Akceptacja:** (1) wyjście NV12 identyczne bit w bit względem E9a z zimną i z ciepłą pamięcią podręczną; (2) przy uszkodzonym/nieaktualnym pliku pamięci podręcznej wynik i kod wyjścia bez zmian (cichy powrót do kompilacji); (3) zmierzony zysk `engine_init` (cel: obniżenie o co najmniej 30%, **HIPOTEZA**; jeśli zysk < 10%, wycofać); (4) brak wzrostu błędów `D3D11_GLES_ERROR`.
- **Weryfikacja:** 10 uruchomień przed/po, kasowanie pamięci podręcznej między seriami; test z obciętym i zmodyfikowanym plikiem; skróty NV12.
- **Wykonawca:** Codex medium po 19.12 ok. 9:00 (zadanie zamknięte, jedno miejsce kodu) albo Sonnet `developer` wcześniej; Neon od 18.12 ok. 18:20 jako alternatywa. Przegląd: `reviewer`.
- **Ryzyko:** zapis do `/data` pod domeną `camera`; pamięć podręczna związana ze sterownikiem; /vendor pełny (nie dotyczy, bo pamięć podręczna w `/data`).

### E9d. CPU: kręcenie wątków, powinowactwo, taktowanie

**F3 · [pomiar offline](rear-fix/codex-stages/F3-dng-pomiar/RAPORT.md)** Feed (mediany 11,17/17,38 s FA/A, p90 11,33/17,49 s) dominuje w emulacji jednowątkowej. W osobnym śladzie Mesa najwięcej czasu zajęło glDrawElementsBaseVertex (698/1314 wywołań, 474/713 ms FA/A). Są to czasy wywołań hosta. Nie wynika z tego koszt aktywnego oczekiwania ani zysk z A57. Zebrać równocześnie user_us, sys_us, temperatury i maski TID na urządzeniu.

- **Cel:** zmniejszyć zużycie CPU i czas jądra bez zmiany wyniku. Zakres: (a) `private_vcomp.h`: po krótkim aktywnym oczekiwaniu przejście na `futex`/zmienną warunkową (wyniki z VCOMP już bitowo jak 1 wątek, wg `progress.md`); (b) powinowactwo workera i wątku GL do A57 (rdzenie 4 i 5) lub użycie klasy `foreground`/`top-app`-podobnej, jeśli E9a potwierdzi, że worker działa na A53; (c) podbicie taktowania na czas zdjęcia przez istniejący HAL zasilania (`power/HintConfig`), zakres do uzgodnienia z właścicielem (ciepło 49,5 °C wg RAPORT-STANU); (d) jeśli czas jądra pochodzi ze strzeżonej sterty (mmap/mprotect), zamiana na alokator produkcyjny (`PRIVATE_FAST_CRT` już jest, więc E9a ma wskazać, co jeszcze).
- **Zależności:** E9a (bez danych nie wiadomo, co zmieniać). Pokrywa się z luką A6 (rdzenie A53 demona aparatu): jedna zmiana w `init.talkman.camera.rc` i pomiar powinny być rozważone razem.
- **Akceptacja:** NV12 bit w bit jak w E9a; czas CPU workera (user+sys) spada o co najmniej 20% (**HIPOTEZA**) lub czas ścienny spada o co najmniej 10%; brak wzrostu temperatury na serii 10 zdjęć z rzędu; brak regresji podglądu (FPS podglądu przy trwającym zdjęciu).
- **Weryfikacja:** seria 10 zdjęć z rejestracją `scaling_cur_freq` i temperatury; `top -H` przed/po.
- **Wykonawca:** Sonnet `advanced-developer` (wątki, planowanie) lub Codex high; zmiany init/power: koordynator z zatwierdzeniem właściciela.

### E9c. Rozgrzany jednorazowy worker (pierwszy krok A2)

**F3 · [pomiar offline](rear-fix/codex-stages/F3-dng-pomiar/RAPORT.md)** 0x100b7c98 poprzedza wczytanie RAW. Na hoście start, PE, kalibracje i init zajęły razem medianowo 0,450/0,479 s FA/A (p90 0,474/0,494 s), w tym start Pythona. Rozgrzewać do granicy odczytu pakietu tylko po pomiarze RAM i kosztu na urządzeniu.

- **Cel:** ukryć zimny start (PE, kalibracje, `engine_init`, EGL) przez przygotowanie następnego workera z wyprzedzeniem. Worker startuje i czeka na dane na gnieździe lub potoku; przy żądaniu demon przekazuje mu deskryptory paczek i parametry (HDR config, LSC, wyjście itd.), po wykonaniu worker kończy się, a demon od razu uruchamia kolejnego (jeśli aparat nadal aktywny). Świeży proces na zdjęcie zostaje, więc nie ma narastania stanu (powód z komentarza w `talkman_icarosd.c`).
- **Wejścia:** `talkman_icarosd.c` (`run_pipe_z`, linie 300-420, parametry przekazywane dziś przez `execl` i środowisko: `TALKMAN_ARC_LSC_FD`, `TALKMAN_ARC_OUTPUT_FD`, `TALKMAN_HDR_CONFIG`, `TALKMAN_ARC_WIN_3A`, `TALKMAN_ARC_INPUTS`, `TALKMAN_ISP_DG_Q8`, temperatura IMX230), harness (`test_hdr_framework.c`: podział na fazę przygotowania i fazę zdjęcia). Ograniczenie: `engine_init` oraz zadania Icaros zależą od parametrów (`Settings.AwbMode`, `ProcessingComplexityLevel` itd., ustawianych w `Write_Task`), więc rozgrzewamy tylko to, co od nich nie zależy (PE, DCC, NVM, FE9D, EGL, shadery), a `Write_Task` i `FeedImage` robimy po otrzymaniu żądania. **Do potwierdzenia w E9a**, czy `engine_init` Icaros (`0x100b7c98`) nie zależy od danych zdjęcia.
- **Zależności:** E9a i E9b (bez nich nie wiemy, co rozgrzewać); **zbiega się z lukami A2 i A1** (stały worker i ZSL) i z **E8** (sprzętowy JPEG): wszystkie modyfikują `talkman_icarosd.c` oraz `LumiaWindowsArc.java`/`ImageSaver.java` w łatce APK E4. Kolejność: E8 (w toku) -> scalenie łatek APK (`scene-fixes`, `dngwin`, E4) -> E9c. Dwóch wykonawców nie edytuje tych plików jednocześnie.
- **Akceptacja:** (1) NV12 bit w bit jak jednorazowy worker, dla Analyzer, FnF i HDR; (2) żądanie wysłane do rozgrzanego workera kończy się w czasie krótszym o zmierzony koszt startu (cel: -0,5 do -1,0 s, **HIPOTEZA**); (3) gdy rozgrzany worker zginął lub wygasł (limit bezczynności np. 60 s, wyłączenie po `onPause` aparatu), demon bez zmian przechodzi na zwykłe `fork+exec`; (4) RAM: pomiar `maxrss` bezczynnego workera i brak zabijania przez LMK; (5) brak dodatkowego CPU w bezczynności (0% w `top`); (6) brak wycieku deskryptorów po 50 zdjęciach.
- **Weryfikacja:** 50 zdjęć z rzędu, skróty NV12, `ARC_STAGE`, logi z rozgrzaniem, test zabicia workera w trakcie rozgrzewania, test zdjęcia po 5 minutach bezczynności, pomiar RAM (`dumpsys meminfo`) i temperatury w bezczynności.
- **Wykonawca:** Sonnet `advanced-developer` lub Codex high (zmiana wieloplikowa: demon + harness + propy); przegląd Codex review lub `reviewer`; testy w telefonie koordynator.
- **Ryzyko:** wzrost RAM i ciepła przy rozgrzanym workerze (decyzja właściciela, patrz 5); uruchomienie GL w procesie nasłuchującym obok podglądu (rywalizacja o GPU z kompozytorem, zmierzyć klatki podglądu); `fork` po utworzeniu wątku GL jest niedozwolony, dlatego proces rozgrzany jest uruchamiany przez `exec`, nie klonowany.

### E9e (warunkowy, domyślnie NIE robić). Przepisanie gorących kerneli CPU

- Uruchamiamy tylko, jeśli E9a pokaże, że kernele CPU (nie GPU i nie start) dominują oraz E9b-E9d nie dały wymaganego czasu, a właściciel zgodzi się na tryb **NIE 1:1 z Windows** (propy domyślnie 0).
- Zakres: wybrany kernel jako NEON lub OpenCL (zbadać `libOpenCL.so` na Adreno 418: wersja, `cl_khr_*`), próg zgodności z oryginałem (propozycja PSNR Y >= 60 dB, maks. różnica <= 1 LSB), notatka w `LUKI.md`.
- **Wykonawca:** Codex xhigh lub `expert`. Nakład 3 do 6 dni, wynik niepewny.

### Podsumowanie harmonogramu wykonawców

| Etap | Zależy od | Kiedy | Wykonawca |
|---|---|---|---|
| E9a offline + pomiar | brak | od zaraz (Sonnet), pomiar po zgodzie właściciela | Sonnet `developer`; koordynator na telefonie |
| E9b | E9a | po 18.12 18:20 (Neon) lub 19.12 9:00 (Codex medium) | Codex medium albo Neon |
| E9d | E9a | równolegle z E9b, ale inne pliki (`private_vcomp.h`, init) | Sonnet `advanced-developer` lub Codex high |
| E9c | E9a, E9b, E8, scalenie łatek APK, A2 | po 19.12 9:00 | Codex high lub Sonnet `advanced-developer` |
| E9e | wyniki E9a-E9d i zgoda | opcjonalnie | Codex xhigh / `expert` |

E9b i E9d dotykają różnych plików (`private_d3d11_gles.h` wobec `private_vcomp.h`/init), więc mogą iść równolegle, o ile wspólny `test_hdr_framework.c` edytuje tylko jedna osoba.

---

## 5. Zależności od innych luk i etapów

- **E8 (sprzętowy JPEG, w toku):** niezależny technicznie, ale ten sam fragment aplikacji (`LumiaWindowsArc.java`, UV, JPEG, EXIF, ok. 1,0 s w tabeli E4) i końcowy pomiar czasu zdjęcia. E9c nie startuje przed scaleniem E8 z łatkami APK.
- **A1 (ZSL) i A2 (stały worker):** E9c jest tylko pierwszym krokiem A2. Prawdziwie stały worker (jeden proces na wiele zdjęć) wymagałby analizy stanu Icaros po zadaniu (powód "świeżego procesu": brak narastania stanu strzeżonej sterty), czego tu nie planuję. A1 nie zmienia pracy workera, tylko to, co dostaje.
- **A4 (JPEG sprzętowy) = E8.**
- **A6 (demon aparatu na A53):** pokrywa się z E9d (powinowactwo CPU). Decyzja w jednym miejscu.
- **E1/E4 (łatki APK):** niezainstalowane na telefonie (APK 9660). Pomiary bazowe E9a robić na tym samym APK i z tymi samymi propami, które zostaną użyte po zmianach.

---

## 6. Ryzyka, rzeczy nieodwracalne, decyzje użytkownika

**Ryzyka**
- Rozproszone źródła workera (1.6): bez E9a nie da się odtworzyć binariów, a każda zmiana workera to ryzyko niezgodności z dziś działającym `rom/*`. Utrata drzewa rund oznacza utratę możliwości budowy.
- Niedeterminizm GPU: jeśli GLES na Adreno daje różne wyniki w kolejnych uruchomieniach (np. kolejność sumowania w shaderach), test "bit w bit" się nie sprawdzi i trzeba przejść na próg PSNR. E9a to sprawdza pierwsze.
- Pamięć podręczna binariów zależy od sterownika (po aktualizacji ROM trzeba ją unieważnić); błędny plik nie może blokować zdjęcia.
- Rozgrzany worker: RAM (HDR do ok. 335 MB `maxrss`, Analyzer niezmierzony), ciepło (49,5 °C zgłoszone wcześniej), rywalizacja o GPU z podglądem i HWUI.
- Powiązanie z kodem Windows: oryginalny `Icaros.dll` i `msvcr120.dll` zostają **lokalnie** (pliki Microsoftu `windows-*-mapped.bin` są wyjmowane z własnego telefonu przy budowie, nie są w repozytorium publicznym); ten plan nie wprowadza nowych plików Microsoftu. Tablica `icaros_shaders_gles.h` zawiera GLSL wygenerowany z shaderów Microsoftu, więc **nie powinna trafić do publicznego repozytorium** (kwestia do sprawdzenia przy publikacji `talkman-public-release`).
- Pomiary i próby na telefonie wpływają na temperaturę i wyniki (zob. wzrost czasu CPU o 65% w E4).

**Kroki nieodwracalne**
- Brak w tym planie. Wgrywanie plików do `/vendor` ma rollback (kopia, usunięcie przed zapisem, sha256) i jest wykonywane przez koordynatora. Zmiany SELinux (zapis pamięci podręcznej) wymagają przebudowy polityki i są ryzykowniejsze niż same binaria (jak w pakiecie E1-E5).

**Decyzje właściciela**
1. Czy poprawić opis A3 i wiersze w raportach (patrz Rekomendacja).
2. Czy dopuścić rozgrzewanie workera przy otwartym aparacie (RAM i ciepło) oraz limit bezczynności.
3. Czy dopuścić podbicie taktowania na czas zdjęcia (ciepło).
4. Czy dopuścić tryb "szybki" NIE 1:1 (E9e); domyślnie nie.
5. Zgoda na sesję pomiarową na telefonie i wybór sceny (zob. `SCENA-TESTOWA.md`).

---

## 7. Największe niewiadome (do E9a)

1. Rzeczywisty podział czasu Analyzer_Gpu (GPU / kernele CPU Icaros / start / jądro): w produkcji nie ma pomiarów.
2. Czy zimny start (`engine_init` i EGL) to rzeczywiście 0,4 do 0,7 s dla workera Analyzer (zmierzone tylko dla HDR) i ile z tego zjada kompilacja shaderów.
3. Czy `GL_NUM_PROGRAM_BINARY_FORMATS` > 0 na Adreno 418 oraz czy `glProgramBinary` daje zysk.
4. Co powoduje 30 do 36% czasu jądra (strzeżona sterta PE, kgsl, kopie 30 MB, błędy stron).
5. Czy wynik GPU jest deterministyczny z uruchomienia na uruchomienie i jak blisko jest Adreno-D3D z Windows.
6. Ile trwa ten sam Analyzer_Gpu w Windows (brak śladu), więc nie wiemy, jaka część różnicy A2 to w ogóle ARC.
7. Wpływ throttlingu (CPU +65% dla tej samej pracy w serii 13 prób).
