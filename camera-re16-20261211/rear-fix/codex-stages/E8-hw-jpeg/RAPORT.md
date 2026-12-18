# E8 — sprzętowy JPEG dla renderu ARC (luka A4)

Wykonał: Sonnet 5.5 (17.12.2026), offline: bez adb, bez flashowania, bez commitów, bez zmian w jądrze i w modułach lampy E7.
Stan: **wersja E8b (po pierwszym teście na telefonie) gotowa do wgrania i ponownego testu; NIESPRAWDZONE na sprzęcie** (silnika JPEG nie da się uruchomić na hoście). Procedura: [PROCEDURA-TESTU.md](PROCEDURA-TESTU.md). Kontrole: `LC_ALL=C.UTF-8 bash run-checks.sh` → **ALL E8 CHECKS PASSED** (46 PASS, [log](logs/run-checks.log)).

## 0. Test na telefonie 17.12 16:35 (hwjpeg=1, jedno zdjęcie) i poprawka E8b

[Log telefonu](logs/phone-test1-logcat.txt): zdjęcie zapisane, ale wolniej niż programowo: `RE16_HWJPEG_HELPER ms=5154 session_ms=4018 job_ms=1044`, `ARC_APPLIED ms=10755`.

**Przyczyna (jedna, dowód w logu):**
1. HAL (pid 743) wziął blokadę o 16:35:30.471 (`create_session`) i **nie oddał jej do końca zdjęcia**: sesja `mm_jpeg` w HAL3 żyje do następnego zdjęcia albo do zatrzymania kanału (`dataProcessRoutine`: `needNewSess=TRUE` przy każdym `DO_NEXT_JOB` niszczy *poprzednią* sesję dopiero przy kolejnym zdjęciu). W starszych logach sesja ginęła po ok. 0,4 s tylko dlatego, że skrypt testowy zamykał kamerę. Przy otwartej aplikacji HAL trzyma `/dev/jpeg0` (kernel: `open_count`, EBUSY) przez cały czas po pierwszym zdjęciu.
2. Helper czekał 4 s na blokadę (`RE16_HWJPEG_LOCK timeout waited_ms=4005`), poszedł dalej bez niej i dostał `jpeg_hw: Cannot open /dev/jpeg0`, `/dev/jpeg1`, `/dev/jpeg3`, `QImageHW10Encoder::IsAvailable … Failed to Initialize the Jpege HW lib`. Biblioteka silnika **po cichu przełączyła się na swój koder programowy** (`QImageSWEncoder`, `jpege_engine_sw_*`): stąd **`job_ms=1044` zamiast 59–77 ms**. Odpowiedź na pkt 2 polecenia: to nie zegar, bus vote, cache ION, tryb pipeline ani wyzerowane metadane (te same wywołania w HAL i helperze dają 64 ms, gdy urządzenie jest wolne), tylko brak urządzenia.

