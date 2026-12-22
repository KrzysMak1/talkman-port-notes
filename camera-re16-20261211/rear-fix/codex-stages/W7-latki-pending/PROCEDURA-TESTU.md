# W7 na talkmanie — procedura dla Opusa

Codex (W7) · 20.12.2026 · do wykonania na urządzeniu po uzgodnieniu testu. Poniższe polecenia nie były wykonywane na telefonie w W7. Skrypty hosta uruchamiaj z katalogu `deploy/`. Bloki opisane jako „telefon” są poleceniami powłoki roota na tym samym urządzeniu. Zachowaj wyniki osobno dla każdego uruchomienia.

## 1. Przygotowanie i wdrożenie

1. Na bazie W1 obowiązuje kolejność **W2 → W3 → W6 → W4 → W7**. W4 zawiera W5. Zostaw kopie wszystkich etapów. W7 wymaga działającego roota, zapisywalnego vendor i możliwości powrotu do 9664 przez `install -r -d` na tej kompilacji userdebug. Zapewnij zasilanie i stabilne połączenie USB. Porównaj numer urządzenia z `LUMIA` (domyślnie `<SERIAL>`). Nie uruchamiaj równolegle drugiego wdrożenia.
2. Przed aktualizacją zachowaj `getprop`, `getenforce`, `ps -AZ`, `logcat -b all -d`, `dmesg` i zdjęcie kontrolne z punktu 3. Zapisz osobno dokładne wartości `persist.camera.talkman.ackdiag`, `persist.vendor.camera.talkman.re16.ccistamp` i `persist.camera.talkman.windowsarc`. Sprawdź, czy nie pozostały aktywne przełączniki z prób. Skrypt nie zmienia propów. Zamknij aparat.
3. Na hoście sprawdź paczkę i uruchom wdrożenie.

```bash
(cd new && sha256sum -c ../new.sha256) && bash deploy.sh
```

Skrypt odrzuca inną partycję niż `/dev/block/mmcblk0p37`, inny boot W1 (SHA z pierwszych 10 375 168 B), APK inne niż 9664 W1 oraz niezgodne sumy z `prereq.sha256` i `base.sha256`. Zapisuje w `phone-backup/` całą partycję 35 651 584 B, APK, cztery polityki, numer i propy. Nie nadpisuje istniejącej kopii. Po weryfikacji podmienia polityki, zapisuje boot, sprawdza odczyt wraz z końcówką, instaluje APK przez `install -r` i sprawdza jego SHA przed rebootem. Przy błędzie przejdź do punktu 5.

## 2. Po restarcie i uruchomieniu aplikacji

Na telefonie sprawdź, czy start systemu się zakończył. Zapisz wyniki i porównaj SHA czterech plików vendor z `new.sha256`. Zachowaj pełny dziennik od startu, także przy błędzie.

```sh
getprop sys.boot_completed
getenforce
cat /proc/cmdline
dumpsys package org.lineageos.lumiacamera | grep -E 'versionCode=|seInfo='
cd /vendor/etc/selinux
sha256sum vendor_mac_permissions.xml vendor_seapp_contexts vendor_sepolicy.cil precompiled_sepolicy
ls -Z /sys/module/msm_sensor/parameters/talkman_cci_ack_last
cat /sys/module/msm_sensor/parameters/talkman_cci_ack_last
am force-stop org.lineageos.lumiacamera
am start -W -n org.lineageos.lumiacamera/net.sourceforge.opencamera.MainActivity
ps -Z -A
ps -A -o LABEL:80,PID,ARGS
```

Oczekuj `9665`, seinfo `lumia_camera` (możliwy sufiks SDK), etykiety `sysfs_camera` i początkowo `disabled`. Zapisz ostatni wynik jako `ps.txt` na hoście. Szersze pole LABEL chroni przed ucięciem kategorii MLS. Uruchom `python3 check-phone.py ps.txt`. Wymagany jest główny proces `org.lineageos.lumiacamera` z etykietą `u:r:lumia_camera_app:s0:…`. Samo istnienie procesu usługi `camera` nie wystarczy. Przy braku procesu, innej domenie lub błędach ładowania polityki przerwij próbę.

Cmdline W1 zawiera `androidboot.selinux=permissive`. Zanotuj rzeczywisty wynik `getenforce`. W trybie Permissive zbierz także odmowy z `permissive=1`. Taki wynik nie potwierdza działania w Enforcing. Nie przełączaj trybu w ramach tej próby.

## 3. Zdjęcie ARC i odmowy AVC

Użyj [sceny A](../../../SCENA-TESTOWA.md), tego samego kadru, oświetlenia i ustawień jak przed zmianą. Tył 4:3, 1×, pojedynczy JPEG, lampa wyłączona. Potwierdź `getprop persist.camera.talkman.windowsarc` = 1 i `getprop init.svc.talkman-icarosd` = running. Jeżeli ARC jest wyłączone, do osobnej próby włącz `setprop persist.camera.talkman.windowsarc 1` i ponownie otwórz aparat. Zachowaj domyślne re16. Zrób zdjęcie, poczekaj na zapis, otwórz JPEG i zachowaj oryginał z EXIF. Sprawdź przód i powrót na tył.

