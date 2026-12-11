# Lumia 950 RM-1104 · ustawienia kodera wideo dla ROM v20

Dwie łaty są przygotowane na aktualnym drzewie ROM v19 i Aparatu 9655. Wspólny przełącznik to `debug.stagefright.talkmanavc=1`. Domyślnie jest wyłączony. W tym przebiegu wykonano wyłącznie analizę i testy offline.

## PROVEN · Windows

| Tryb | Dowód i wynik |
| --- | --- |
| 1080p30 | Osiem oryginalnych MP4. AVC Main L4.0, 17,184–17,784 Mb/s, zwykle 28 pakietów między klatkami sync, przeważają serie po dwie klatki B. AAC-LC stereo 48 kHz, 190,1–197,9 kb/s. Dla `WP_20261122_19_43_29_Pro.mp4` pierwsze trzy pakiety sync zaczynają się na bajtach 80, 1777521 i 3993652. Eksport `ProTrim` to osobny wynik, pominięty w tym zakresie. |
| Slow motion 720p120 → 30 | `WP_20261124_17_08_04_Pro_120fps.mp4` ma AVC Main L3.1, 8 985 513 b/s, 1269 klatek w 42,280733 s, 45 odstępów sync po 28 pakietów, 407 serii po dwie klatki B i jedną serię z pojedynczą B. Brak ścieżki audio. Sufiks pliku oznacza 120 fps, co odpowiada 4× zwolnieniu przy nominalnym odtwarzaniu 30 fps. |
| 4K30 | Zrzut z egzemplarza właściciela pokazuje 3840×2160 przy 24, 25 i 30 fps. W `Microsoft.CameraApp.WP.dll` procedura od offsetu `0x32e1f4` sprawdza wymiary, a gałąź UHD rozróżnia liczniki 24, 25 i pozostałe. Oryginalne instrukcje podają do tego samego settera pod `0x32e44a` odpowiednio 39 845 888, 42 991 616 i 52 428 800 b/s. Replay potwierdza argumenty dla 24/25/30. Osobny fabryczny profil `CreateMp4(8)` w `Windows.Media.dll` ma AVC 3840×2160/30, 36 Mb/s i AAC 192 kb/s, 48 kHz stereo. 36 Mb/s jest wartością fabryki API, a 52 428 800 b/s wartością gałęzi aplikacji. Profil/level w SPS, GOP, B i faktyczne audio pliku 4K pozostają do pomiaru. |
| 1080p60 | Lokalny zrzut `wp_ss_20261120_0010.png` wyraźnie pokazuje 1920×1080/60, obok 30/25/24. W pakiecie aplikacji występuje nazwa `BIT_RATE_1080P_60FPS` pod offsetem `0x154a15`. Sama nazwa i pozycja menu potwierdzają istnienie trybu. W znalezionych plikach brak klipu oraz potwierdzonych nastaw kodera tego trybu. |
| 720p30 | Zrzut potwierdza opcję 1280×720/30. `Windows.Media.dll` w gałęzi `CreateMp4(2)` przekazuje AVC, 1280×720/30 i 9 000 000 b/s pod offsetem `0x256560`, a AAC 192 kb/s stereo 48 kHz pod `0x2564ee`. To dowód wartości przekazywanych przez fabrykę profili. Brak klipu pozwalającego potwierdzić parametry finalnego strumienia. |

[Metadane MP4, SHA-256, offsety sync i serie B](evidence/windows-mp4.json) · [Replay fabryki profili i gałęzi UHD](evidence/profile-replay.json) · [Offsety i bajty ARM](evidence/codec-offsets.txt) · [Spis sesji z identyfikatorem i SHA-256 zrzutu](../../../outputs/windows-ref-session/manifest.csv)

- Replay Unicorn uruchamia oryginalny Thumb do granicy wywołania. W gałęzi UHD podstawia obiekt zwracany przez odczyt właściwości wideo. W fabryce MP4 rejestruje argumenty audio i wideo, a konstruktor audio zastępuje udanym powrotem. Fabryka dla 1080p30 przekazuje 18 Mb/s i AAC 192 kb/s. Te liczby opisują argumenty API. [Skrypt replay](tools/replay_profiles.py) · [Kod aplikacji](evidence/app-dispatch.asm) · [Fabryka Windows Media](evidence/mf-profile.asm)
- `LumiaDeviceMFT.dll` zawiera identyfikatory MF bitrate, profilu i level pod `0xd14c0/0xd1610/0xd16f0`. `MFCaptureEngine.dll` i `mfh264enc.dll` zawierają też identyfikator GOP pod `0x76a4` i `0x40a0`. W `QcVidEncmftH2648994.dll` handler `HandleMPVGOPSize` od offsetu `0xda20` przekazuje wartość do właściwości wewnętrznej nr `0x0e` przy `0xdb24`. `GetDefaultBFrameCount` przy `0x28e9e` czyta pole obiektu `+0x48` po sprawdzeniu warunku na `+0x1ac`. Te ścieżki potwierdzają mechanizmy ustawiania GOP i odczytu B. Nie wyznaczają wartości dla konkretnego trybu aparatu bez stanu sesji. [Inwentarz MainOS](evidence/mainos.txt) · [Kod MFT Qualcomm](evidence/qc-codec.asm)

