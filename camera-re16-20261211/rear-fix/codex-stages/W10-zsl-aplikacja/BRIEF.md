# W10: ZSL w naszej aplikacji aparatu (ścieżka ARC), offline, bez telefonu

Decyzja właściciela z 20.12.2026: dodać obsługę ZSL w naszej aplikacji (org.lineageos.lumiacamera, APK 9665 i nowsze).
Wykonawca: Codex, podpis „Codex (W10)”. Katalog roboczy: `$WORK`. Start po W9.

## Stan i problem
- ZSL z N5 (`re16.zsl=1/2`, `MaxHistoryFrames=8`, `ZslFindNearestFrame` 1:1 z qccamisp 0x0040cb70) działa tylko w kliencie HAL3 JPEG z wewnętrznym kanałem RAW.
- Nasza aplikacja z ARC zamawia własny strumień RAW, więc ZSL nigdy się nie włącza. Pokazuje to log W2 `RE16_ZSL_SESSION … reason=`.
- Na telefonie od naciśnięcia migawki do RAW mija ok. 2,4–3,3 s (`phone/Y2-worker*.logcat.txt`, 20.12). To główny cel ZSL.

## Źródła
- `rear-fix/neon-tuning/N5-worker-zsl/RAPORT.md`
- `rear-fix/codex-stages/F10-architektura-plan/PROJEKT.md` (plan ZSL, pkt 25)
- W2 RAPORT (ZSL_SESSION, pamięć na jądrze 3.10), W6 RAPORT §8 (EXIF lampy przy ZSL), F11.
- Windows:
  - qccamavs 0x4b41bc i 0x4a8d14 (bufor i PhotoSequence),
  - qccamcore 0x425794, 0x425908 i 0x425aa0 (metadane po Frame ID),
  - LumiaDeviceMFT (sekwencja zdjęcia).
- Emulator `w10m-emulator-20261214/README.md`:
  - ścieżka A (Unicorn) dla kodu ARM aparatu,
  - ścieżka B (SDK QEMU) zawiera tylko system.

## Zadanie
1. **Plan (`PLAN.md`).** Jak Windows realizuje ZSL i PhotoSequence:
   - historia klatek RAW i metadanych,
   - wybór klatki najbliższej chwili naciśnięcia,
   - wykluczenia: lampa, ręczne ustawienia, AE-lock, zoom, wideo.

   Następnie które z dwóch rozwiązań jest bliższe Windows i bezpieczniejsze dla pamięci (worker ~90 MB, LMK):
   - a) HAL utrzymuje historię RAW dla strumienia RAW aplikacji, a aplikacja wysyła żądanie „weź klatkę z czasu T”;
   - b) aplikacja trzyma pierścień RAW (Camera2 `ImageReader`, `maxImages`) i sama wybiera klatkę po `SENSOR_TIMESTAMP`.
2. **Implementacja wybranej drogi:**
   - aplikacja: za ustawieniem i propem `re16.zslapp` (domyślnie 0);
   - HAL: za istniejącym `re16.zsl`, bez zmiany zachowania przy 0;
   - zachowane te same wykluczenia co w N5;
   - wybrana klatka trafia do ARC razem z jej metadanymi (ET, gain, AWB, LSC, temperatura) według zasad `arcwin1to1` (N6), a EXIF pochodzi z tej klatki (W6);
   - tag `zslTriggerTime` i zapasowy zegar `capture-clock` jak w N5;
   - log `RE16_ZSL_APP` z polami: wybrana klatka, opóźnienie względem naciśnięcia, powód odrzucenia.
3. **Testy offline:**
   - wybór klatki po czasie: brak klatki, duplikaty czasu, nadpisanie historii;
   - wykluczenia;
   - spójność ID RAW, metadanych i EXIF;
   - pamięć: limit pierścienia, brak wycieku `Image` / `HardwareBuffer`;
   - przy 0 zachowanie identyczne z APK 9665 i HAL W8.

   Testy JUnit aplikacji (167 z W7) mają przechodzić.
4. **APK z kolejnym `versionCode`.** Podpis WYŁĄCZNIE przez `sign-apk.py` lub `sign-apk-re16.py` obecnym kluczem (hasło z pliku `signing/password`, nigdy go nie wypisuj ani nie loguj), certyfikat `25b90711…`, potwierdzenie przez `apksigner verify`.
5. **Paczka `deploy/`** według wzoru W8 (base-SHA, kopie, trap, `|| true` przy stop, rollback).
   - Na tej Lumii **nie ma usługi `camera-provider-2-4`**, bo HAL działa w `cameraserver`. Restartuj tylko `cameraserver`, `qcamerasvr` i w razie potrzeby `talkman-icarosd`.
   - Do paczki dołącz `PROCEDURA-TESTU.md` dla Opusa: stoper, czas od naciśnięcia do klatki przy 0 i 1, ruchomy obiekt, w ciemności, z lampą (wykluczenie), z zoomem (wykluczenie), RSS, LMK.

## Ograniczenia
- Graf przed grep: komendy `graphify` uruchamiaj z `$PROJECT`, kolejno domyślny, `-src`, `-full`.
- Build tylko pod `flock $WORK/.android-build.lock`. Soong w piaskownicy pada, więc Ninja z grafu. APK buduj przyrostowo jak w W7 `scripts/apk.sh`.
- Bez adb, telefonu, fastboot, commitów i `kernel/**`.
- Kopie zmienianych plików do `orig/`. Sprawdź `rear-fix/LOCKS.md`.
- Pliki zmieniane też przez W9 buduj na bazie W9.
- Heurystyki oznaczaj „NIE 1:1 z Windows” i dopisuj do LUKI.md. Materiały Microsoftu zostają lokalnie.
- Raport po polsku w `RAPORT.md`, postęp zapisuj na bieżąco.
- Na końcu dopisz „STAN ETAPU W10: zakończony offline” i wiersz W10 w `camera-re16-20261211/KOLEJKA-1do1.md`.
