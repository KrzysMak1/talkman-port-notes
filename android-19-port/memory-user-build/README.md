# Lumia 950 — RAM, microG i wariant user

Pierwszy start 12L pozostaje na `lineage_talkman-userdebug`. Samodzielne sprawdzenie reguł SELinux dla `user` przeszło. Kompilacja całego wariantu i uruchomienie go z SELinux enforcing wymagają dalszej integracji.

## Pamięć

- `device/msft/talkman/rootdir/etc/init.talkman.rc:145` — wybór kompresora pozostawiono sterownikowi. Zarówno `mmo_defconfig`, jak i istniejący `out/target/product/talkman/obj/KERNEL_OBJ/.config` mają `CONFIG_ZRAM=y`, `CONFIG_LZO_COMPRESS=y` i wyłączone `CONFIG_ZRAM_LZ4_COMPRESS`. W `drivers/block/zram/zram_drv.c` domyślny kompresor to LZO. Zapis nazwy `lz4` w tym sterowniku może się powieść, po czym ustawienie `disksize` zawiedzie przy tworzeniu kompresora. Usunięcie zapisu pozwala wystartować na sprzętowej konfiguracji ROM-u i na jądrze z innym działającym ustawieniem domyślnym.
- `rootdir/etc/fstab.talkman:27` — 1152 MiB = 1207959552 B, czyli 1024 + 128 MiB (+12,5%) i 37,5% z nominalnych 3072 MiB. Dodatkowe 128 MiB stron logicznych przy przykładowym współczynniku 2:1 kosztuje ok. 64 MiB RAM plus metadane i narzut alokatora. Tablica stron rośnie o 32768 wpisów przy stronach 4 KiB. Przy danych słabo kompresowalnych narzut może zbliżyć się do 128 MiB plus metadane. Limit logiczny zram wraz z niewielkim przyrostem zmniejsza koszt tej niepewności.
- `rootdir/etc/init.talkman.rc:151` — `swappiness=70` wobec domyślnego 60 w `mm/vmscan.c`. Dla tej wersji jądra bazowe wagi anon/plik przesuwają się z 60/140 do 70/130, przed uwzględnieniem historii reclaimu. To daje większą szansę usunięcia zimnych stron anonimowych przy zachowaniu plików i kodu w cache. Początkową nastawę trzeba sprawdzić na telefonie, zwłaszcza przy obciążeniu LZO. Zachowano 4 strumienie (istniejący limit współbieżności) i `page-cluster=0` (strona 4 KiB na odczyt swap bez dodatkowego readahead). `sepolicy/file.te:10`, `sepolicy/genfs_contexts:2` i `sepolicy/vendor_init.te:3` nadają zgodę na zapis jednego węzła. Nieudany zapis pozostawia wartość jądra. Brak zram lub nieudany `swapon_all` pozostawia system bez tego swapu. Init loguje błąd i kontynuuje akcje.
- `device.mk:25` zachowuje profil ART 8/192/512 MiB (start/growth limit/max). Nie ma pomiarów uzasadniających zwiększenie stert kosztem cache aplikacji. Ustawienia `ro.lmk.use_psi=false` i `ro.lmk.use_minfree_levels=true` z `device.mk:95` nadal pasują do ścieżki bez PSI i MEMCG. Wariant `user` w `rootdir/Android.mk:24` wybiera `rootdir/etc/fstab-verity.talkman` dla vendor. Jeśli wybór pozostanie, koordynator powinien zmienić jego `zramsize=533413200` na `zramsize=1207959552`. Przy ujednoliceniu fstab opisanym poniżej wartość zostanie odziedziczona z edytowanego pliku.

### Progi LMK do włączenia przez koordynatora

`ProcessList.java:437,944–1033` oblicza sześć par i wysyła `LMK_TARGET`. `lmkd.cpp:1355–1428` zapisuje je do sysfs sterownika. Właściwości `ro.lmk.*` nie zawierają nastawy tych sześciu progów. Zapis z init rywalizowałby z frameworkiem po ponownym połączeniu z lmkd. Dokładna zmiana poza zakresem tego zadania to dodanie w `device/msft/talkman/overlay/frameworks/base/core/res/res/values/config.xml`, wewnątrz `<resources>`, wpisu:

```xml
<integer name="config_lowMemoryKillerMinFreeKbytesAbsolute">262144</integer>
```

Zachować kolejność i wartości `oom_score_adj` z `ProcessList`. Skala RAM dochodzi do 1 od 700 MiB. Dwa ostatnie progi arm64 rosną w źródle odpowiednio ×1,5 i ×1,75. Proponowane 256 MiB to 1/12 nominalnego RAM oraz −59 MiB względem 315 MiB w ostatnim slocie (−18,73%). Framework skaluje proporcje przez `262144 / 322560 = 256/315`, obcina do całych KiB, a potem do stron 4 KiB w protokole. Utrzymuje oddzielną rezerwę powierzchni UI. Dla 1440 × 2560 × 4 B × 3 bufory wynosi ona 43200 KiB, o ile nie zmieniono zasobu tej rezerwy.

| oom_score_adj | Bazowo KiB | Bazowo strony | Propozycja KiB | Propozycja strony |
| ---: | ---: | ---: | ---: | ---: |
| 0 | 73728 | 18432 | 59918 | 14979 |
| 100 | 92160 | 23040 | 74898 | 18724 |
| 200 | 110592 | 27648 | 89877 | 22469 |
| 250 | 129024 | 32256 | 104857 | 26214 |
| 900 | 221184 | 55296 | 179755 | 44938 |
| 950 | 322560 | 80640 | 262144 | 65536 |

Sterownik wymaga, aby skorygowana liczba wolnych stron i liczba stron plikowych jednocześnie spadły poniżej progu. Zmniejszenie progu zatem opóźnia zabijanie i może zwiększyć czas reclaimu. Mierzyć zimne starty, klatki i `allocstall`. Jeżeli opóźnienie rośnie, wycofać najpierw overlay LMK, potem osobno porównać `swappiness=60` i `70`. Progi bazowe pozostają aktywne w tym zestawie łatek.

## microG

- `frameworks/base/services/core/java/com/android/server/pm/PackageManagerService.java:8957–8998` — usunięto warunek kompilacji debuggable z `isMicrogSigned()`. Deklaracja natywna pozostała potrzebna rejestracji w `services/core/jni/com_android_server_pm_PackageManagerService.cpp:29`. `AppsFilter.java:748` używa tego samego predykatu i nadal wymaga `forceQueryable` dla wyjątku microG.
- Lineage w tym drzewie nie deklaruje ani nie sprawdza przyznania `android.permission.FAKE_PACKAGE_SIGNATURE`. Oba dostarczone APK proszą o nią w swoich manifestach. Zachowano reguły tego wariantu Lineage: nazwa `com.google.android.gms` lub `com.android.vending`, dokładny zestaw z jednym certyfikatem microG oraz dokładnie ten podpis Google, który przewiduje stała `MICROG_FAKE_SIGNATURE`. Brakująca zgodna nazwa, podpis lub metadana nie daje fałszywego podpisu. `device/msft/talkman/microg/microg.mk:1` odzwierciedla oba warianty buildu. Certyfikat obu dostarczonych APK to `9bd06727e62796c0130eb6dab39b73157451582cbd138e86c468acc395d14165`.

## Wariant user

- `device/msft/talkman/lineage_talkman.mk:20–27` ustawia `WITH_ADB_INSECURE` tylko dla `userdebug/eng`. Dla `user` Lineage generuje `ro.adb.secure=1`. `rootdir/etc/init.talkman.bootlog.sh:18` wychodzi przed zapisem do `/cache` przy `ro.debuggable` innym niż 1, także przy braku odczytu tej właściwości. Stare logi z userdebug pozostają na partycji. Usługa ma `disabled` i `oneshot` i jest uruchamiana jawnie w `post-fs`.
- `sepolicy/init.te:11,28,60` i `sepolicy/vendor_init.te:13` — pięć konfliktów `neverallow` ograniczono do istniejącego diagnostycznego wariantu polityki. Dotyczy to `execute_no_trans` dla USB, powłoki i toolboxa oraz `setattr` na `gps_conf_file` dla `init` i `vendor_init`. Test samodzielny po zmianie zamyka oba etapy platformowego `sepolicy_neverallows` dla `user`.

