# LineageOS 19.1 bez eBPF na Lumii 950

Łatka przywraca ścieżkę sieciową z LineageOS 18.1 dla Lumii 950 (talkman, Linux 3.10). W konfiguracji telefonu `CONFIG_NETFILTER_XT_MATCH_QTAGUID=y`. Ten sterownik rejestruje dopasowanie `owner` w rewizji 1 dla IPv4 i IPv6. W tym drzewie konfiguracja `QTAGUID` wymaga wyłączonego osobnego `CONFIG_NETFILTER_XT_MATCH_OWNER`.

## Wybór ścieżki i start systemu

`android::bpf::isBpfSupported()` wykonuje raz na proces próbę `bpf(2)` z nieprawidłowym poleceniem. Tylko `ENOSYS` włącza ścieżkę zgodności. Przy innych wynikach ładowanie programów i obsługa błędów pozostają takie jak w 12L. Próba nie tworzy map ani programów. Wykrywa brak wywołania systemowego. Pełną obsługę wymaganych funkcji eBPF nadal weryfikuje loader.

Gdy próba zwraca `ENOSYS`, `bpfloader` pomija ładowanie obiektów i ustawia `bpf.progs_loaded=1`. Wartość oznacza wtedy zakończenie etapu startowego. Dotychczasowe oczekiwanie w netd i gpuservice zostaje odblokowane. `init.rc` nadal przygotowuje prawa do `/proc/net/xt_qtaguid` i `/dev/xt_qtaguid` przed uruchomieniem usług. Na 3.10 błędy montowania bpffs lub zapisu do nieobecnych parametrów JIT mogą trafić do logu init. Rozstrzygające są wynik loadera, właściwość i stan usług.

## Zmienione pliki

| Projekt | Plik | Zmiana |
| --- | --- | --- |
| `system/bpf` | `libbpf_android/include/bpf/BpfUtils.h` | Wspólna próba obecności `bpf(2)`, zapamiętana na czas życia procesu. |
| `system/bpf` | `bpfloader/BpfLoader.cpp` | Pominięcie operacji na eBPF przy `ENOSYS` i sygnalizacja ukończenia etapu startowego. |
| `system/netd` | `server/TrafficController.cpp` | Pominięcie inicjalizacji map, programów cgroup i nasłuchu zamknięcia gniazd. Powrót do `libqtaguid` przy tagowaniu, zdejmowaniu tagów, przełączaniu zestawów liczników i usuwaniu danych UID. Sprawdzanie uprawnień do tagowania pozostaje aktywne. Operacje wymagające map zwracają `EOPNOTSUPP`. |
| `system/netd` | `server/BandwidthController.cpp` | Przywrócenie reguł zliczania `owner --socket-exists` i wyjątków dla IPsec i CLAT z 18.1. Listy UID dla sieci taryfowych używają `bw_penalty_box` i `bw_happy_box`. |
| `system/netd` | `server/FirewallController.cpp` | Wybór istniejących reguł iptables dla Doze, standby, oszczędzania energii i trybu ograniczonego. |
| `system/netd` | `server/ClatdController.cpp` | Pominięcie map i filtrów TC CLAT. Translacja 464XLAT odbywa się w `clatd` w przestrzeni użytkownika. |
| `system/netd` | `server/NetworkController.cpp` | Pominięcie czyszczenia kolejek `clsact` przy starcie netd w trybie zgodności. |
| `system/netd` | `server/RouteController.cpp` | Pominięcie konfiguracji `clsact`. Na kernelu bez `bpf(2)` starszym niż 4.9 reguły z zakresem UID używają atrybutów netlink `FRA_UID_START=18` i `FRA_UID_END=19` z UAPI kernela Lumii. |

`libnetd_server`, netd i bpfloader mają już wymagane zależności w Soong. W 12L `NetworkStatsService` i `NetworkStatsFactory` wybierają istniejący odczyt qtaguid z `/proc`, gdy brakuje przypiętej mapy statystyk. `TrafficStats` nadal przekazuje operacje tagowania przez `libnetd_client` do netd. W Connectivity brak przypiętych map tetheringu pozostawia shim BPF w stanie niezainicjalizowanym. Instalacja filtrów i polling offloadu są wtedy pomijane, a netd nadal ustawia forwarding, NAT i liczniki tetheringu w iptables.

