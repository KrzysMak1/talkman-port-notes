# W5 — ciemniejsza scena: AF ustawia ostrość → jasność miga kilka razy → ostrość się rozjeżdża → AF od nowa

Wykonawca: kolejny wolny (Neon gemini-4-neon-high / Codex gpt-6.3-astra po 24.12 / Sonnet w agy po 26.12). **Priorytet właściciela 19.12: zbadać w Windows i poprawić — robi się zaraz po W2 (przed W4/W3).** Jeśli W4 jeszcze nie ruszył, W5 ma pierwszeństwo w plikach `windows_af/**`.
Katalog roboczy: $WORK. Zasady: `../../COMMON.md`, `rear-fix/LOCKS.md`, build pod
`flock $WORK/.android-build.lock`, bez adb/telefonu (testuje Opus), bez commitów, nie cofać F1–F11/N1–N6b/W1–W4.
Graf: z $PROJECT `graphify def/callers` przed grep. Emulacja Windows: pamięć „windows-emulation-tools”.

## Objaw (właściciel, „znany problem”, był przed 19.12)
Tył skierowany na ciemniejszy obszar: AF ustawia ostrość, następnie jasność podglądu miga kilka razy, ostrość się rozjeżdża, AF próbuje jeszcze raz.

## Dowód (`camera-re16-20261211/phone/AEDARK-20261219.{logcat,dmesg,props}.txt`; zegar telefonu ~10 min za PC, sesja od 22:18:28)
- Start sesji: AEC nie zbiega (`NATIVE_AEC_SOF … settled=0`, gain 1.15→2.5, ISO skacze 214→15→48→91), a CAF startuje już w klatce 7
  (`ORIGINAL_AF_BEGIN mode=continuous frame=7`), `ORIGINAL_AF_AEC … converged=0`, lux spada 161→58 w ~0,5 s.
- `NATIVE_CAF_RETRIGGER … source=NIPS` 13× w ~2 s (state 1↔6), soczewka 901→924→896→858→795→869→918→948→933→898, dopiero `ORIGINAL_AF_SETTLED frame=80`.
- Logi AE/AF są rzadkie (dławione) — brak pełnego śladu samego migania; `RE16_YBOOST applied=1` z rosnącym `totalQ8` (332→486) w tej samej
  chwili (yboost włączony na stałe 19.12 — sprawdź, czy nie dokłada wahań jasności, choć problem był wcześniej).
- Propy (stan stały 19.12): `phone/props-stale-20261219.txt` (yboost, la40frame, wbcap, nativemodes=1, arcwin1to1, …; `windowsae`, `windowscaf`, `afregions`).

## Do zrobienia
0. **Najpierw Windows (obowiązkowo, dowód adresami):** jak Windows 10 Mobile na Lumii 950 zachowuje się w tej samej sytuacji —
   ReVa/Ghidra na `qccamisp8992.sys`, `qccamcore8992.sys`, `LumiaDeviceMFT.dll` (+ DCC 0AEACA05: bloki CAF/AEC/NIPS): kiedy CAF może wystartować
   (warunek AEC converged/settled, licznik stabilnych klatek, próg zmiany luminancji), jak NIPS/scene-change odróżnia zmianę jasności od zmiany
   sceny (normalizacja metryki ostrości, histereza, okno czasowe), jak AEC w słabym świetle tłumi oscylacje (krok, histereza, prędkość zbiegania).
   Gdzie się da — zweryfikuj emulacją (Unicorn ścieżka A / QEMU SDK ścieżka B, pamięć „windows-emulation-tools”) na wektorach z logu.
   Wynik: tabela „Windows (adres, warunek, stałe) vs nasz port (plik:linia)” w RAPORT i poprawka 1:1 tam, gdzie się da.
1. Hipotezy do sprawdzenia w kodzie i porównania z Windows (`qccamisp`/`qccamcore` CAF/AEC gating, DCC 0AEACA05):
   (a) CAF/NIPS startuje i retriggeruje przed zbiegnięciem AEC (Windows bramkuje CAF na AEC settled / stabilności luminancji?);
   (b) AE oscyluje w słabym świetle (przełączanie trybu / FLL / gain-limit, LA40, `aeclong`, nocny profil, histereza) — miganie jasności;
   (c) zmiana jasności zmienia statystyki BF/HPF → NIPS widzi „zmianę sceny” → retrigger → soczewka odjeżdża; brak normalizacji fokus-metryki do jasności;
   (d) wpływ `yboost` / `la40frame` (podgląd) na wejście AF.
2. Dodaj diagnostykę za `persist.camera.talkman.afdiag=1` / nowym propem (pełny ślad co klatkę: AEC gain/ET/lux/settled, NIPS score/próg,
   BF metryka, pozycja soczewki) — żebym mógł zebrać kompletny log na telefonie; podaj dokładną procedurę.
3. Popraw przyczynę (za nowym propem `re16.afaedark`, dom. 0), test hosta odtwarzający sekwencję z logu, heurystyki „NIE 1:1 z Windows” + LUKI.md.
4. Build, `W5/modules.sha256`, `W5/run-checks.sh`, mini-paczka `W5/deploy/` jak W1 (bez boot/APK, `LUMIA=<PHONE-IP>:5555`), test na sucho.
Wyjście: `W5/RAPORT.md`, wiersz W5 w `KOLEJKA-1do1.md`, na końcu **„STAN ETAPU W5: zakończony offline”**.