**Poprawki:**
* **HAL (`QCamera3PostProc.cpp`, `camera.msm8992.so` przebudowany z drzewa E7):** przy `hwjpeg ≠ 0` sesja JPEG jest niszczona zaraz po zakończeniu zadania (`DO_NEXT_JOB`, gdy kolejki `ongoing`/`input` puste). Kolejne zdjęcie i tak tworzy nową sesję (`needNewSess=TRUE`), więc nie ma kosztu dodatkowego; urządzenie jest zajęte tylko ok. 0,1–0,15 s na zdjęcie (create 24 + zadanie 64 + destroy 4 ms). Blokada `flock` w `libmmjpeg_interface` obejmuje teraz właśnie ten odcinek, więc „blokada tylko na czas jobu” jest spełniona bez zmiany semantyki sesji HAL. Czekanie na blokadę 2 s zamiast 4 s. Przy `hwjpeg=0` kod się nie wykonuje. **Odtwarzalność:** `camera.msm8992.so` zbudowany z drzewa z cofniętym hunkiem E8 ma SHA równy wersji E7 z telefonu (`da80849490e8aa0a…`, [log](logs/build-hal-repro.log)), więc zmiana jest jedynym wkładem E8 w ten moduł; ciągi `re16.flashauto/flashpre` i inne z E7 są na miejscu.
* **Helper nie przechodzi już po cichu na koder programowy silnika:** po `create_session` sprawdza w `/proc/self/fd`, czy proces trzyma `/dev/jpeg0`; jeśli nie, kończy z kodem 13 (status 113) i aplikacja od razu koduje sama (zamiast czekać 1 s na wolniejszą wersję tego samego).
* **Czas helpera (cel ≤ ~150 ms):** zmierzone na telefonie: ION+kopia 67, `jpeg_open` 25, `create_session` ok. 25, silnik 64 (gdy wolny). Teraz kopia okna do ION biegnie w **3 wątkach równolegle z `jpeg_open`+`create_session`** (sesja tylko rejestruje bufor, nie czyta go), więc szacunek: exec 15 + ION 8 + max(kopia ok. 25, open+session ok. 50) + silnik 65 + teardown 5 ≈ **140–150 ms** (do zmierzenia; log helpera ma teraz `ion_ms/open_ms/session_ms/copy_wait_ms/job_ms`). Limity czasu skrócone: alarm 4 s < nadzorca 5 s < aplikacja 7 s.
* **SELinux** (z odmów w logu telefonu): `allow camera untrusted_app:fd use`, `appdomain_tmpfs:file {getattr read write map setattr}`, `vendor_file:file entrypoint` (+ `execute_no_trans`).

**Nowość E8b: zoom i mniejsze rozmiary w silniku (protokół v8, parametry v2 = 56 B).** Okno (crop zoomu) jest kopiowane do ION, a `main_dim.dst_dim` = rozmiar docelowy (mm_jpeg ustawia wtedy `OMX_IndexConfigCommonInputCrop` = okno i `OMX_IndexConfigCommonOutputCrop` = cel, czyli skaler silnika; ten sam mechanizm co `main_dim.dst_dim`/`crop` w `QCameraPostProc` HAL1 dla zdjęć z cropem). Dozwolone: obie osie w tym samym kierunku, stosunek 1/4…4, rozmiary parzyste, cel ≤ 24 Mpx. Poza zakresem: dotychczasowy tor programowy. Zasięg: zoom 2× i 4×, 8 MP (3264×2448, 3840×2160), do 1280×960 z 4992×3744. **Czego nie udało się ustalić offline:** twardych limitów skalera rdzenia JPEG 1.0 (`Version 10030000`). Z kodu wynika tylko: rejestry kroków 5.21 (`jpege_lib_hw_scale_reg_cfg`: krok = wejście/wyjście·2²¹, czyli ułamek 5 bitów całkowitych → nie więcej niż ok. 32× w dół) oraz że walidacja „kierunek/stosunek” (`scale dir/ratio failed`, 1/32…32) siedzi w koderze programowym biblioteki, nie w sprzętowym. Zakres 1/4…4 jest więc **zachowawczy wybór, nie limit sprzętu**; jakość skalera sprzętowego (interpolacja) i obsługa zwiększania nieznane do pierwszego zdjęcia. Zabezpieczenia: rozmiar w nagłówku SOF wyniku musi równać się celowi (inaczej status 111 → programowo), a log pokazuje `scaled=1`, `job_ms` (ponad ok. 300 ms = silnik przeszedł na koder programowy biblioteki).

## 1. Ustalenia (dowody) przed projektem