Kod zgodności opiera się na lokalnym drzewie 18.1. Zakres usuniętych ścieżek porównano z opisem [portu dla tuna w PR netd #3](https://github.com/Oichkatzelesfrettschen/android_system_netd/pull/3).

## Oczekiwane działanie i ograniczenia

- Przewidziane działanie obejmuje Wi‑Fi i transmisję komórkową, DNS przez resolver netd, podstawowe VPN oparte na TUN, hotspot przez routing i NAT oraz statystyki per interfejs, UID i tag. 464XLAT i programowy tethering mogą mieć niższą wydajność niż offload eBPF.
- Reguły Doze, standby, powersave, trybu ograniczonego i Data Saver wykorzystują dopasowanie właściciela gniazda z 18.1. Na tej konfiguracji dostęp do gniazd IP reguluje `CONFIG_ANDROID_PARANOID_NETWORK` z grupą `inet`. Aktualizacja uprawnień do tagowania pozostaje w netd.
- Liczniki qtaguid stosują semantykę 18.1. Przypisanie pakietów IPsec, CLAT i ruchu przekazywanego należy porównać z licznikami interfejsu. Statystyki GPU i inne metryki wymagające przypiętych programów BPF mogą być niedostępne.

## Zapora per aplikacja

`firewall.patch` uzupełnia `no-ebpf.patch` i dotyczy wyłącznie `system/netd/server`. W 19.1 przełączniki w informacjach o aplikacji obsługuje `Settings/AppDataUsage`. Blokada całej sieci zmienia listę UID dopuszczonych w trybie ograniczonym, a przełączniki Wi‑Fi, danych komórkowych i VPN zmieniają politykę UID w `NetworkPolicyManagerService`. LineageSettingsProvider włącza tryb ograniczony domyślnie. Gdy jest włączony, framework przekazuje aktualną listę do `fw_restricted` przez `NetworkManagementService`. Decyzja dla poszczególnych typów transportu zależy od aktywnej sieci, tak jak w 19.1. Oddzielne reguły dla innych, równocześnie dostępnych sieci były częścią ścieżki 18.1.

`FirewallController` używa reguł iptables z 18.1 do podmiany całej listy i zmian pojedynczych UID. Doze, standby i powersave używają tych samych mechanizmów, a Data Saver zachowuje listy `bw_penalty_box` i `bw_happy_box` z bazowej łatki. Ustawianie praw do statystyk nadal aktualizuje stan używany do tagowania. Na kernelu 3.10 prawo `INTERNET` do otwierania gniazd IP opiera się na grupie `inet`; ścieżka zapory działa na pakietach, z wyjątkami dla ruchu systemowego i lokalnego.

`PermissionMonitor` przekazuje do netd listę UID objętych aktywnym VPN, którego te UID nie mogą omijać. Na 3.10 netd podmienia `fw_vpn_ingress` w tabeli `filter` osobno dla IPv4 i IPv6. Łańcuch jest podpięty do `INPUT` za rozliczaniem i pozostałymi regułami zapory. Dla UID z listy odrzuca pakiety z interfejsów innych niż wskazany tunel i `lo`, gdy qtaguid rozpozna właściciela gniazda. Pakiety TCP RST zachowują wyjątek. Ponowne dodanie UID z innym tunelem zastępuje poprzedni interfejs; usunięcie UID usuwa jego regułę. Błędy iptables są logowane, a start netd trwa dalej. Jeśli aktualizacja VPN nie powiedzie się w jednej rodzinie adresów, kolejna operacja VPN ponowi całą podmianę.

To dopasowanie ma zasięg zależny od rozpoznania gniazda przez qtaguid w `INPUT`, głównie dla TCP i UDP. Pakiety bez rozpoznanego właściciela omijają filtr per UID, a wyjątek DNS oparty na tagu eBPF nie jest dostępny w iptables. Reguły `ip rule` według UID nadal obsługują routing i blokadę ruchu poza VPN. Przed poleganiem na izolacji sprawdź zarówno filtrowanie wejściowe, jak i zachowanie always-on podczas awarii tunelu.

### Test zapory

1. Sprawdź `adb shell settings get global restricted_networking_mode`. Oczekiwana wartość w LineageOS to `1`. Ustal UID aplikacji testowej poleceniem `adb shell cmd package list packages -U NAZWA_PAKIETU`.
2. Przy wyłączonych ograniczeniach aplikacji jej UID powinien mieć regułę `RETURN` w `fw_restricted`. Włącz „Ogranicz dostęp do sieci”, otwórz w aplikacji nowe połączenie IPv4 i IPv6 i potwierdź jego blokadę. Reguła `RETURN` dla tego UID powinna zniknąć. Po wyłączeniu ograniczenia powinna wrócić. Powtórz osobno dla Wi‑Fi, sieci komórkowej i VPN, z odpowiednim transportem aktywnym. Przełącz aktywną sieć i sprawdź ponownie, bez zmiany ustawień aplikacji. Sprawdź też odtworzenie polityki po restarcie telefonu.
3. Z nieomijalnym VPN na TUN odczytaj nazwę tunelu z `adb shell ip link show`. W `fw_vpn_ingress` oczekuj reguły postaci `! -i tun0 -m owner --uid-owner UID -j DROP` dla aplikacji objętej VPN. Z kontrolowanego hosta wyślij TCP lub UDP na gniazdo nasłuchujące w aplikacji, przez tunel i przez interfejs fizyczny. Sprawdź ruch przez `lo` i wzrost licznika DROP dla odrzuconych pakietów. Powtórz dla IPv4 i IPv6 oraz z UID wyłączonym z VPN. Po rozłączeniu tunelu wpisy jego UID powinny zniknąć. Po połączeniu ponownie powinny wskazywać aktualny tunel.

   ```sh
   adb shell su 0 iptables -nvL fw_restricted
   adb shell su 0 ip6tables -nvL fw_restricted
   adb shell su 0 iptables -nvL fw_OUTPUT
   adb shell su 0 iptables -nvL INPUT
   adb shell su 0 iptables -nvL fw_vpn_ingress
   adb shell su 0 ip6tables -nvL fw_vpn_ingress
   adb shell su 0 iptables -S fw_vpn_ingress
   adb shell su 0 ip6tables -S fw_vpn_ingress
   ```

4. Na urządzeniu z eBPF porównaj działanie przełączników i VPN z wcześniejszym obrazem. Oczekuj reguł w mapie właścicieli UID i braku `fw_vpn_ingress`.

W bieżącym drzewie obie łatki są już zastosowane. W kopii tego samego drzewa po zastosowaniu `no-ebpf.patch` sprawdź i zastosuj uzupełnienie z katalogu `android-19`.

```sh
patch --dry-run -p1 < ../android-19-port/no-ebpf/firewall.patch
patch -p1 < ../android-19-port/no-ebpf/firewall.patch
```

## Weryfikacja na urządzeniu

1. Po zimnym starcie sprawdź gotowość loadera i stabilność PID netd. W logu szukaj `talkman no-eBPF`, błędów iptables, odrzuceń SELinux i błędów routingu. Wartość `init.svc.bpfloader=stopped` jest normalna dla usługi `oneshot`, gdy `bpf.progs_loaded=1`.

   ```sh
   adb shell 'uname -r; getprop bpf.progs_loaded; getprop init.svc.bpfloader; getprop init.svc.netd; pidof netd; getprop sys.boot_completed'
   adb logcat -b all -d | grep -Ei 'talkman no-eBPF|bpfloader|TrafficController|netd|iptables|qtaguid|clatd|avc: denied'
   adb shell su 0 dmesg | grep -Ei 'qtaguid|bpf|iptables|avc: denied'
   adb shell dumpsys netd
   ```

2. Z aplikacji pobierz plik i rozwiąż nazwę hosta osobno na Wi‑Fi i LTE. Powtórz po przełączeniu domyślnej sieci. Przy APN IPv6-only sprawdź także połączenie do celu IPv4 i obecność interfejsu `v4-*`. Sprawdź zestawienie, rozłączenie i ponowne zestawienie VPN oraz trasę dla aplikacji włączonych i wyłączonych z tunelu. Przy VPN z blokadą sprawdź zachowanie przed zestawieniem tunelu i po jego zerwaniu.

   ```sh
   adb shell dumpsys connectivity
   adb shell dumpsys dnsresolver
   adb shell 'ip -4 rule show; ip -6 rule show; ip link show'
   ```

   Narzędzie `ip` z 12L może nie wypisać starego formatu zakresu UID. Testuj faktyczny wybór trasy przez aplikację i sprawdź log netd pod kątem błędów `adding ... rule` oraz `deleting ... rule`.

3. Połącz klienta z hotspotem. Sprawdź adres z DHCP, zapytania DNS i pobieranie danych. Po zmianie sieci nadrzędnej z Wi‑Fi na LTE powtórz próbę i sprawdź wzrost liczników `tetherctrl_counters`. Powtórz dla IPv6, jeżeli operator i upstream je udostępniają.

   ```sh
   adb shell dumpsys tethering
   adb shell su 0 iptables -t filter -nvL tetherctrl_counters
   adb shell su 0 ip6tables -t filter -nvL tetherctrl_counters
   ```

4. Wygeneruj tagowany ruch z aplikacji przez `TrafficStats.setThreadStatsTag()` i `TrafficStats.tagSocket()`. Porównaj liczniki przed transferem, po transferze i po odtagowaniu. Sprawdź obie rodziny adresów oraz aplikację objętą regułą Data Saver. Polecenia z `su 0` wymagają obrazu z dostępem root do diagnostyki.

   ```sh
   adb shell su 0 ls -lZ /proc/net/xt_qtaguid/ /dev/xt_qtaguid
   adb shell su 0 head -n 20 /proc/net/xt_qtaguid/stats
   adb shell dumpsys netstats --poll
   adb shell dumpsys netstats --full --uid --tag
   adb shell su 0 iptables -S
   adb shell su 0 iptables -t raw -S bw_raw_PREROUTING
   adb shell su 0 ip6tables -t mangle -S bw_mangle_POSTROUTING
   ```

5. Na urządzeniu z pełną obsługą eBPF sprawdź przypięte mapy, stan TrafficController i działanie tetheringu. Oczekiwane są dopasowania `-m bpf` w łańcuchach rozliczania ruchu oraz brak komunikatu o qtaguid.

## Stan weryfikacji

Sprawdzono nagłówki, zależności Soong i różnice względem 18.1 oraz czystej 19.1. Testy C++ na hoście objęły próbnik z symulowanymi wynikami systemowymi, przepływ sterowania loadera, generowanie list poleceń iptables i serializację zakresów UID. Dla eBPF lista poleceń rozliczania jest identyczna z 19.1. Dla qtaguid jest zgodna z 18.1 po usunięciu pustych wierszy. Test netlink sprawdził oba formaty zakresu, dodawanie i usuwanie oraz reguły bez UID. Testy hosta nie wykonują tych operacji na kernelu Lumii.

Zastosowano plik `no-ebpf.patch` do kopii plików z rewizji bazowych. Wynik jest identyczny bajtowo z plikami w roboczym drzewie 19.1.

W przypadku `firewall.patch` sprawdzono podmianę reguł VPN, ponowne dodanie UID, zmianę tunelu, usuwanie i ponowienie po błędzie w teście generowania poleceń na hoście. Zmienione jednostki C++ oraz test skompilowano do plików obiektowych przy użyciu flag ARM64 z wygenerowanej konfiguracji Soong. Zastosowanie łatki w kopii drzewa po `no-ebpf.patch` odtwarza wszystkie zmienione pliki bajt w bajt.

Pozostają do sprawdzenia kompilacja i linkowanie modułów Androida przez Soong, start telefonu w trybie SELinux enforcing, akceptacja reguł przez kernel, zachowanie modemu i Wi‑Fi, CLAT, tethering, liczniki, VPN oraz regresje na urządzeniu z eBPF. Nie wykonano pełnej kompilacji ROM-u ani testów na urządzeniu.

`no-ebpf.patch` zawiera różnice obu projektów z prefiksami względem katalogu `android-19`. Dla czystego drzewa tej samej synchronizacji można sprawdzić łatkę przez `git apply --check ../android-19-port/no-ebpf/no-ebpf.patch` uruchomione z `android-19`. Bieżące drzewo zawiera już te zmiany.