### Zmiany poza własnością zadania i warunki testu user

1. `BoardConfig.mk:232–234` już warunkuje `SELINUX_IGNORE_NEVERALLOWS := true` przez `$(filter userdebug eng,$(TARGET_BUILD_VARIANT))`. Zachować ten warunek. Ten sam warunek powinien objąć sam wiersz `androidboot.selinux=permissive` z linii 64. Init produkcyjny w 12L kompiluje się bez `ALLOW_PERMISSIVE_SELINUX`, więc z tym argumentem i tak może uruchomić enforcing. Przed próbą `user` zebrać AVC na `userdebug` i zweryfikować enforcing w osobnym obrazie diagnostycznym.
2. `vendor.prop:55` zawsze wnosi `ro.secure=0`. `property_service.cpp:1082` ładuje vendor później niż system, a adbd używa tej właściwości również przy `ro.debuggable=0`. Usunąć `ro.secure=0` ze statycznego `vendor.prop` i przenieść je do `PRODUCT_VENDOR_PROPERTIES += ro.secure=0` pod warunek `userdebug/eng` w wspólnym `device.mk`, żeby zachować oba dotychczasowe produkty diagnostyczne. Sprawdzić końcowe pliki system i vendor oraz rzeczywiste UID adbd.
3. `device.mk:332–340,556–562` i `rootdir/Android.mk:24–28` wybierają dla `user` inny fstab i stary produkt verity. Przed użyciem aktualnej ścieżki paczki TWRP najkrótszy wariant zgodności to używanie `etc/fstab.talkman` dla obu wariantów w module vendor oraz dla obu kopii ramdysku, i wycofanie całego bloku dziedziczenia `verity.mk` dla `user` razem z `PRODUCT_SYSTEM_VERITY_PARTITION`. Wymaga to decyzji koordynatora dotyczącej integralności obrazu. Jeśli verity ma zostać, trzeba uzgodnić flagi i podpis obu obrazów z fs_mgr 12L. W parserze `verify` jest flagą bez argumentu, obecny fstab używa `verify=…`, `PRODUCT_VENDOR_VERITY_PARTITION` jest zakomentowane, a `verity.mk` żąda FEC przy wyłączonym `CONFIG_DM_VERITY_FEC`. Stary fstab ma też `forcefdeorfbe` dla `/data` zamiast `encryptable=footer`. Do próby migracji danych zachować dokładnie konfigurację userdata z fstab diagnostycznego. Po rozwiązaniu fstab ponownie sprawdzić sposób montowania system/vendor i działanie recovery.
4. `rootdir/etc/init.talkman.usb.rc:29,41,58` oraz `init.talkman.misc.rc:5` wykonują skrypty USB i BT z domyślną domeną. Dla enforcing przypisać obu skryptom osobne typy pliku wykonawczego i domeny z `init_daemon_domain`, wtedy wywołania `exec -` przejdą automatycznie w odpowiednią domenę. USB potrzebuje dostępu do odpowiednich węzłów g_android/role i właściwości konfiguracji USB. BT potrzebuje odczytu pliku `/persist/bdaddr.txt` i kontrolowanej drogi ustawienia `ro.boot.btmacaddr`. Sprawdzić AVC przed nadaniem każdej reguły. Pozostawić `gps.conf` na partycjach RO w trybie 0644 w czasie pakowania (potwierdzono w istniejących obrazach). Usunąć redundantne `chmod 0644` dla kopii GPS z `init.talkman.rc:256,257,470,471` oraz `init.talkman.gps.rc:33–34`.
5. Pomocnicze usługi nadal wymagają kwalifikacji wariantu `user`: w `init.talkman.rc:135,643,660` ograniczyć start `talkman-cci-perm` i ramdump do diagnostyki. `init.talkman.ramdump.rc` ma triggery dla obu wartości swojego przełącznika, więc zweryfikować je także przy zachowanym `persist.*` z poprzedniego ROM-u. W `init.talkman.diag.rc` ograniczyć `cnss_diag` oraz tworzenie `/data/diag_logs` i `chmod 666 /dev/diag` do diagnostyki. `init.talkman.logd.rc` uruchamia adbd wcześnie, a `system.prop` i `init.talkman.usb.rc:13` domyślnie uruchamiają gadget ADB. Jeśli `user` ma mieć ADB tylko na żądanie użytkownika, trzeba warunkować zarówno domyślne `persist.sys.usb.config=adb`, jak i wymuszenia rc oraz skryptu USB. Uwierzytelnione ADB w zadaniu pozostaje potrzebne do prób.
6. `AndroidProducts.mk:21` `COMMON_LUNCH_CHOICES` steruje listą podpowiedzi. Jawny `lunch lineage_talkman-user` nie wymaga dodania do listy. `tools/check_12l.py` używa roota i sprawdza permissive, reguły iptables oraz dmesg. `tools/usb_insert_logger.py` wymaga roota również do zapisu węzłów. Oba uruchamiać na `userdebug`. `tools/fetch_bootlog.py` uruchamiać na diagnostycznym Androidzie lub w TWRP. W `flash-day/backup_12l.py` krok `props` może na `user` wykonać odczyt publicznych właściwości zwykłą powłoką, po pominięciu `adb root`. Kopia, flash i rollback mają dalej używać sprawdzonego TWRP z root. Narzędzia i procedurę flash-day zostawiono koordynatorowi.