1. **Zwykłe zdjęcia przez HAL są już sprzętowe.** `QCamera3PostProcessor::encodeData` → `mm_jpeg_interface` → `OMX.qcom.image.jpeg.encoder_pipeline` (`libqomx_jpegenc_pipe.so`, silnik `jpeg_hw`, `Version 10030000`). Logi z telefonu: `mm_jpeg_start_job` → `mm_jpeg_fbd` **59–77 ms (mediana 64 ms, n=21) dla 4992×3744 q95** ([baseline](logs/baseline-software-vs-hal-hw.txt)). Zatem luka A4 dotyczy wyłącznie **renderu ARC kodowanego w aplikacji**.
2. **Koszt programowego kodera ARC** (te same logi, 37 zdjęć tyłem 4:3): pread 66 + zamiana UV 435 + `YuvImage.compressToJpeg` 523 ms = **ok. 1,0 s mediany** z ok. 5,5–7 s całego ARC (mieszane tryby `arcfast`).
3. **Windows**: 4 pliki `WP_*.jpg` z `android-return-20261030/windows-tree`: baseline SOF0, 4:2:0, **DQT = standardowe tablice IJG q95 (odległość 0)**, `DRI=334` (jeden MCU-wiersz 5344 px), jedna wspólna sekcja DHT, APP15; układ znaczników typowy dla koderów sprzętowych. Nasz programowy: q95 IJG, 4:2:0, bez DRI, 4 sekcje DHT. Kod sterownika JPEG Windows nie jest w `decomp/` ani w obrazach emulatora (ścieżki A/B nie mają go), więc wniosek jest z plików ([jpeginfo.py](tools/jpeginfo.py)), nie z kodu.
4. **Jakość silnika = IJG.** `QIQuantTable::setTable(q)` w `libmmqjpeg_codec.so` (`0x9cb8`, deasemblacja Thumb): `q<2→1`, `q>97→98`, `q≥51: skala=50,0/(100−q)`, `q<50: skala=q/50,0`, `wartość = baza/skala + 0,5` (stała 50,0 odczytana z puli literałów `0x9f28`); tablica bazowa = Annex K (znaleziona w `libmmqjpeg_codec.so` i `libjpegehw.so`). To wzór IJG, więc `QFactor=95` ma dać DQT jak w Windows. **Do potwierdzenia na telefonie** (`jpeginfo.py`: `est_q=95 dist=0`).
5. **Jeden rdzeń JPEG, tylko jeden otwierający.** `msm8992-camera.dtsi`: `qcom,jpeg@fda1c000` (encoder) i `jpeg_dma` (`/dev/jpeg3`); `msm_jpeg_sync.c:715`: drugi `open` → **EBUSY**. HAL otwiera urządzenie w `create_session` i trzyma do `destroy_session` (log: `jpege_lib_init` w trakcie `mm_jpeg_create_session`, `OMX_FreeHandle` ~0,45 s później). Bez wzajemnego wykluczania helper i następne zdjęcie z HAL mogłyby sobie odebrać urządzenie (strata zdjęcia po stronie HAL).
6. **Geometria bufora wejściowego** (stride/scanline do 64, CbCr `scanline/2`, długość do 4 KiB) odtwarza dokładnie liczby z logów HAL: 4992×3744 → `cbcrStartOffset = (18849792, 9424896)`, `totalSize 28274688`; 2592×1944 → `5206016 / 2603008 / 7811072` (asercje w [test-core.c](tests/test-core.c)).

## 2. Wybrana droga i uzasadnienie

**Helper `talkman-hwjpeg` uruchamiany przez `talkman-icarosd` (protokół v8) + blokada urządzenia JPEG w `libmmjpeg_interface`.**

```
aplikacja ──v8: {NV12 memfd (render ARC), JPEG memfd, params memfd}──► @talkman_arc (talkman-icarosd, fork per połączenie)
   │                                                                     │ sprawdza parametry (hwj_check_params), fork+exec, timeout 5 s
   │                                                                     ▼
   │                                                          talkman-hwjpeg  (domena camera, ten sam proces-na-zdjęcie co worker ARC)
   │                                                            okno → bufor ION (kopia wierszy, clean/inv cache)
   │                                                            jpeg_open → create_session → start_job (jak QCamera3PostProc)
   │                                                            bitstream → memfd wyjściowy (mmap), ftruncate(len)
   ◄──────────── odpowiedź: status, output_bytes, w/h, ms ───────────────┘
   EXIF dopisuje dalej LumiaArcJpeg (bez zmian); każdy błąd → programowy koder jak dotąd.
```

Dlaczego tak:

* **Proces vendor z dostępem do `/dev/jpeg0`/ION**: aplikacja nie ma do nich dostępu; `camera` ma `camera_device`, `ion_device`, `vendor_file execute` (reguły już są w `camera.te`). Ten sam wzorzec co worker ARC: nowy proces na zdjęcie, izolacja awarii i zawieszeń (watchdogi: alarm 4 s w helperze < nadzorca 5 s < aplikacja 7 s).
* **Tę samą ścieżkę kodowania co HAL** (`mm_jpeg_interface`, nie własny OMX): udowodniona na tym sprzęcie na tym samym rozmiarze i jakości; kod helpera to ta sama sekwencja wywołań co `encodeData` (60 linii istotnej logiki).
* **Odrzucone: kodowanie w HAL / rozszerzenie `camera.msm8992.so`.** Wymagałoby przebudowy modułu z E7 (flash) i ryzyka dla zwykłych zdjęć; `g_jpeg_obj` jest singletonem procesu, a `QCamera3PostProcessor` zarządza własną sesją, więc drugi użytkownik w tym samym procesie też dostałby EBUSY. Crash w HAL zabijałby cameraserver.
* **Odrzucone: reprocess YUV→JPEG przez Camera2/HAL** (wstrzyknięcie NV12 jako wejścia reprocess). Wymaga strumienia wejściowego YUV 30 MB przez bufory gralloc, zmian w sesji Camera2 aplikacji (`winmodes_stream`) i ponownej przebudowy HAL; powoduje przy okazji ponowne uruchomienie 3A/CPP dla zdjęcia, którego ARC nie powinien już zmieniać. Dużo większa powierzchnia ryzyka niż helper.
* **Odrzucone: OMX bezpośrednio (`libqomx_jpegenc`)**: to ten sam silnik, ale bez `mm_jpeg_interface` trzeba samemu odtworzyć kolejność ~15 wywołań OMX (offset, tryb, speed, work buffer, QFactor, crop); `mm_jpeg_interface` jest już w drzewie i działa.
* **Odrzucone: stały helper (demon)**. Spawnowanie na zdjęcie kosztuje ok. 100–150 ms (`jpeg_open` + alokacja ION + `create_session` ≈ 12–25 ms wg logów HAL), a oszczędność względem programowego kodera to ok. 700 ms; demon dodałby cykl życia, sepolicy i pamięć ION w tle. Do rozważenia po pomiarach.

### Wzajemne wykluczanie (zmiana w `libmmjpeg_interface.so`)

`mm_jpeg.c`: gdy powstaje **pierwsza** sesja OMX procesu, `flock(LOCK_EX)` na `/data/vendor/camera/mm_jpeg_hw.lock`; zwalniany po zniszczeniu **ostatniej** sesji. Czeka maks. 2 s (potem kontynuuje bez blokady = zachowanie sprzed E8; helper wtedy i tak odpada po kontroli `/dev/jpeg0`). Od E8b blokada naprawdę trwa tylko ok. 0,1–0,15 s na zdjęcie, bo HAL niszczy sesję po zadaniu (pkt 0). **Aktywne tylko przy `re16.hwjpeg ≠ 0`** (odczyt propa przy tworzeniu sesji; przy `0` nie powstaje nawet plik). `flock` znika ze śmiercią procesu. Test hosta: [test-lock.c](tests/test-lock.c) na wyciętym dosłownie bloku z `mm_jpeg.c`.
Biblioteka jest używana wyłącznie przez HAL kamery i helper; źródła przed E8 starsze niż ROM z 07.12 (`libmmjpeg_interface.so` w drzewie = ta z telefonu).

## 3. Prop, bit funkcji, zakres

