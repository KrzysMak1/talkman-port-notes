# Zamrażanie aplikacji w pamięci podręcznej na Lumii 950

Backport Bindera i obsługa cgroup v1 są w drzewie Androida 19.1. Na obecnym jądrze 3.10 Android pozostawi funkcję wyłączoną. Włączenie wymaga uzupełnienia obsługi SIGKILL w freezerze jądra i podpięcia `freezer.mk` przez koordynatora.

## Zmiany

| Plik | Zmiana |
| --- | --- |
| `kernel/mmo/msm8994/include/uapi/linux/android/binder.h:189` | Dwie 12-bajtowe struktury oraz numery Linuksa 5.15. `BINDER_FREEZE=0x400c620e`, `BINDER_GET_FROZEN_INFO=0xc00c620f`, `BR_FROZEN_REPLY=0x7212`. |
| `kernel/mmo/msm8994/drivers/android/binder.c:2124` | Odrzuca nowe synchroniczne wywołania do zamrożonego celu i rejestruje flagę. Kolejkuje oneway w istniejącej, ograniczonej pojemnością kolejce. Odpowiedzi do rozpoczętych transakcji mogą dojść podczas opróżniania. |
| `kernel/mmo/msm8994/drivers/android/binder.c:3481` | Dwa ioctl dostępne dla UID systemu oraz `CAP_SYS_ADMIN`. Obejmują wszystkie konteksty danego TGID. Stan, bufory i stosy są odczytywane pod własnym `binder_main_lock` każdego kontekstu. Jądro czeka między odczytami bez blokad kontekstów, a `-EAGAIN` lub przerwanie cofa stan na wszystkich kontekstach. Referencja do `struct pid` rozróżnia powtórnie przydzielony numer PID. `binder_open` dziedziczy stan z istniejącego uchwytu danego procesu. |
| `device/msft/talkman/configs/cgroups.json:9`, `configs/task_profiles.json:2`, `freezer/freezer.mk:3` | Opcjonalny kontroler v1 `freezer` dzieli drzewo `/acct` z `cpuacct` i ma własny atrybut `FreezerStateV1`. Fragment produktu instaluje atrybut w `/vendor/etc/task_profiles.json`. |
| `system/core/libprocessgroup/setup/cgroup_map_write.cpp:308` | Gdy oba opcjonalnie współdzielone kontrolery v1 wskazują `/acct`, init próbuje montowania `cpuacct,freezer`. Przy braku kontrolera albo potwierdzenia obsługi SIGKILL wraca do zwykłego montowania `cpuacct`. Jeśli cofnięcie montowania się nie powiedzie, aktywne `cpuacct` pozostaje dostępne i framework nadal blokuje zamrażanie. |
| `system/core/libprocessgroup/cgroup_map.cpp:118`, `processgroup.cpp:452` | Parser `/proc/<pid>/cgroup` rozpoznaje całe nazwy kontrolerów w hierarchii współdzielonej. Istniejący kod tworzenia grup nadaje UID systemu tylko plikowi `freezer.state` w grupie PID. Tworzenie i sprzątanie grup wykorzystują dotychczasowe `/acct/uid_UID/pid_PID`. |
| `frameworks/base/services/core/jni/com_android_server_am_CachedAppOptimizer.cpp:294` | Wybiera v1 po odczycie `/acct/freezer.killable=1` i potwierdzeniu członkostwa w kontrolerze. Sprawdza także `BINDER_FREEZE` przez odblokowanie własnego PID. Dla v2 odczytuje `cgroup.freeze` i zachowuje profile `Frozen`/`Unfrozen`. |
| `frameworks/base/services/core/jni/com_android_server_am_CachedAppOptimizer.cpp:320` | Na v1 sprawdza, czy PID należy do oczekiwanej grupy UID/PID, zapisuje `FROZEN` lub `THAWED`, a przy zamrażaniu sprawdza stan do 50 ms. Jeśli grupa pozostaje w `FREEZING`, cofa żądanie przez ten sam deskryptor. |
| `frameworks/base/services/core/java/com/android/server/am/CachedAppOptimizer.java:647`, `:980`, `:1400` | Włącza freezer według istniejącej domyślnej wartości DeviceConfig `true`, po pozytywnym sprawdzeniu możliwości. Ustawienie globalne `cached_apps_freezer=disabled` anuluje zaplanowane zamrażanie i odmraża zarządzane aplikacje. Błąd przy zamrożeniu Bindera zostawia proces aktywny. Błąd zamrożenia grupy cofa stan Bindera. Jeśli cofnięcie stanu albo odmrożenie v1 się nie uda, AMS kończy dany proces. |