## Polecenia testowe dla właściciela

Najpierw porównać bazowy i zmieniony `userdebug` w tym samym stanie aplikacji i temperatury. Po uruchomieniu sprawdzić:

```sh
adb -s <SERIAL> root
adb -s <SERIAL> wait-for-device
adb -s <SERIAL> shell 'getprop sys.boot_completed; getprop ro.build.type; getenforce; getprop sys.lmk.minfree_levels; cat /sys/module/lowmemorykiller/parameters/{adj,minfree}; cat /proc/sys/vm/{swappiness,page-cluster}; cat /proc/swaps; cat /sys/block/zram0/{disksize,comp_algorithm,max_comp_streams}; cat /proc/meminfo'
adb -s <SERIAL> shell 'for node in mm_stat orig_data_size compr_data_size mem_used_total; do p=/sys/block/zram0/$node; [ ! -r "$p" ] || cat "$p"; done'
adb -s <SERIAL> shell 'grep -E "^(allocstall|pgscan_direct|pgmajfault|pswpin|pswpout)" /proc/vmstat'
adb -s <SERIAL> shell 'logcat -d -b all -s lmkd; dmesg | grep -Ei "lowmemorykiller|zram|oom.kill"'
adb -s <SERIAL> shell dumpsys gfxinfo com.android.settings reset
adb -s <SERIAL> shell am start -W -a android.settings.SETTINGS
adb -s <SERIAL> shell am start -W -a android.media.action.IMAGE_CAPTURE
adb -s <SERIAL> shell am start -W -a android.intent.action.VIEW -d https://example.com
adb -s <SERIAL> shell am start -W -a android.settings.SETTINGS
adb -s <SERIAL> shell dumpsys gfxinfo com.android.settings framestats
adb -s <SERIAL> shell dumpsys activity processes > talkman-processes.txt
adb -s <SERIAL> shell 'ls -l /cache/talkman-bootlog/boot.0; cat /cache/talkman-bootlog/boot.0/complete'
```

