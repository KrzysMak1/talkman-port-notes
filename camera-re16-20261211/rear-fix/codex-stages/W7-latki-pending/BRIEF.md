# W7: integracja trzech łatek pending z W6 (offline, bez telefonu)

Zgoda właściciela z 20.12.2026 obejmuje wszystkie trzy łatki, także zmianę w jądrze (`kernel/**`) i nowy boot.img.
Wykonawca: Codex (podpis „Codex (W7)”). Katalog roboczy: `$WORK`.
Najpierw przeczytaj `W6-reszta-luk/RAPORT.md` (rozdziały 6 i 8, „Uzupełnienie do 6 i 8”) oraz `W1-paczka-wdrozenia/BRIEF.md` i `RAPORT.md`, bo W1 zbudował już boot, sepolicy i APK. Powtórz jego metody, nie wymyślaj nowych.

Łatki są w `W6-reszta-luk/pending/`:

1. `cci-imx230-shift.patch`
   - Jądro: dekoder shift CCI czyta 0x3028 zamiast 0x3100, tylko dla tylnego aparatu.
   - Nałóż łatkę na drzewo w stanie W1 (`android-19/kernel/mmo/msm8994`). Zbuduj i spakuj boot.img tak samo jak W1 (gcc 4.9, ramdysk, cmdline i DTB jak w W1).
   - Wynik: `deploy/new/boot.img` z sumą sha256. Punktem powrotu jest boot z W1, czyli to, co jest teraz na telefonie.
   - Test: `tests/cci_shift.py` z W6 na zintegrowanym źródle.
2. `selinux-lumia.patch`
   - Seinfo i domena `lumia_camera_app` dla certyfikatu 25b90711… oraz `org.lineageos.lumiacamera`, plus genfs dla `talkman_cci_ack_last`.
   - Zintegruj łatkę w `android-19/device/msft/talkman/sepolicy` razem z mac_permissions.
   - Zbuduj polityki tak jak W1 (Ninja z grafu, nie Soong).
   - Sprawdź ją kontrolą neverallow, porównując z bazą: te same 11 istniejących naruszeń i żadnych nowych. Sprawdź też checkseapp i secilc.
   - W paczce mają być wszystkie pliki selinux potrzebne na telefonie, łącznie z plikami system_ext i system, jeśli mac_permissions tam trafia.
   - Opisz, jak paczka sprawdzi po wgraniu, w jakiej domenie działa proces aparatu.
3. `opencamera-v6.patch`
   - APK: tylko porządek nazw w masce v6, bez zmiany ABI.
   - Nałóż łatkę i zbuduj APK z kolejnym versionCode po W1.
   - Podpisuj WYŁĄCZNIE przez `sign-apk.py` lub `sign-apk-re16.py` obecnym kluczem. Hasło czytaj z pliku `signing/password`. Nigdy go nie wypisuj ani nie loguj.
   - Certyfikat musi być `25b90711…`. Potwierdź to przez `apksigner verify`.

## Paczka W7

- `deploy/` zawiera deploy.sh, rollback.sh, files.txt, new/ i new.sha256 według wzoru W6, z poprawkami z recenzji W6:
  - `|| true` przy stop,
  - strażnik `[ -n "$f" ]` we wszystkich pętlach,
  - po błędzie SHA po `mv`: żadnego restartu usług na mieszanym zestawie, tylko komunikat o rollbacku.
- Boot zapisuj przez `dd` z kontrolą partycji `mmcblk0p37` i sumy obecnego boot (W1), a kopię zapasową zrób najpierw.
- APK instaluj przez `install -r`, kopię zapasową bieżącego APK zrób najpierw.
- Kolejność wdrożenia: W2 → W3 → W6 → W4 → W7. Wszystkie propy re16 pozostają domyślne.
- `PROCEDURA-TESTU.md` dla Opusa:
  - po reboot sprawdzić domenę procesu aparatu (`ps -Z`), brak nowych AVC i zniknięcie AVC z X1 (connectto do camera, vendor_talkman_camera_prop);
  - z `re16.ccistamp=1` i `persist.camera.talkman.ackdiag=1` porównać timeUs z mono_ns/1000;
  - zdjęcie testowe ARC.

## Ograniczenia

- Graf przed grep: komendy `graphify` uruchamiaj z `$PROJECT`, w kolejności grafów z CLAUDE.md projektu.
- Build tylko pod `flock $WORK/.android-build.lock`.
- Bez adb, telefonu, fastboot i commitów.
- Kopie zmienianych plików współdzielonych zapisz w `orig/`.
- Heurystyki oznaczaj „NIE 1:1 z Windows”.
- Materiały Microsoftu zostają lokalnie.
- Raport po polsku w `RAPORT.md`. Na końcu, gdy paczka jest kompletna i testy offline przechodzą, dopisz „STAN ETAPU W7: zakończony offline”.
- Dopisz wiersz W7 do `camera-re16-20261211/KOLEJKA-1do1.md`.