## Port v19 i zmiany w v20

| Tryb | V19, ustawienia lub próbka archiwalna | V20 z włączonym przełącznikiem |
| --- | --- | --- |
| Tył 1080p30 | Oba XML mają 17,5 Mb/s i AAC 192 kb/s stereo 48 kHz. Archiwalny MP4 miał Baseline L4.0 i odstęp sync 30. | Zachowuje bitrate A. Żąda Main, nominalnie L4.0, GOP 28 i maks. 2 B. |
| 4K30 | 42 Mb/s, AAC 96 kb/s 48 kHz. W systemowym XML mono, w vendorowym stereo. Archiwalny MP4 miał Baseline L5.1, bez B. | Domyślny bitrate aplikacji 52 428 800 b/s. Dla 24/25 fps odpowiednio 39 845 888/42 991 616 b/s. AAC 192 kb/s stereo 48 kHz przy domyślnej liczbie kanałów. Żąda Main L5.1, GOP 28 i maks. 2 B. |
| 720p30 | 12 Mb/s, AAC 96 kb/s 48 kHz, mono w systemowym XML i stereo w vendorowym. | Aplikacja domyślnie żąda 9 Mb/s i AAC 192 kb/s stereo 48 kHz. Recorder żąda Main L3.1, GOP 28 i maks. 2 B. |
| 1080p60 i 720p60 | Brak osobnych wpisów XML. Globalny limit AVC w XML to 30 fps. Lista jakości Camera2 zależy od rozmiarów i zakresów FPS zgłoszonych przez HAL. | Recorder dopuszcza jawne 60 fps dla tych dwóch rozmiarów, tylko w AVC/MP4 z wejściem Surface. Main L4.2 dla 1080p60, dla 720p60 zwykle L3.2. GOP 28 i maks. 2 B to wariant próbny. Aplikacja bierze dotychczasowe nastawy bitrate i audio dla 60 fps. |
| Slow motion 720p120 → 30 | Profil HFR w XML to 27 Mb/s przy przechwytywaniu 120 fps. Aplikacja podnosi bitrate HFR do co najmniej 56 Mb/s przed skalowaniem, więc dla ustawienia domyślnego żąda 14 Mb/s po skalowaniu 0,25×. Starsza próbka Androida ma 29,94 Mb/s, Baseline L4.1, bez audio i odstęp sync 28. | Aplikacja żąda 9 Mb/s w strumieniu odtwarzanym przy 30 fps i przekazuje nadal `captureRate=120`. Audio pozostaje wyłączone w istniejącym torze slow motion. Recorder żąda Main L3.1, GOP 28 i maks. 2 B przy nagraniu bez audio. |

[Parametry XML i weryfikacja łatek](evidence/patch-check.log) · [Archiwalne MP4 Androida](../../camera-re-20261129/evidence/video.json)

- [01 · StagefrightRecorder](patches/01-StagefrightRecorder.patch) rozszerza istniejącą właściwość na AVC/MP4 w 720p, 1080p i 2160p przy 24/25/30 fps, dwa tryby 60 fps i 720p120 → 30 bez audio. Dobiera minimalny level do bitrate i FPS **zapisu**. Jawne żądanie profilu, levelu lub niestandardowy odstęp I pozostają nadrzędne dla struktury AVC. Eksperymentalna struktura I/P/B pomija żądanie warstw czasowych. Znacznik startu to `StagefrightRecorder: TALKMAN_AVC` i opis żądania.
- [02 · Aparat](patches/02-Preview.patch) wybiera bitrate po istniejącym przeliczeniu slow motion. Zachowuje ręczną preferencję bitrate, istniejące minimum HFR dla nastaw ręcznych, wybór mono, wyłączenie audio i inne formaty. Lista jakości Camera2 nadal powstaje z rozmiarów, profili i przedziałów HAL. Aplikacja używa istniejącego czytnika właściwości.
- 1080p30 ma już zbliżone ustawienia w obu XML. Dalsze zmiany domyślnych wartości realizuje łata aplikacji pod wspólną właściwością, bo statyczny XML zmieniłby wyniki przy wyłączonej właściwości. W obu profilach XML pozostają wartości v19. Oznacza to też, że inny klient MediaRecorder otrzyma wariant struktury Stagefright po włączeniu właściwości, a jego własny bitrate i audio nadal pochodzą z jego żądania.

