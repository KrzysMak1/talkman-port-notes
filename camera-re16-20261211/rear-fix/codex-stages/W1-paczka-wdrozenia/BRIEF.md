# W1 — paczka wdrożenia na telefon: jądro + vendor + sepolicy + APK (offline, BEZ telefonu)

Wykonawca: Neon (gemini-4-neon-high); przy limicie Gemini przejmuje Sonnet w agy (podpis „Sonnet-agy (W1)”).
Start dopiero po „STAN ETAPU N6b: zakończony offline” (N6/RAPORT.md). Katalog roboczy: $WORK.
Zasady: `../../COMMON.md`, `rear-fix/LOCKS.md` (zablokuj, czego dotykasz), build tylko pod
`flock $WORK/.android-build.lock`, **żadnego adb / telefonu / fastboot / dd na urządzenie**
(wgrywa Opus), bez commitów, nie cofać F1–F11/N1–N6b. Graf: z $PROJECT `graphify query` przed grep.

Właściciel 19.12: „wgranie całej naszej pracy offline od ostatniego wgrania”, łącznie z jądrem. Stan telefonu (ostatnie wgrania):
jądro E7 17.12 (`codex-stages/E7-full-flash/boot-hill-full.img`, sha `072a831e…`), vendor E8/E8b 17.12 (`E8-hw-jpeg/deploy/`),
**vendor F1–F5 18.12 (`camera-re16-20261211/phone/deploy-F5/`, 30 plików, `new.sha256`) — to ostatnie wgranie**, APK 9662-e8 (F5 nie ruszał APK ani boot).
Wszystko zrobione offline po 18.12 15:49 (F6, F7, F8, F9, F10 – tylko analiza, F11, N1, N2, N3, N5/N5b, N6/N6b, oraz każdy wcześniejszy plik,
który w out/ różni się od wgranego) ma trafić do paczki.

## 1. Jądro → nowy boot.img
- Baza: drzewo jądra w stanie E7 (`E7-full-flash/scripts/build-kernel.sh hill` + `scripts/pack-variant-boot.sh`, ramdysk/cmdline/offsety
  jak `boot-hill-full.img`; DTB E6). Sprawdź, czy drzewo `kernel/mmo/msm8994` jest w stanie E7 (łatki `E7/patches/01-kernel-*`).
- Dołóż łatki pending: `F9-ois-redeye/pending/kernel-ois-powerdown-standby.patch` oraz `neon-tuning/N6-wejscia-arc/pending/kernel-cci-sof-ack.patch`
  (w wersji po N6b). Kopie sprzed do `W1/orig/`. Sprawdź `git apply --check`/`patch --dry-run`, potem nałóż.
- Wszystkie nowe zachowania jądra domyślnie wyłączone (parametry/propy = 0); przy wyłączonych — kod maszynowy niezmienionych
  obiektów jak E7 (porównaj `objdump -d -r` jak w E7 RAPORT §63).
- Zbuduj (gcc 4.9 jak E7), spakuj `W1/deploy/new/boot.img`, zapisz sha256; zachowaj też `boot-hill-full.img` E7 jako punkt powrotu.
- Jeśli coś w jądrze jest niezgodne z ramdyskiem/ROM-em (np. moduły .ko), opisz i zatrzymaj się na tej części (reszta W1 dalej).

## 2. APK
- Z N3 (`neon-tuning/N3*`, wersja 9663, patch `talkman_camera_app-re16-e1-e5-e8-n3.patch`) + `N6/pending/opencamera-arcwin1to1.patch`
  (po N6b) → versionCode **9664**. Podpis WYŁĄCZNIE `sign-apk.py`/`sign-apk-re16.py` obecnym kluczem (hasło z pliku `signing/password`,
  nigdy nie wypisuj/nie loguj). Cert musi być `25b90711…` jak 9662-e8/9663. Sprawdź `apksigner verify`.