* **`persist.vendor.camera.talkman.re16.hwjpeg`**, domyślnie `0` (prefiks `re16.` jest już `vendor_talkman_camera_prop`: bez zmian w `property_contexts`).
* **Bit funkcji aplikacji 32** = `hwjpeg` (odpowiedź v6: słowo „width” bit 4; aplikacja czyta `(width & 31) << 1`). Dotychczasowe: 1 flash, 2 stillfast, 4 videostart, 8 arclsc, 16 rear-still.
* Prop włączony **sam** przełącza demon z binarki „stock v19” na obecny build (bramka na początku `main`), tak jak każdy inny prop `re16.*`.
* Kodowane okno równe rozmiarowi docelowemu (4992×3744 z okna 176..5168; 5344×3008; przód 2592×1944; HDR Artistic z `src_offset`) **oraz (E8b) okno ≠ cel w zakresie skali 1/4…4** (zoom, mniejszy JPEG: skaluje silnik). Poza zakresem → `RE16_HWJPEG_FALLBACK reason=geometry-or-scale-range` i tor programowy (skalowanie Bitmap).
* Jakość **95** jak programowy; tablice jak Windows (patrz pkt 1.4). Bez miniatury, bez EXIF z silnika (przechodzi `LumiaArcJpeg.writeExif`, który i tak przepisuje APP1).

### NIE 1:1 z Windows (wiersz w [LUKI.md](../../neon-p3/LUKI.md))

1. Windows koduje zero-copy z bufora DXGI do silnika; my kopiujemy okno z memfd do ION (ok. 28 MB, 20–50 ms).
2. Skalowanie w silniku (zoom, mały JPEG) zamiast skalera ARC/Bitmap; poza 1/4…4 programowo; jakość interpolacji silnika do oceny na telefonie.
3. Układ znaczników z silnika (JFIF/EXIF/`DRI`/DHT) nieznany do pierwszego zdjęcia; Windows ma `DRI=334` i jedną sekcję DHT. Do porównania `jpeginfo.py`.
4. Tablice DQT zakładane jako IJG q95 z analizy kodu `setTable`; nie zmierzone na wyjściu silnika.

## 4. Pliki

| Plik | Zmiana |
|---|---|
| `device/msft/talkman/camera/windows_arc/talkman_hwjpeg.c` (nowy) | helper: ION, `mm_jpeg_interface`, wyjście do memfd, watchdogi, log `RE16_HWJPEG_HELPER` |
| `…/windows_arc/talkman_hwjpeg_core.h` (nowy) | czysta logika (walidacja, geometria, kopia okna, koniec JPEG) — testowana na hoście tym samym kodem |
| `…/windows_arc/talkman_hwjpeg_protocol.h` (nowy) | protokół v8, struktura parametrów (48 B), kody wyjścia |
| `…/windows_arc/talkman_icarosd.c` | obsługa v8 (`run_hwjpeg`), bit w odpowiedzi v6, bramka „stock”; 2 linie zmienione, reszta dodana |
| `…/windows_arc/Android.mk` | moduł `talkman-hwjpeg` + `LOCAL_REQUIRED_MODULES` demona (bez zmian `device.mk`) |
| `…/QCamera2/stack/mm-jpeg-interface/src/mm_jpeg.c` | blokada urządzenia JPEG (tylko dodane linie) |
| `device/msft/talkman/sepolicy/camera.te` | `execute_no_trans`, `entrypoint`, `untrusted_app:fd use`, `appdomain_tmpfs:file {…}` (E8b) |
| `…/QCamera2/HAL3/QCamera3PostProc.cpp` (E8b) | po zakończeniu zadania sesja JPEG niszczona (tylko `hwjpeg ≠ 0`), 14 dodanych linii |
| `lumia-camera-app/build-re16-e8/opencamera/…/LumiaWindowsArc.java`, `AndroidManifest.xml`, `LumiaHwJpegTest.java` | klient v8 (parametry v2, skala), bit 32, logi `RE16_HWJPEG path=hw/sw`, `versionCode 9662` |
| [talkman_camera_app-re16-e1-e5-e8.patch](talkman_camera_app-re16-e1-e5-e8.patch) | łatka skumulowana (baza 9659, ta sama co E1–E5) |
| `orig/…` | kopie plików sprzed edycji |