Na telefonie po zdjęciu oraz po punkcie 4 zapisz pełne `logcat -b all -d -v threadtime` i `dmesg`. Na hoście można odszukać zdarzenia poleceniem

```bash
grep -Ei 'avc:|SELinux|seapp|mac_permissions|LumiaWindowsArc|ARC_APPLIED|ARC_FALLBACK|TalkmanSensorACK|FATAL EXCEPTION' logcat.txt dmesg.txt
```

Wymagaj `ARC_APPLIED capture=… camera=0` dla tego ujęcia, bez `ARC_FALLBACK`, ANR, restartu usługi i nowych AVC względem kontroli. Porównaj PID/UID, scontext, tcontext, klasę i operację. Powtórz ścieżkę ImageSaver z X1. Powinny zniknąć odmowy `{ connectto }` do `u:r:camera:s0` dla `talkman_arc` i odczytu `vendor_talkman_camera_prop` (X1, w. 3769–3771). Sprawdź również przekazane fd oraz odczyt sysfs. Dawne odmowy `vendor_default_prop` w AsyncTask (X1, w. 597–598) rejestruj oddzielnie. W7 nie nadaje tego uprawnienia. Brak wywołania ARC lub pusty log nie potwierdza poprawki.

## 4. Czas CCI

Po kontroli domyślnej zamknij aplikację. Na telefonie włącz diagnostykę tylko na czas próby. Sprawdź odczyt obu właściwości i parametru. Przygotuj manualną długą ekspozycję tyłu, tak by po otwarciu uzyskać `shift > 0`. Zbieraj logcat na żywo z tej próby do `logcat.txt`.

```sh
p=/sys/module/msm_sensor/parameters
echo 1 > "$p/talkman_cci_ack_stamp"
setprop persist.vendor.camera.talkman.re16.ccistamp 1
setprop persist.camera.talkman.ackdiag 1
getprop persist.vendor.camera.talkman.re16.ccistamp
getprop persist.camera.talkman.ackdiag
cat "$p/talkman_cci_ack_stamp"
i=0
while [ "$i" -lt 600 ]; do
    cat "$p/talkman_cci_ack_last" || break
    sleep 0.02
    i=$((i+1))
done > /data/local/tmp/w7-cci.txt
```

Podczas tej pętli otwórz aparat i zrób zdjęcie. Odczyt pokazuje tylko ostatni zapis na sensor, a `ack_log` raportuje pierwsze 16 zapisów na generację. Przenieś wynik na host jako `cci.txt`. Na hoście uruchom `python3 check-phone.py cci.txt logcat.txt`.

* Wiersz sysfs ma pola `cam valid seq mono_ns AG DG lines shift`. Dla tyłu wymagaj `0 1`, niezerowego seq i w logu `KERNEL_WRITE_SUCCESS profile=0 regs=17` z takimi samymi analogCode, digitalCode, coarse i shift. Musi zachodzić dokładnie `timeUs = mono_ns // 1000`. Liczniki seq i sequence są niezależne. Program wypisuje zgodne pary z niezerowym shift. Pojedyncza zgodność dowodzi przechwycenia tej próbki, nie wszystkich zapisów.
* Przy braku pary powtórz z nową sesją i zachowaj oba ślady. Samo `shift=0` nie testuje poprawki 0x3028. Sprawdź osobno krótki czas i przód (profil 1, pełny zapis 16, shift 0). Potwierdzenie zastosowania ekspozycji w klatce wymaga SOF. N+2 pozostaje **NIE 1:1 z Windows**.

## 5. Zakończenie lub powrót

Po próbie zamknij aplikację, przywróć dokładne poprzednie wartości zmienionych propów (dla pustej wartości użyj `setprop nazwa ''`), wykonaj `echo 0 > /sys/module/msm_sensor/parameters/talkman_cci_ack_stamp` i potwierdź `disabled` w `talkman_cci_ack_last`. Sprawdź ponowne otwarcie. Zachowaj logi i kopie lokalnie.

**Błąd po rozpoczęciu podmiany** — nie uruchamiaj ręcznie usług i nie restartuj urządzenia na mieszanym zestawie. Przywróć połączenie z tym samym urządzeniem. Z oryginalnego katalogu `deploy/` wykonaj `bash rollback.sh`. Nie usuwaj znaczników ani kopii. Nie używaj kopii E7 z W1. Powrót po przerwanym dd wymaga na hoście Python 3, nienaruszonej części partycji za obrazem oraz zgodności bloków 4096 B z W1 lub W7, z tolerancją jednego uszkodzonego bloku. Przy odmowie weryfikacji lub braku dostępu do powłoki przerwij i przekaż Opusowi log oraz stan kopii. Nie wymuszaj zapisu. Błąd przed utworzeniem kompletnej kopii nie wymaga przywracania partycji.

Powrót W7 odtwarza cztery pliki polityki, całą partycję z boot W1 i APK 9664 przez `install -r -d`, weryfikuje wynik i restartuje telefon. Sprawdź 9664, wcześniejszą domenę i działanie aparatu. W4 i W6 pozostają wgrane. Dalsze wycofywanie tylko w odwrotnej kolejności W4 → W6 → W3 → W2.