Powtórzyć sekwencję przełączania podczas przewijania ustawień i po zapełnieniu cache kilkoma aplikacjami. Zbierać liczniki przed i po. Na `userdebug` oczekiwane są aktywny swap z `disksize=1207959552`, algorytm `[lzo]`, `swappiness=70` i `page-cluster=0`. Same kilobajty w `/proc/swaps` mogą być mniejsze o stronę nagłówka. `adj` ma być `0,100,200,250,900,950`. Bez dodatkowego overlayu oczekiwane są bazowe `minfree` z tabeli.

Po zamknięciu zmian koordynatora i kompilacji `user`, z uprzednio autoryzowanym ADB:

```sh
adb -s <SERIAL> shell 'getprop sys.boot_completed; getprop ro.build.type; getprop ro.debuggable; getprop ro.adb.secure; getprop ro.secure; id; getenforce; getprop init.svc.talkman-bootlog; cat /proc/swaps'
adb -s <SERIAL> root
adb -s <SERIAL> shell pm path com.google.android.gms
adb -s <SERIAL> shell pm path com.android.vending
adb -s <SERIAL> shell monkey -p com.google.android.gms -c android.intent.category.LAUNCHER 1
adb -s <SERIAL> logcat -d -b all -s PackageManager
```

Oczekiwane `user`, `ro.debuggable=0`, oba `ro.*secure=1`, UID 2000, odmowa `adb root`, enforcing i brak nowego zapisu czarnej skrzynki (porównać z TWRP czas `boot.0`). W oknie microG wejść w Self-Check i sprawdzić podszywanie oraz oba pakiety. W teście aplikacyjnym odczytać `getPackageInfo` dla obu nazw przez `GET_SIGNATURES` i `GET_SIGNING_CERTIFICATES`. Porównać oba raportowane podpisy z `MICROG_FAKE_SIGNATURE`. Na osobnej instalacji testowej z APK o obcej nazwie lub podpisie i tej samej metadanej wynik musi wskazywać prawdziwy podpis APK. Sam `dumpsys package` służy do kontroli instalacji, ponieważ prezentuje stan rejestru z prawdziwym podpisem. Sprawdzić też Wi-Fi, BT, GPS, aparat, połączenie głosowe i ponowne połączenie autoryzowanego ADB.

## Wyniki hosta i dostarczenie zmian

- `sh -n` i `host_init_verifier` z plikami passwd z istniejącego obrazu przeszły. Próbę wczesnego wyjścia czarnej skrzynki wykonano z podstawionym `getprop` dla `user`, braku właściwości i jawnie wyłączonej rejestracji na `userdebug`.
- `apksigner verify` dla API 32 przechodzi dla obu APK. `aapt dump xmltree` oraz `aapt dump --values resources` potwierdzają zgodne z PMS wartości metadanych, nazwy i wpis żądania uprawnienia w APK.
- `build/soong/soong_ui.bash --make-mode selinux_policy` dla `user` z osobnym `OUT_DIR` zatrzymało się przy `.path_interposer_log` z `setsockopt: operation not permitted`. Użyto poleceń m4 `policy.conf` i `policy_2.conf` z istniejącego Ninja dla `target_build_variant=user`, potem `checkpolicy -M -c 30` i `sepolicy-analyze neverallow -w -f`. Przed zmianą pięć naruszeń. Po zmianie oba etapy przeszły, a lista domen permissive była pusta. Pełny graf Soong, split CIL i gotowe obrazy `user` pozostają do sprawdzenia.
- `git diff --check` dla dotkniętej ścieżki frameworka i `git apply --reverse --check --whitespace=error` dla obu łatek przeszły. Git urządzenia wskazuje na brakujące `.repo/projects/device/msft/talkman.git`. Łatka urządzenia powstała przez `git diff --no-index` na kopiach plików sprzed własnych modyfikacji i po nich. Łatka frameworka obejmuje jedynie zmieniony plik PMS. Docelowy katalog `android-19-port/memory-user-build` jest zamontowany tylko do odczytu w tej sesji, więc raport i łatki są w katalogu zastępczym. Kompilacji całego ROM-u i poleceń na telefonie nie wykonywano.