Nie ruszono: jądro, `device.mk`, `BoardConfig.mk`, `ueventd.talkman.rc`, moduły lampy. `camera.msm8992.so` przebudowany tylko dla hunka E8b (patrz pkt 0).

## 5. Build i artefakty

* Build: `m -j12 camera.msm8992 talkman-hwjpeg talkman-icarosd libmmjpeg_interface` ([log](logs/build-m3.log); pierwsza wersja: [m1](logs/build-m1.log)) oraz `m -j12 vendor_sepolicy.cil precompiled_sepolicy` (z `sepolicy_neverallows`, [log](logs/build-policy2.log)). `vendor_sepolicy.cil` różni się od wersji z 14.12 **dokładnie 4 regułami**.
* APK: `Aparat-Lumia-9662-e8.apk` (`versionCode 9662` > 9661 na telefonie, `1.56.2-lumia.46-re16-e8b`), `assembleRelease` OK ([log](logs/gradle-9662-assemble.log)), podpisany tym samym kluczem właściciela (skrót certyfikatu `25b90711…03c4` jak 9660, v2/v3 PASS, [weryfikacja](logs/apk-signature-9662.txt)). Zawiera wszystkie zmiany E1–E5 (19 literałów tekstowych z łatki 9660 sprawdzonych w DEX).
* Pakiet: `deploy/` — `files.txt` (6 plików vendor, w tym `camera.msm8992.so`), `new/`, `new.sha256`, `apk/`, `deploy.sh` (kopia z telefonu do `phone-backup`, chmod 755/644, `restorecon`, weryfikacja SHA, install APK z kopią starego, reboot), `rollback.sh`. **Bez `boot.img`.**

| Plik na telefonie | SHA-256 (pocz.) |
|---|---|
| `/vendor/bin/talkman-hwjpeg` (nowy) | `cd81a229bccb0035` |
| `/vendor/bin/talkman-icarosd` | `01ea6428c14569da` (14.12: `0608ffe598632459`) |
| `/vendor/lib/libmmjpeg_interface.so` | `1b469702e9d612d6` |
| `/vendor/lib/hw/camera.msm8992.so` | `085f6c8630da9b02` (E7: `da80849490e8aa0a`) |
| `/vendor/etc/selinux/precompiled_sepolicy` | `5f741a338897a036` |
| `/vendor/etc/selinux/vendor_sepolicy.cil` | `10e132084a673116` |
| APK 9662 | `7dcd1cb681117e2f` |

## 6. Testy offline (wszystko w `run-checks.sh`)

| Test | Wynik |
|---|---|
| Rdzeń (`test-core.c`, ASan+UBSan): walidacja parametrów (mutacje każdego pola + 2 mln losowych), geometria = liczby z logów HAL, kopia okna vs odniesienie piksel po pikselu (640×480, 5344×3744, 2592×1944, offset), padding nietknięty, krótkie źródło = błąd, koniec JPEG | PASS |
| Blokada (`test-lock.c`) na dosłownym wycinku `mm_jpeg.c`: prop 0 → brak pliku i blokady; wzajemne wykluczanie dwóch procesów; ograniczone oczekiwanie; zwolnienie po śmierci procesu | PASS |
| **End-to-end hosta** (`test-e2e.py`): prawdziwe `talkman_icarosd.c` (v8, fork/exec/timeout) + prawdziwe `talkman_hwjpeg.c` (32-bit) wobec atrapy silnika. Silnik-atrapa sprawdza geometrię wejścia i zwraca próbki pikseli okna: 4:3, 16:9, przód, połowa Artistic; 7 odrzuconych żądań (statusy 11/12/13); tryby awarii: crash (23), błąd zadania (110), nie-JPEG (111), `jpeg_open` (106), `create_session` (107), zawieszenie zadania (109), zawieszenie przed zadaniem (22, zabity przez nadzorcę); 4 równoległe żądania; demon żyje; alarm po zawieszonym teardown (wyjście 0 po 7 s, wynik nienaruszony) | 35 PASS (E8b: skalowanie zoom 2×/4×, 8 MP, 16:9 8 MP, 1280×960, odrzucenia poza zakresem, status 113 przy utraconym urządzeniu) |
| Zgodność struktury C ↔ aplikacja: bajty `talkman_hwjpeg_params` == stała w `LumiaHwJpegTest` | PASS |
| Aplikacja: łatka stosuje się do 9659 i odtwarza drzewo E8 bajt w bajt; E5→E8 zmienia tylko manifest, `LumiaWindowsArc.java`, +1 test; JUnit **167/167** (163 dotychczasowe + 4 nowe: bajty żądania v2, okna bez skali, skala w silniku, poza zakresem) | PASS |
| Regresje: `codex-p2`, `neon-p3`, `front-colour-start` `run-checks.sh` exit 0; `E7-full-flash/run-checks.sh` „ALL E7 CHECKS PASSED” ([log](logs/reg-E7.log)) | PASS |