## 3. Paczka `W1/deploy/` (wzór: `E7-full-flash/deploy/deploy.sh` + `rollback.sh`, `E8-hw-jpeg/deploy/deploy.sh`)
- `files.txt` + `new/`: SUMA plików ze wszystkich etapów od 12.12 (każdy `modules.sha256`/`files.txt`/`SHA256SUMS` w
  `rear-fix/codex-stages/*`, `rear-fix/neon-tuning/*`, `rear-fix/neon-p*`, `rear-fix/deploy-*`, `phone/deploy-F5`) w aktualnej wersji z
  `out/target/product/talkman/`; zaznacz w MANIFEST, które różnią się od `deploy-F5/new.sha256` / E8 / E7 (czyli realnie wgrywane).
  `deploy.sh` i tak pushuje tylko pliki różne od telefonu (porównanie sha jak E8). Nie pomiń plików system/ (jeśli etap zmienił),
  sepolicy (`vendor_sepolicy.cil`, `precompiled_sepolicy`, `vendor_property_contexts`, `vendor_file_contexts` jeśli zmienione),
  rc/init (`talkman-ois.rc` itd.), nowe binaria (`talkman-icaros-worker`…), pliki `/data/vendor/...` NIE.
  Dla każdego pliku: źródłowy etap + sha256 w `W1/MANIFEST.md`. Sprawdź, czy `vendor.prop`/`build.prop` zmiany (domyślne propy) też trzeba
  przenieść — jeśli tak, jak (wpis w `files.txt` albo `setprop` w osobnym kroku).
- `deploy.sh`: root → kopia z telefonu (props, każdy zmieniany plik, `boot` przez dd do `phone-backup/boot.img`) → remount vendor →
  push → chmod/chown/`restorecon` (także nowe pliki rc/bin) → weryfikacja SHA → `dd` boot.img (z kontrolą partycji `mmcblk0p37` i sha
  obecnego boot = E7 `072a831e…`, inaczej FORCE) → `install -r` APK 9664 → reboot. Wszystkie propy re16.* zostają domyślne (0).
- `rollback.sh`: przywraca pliki z `phone-backup/`, boot z kopii, APK z `app-before.apk`.
- `bash -n` obu skryptów; test na sucho: skrypt hosta, który podmienia `adb` na atrapę (fake adb w PATH) i sprawdza kolejność i listę operacji.
- `W1/PROCEDURA-TESTU.md`: kolejność testów na telefonie wg „Testy odłożone” w `KOLEJKA-1do1.md` (kontrola wszystkie propy=0 → 0 AVC,
  dmesg jądra; potem po jednym: F6–F9 (lampa/AWB, OIS, red-eye), N1, N2 nativemodes, N5 arcworker, zsl=1/2, N6 arcwin1to1, APK 9664),
  dla każdego: komendy setprop/stop/start, co zebrać (logcat filtry, dmesg, pliki zdjęć), oczekiwane logi, kryterium OK.

## Wyjście
`W1/RAPORT.md` po polsku: co w paczce (lista + sha), jak zbudowane jądro i APK, wynik testów na sucho, ryzyka (np. rozmiar boot,
moduły jądra), „NIE 1:1 z Windows” jeśli dotyczy + LUKI.md; wiersz W1 w `KOLEJKA-1do1.md`; blokady zwolnione;
na końcu **„STAN ETAPU W1: zakończony offline”**.

## Uwagi z ponownego przeglądu N6b (Opus 20:25) — obowiązkowe w W1
1. `N6/pending/kernel-cci-sof-ack.patch` używa `ktime_get_ns()`, którego NIE MA w jądrze 3.10.108 (`kernel/mmo/msm8994`) → błąd linkowania.
   Zamień na `ktime_to_ns(ktime_get())` (CLOCK_MONOTONIC) przy nakładaniu w W1 i popraw plik w `N6/pending/` (zablokuj w LOCKS).
2. `N6/pending/opencamera-arcwin1to1.patch`: `queryFrontStrictMatchAsync()` działa przy każdym otwarciu przodu także przy arcwin1to1=0
   i ustawia `strictRawMatch=false` (zmiana zachowania vs przed N6). Ogranicz do `features & 128`, potem dopiero buduj APK 9664.
3. (drobne, jeśli tanie) `arc_frame_v2_store`: nie zastępuj wpisu źródłem o niższym priorytecie (sof-ack > f3 > iso-split); test.
   Jeśli zmieniasz moduły N6 — przebuduj, zaktualizuj `N6/modules.sha256` i `N6/run-checks.sh` musi przejść.