## INFERRED · granice i ryzyko

- Main/GOP/B dla 4K, normalnego 720p i 60 fps to wartości do sprawdzenia. Ustawienia AAC i bitrate dla 720p30 pochodzą z fabryki Windows Media. Dla UHD bitrate pochodzi z nadpisania aplikacji Windows, a audio z fabryki. Nominalne 24/25 fps i 720p60 używają tej samej strategii struktury AVC. Żaden z tych wariantów nie ma lokalnej próbki referencyjnej MP4.
- W ścieżce OMX wyznaczanie liczby P przy dwóch B może skrócić żądane 28 klatek do 27. Koder Venus może dodatkowo zmienić B, profil lub level, zgubić klatki, opóźnić start albo odmówić konfiguracji. Szczególne przypadki to 4K z B, 60 fps i L3.1 przy rzeczywistym wejściu 120 fps. `TALKMAN_AVC` oznacza przekazanie formatu do kodera. O zachowaniu rozstrzygają MP4, dekodowanie i czasy klatek.
- Dostępność 1080p60 Windows jest potwierdzona. Dostępność tej kombinacji Camera2 w v20 i zdolność kodera do utrzymania 60 fps wymagają testu na urządzeniu. Łata nie dodaje konfiguracji HAL. Zwykła sesja 1080p60 jest warunkowa, nawet jeśli w aplikacji pojawia się 60 fps dla innego rozmiaru. Porównanie 720p60 przebiega tak samo.

## Weryfikacja offline

- Kompilacja jednej jednostki `StagefrightRecorder.cpp` na ARM64 z zapisanymi flagami Soong. Java skompilowana na lokalnych zależnościach. Przeszły 163 testy JUnit, w tym dwie próby ustawień wideo, oraz osobny test AF uruchamiany przez `main`. [ARM64](evidence/compile-recorder.log) · [Java](evidence/java-offline.log)
- Obie łaty przeszły `patch -p1 --dry-run --fuzz=0` na bieżącym drzewie. Zastosowanie na kopiach dało pliki bajtowo identyczne z `src/`. [Wynik](evidence/patch-check.log)

Uruchomienie z katalogu `work` korzysta z istniejących zależności lokalnych.

```bash
D=camera-re7-20261203/video
python3 -B "$D/tools/check_patches.py"
python3 -B "$D/tools/compile_recorder.py"
python3 -B "$D/tools/java_offline.py"
python3 -B "$D/tools/replay_profiles.py"
python3 -B "$D/tools/probe_samples.py" ../outputs/windows-ref-session/raw/WP_*.mp4
```

## Plan telefonu · osobna sesja po instalacji v20 i APK z obiema łatami

1. Ustaw w Aparacie katalog `LumiaCameraTest` pod DCIM. Przy SAF wskaż ten sam folder. Wszystkie próbne klipy i ewentualne zdjęcia zapisuj wyłącznie w `DCIM/LumiaCameraTest`. Zapisz dotychczasową wartość właściwości. Ustaw MP4/H.264, bitrate domyślny, kanały domyślne, dźwięk włączony i zwykłe tempo. Użyj tylnego aparatu, stałego położenia telefonu i tego samego oświetlenia w A i B.

   ```bash
   D=camera-re7-20261203/video
   mkdir -p "$D/phone"
   adb shell mkdir -p /sdcard/DCIM/LumiaCameraTest
   adb shell ls -ld /sdcard/DCIM/LumiaCameraTest
   adb shell getprop debug.stagefright.talkmanavc
   adb shell getprop ro.product.device
   adb shell dumpsys media.camera > "$D/phone/camera-before.txt"
   ```

2. Dla każdego wariantu wykonaj poniższą procedurę z `MODE=0` dla A i `MODE=1` dla B. Zmień `NAME` dla każdego klipu, np. `1080p30-ruch`, `4k30-pauza`, `720p120-slow`. Po otwarciu aplikacji wybierz parametry i nagraj scenę. Wydruk listy po próbie pozwala przypisać nazwę nowego pliku bez modyfikowania danych na telefonie.

   ```bash
   MODE=0
   NAME=1080p30-ruch
   adb shell setprop debug.stagefright.talkmanavc "$MODE"
   adb shell getprop debug.stagefright.talkmanavc
   adb shell am force-stop org.lineageos.lumiacamera
   START=$(adb shell date '+%m-%d %H:%M:%S.000' | tr -d '\r')
   adb shell monkey -p org.lineageos.lumiacamera -c android.intent.category.LAUNCHER 1
   # Tutaj nagraj i zatrzymaj klip w aplikacji.
   adb shell ls -lt /sdcard/DCIM/LumiaCameraTest > "$D/phone/$MODE-$NAME-files.txt"
   adb logcat -d -b all -v threadtime -T "$START" > "$D/phone/$MODE-$NAME.log"
   rg -in 'TALKMAN_AVC|StagefrightRecorder|OMX.qcom.video.encoder.avc|clipVideoFrameRate|will be set to|ACodec|MediaCodecSource|MPEG4Writer|avc: denied' "$D/phone/$MODE-$NAME.log"
   # Wstaw rzeczywistą nazwę z listy przed pobraniem.
   REMOTE_FILE=VID_RRRRMMDD_GGMMSS.mp4
   adb pull "/sdcard/DCIM/LumiaCameraTest/$REMOTE_FILE" "$D/phone/$MODE-$NAME.mp4"
   ```