Protokół Binder 8 i `BR_TRANSACTION_SEC_CTX` zachowują swoje wartości. AOSP libbinder korzysta z istniejącego kodu. `CONFIG_CGROUP_FREEZER=y` jest już w defconfigu. Montowanie odbywa się podczas konfiguracji cgroups w init i nie wymaga osobnego rc. Android respektuje `activity_manager_native_boot/use_freezer=false` oraz jawne ustawienia użytkownika. Nie jest potrzebne zapisywanie tego ustawienia przy starcie.

Źródła ABI i semantyki sterownika: [Linux 5.15 UAPI](https://github.com/torvalds/linux/blob/v5.15/include/uapi/linux/android/binder.h), [Linux 5.15 Binder](https://github.com/torvalds/linux/blob/v5.15/drivers/android/binder.c).

## Integracja przez koordynatora

1. W `device/msft/talkman/device.mk` dodać poniższy wiersz. Istniejący wpis kopii `cgroups.json` zostaje.

   ```make
   $(call inherit-product, device/msft/talkman/freezer/freezer.mk)
   ```

2. W `kernel/mmo/msm8994/kernel/freezer.c:40` rozdzielić warunek dla PM i cgroup. W gałęzi cgroup wyjąć spod zamrożenia użytkowy wątek z oczekującym SIGKILL. Dotychczasowa gałąź `pm_freezing` za tym fragmentem zostaje.

   ```c
   if (pm_nosig_freezing)
           return true;

   if (cgroup_freezing(p) &&
       ((p->flags & PF_KTHREAD) || !fatal_signal_pending(p)))
           return true;
   ```

   W pętli `__refrigerator()` w tym samym pliku (obecnie wiersz 68) zastąpić bezwarunkowe `set_current_state(TASK_UNINTERRUPTIBLE)` poniższym wyborem. Pozwala on wybudzić zadanie przez ścieżkę `TASK_WAKEKILL` dla SIGKILL, z zachowaniem priorytetu zamrażania PM.

   ```c
   if ((current->flags & PF_KTHREAD) || pm_freezing || pm_nosig_freezing)
           set_current_state(TASK_UNINTERRUPTIBLE);
   else
           set_current_state(TASK_KILLABLE);
   ```

3. W `kernel/mmo/msm8994/kernel/cgroup_freezer.c:458` po wprowadzeniu uzupełnienia dodać deklarację zdolności. Przed tablicą `files[]` dodać funkcję, a do tablicy dodać wpis poniżej. `read_u64` zwróci `1\n` wyłącznie w pliku `freezer.killable` w korzeniu hierarchii. Przed użyciem w ROM-ie zweryfikować test SIGKILL i usypianie urządzenia.

   ```c
   static u64 freezer_killable_read(struct cgroup *cgroup, struct cftype *cft)
   {
           return 1;
   }
   ```

   ```c
   {
           .name = "killable",
           .flags = CFTYPE_ONLY_ON_ROOT,
           .read_u64 = freezer_killable_read,
   },
   ```

Obecny `kernel/freezer.c` usypia zamrożony wątek w `TASK_UNINTERRUPTIBLE`, także przy stanie cgroup v1. Android zabija aplikacje również bez wywołania odmrożenia przez CachedAppOptimizer. Samo zapisywanie `FROZEN` mogłoby więc zatrzymać odzyskiwanie pamięci. Deklaracja jest bramką dla sprawdzonego zachowania jądra. Powyższe zmiany są poza przydzielonymi plikami. [Propozycja LKML dotycząca killable freezer v1](https://lists.openwall.net/linux-kernel/2020/02/19/1164).

## Testy na telefonie dla koordynatora

### Start i wyłączenie awaryjne

Najpierw sprawdzić obraz z Androidem po zmianach i jądrem bez uzupełnienia killable. Oczekiwane `sys.boot_completed=1`, `use_freezer=false` oraz zwykłe `cpuacct` na `/acct`. Powtórzyć na jądrze z kompletem zmian. Wtedy oczekiwane są `use_freezer=true`, oba kontrolery w opcji montowania i `freezer.killable=1`, przy braku nadpisania DeviceConfig lub Settings.

```sh
adb root
adb wait-for-device
adb shell getprop sys.boot_completed
adb shell 'grep " /acct " /proc/mounts'
adb shell 'cat /acct/freezer.killable'
adb shell settings get global cached_apps_freezer
adb shell device_config get activity_manager_native_boot use_freezer
adb shell 'dumpsys activity settings | grep -E "use_freezer|freeze_debounce_timeout"'
adb logcat -d -s ActivityManager | grep -Ei 'freezer|binder'
```

### SIGKILL bez odmrażania

Po sprawdzeniu `freezer.killable=1` wykonać w grupie testowej. `kill -9` ma zakończyć proces wciąż w stanie `FROZEN`. Pułapka odmrozi i posprząta grupę także po błędzie.

```sh
adb shell '
  test "$(cat /acct/freezer.killable)" = 1 || exit 1
  d="/acct/freezer-smoke-$$"
  mkdir "$d" || exit 1
  sleep 90 & p=$!
  trap '\''echo THAWED > "$d/freezer.state"; kill -9 "$p" 2>/dev/null; wait "$p" 2>/dev/null; rmdir "$d"'\'' EXIT
  echo "$p" > "$d/cgroup.procs" || exit 1
  echo FROZEN > "$d/freezer.state" || exit 1
  sleep 1
  test "$(cat "$d/freezer.state")" = FROZEN || exit 1
  kill -9 "$p" || exit 1
  sleep 1
  test -z "$(cat "$d/cgroup.procs")" || exit 1
  echo "SIGKILL: OK"
'
```

### Zamrożenie aplikacji, wznowienie i wyłączenie na żywo

Test skraca debounce do 3 s i korzysta z Kalkulatora AOSP. Polecenie odczytu poniżej ma pokazać `FROZEN` po powrocie do Home. Ponowne uruchomienie aktywności powinno pokazać `THAWED` i ten sam PID. Powtórzyć przejście do Home, zapisać `disabled` podczas `FROZEN` i oczekiwać `THAWED` bez restartu aplikacji.

```sh
old_freezer=$(adb shell settings get global cached_apps_freezer | tr -d '\r')
old_timeout=$(adb shell device_config get activity_manager_native_boot freeze_debounce_timeout | tr -d '\r')
adb shell settings put global cached_apps_freezer enabled
adb shell device_config put activity_manager_native_boot freeze_debounce_timeout 3000
adb shell monkey -p com.android.calculator2 1
adb shell pidof com.android.calculator2
adb shell input keyevent KEYCODE_HOME
sleep 10
adb shell 'p=$(pidof -s com.android.calculator2); test -n "$p" && cat "/proc/$p/cgroup" /acct/uid_*/pid_"$p"/freezer.state'
adb shell monkey -p com.android.calculator2 1
adb shell 'p=$(pidof -s com.android.calculator2); test -n "$p" && cat "/proc/$p/cgroup" /acct/uid_*/pid_"$p"/freezer.state'
adb shell input keyevent KEYCODE_HOME
sleep 10
adb shell settings put global cached_apps_freezer disabled
sleep 1
adb shell 'p=$(pidof -s com.android.calculator2); test -n "$p" && cat /acct/uid_*/pid_"$p"/freezer.state'
adb logcat -b events -d -s am_freeze am_unfreeze am_kill
adb logcat -d -s ActivityManager | grep -Ei 'freezer|freezing|frozen|unfroze'
if [ "$old_freezer" = null ]; then
    adb shell settings delete global cached_apps_freezer
else
    adb shell settings put global cached_apps_freezer "$old_freezer"
fi
if [ "$old_timeout" = null ]; then
    adb shell device_config delete activity_manager_native_boot freeze_debounce_timeout
else
    adb shell device_config put activity_manager_native_boot freeze_debounce_timeout "$old_timeout"
fi
```

Sprawdzić także `enable → Home → FROZEN → am force-stop`, po czym aplikacja powinna zniknąć z `pidof`, a pusta grupa PID powinna zostać usunięta. Pod presją pamięci obserwować logi LMK i sprzątanie grup. Z zamrożoną aplikacją sprawdzić suspend/resume oraz połączenie, powiadomienie i ponowne wejście na ekran. Przykładowe odczyty podczas tych prób:

```sh
adb shell monkey -p com.android.calculator2 1
adb shell input keyevent KEYCODE_HOME
# Odczekać skonfigurowany debounce i potwierdzić FROZEN przed force-stop.
adb shell 'p=$(pidof -s com.android.calculator2); test -n "$p" && cat /acct/uid_*/pid_"$p"/freezer.state'
adb shell am force-stop com.android.calculator2
adb shell pidof com.android.calculator2
adb shell input keyevent KEYCODE_SLEEP
sleep 30
adb shell input keyevent KEYCODE_WAKEUP
adb shell 'dmesg | grep -Ei "lowmemorykiller|freezer|binder|suspend" | tail -80'
adb logcat -b events -d -s am_freeze am_unfreeze am_kill
```

## Kontrole lokalne i ryzyka

- `mmo_defconfig` i pojedynczy `drivers/android/binder.o` ARM64 skompilowane z GCC 4.9 w `out/codex-kernel-freezer`. Skrypt drzewa zgłosił brak istniejących syscalli `sched_setattr` i `sched_getattr`.
- Asercje C potwierdziły wartości ioctl, rozmiary struktur, protokół 8 i wartość `BR_TRANSACTION_SEC_CTX`. Dwa JSON-y poprawne, fragment Make zwrócił oczekiwaną kopię do vendor.
- Clang `-fsyntax-only` na komendach ARM64 z Soong przeszedł dla JNI i trzech plików libprocessgroup. JDK 11 skompilował pojedynczy `CachedAppOptimizer.java` przy użyciu istniejących JAR-ów Soong. Lokalny test parsera sprawdził korzeń, wspólną hierarchię v1 w obu kolejnościach, cgroup v2 i brak dopasowania do części nazwy.
- `git diff --check` dla system/core i frameworks/base oraz `git apply --check --reverse` dla czterech patchy przeszły. W tym checkoutcie symlinki `.git` dla jądra i urządzenia nie mają celów. Ich patche to `git diff --no-index` wobec zapisu plików sprzed zadania. Patche system/core i frameworks/base pochodzą z `git diff HEAD` dla przydzielonych plików.
- Cgroup v1 może długo pozostawać w `FREEZING` przy nieprzerywalnym I/O. Limit 50 ms powoduje bezpieczne ponowienie, lecz pod dużym obciążeniem może zmniejszyć skuteczność. Dodatkowe opóźnienie podczas opróżniania Bindera oraz uprawnienia do `freezer.state` wymagają pomiaru na sprzęcie. Po ewentualnym przejściu SELinux z permissive na enforcing trzeba zweryfikować dostęp init i system_server do cgroups oraz ioctl.
- Raport i patche znajdują się w `out/codex-kernel-freezer/report`, ponieważ środowisko wykonawcze nie pozwala zapisać w `../android-19-port/freezer`. Pełna kompilacja ROM-u i testy sprzętowe pozostają do wykonania przez koordynatora.