**Czasu kodowania programowego na hoście nie mierzono** (niemiarodajny). Zamiast tego logi pomiarowe po obu stronach: aplikacja `RE16_HWJPEG path=sw|hw ms=` (sw zawsze, także przy `hwjpeg=0`), demon `RE16_HWJPEG … ms= service_ms=`, helper `RE16_HWJPEG_HELPER ms= copy_ms= open_ms= session_ms= job_ms=`, biblioteka `RE16_HWJPEG_LOCK waited_ms=`.

## 7. Ryzyka i niewiadome

1. **Nie uruchomione na silniku po poprawce.** (Pierwszy test z 17.12 pokazał, że łańcuch dociera do silnika i zwraca poprawny JPEG; silnik sprzętowy nie był jednak użyty.) Pierwsze zdjęcie może ujawnić różnice w sekwencji wołań względem HAL (np. wymagane pola metadanych; helper podaje wyzerowany `metadata_buffer_t`). Każdy błąd → programowy koder, zdjęcie nie ginie.
2. **Spór o jedyny rdzeń**: blokada działa tylko, gdy wszystkie sesje przechodzą przez nową `libmmjpeg_interface.so` (HAL i helper — tak). Czekanie HAL na helper ≤ ~0,3–0,5 s; limit 4 s.
3. **Pamięć ION**: helper alokuje ok. 28–30 MB (wejście) + `jpeg_open` ok. 28 MB (bufor roboczy) równolegle z buforami HAL (ok. 28 MB). Przy braku ION: status 104 → programowo.
4. **Zysk mniejszy niż silnik sam**: kopia okna (20–50 ms), start procesu i `jpeg_open`/`create_session`/teardown (łącznie rząd 150–250 ms) wchodzą w koszt. Oczekiwane oszczędności ok. 0,6–0,8 s na zdjęcie tyłem 4:3 — do zmierzenia.
5. Włączenie propa przełącza demon z „stock” na obecny build (patrz pkt 3); zachowanie zwykłych żądań ARC jest takie jak przy innych propach `re16.*` już włączonych na telefonie.
6. `deploy.sh` przebudowuje politykę (`precompiled_sepolicy`/`.cil`) jak `deploy-1214`; reguła jest jednowierszowa i niekrytyczna (telefon działa `permissive`).
7. Skalowanie w silniku: jakość i zakres nieznane (pkt 0). Kolejny krok, jeśli czas helpera > 150 ms: stały helper bez narzutu startu procesu.
8. Zmiana `camera.msm8992.so` (HAL): jedyna zmiana to zniszczenie sesji JPEG po zadaniu przy `hwjpeg ≠ 0`; ścieżka niszczenia już istnieje (`CAMERA_CMD_TYPE_STOP_DATA_PROC`). Ryzyko: wyścig z końcem callbacku (niszczenie czeka na blokadę sesji `mm_jpeg_fbd`, więc bezpieczne) — do obserwacji w serii zdjęć.

## STAN ETAPU: zakończony (offline)

Niedokończone, wymaga telefonu: potwierdzenie `path=hw`, DQT/`DRI`/znaczników wyjścia silnika, pomiar czasu hw vs sw, test serii zdjęć (blokada JPEG), przód i 16:9.