3. Matryca prób obejmuje poniższe sceny. W każdym A/B zachowaj kolejność z tej samej matrycy. Przerwij B dla danego trybu, jeśli start zawiesza kamerę, zapis jest pusty albo wraca błąd konfiguracji. Zapisz wtedy log, przełącz na 0 i ponownie uruchom Aparat.

   | Tryb | Przebieg i sprawdzenie |
   | --- | --- |
   | Tył 1080p30, 720p30, 4K30 | 5 s planszy z drobnym tekstem, 10 s płynnego panoramowania, 5 s planszy. Klaśnij na początku i na końcu, aby sprawdzić synchronizację. Oczekuj odpowiednio 17,5/9/52,43 Mb/s w żądaniu B, realistycznie zmiennej średniej w MP4, AAC-LC stereo 48 kHz z żądaniem 192 kb/s. |
   | Tył 1080p60 i 720p60 | Wybierz 60 fps i odczytaj listę dostępnych rozmiarów. Dla każdej dostępnej pary nagraj 10 s obracającej się tarczy z markerem lub płynnego ruchu w jasnym świetle. W B oczekuj `fps=60 capture=60.00` i ok. 600 klatek w 10 s. Jeśli dany rozmiar nie występuje, zanotuj listę i konfigurację Camera2. |
   | Tył 4K24/25, 1080p24/25, 720p24/25 | Dla każdej dostępnej pary 10 s ruchu. Dla 4K sprawdź żądania 39 845 888 i 42 991 616 b/s. Jako kontrolę 4K30 nagraj też 5 s, pauza 3 s, wznowienie 5 s i zatrzymanie. Sprawdź obrazy przed i po wznowieniu oraz synchronizację dźwięku. |
   | Slow motion 0,25× | Wybierz 720p HFR i użyj szybko poruszającego się obiektu oraz zegara w kadrze. Nagraj 5 s w mocnym, niemigoczącym świetle. Oczekuj `fps=30 capture=120.00`, ok. 600 kolejnych klatek, ok. 20 s odtwarzania i braku audio. W B sprawdź ok. 9 Mb/s i Main L3.1 oraz rozkład B i odstępów sync. |
   | Kontrole ustawień | Wykonaj 5 s z ręcznym bitrate i mono na tylnym 720p30, 5 s z wyłączonym dźwiękiem oraz 5 s z przodu przy zwykłym 1080p30. Potwierdź zachowanie preferencji oraz powrót z wideo do wizjera zdjęciowego. W A znacznik `TALKMAN_AVC` powinien być nieobecny dla każdej sesji. |

4. Sprawdź zapis i dekodowanie. Odstępy w `gop` są odległościami pakietów z flagą sync. Serie `b_runs` pochodzą z typów dekodowanych klatek. W B zapis może mieć 27 zamiast oczekiwanych 28 klatek między sync. W 60 fps i slow motion obejrzyj sekwencję klatka po klatce, aby policzyć powtórzenia i odróżnić tempo zapisu od faktycznej szybkości sensora. Przy 4K30 powtórz udaną krótką próbę przez 60 s, kontrolując przerwania i błędy przy rozgrzaniu.

   ```bash
   python3 -B "$D/tools/probe_samples.py" "$D/phone/"*.mp4 > "$D/phone/streams.json"
   for clip in "$D/phone/"*.mp4; do
       ffmpeg -v error -xerror -i "$clip" -f null - || break
   done
   ffmpeg -v error -i "$D/phone/1-720p120-slow.mp4" -map 0:v:0 -f framemd5 \
       "$D/phone/1-720p120-slow-framemd5.txt"
   adb shell setprop debug.stagefright.talkmanavc 0
   adb shell am force-stop org.lineageos.lumiacamera
   ```

   Jeśli przed próbą właściwość miała wartość 1, przywróć ją po sprawdzeniu A. Przywróć poprzedni katalog zapisu w Aparacie po zebraniu plików. Prywatne pliki referencyjne użyte w analizie znajdują się w lokalnym archiwum właściciela.
