# F2 — kolejka 1:1, poziom 1 (proste punkty 1–4 z KOLEJKA-1do1.md)

Najpierw przeczytaj ../COMMON.md (zasady, build, regresje, emulator ścieżki A/B) i camera-re16-20261211/KOLEJKA-1do1.md. Graf: z $PROJECT `graphify query "..."` przed grep.
Drzewo zawiera już F1 i F1b (nie cofaj ich zmian). OFFLINE: bez adb, flashowania, commitów. Kopie przed edycją do F2-poziom1/orig/. RAPORT.md po polsku dopisywany po każdym punkcie. Testy wymagające telefonu NIE blokują pracy: opisz je i dopisz do sekcji „Testy odłożone” w KOLEJKA-1do1.md.

## Punkty (po kolei)
1. **Dokumentacja A3**: w camera-re16-20261211/ROZNICE-APARAT-vs-WINDOWS.md i w raporcie stanu popraw wpis A3 — ARC działa na GPU (prywatna warstwa D3D11→GLES, 57 shaderów DXBC przez HLSLcc; dowód: PLAN-GPU-ARC.md i replay F1b-front-turkus). Zaktualizuj też stan luk 30/I1 (F1b), D3/off=000 i D1/awbmode5 (F1).
2. **C1**: `windows_aec/aec_live.c:260` ma `preview_control=1` na sztywno; Windows używa `controls={1,0}` (AWB wewnątrz AEC). Ustal z dekompilacji/Unicorna, co dokładnie znaczą oba wpisy i kiedy Windows podaje 0. Popraw jako błąd portu (bez propa, jeśli dowód jest jednoznaczny; inaczej `re16.aecawbctl`, domyślnie 0). Test hosta / replay Unicorn na zapisanych statystykach (phone/scene-1217, scene-1213).
3. **I2**: zastąp heurystykę `frontstart`/`rearstart` licznikiem Windows `winstartdrop` (gotowy z E2-front-start, test-winstartdrop.sh). Zachowaj prop dla starego zachowania tylko jeśli potrzebny do A/B; opisz „1:1 / NIE 1:1”.
4. **A6** (część offline): `qcamerasvr`/demony aparatu są przypięte do 3 rdzeni A53 (luka 35). Znajdź, skąd (init .rc, cpuset, task_profiles, writepid), i przygotuj zmianę pozwalającą użyć rdzeni A57 tylko na czas pracy aparatu, za propem `re16.camcpu` (domyślnie 0). Pomiar czasu/temperatury → „Testy odłożone”.
Punkt 5 (propy produkcyjne) i 6 (testy) pomijasz — czekają na właściciela.

## Wyjście
Build zmienionych modułów (COMMON; przy błędzie Soong socket — Ninja z istniejącego grafu), run-checks.sh F2 + regresje z COMMON + F1 + F1b + E5 + E8. RAPORT: per punkt przyczyna z dowodem, poprawka, prop, 1:1 czy nie, moduły + sha256 (16 zn.), oczekiwane logi, test telefonu. Na końcu „STAN ETAPU”.
