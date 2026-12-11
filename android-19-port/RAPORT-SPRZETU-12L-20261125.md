# Lumia 950 pod Androidem 12L — co zostało do 100% sprzętu względem Windows

**Stan na 25.11.2026, wieczór.** ROM: LineageOS 19.1 / Android 12L, wersja v11 (26.11; wcześniej v7–v10), jądro 3.10.108. Telefon jest obecnie na Windows 10 Mobile, więc **żadna wersja 12L nie była jeszcze uruchomiona na telefonie**.

## Jak czytać ten raport

Podstawą jest audyt 128 pozycji z 2.11 (`archiwum/sprzet/wyniki/hardware-status-20261102-telefonia/RAPORT-SPRZETU-ANDROID-20261102.md`) oraz późniejsze prace: dźwięk 4.11, hotspot 3.11, start sieci 2.11, aparat 5–24.11 (rejestr R01–R27 w `camera-parity-20261113/parity-ledger.json`), ładowanie przy wyłączonym 24.11 i port 12L 25.11.

Wszystko, co oznaczono jako „działało”, sprawdzono **na telefonie pod Androidem 11 (LineageOS 18.1)**. Poprawki są przeniesione do 12L, ale w 12L trzeba je potwierdzić ponownie, bo zmieniły się system, sieć (bez eBPF), aparat (HAL1 natywny) i SELinux.

| Oznaczenie | Znaczenie |
| --- | --- |
| ✅ działało | potwierdzone na telefonie pod 18.1; w 12L przeniesione, do ponownego sprawdzenia |
| 🟡 częściowo | działa część; jest konkretna luka do zrobienia |
| 🧪 gotowe, niesprawdzone | kod jest w ROM-ie, ale nigdy nie był uruchomiony na telefonie |
| 🔍 niesprawdzone | brak rozstrzygającego testu, bez dowodu awarii |
| ❌ brak | potwierdzony brak w ROM-ie |
| ⛔ poza zasięgiem | technicznie nierealne albo nieopłacalne 1:1 |

Nie podaję jednego procentu: zdjęcie, czujnik i wielodniowa stabilność nie są porównywalnymi jednostkami. Liczby w podsumowaniu to liczby pozycji.

## Podsumowanie

| Obszar | ✅ | 🟡 | 🧪 | 🔍 | ❌ | ⛔ |
| --- | ---: | ---: | ---: | ---: | ---: | ---: |
| 1. System, stabilność, bezpieczeństwo | 1 | 4 | 4 | 1 | 0 | 1 |
| 2. Telefonia i sieć komórkowa | 6 | 1 | 4 | 2 | 0 | 0 |
| 3. Wi-Fi, Bluetooth, NFC, GPS | 2 | 4 | 1 | 6 | 0 | 0 |
| 4. Ekran, dotyk, kolory | 2 | 2 | 6 | 1 | 0 | 0 |
| 5. Aparat (R01–R27, interfejs, IR) | 3 | 21 | 3 | 0 | 1 | 1 |
| 6. Dźwięk | 2 | 2 | 0 | 4 | 0 | 0 |
| 7. Czujniki i biometria | 3 | 5 | 0 | 0 | 1 | 1 |
| 8. Pamięć, USB, obraz zewnętrzny | 3 | 3 | 1 | 0 | 1 | 1 |
| 9. Zasilanie, ładowanie, temperatura | 0 | 4 | 2 | 2 | 0 | 0 |
| 10. Przyciski, wibracje | 1 | 1 | 0 | 1 | 0 | 0 |
| **Razem (115 pozycji)** | **23** | **47** | **21** | **17** | **3** | **4** |

**Najważniejsze otwarte sprawy, w kolejności:**
1. Pierwszy start 12L na telefonie i sprawdzenie wszystkiego, co działało w 18.1. Bez tego reszta jest teorią.
2. Stabilność: samoczynne restarty i `thermal-engine`, nierozwiązane od 2.11.
3. Oszczędzanie energii: stany retention CPU/L2 są wyłączone, pobór w czuwaniu niezmierzony.
4. Aparat 1:1: ton, odszumianie, AF, Rich Capture/HDR, slow motion 120 kl./s, seria z przedniego aparatu.
5. VoLTE/VoWiFi: wymaga zapisu ustawień IMS do modemu, za Twoją osobną zgodą na telefonie.
6. USB-C: tryb host (OTG) i obraz na monitor (Display Dock).
7. GPS: potwierdzony fix satelitarny i wspomaganie XTRA.
8. Glance w trybie niskiego poboru.

---

## 1. System, stabilność, bezpieczeństwo

| Element | Windows | Android 12L teraz | Co zostało | Telefon? |
| --- | --- | --- | --- | --- |
| Start systemu | stabilny | 🧪 v11 gotowy: audyt paczki, VINTF i init OK, czarna skrzynka startu w `/cache/talkman-bootlog` | pierwsze uruchomienie, `check_12l.py`, poprawki z logów | tak |
| Samoczynne restarty | brak | 🟡 w 18.1 kilka nieoczekiwanych restartów (2.11, 15.11, 17.11), przyczyna nieustalona; crash RIL po SMS naprawiony | zbieranie pstore/tombstone na 12L, analiza; czarna skrzynka już jest | tak |
| SELinux | n/d | 🟡 permissive; polityka `user` sprawdzona offline (5 konfliktów rozwiązanych) | zebrać odmowy z pierwszych startów (`selinux/avc_to_rules.py`), przejść na enforcing | tak |
| Build `user` | n/d | 🟡 microG działa w `user` (łatka), ADB i czarna skrzynka tylko w `userdebug`; niedokończone domeny dla skryptów USB/BT/GPS w `user-build-2-partial/` | dokończyć domeny SELinux skryptów, wspólny fstab, test na telefonie po udanym `userdebug` | częściowo |
| Mrożenie aplikacji w tle | n/d (Windows ma własny model) | 🧪 v7: Binder freeze + cgroup v1 freezer, zamrożony proces da się zabić (`freezer.killable`) | testy z `freezer/README.md` (SIGKILL, Kalkulator, uśpienie) | tak |
| Pamięć | n/d | 🧪 v7: zram 1152 MiB LZO, `swappiness` 70, LMK 256 MiB | pomiar zimnych startów, `allocstall`, ewentualne cofnięcie progów | tak |
| Łatki Androida | aktualizacje do 2019 | ✅ wszystkie 273 repozytoria Lineage 19.1 na najnowszym commicie (poprawki do 18.11.2026); napis w Ustawieniach pokaże 5.03.2025 | co miesiąc `repo sync` i przebudowa | nie |
| Łatki jądra | n/d | 🟡 v7: Binder CVE-2019-2215, TTY CVE-2020-29660/29661, af_unix CVE-2021-0920, TCP SACK CVE-2019-11477/11478, inotify CVE-2017-7533 (v9); 8 innych sprawdzonych już poprawionych | sterowniki Qualcomma (KGSL, ION, Wi-Fi, kamera, audio): setki CVE z biuletynów, osobne duże zadanie | nie |
| Szyfrowanie danych | BitLocker | 🔍 `ro.crypto.state=unsupported` w 18.1 | decyzja: FBE wymaga zmian w vold/keystore i formatu danych, więc ryzyko utraty danych | tak |
| Aktualizacje bez komputera | Windows Update | 🧪 Updater z generatorem listy, brak serwera | Twoja decyzja, gdzie hostować (np. GitHub Releases) | nie |
| Android 13 i nowsze | n/d | ⛔ wymaga eBPF, którego jądro 3.10 nie ma | 12L to ostatni realny Android na tym jądrze | — |

## 2. Telefonia i sieć komórkowa

| Element | Windows | Android 12L teraz | Co zostało | Telefon? |
| --- | --- | --- | --- | --- |
| SIM, rejestracja 2G/LTE | ✅ | ✅ Orange LTE, start sieci ok. 25 s (było 60+ s) | ponownie na 12L (rild legacy, `zz-talkman-rild.rc`) | tak |
| Połączenia (wych./przych., ekran odbioru) | ✅ | ✅ zestawianie, Odbierz/Odrzuć | **słyszalność mowy w obie strony** nie była testowana po 2.11 | tak |
| SMS / MMS | ✅ | ✅ w obie strony, MMS z JPEG | długie wiadomości, alfabety, grupowe MMS | tak |
| Internet LTE, przełączanie z Wi-Fi | ✅ | ✅ HTTP 204 w obu kierunkach | na 12L: ścieżka bez eBPF (xt_qtaguid + iptables) | tak |
| LTE+ (agregacja) i kreski zasięgu | ✅ | ✅ wskaźnik LTE+ i kreski przy wyłączonych danych (24.11) | ponownie na 12L | tak |
| Hotspot 2,4/5 GHz | ✅ | ✅ potwierdzony 3.11 z drugim telefonem | ponownie na 12L (tethering bez eBPF) | tak |
| Zapora per aplikacja | n/d | 🧪 iptables (`fw_restricted`, `fw_vpn_ingress`) zamiast eBPF | testy z `no-ebpf/` | tak |
| **VoLTE** | ✅ (zależnie od operatora) | 🧪 Android gotowy: `ims.apk`, most IMS, VoLTE dozwolone u wszystkich operatorów | **zapis ustawień IMS do modemu** (`volte/modem-ims-plan.md`): kopia EFS, potem zapis za Twoją zgodą; zgoda sieci | tak |
| **Rozmowy wideo (VT)** | ✅ | 🧪 v11: brakujące API Oreo dla `lib-imsvt.so` dostarcza `libtalkman_imsvt_shim`, alokacje w blobie podniesione do rozmiarów 12L, wszystkie symbole rozwiązane (`vt/README.md`) | VoLTE z zapisem IMS w modemie, potem rozmowa wideo w obie strony | tak |
| **Wi-Fi Calling** | ✅ (u części operatorów) | 🧪 ePDG w modemie, ścieżka `r_rmnet`, WFC dozwolone | pozycje WFC w modemie, test w trybie samolotowym z Wi-Fi | tak |
| USSD | ✅ | 🔍 | test kodu, np. stanu konta | tak |
| Kontakty z SIM | ✅ | 🔍 | odczyt i import | tak |
| Roaming, 3G, wszystkie pasma | ✅ | 🟡 sprawdzone tylko 2G i LTE Orange | test 3G i w innej sieci | tak |

## 3. Wi-Fi, Bluetooth, NFC, GPS

| Element | Windows | Android 12L teraz | Co zostało | Telefon? |
| --- | --- | --- | --- | --- |
| Wi-Fi: połączenie i internet | ✅ | ✅ (QCA6174) | na 12L | tak |
| Wi-Fi: 5 GHz | ✅ | ✅ potwierdzone w hotspocie 5220 MHz | test jako klient na 5 GHz | tak |
| Wi-Fi: roaming między AP, długie czuwanie | ✅ | 🟡 raz odrzucony roaming, potem samo się połączyło | kilka AP, dłuższe czuwanie | tak |
| Wi-Fi Direct | ✅ | 🔍 | sesja z drugim urządzeniem | tak |
| Bluetooth: parowanie | ✅ | 🟡 stos działa, bez świeżego testu akcesorium | parowanie, ponowne łączenie | tak |
| Bluetooth: muzyka A2DP/AVRCP | ✅ | 🔍 | odsłuch, sterowanie | tak |
| Bluetooth: rozmowy HFP, BLE, klawiatura | ✅ | 🔍 | zestaw głośnomówiący, opaska BLE, HID | tak |
| NFC: tagi | ✅ | 🔍 usługa i konfiguracja RF obecne | odczyt/zapis tagu | tak |
| NFC: płatności (HCE) | ✅ (Wallet) | 🔍 | HCE technicznie, ale aplikacje bankowe wymagają certyfikacji urządzenia (Play Integrity), czego ROM nie przejdzie | tak |
| GPS: sygnał | ✅ | 🟡 odbierano satelity (20–30 dB-Hz przy oknie) | — | — |
| **GPS: fix i nawigacja** | ✅ | 🔍 brak potwierdzonego fixa | test na zewnątrz: TTFF, dokładność | tak |
| GPS: wspomaganie XTRA/SUPL | ✅ | 🟡 modem odrzucał dane XTRA (wersja/format) | dobrać format XTRA zgodny z modemem; po naprawie SIM nie powtarzano | tak |
| Lokalizacja z sieci | ✅ | 🧪 microG (lokalna baza/serwisy) | test w microG Self-Check | tak |

## 4. Ekran, dotyk, kolory

| Element | Windows | Android 12L teraz | Co zostało | Telefon? |
| --- | --- | --- | --- | --- |
| Obraz 1440×2560 AMOLED, 60 Hz | ✅ | ✅ | na 12L (HWC2on1) | tak |
| Dotyk, multitouch | ✅ | ✅ podstawowy | test siatki i multitouch | tak |
| Profil kolorów Windows (Standard/Żywy/Chłodny/Zaawansowany) | ✅ | 🧪 1:1 liniowo z kalibracją DPP (różnica 4,8·10⁻⁹), na GPU | pomiar kolorymetrem; nieliniowa część sterownika Windows (wielomian, LUT, PA) nieodtworzona | tak |
| Kolory sprzętowo (PCC) | ✅ (sterownik) | 🧪 v7: węzły `rgb`, `pcc_matrix`, `pcc_format`; profil Windows na PCC po ustawieniu `persist.sys.talkman.colour_hw=1` | **ustalić format współczynników** (S3.15 znak-moduł albo uzupełnienie do dwóch) na planszy testowej, potem włączyć na stałe | tak |
| LiveDisplay: kalibracja RGB | n/d (dodatek Androida) | 🧪 v7: HAL `sysfs` + węzeł `rgb` w jądrze | test w Ustawieniach | tak |
| Światło nocne, dodatkowe przyciemnienie | ✅ (Night light) | 🧪 GPU | płynność przy włączonym filtrze | tak |
| Automatyczna jasność | ✅ | 🟡 czujnik światła dostępny | kalibracja lux i krzywej jasności | tak |
| **Glance** | ✅ (niski pobór) | 🟡 przyciemniony ekran, większy pobór | komendy niskiego poboru panelu Duke: znalezione w sterowniku Windows (pakiety DSI, 20/42 ms, PMIC), ale bez potwierdzonej kolejności dla obu łączy DSI (`glance/README.md`). Do dokończenia z pomiarem prądu | tak |
| Stuknij dwukrotnie, aby wybudzić | ✅ | 🧪 Power HAL → `wake_gesture` Synaptics | test z prawdziwego uśpienia | tak |
| Odtwarzanie chronionych filmów (Widevine) | ✅ | 🧪 v10: wtyczka Widevine dostaje własny protobuf-lite 3.0 (w 18.1 nie ładowała się w ogóle) | test w aplikacji z DRM (np. Netflix, poziom L3) | tak |
| Tryb rękawiczek (czułość) | ✅ | 🔍 | sprawdzić, czy sterownik Synaptics ma przełącznik | tak |

## 5. Aparat (rejestr R01–R27, stan na 22–25.11)

Ogólnie: oba aparaty działają w Camera1/Camera2 (w 12L także natywny HAL1 przez `connectLegacy`). Aparat Lumia 9647 (Open Camera z interfejsem Windows) jest w v7: 136/136 testów, zbudowany Gradle. Wiele punktów zaimplementowano po 19.11, ale **od tamtej pory nie było ich na telefonie**: telefon jest na Windows.

| Punkt | Obszar | Stan | Co zostało |
| --- | --- | --- | --- |
| R01 | Ton, gamma, kontrast | 🟡 oryginalna gamma Windows aktywna (wizjer i film 100% po 0,5 s); LTM rozpoznany | wartości strojenia LTM i port `ltm44`, porównanie scen |
| R02 | Odszumianie, detal | 🟡 ARC Windows (Icaros na GPU) dla zdjęć; metadane WB/kolor/gamma dokładne | zwykłe odszumianie/wyostrzanie ISP poza ARC, porównanie |
| R03 | Ciągły AF, śledzenie | 🟡 oryginalny CAF Windows w HAL, okno 0,55×0,55 | pomiar trafności i szybkości z Windows |
| R04 | Pole AF/pomiaru dotykiem | 🟡 0,2×0,35 kadru jak w Windows (9641) | test na telefonie |
| R05 | OIS | 🟡 tryby Windows (wizjer/zdjęcie/film) przełączane na żywo | pomiar skuteczności optycznej |
| R06 | Dokładność optyczna | 🟡 baza Windows zmierzona (MTF50) | porównanie Androida na tej samej planszy |
| R07 | Pomiar, twarze | 🟡 wagi twarzy Windows (9641) | test na telefonie |
| R08 | Czas, wzmocnienie, ISO | 🟡 tył zgodny; przód: podział wzmocnienia analog/cyfra jak Windows (18.11, RAW zgodny z metadanymi ±2,5%) | zaokrąglanie wzmocnienia analogowego Windows, max czułość przodu |
| R09 | Ręczne sterowanie, EV ±3 | 🟡 EV jak Windows, kroki zgodne | porównanie z Windows |
| R10 | Balans bieli w Kelvinach | 🟡 tryb 6 Windows 2000–10000 K z kalibracji modułu | przekazanie AwbMode do ARC, porównanie optyczne |
| R11 | Lampa: kolor, pomiar | ❌ lampa to jeden GPIO (torch on/off); Windows steruje prądem 3 diod | wymaga sterowania prądem kanałów w jądrze: nieznany układ, prawdopodobnie niewykonalne 1:1 |
| R12 | Blokada WB w Camera2 | ✅ zamknięte | — |
| R13 | Klatka zastosowania ustawień | 🟡 powiązanie żądanie→RAW | pełna weryfikacja |
| R14 | Rich Capture, auto-HDR | 🟡 bracketing Windows (Nips3A), auto-HDR w 9643+ | decyzja auto-HDR to heurystyka (brak w makernote); porównanie scen |
| R15 | Dynamic Flash | 🟡 lampa naprawiona (wcześniej nie działała nigdzie), Dynamic Flash w aplikacji | późniejsza regulacja błysku jak w Windows |
| R16 | Living Images | 🧪 format plików Windows (JPEG+XMP+ZIP), przeglądarka | test na telefonie, zgodność odtwarzania |
| R17 | PureView zoom, podwójny zapis | 🟡 podwójny zapis jak w Windows na 950 (JPEG / JPEG + DNG, teksty Windows; pary 5+38 MP miała tylko Lumia 1020); zoom przez oryginalny skaler ARC opcjonalny (9639+) | test zoomu ARC na telefonie |
| R18 | Bracketing, serie | 🟡 tył dokładny; przód w Aparacie klatka po klatce (20.11); seria przytrzymaniem przycisku aparatu jak Windows (9641) | test na telefonie; inne aplikacje (captureBurst na przodzie) nadal z błędem czujnika |
| R19 | RAW/DNG | 🧪 oryginalny koder DNG Windows w usłudze ARC | test plików |
| R20 | Opcje i opisy | 🟡 3 opcje dodane, 19 oczekujących | dokończyć opcje |
| R21 | Zwykłe nagrywanie | ✅ przerwy obrazu w filmie tylnym naprawione 18.11 (tryby 16:9 IMX230 dawały 3006 zamiast 3008 linii; `windows_geometry.c`), 10/10 nagrań bez błędu; jest w 12L | ponownie na 12L |
| R22 | Slow motion 120 kl./s | 🟡 ok. 114 kl./s bez dźwięku, 92 z dźwiękiem | stałe 120 kl./s |
| R23 | Stabilizacja filmu | 🟡 OIS w trybie wideo; EIS Qualcomma wyłączone | porównanie z Windows |
| R24 | Dźwięk filmu (Rich Recording) | 🟡 stereo AAC jak Windows (profil ACDB 34 SPKR_MIC_STEREO, 18.11); zawieszanie audio przy nagrywaniu naprawione (brak `perfd`); oba w 12L | Rich Recording (dźwięk wysokiej amplitudy z 4 mikrofonów) i porównanie z Windows |
| R25 | Spust, start z blokady | ✅ półspust AF, pełny spust, uruchamianie z blokady jak w Windows | ponownie na 12L |
| R26 | Geotag, zapis na kartę | 🟡 zachowanie Windows rozpoznane | test zapisu na microSD |
| R27 | Reakcje na błędy | 🧪 okna Windows PL/EN (limit 3 h, rozmiar, temperatura, bateria) | test na telefonie |
| UI | Interfejs 1:1 z Windows | 🟡 etapy 4.1–4.7: wizjer, tryby, Pro, AF/zoom, ustawienia, podgląd, przycinanie | pozostałe pozycje: panel Pro (Kelvin/RGB jako pokrętła), samowyzwalacz, panorama przed startem, pełny ekran pierwszego uruchomienia, przeglądarka jak „Zdjęcia” |
| IR | Kamera IR (tęczówka) | ⛔ patrz rozdz. 7 | — |

## 6. Dźwięk

| Element | Windows | Android 12L teraz | Co zostało | Telefon? |
| --- | --- | --- | --- | --- |
| Głośnik multimedialny | ✅ | ✅ odtwarzanie | pomiar głośności i zniekształceń względem Windows | tak |
| Mikrofony, profil Microsoftu | ✅ | ✅ 20/20 parametrów DSP Microsoftu, 5 trybów mono i 3 stereo (4.11) | **porównanie jakości mowy w prawdziwej rozmowie** | tak |
| Słuchawka i mowa w rozmowie | ✅ | 🔍 | rozmowa z odsłuchem w obie strony, echo | tak |
| Głośnomówiący | ✅ | 🔍 | rozmowa na głośniku | tak |
| Gniazdo 3,5 mm (słuchawki, mikrofon, przycisk) | ✅ | 🔍 detekcja jest | test zestawu słuchawkowego | tak |
| Nagrywanie stereo / HAAC | ✅ | 🟡 film nagrywa stereo (ACDB 34); dyktafon i HAAC niesprawdzone | stereo w dyktafonie, porównanie HAAC z Windows | tak |
| USB audio | ✅ | 🟡 zależy od trybu host (rozdz. 8) | po OTG | tak |
| Radio FM | ❓ | 🔍 | układ WCN może mieć FM, ale Windows na 950 radia nie udostępniał; niski priorytet | tak |

## 7. Czujniki i biometria

| Element | Windows | Android 12L teraz | Co zostało | Telefon? |
| --- | --- | --- | --- | --- |
| Akcelerometr, obrót ekranu | ✅ | ✅ z korektą biasu tego egzemplarza | na 12L | tak |
| Żyroskop | ✅ | 🟡 dostępny | kontrola skali, kierunku i dryftu | tak |
| Magnetometr AK09912 | ✅ | 🟡 dostępny | kalibracja kompasu (hard/soft iron) | tak |
| Światło | ✅ | 🟡 dostępny | kalibracja lux | tak |
| Zbliżeniowy | ✅ | 🟡 dostępny | test przy uchu w rozmowie | tak |
| Barometr ZPA2326 | ✅ | 🟡 realne odczyty ~1021 hPa | porównanie z odniesieniem | tak |
| Temperatura układu ZPA2326 | ✅ | ✅ poprawny typ producenta | — | — |
| Hall (klapka, tył) | ✅ | ✅ obie reagują, klapka gasi/zapala ekran | test z prawdziwym etui | tak |
| Kroki, SensorCore (ruch w tle) | ✅ | ❌ brak licznika kroków | sprzętowy hub nie jest udostępniony; możliwy programowy licznik kroków z akcelerometru (batching), z pomiarem poboru | tak |
| **Skaner tęczówki (Windows Hello)** | ✅ (beta) | ⛔ brak | kamera IR + oświetlacz IR + algorytm rozpoznawania tęczówki + bezpieczna ścieżka biometryczna Androida (TEE). Algorytm Microsoftu jest w Windows, nie do przeniesienia; własny algorytm bez certyfikacji nie byłby bezpieczny. Realnie: nie | — |

## 8. Pamięć, USB, obraz zewnętrzny

| Element | Windows | Android 12L teraz | Co zostało | Telefon? |
| --- | --- | --- | --- | --- |
| eMMC 32 GB | ✅ | ✅ | — | — |
| microSD: wykrycie, zapis, restart | ✅ | ✅ FAT32, DDR50, test SHA | hot-swap nie dotyczy (karta pod baterią) | — |
| microSD: exFAT, pamięć adoptowana | ✅ (exFAT) | 🟡 FAT32 działa | exFAT i adopcja | tak |
| USB: ADB, transfer | ✅ | ✅ High-Speed | — | — |
| USB: MTP/PTP, SuperSpeed (USB 3) | ✅ | 🟡 kontroler zgłasza High-Speed | MTP do komputera, tryb SuperSpeed | tak |
| **USB OTG (pendrive, klawiatura, mysz)** | ✅ | 🟡 rola wymuszona na peripheral/UFP | sterowanie rolą USB-C, VBUS i multiplekserem w jądrze | tak |
| **Display Dock / obraz przewodowy** | ✅ | ❌ | multiplekser USB-C, ścieżka obrazu, hotplug. Wymaga rozpoznania, jak Windows steruje dokiem; duże zadanie | tak |
| Miracast | ✅ | 🧪 źródło Wi-Fi Display AOSP jest w Lineage 19.1 (`RemoteDisplay`, `libstagefright_wfd`), `config_enableWifiDisplay=true`, bez HDCP | test z odbiornikiem: Ustawienia → Przesyłanie → Włącz wyświetlacz bezprzewodowy | tak |
| Continuum | ✅ | ⛔ to środowisko Windows | odpowiednik: tryb pulpitu Androida 12L na monitorze, gdy będzie obraz (Dock lub Miracast) | — |

## 9. Zasilanie, ładowanie, temperatura

| Element | Windows | Android 12L teraz | Co zostało | Telefon? |
| --- | --- | --- | --- | --- |
| Ładowanie USB | ✅ | 🟡 odczyty baterii są; w jednej migawce „Discharging” pod USB | pomiar prądu ładowania | tak |
| Szybkie ładowanie (QC 2.0) | ✅ | 🔍 w DTB `disable-hvdcp` | decyzja i test z oryginalną ładowarką | tak |
| Ładowanie bezprzewodowe Qi | ✅ | 🔍 | test na podstawce | tak |
| Ładowanie wyłączonego telefonu | ✅ | 🧪 jądro rozpoznaje start z ładowarką; oryginalne ikony Windows (24.11). Mostek BCD nietknięty | test: wyłączony telefon + kabel | tak |
| Kondycja baterii | ✅ | 🟡 poziom, napięcie, temperatura, licznik | pełny cykl; **limit ładowania do 80%** (opcja do dodania, bateria z 2015 r.) | tak |
| **Czuwanie i pobór energii** | ✅ | 🟡 globalna blokada uśpienia nieaktywna, ale retention CPU/L2 wyłączone przez skrypt | bezpiecznie włączyć retention, zmierzyć pobór bez kabla. Największy wpływ na baterię | tak |
| **thermal-engine** | ✅ | 🟡 w 18.1 kończył się błędem (9 wyjść na start) | ustalić przyczynę, sprawdzić progi i dławienie na 12L | tak |
| Mrożenie aplikacji | n/d | 🧪 v7 | pomiar zysku | tak |

## 10. Przyciski, wibracje

| Element | Windows | Android 12L teraz | Co zostało | Telefon? |
| --- | --- | --- | --- | --- |
| Power, głośność | ✅ | 🟡 zarejestrowane | test każdego przycisku | tak |
| Przycisk aparatu (półspust/spust, z blokady) | ✅ | ✅ (R25) | ponownie na 12L | tak |
| Wibracje | ✅ | 🔍 interfejs jest | test siły i wzorów | tak |
| Dioda powiadomień | brak w 950 | — | — | — |

---

## Plan do 100%

### A. Do zrobienia bez telefonu (mogę robić teraz)

| # | Zadanie | Wielkość |
| --- | --- | --- |
| A1 | ✅ **gotowy zestaw (26.11):** `user-build/` (łatka 34 pliki, polityka i init sprawdzone offline dla `user` i `userdebug`); nakładać po pierwszym starcie i zebraniu odmów SELinux | — |
| A2 | ~~Przerwy w filmie tylnym (R21)~~: **już naprawione 18.11** i obecne w 12L (sprawdzone 26.11) | — |
| A3 | Aparat: R08/R18/R17/R21/R24 są już zrobione albo zamknięte (sprawdzone 26.11). Bez telefonu zostaje R20 (19 opcji) i elementy interfejsu (Pro: Kelvin/RGB, samowyzwalacz, panorama, ekran pierwszego uruchomienia) | średnie |
| A4 | ~~Stereo w filmie (R24)~~: **już działa od 18.11** i jest w 12L; zostaje Rich Recording i stereo dyktafonu (wymaga odsłuchu na telefonie) | małe |
| A5 | ✅ **zrobione w kodzie (26.11):** Kontrola ładowania Lineage (Ustawienia → Bateria) przez `battery_charging_enabled`: ładowanie baterii wstrzymane, telefon dalej zasilany z USB; do v8 | — |
| A6 | ⚠️ **zbadane (26.11):** Windows liczy kroki w Qualcomm Sensor Core na DSP (`qcSensors8994.dll`, `LumiaPedometerDriver.dll`, `qcadsp8992.mbn`). Licznik w HAL na procesorze głównym nie liczyłby w uśpieniu, więc nie robię go. Właściwa droga to czujniki na DSP (SSC): duży projekt, wymaga telefonu | duże |
| A7 | ⚠️ **rozpoznane (26.11, `usbc-dock/README.md`):** CC/rolę obsługuje FPGA iCE5LP2K „UC120” (konfiguracja fabryczna, sterownik Windows `ice5lp_2k.sys` tylko rejestry), mux HD3SS460 (`typecmux.sys`), obraz Docka `hdmidpi.sys`. Do zrobienia: sterownik UC120, OTG z bezpiecznym VBUS, tor obrazu; tylko z telefonem | duże |
| A8 | 🟡 **w toku (26.11):** QuadRooter, CVE-2017-8890, CVE-2016-8655 już poprawione; **CVE-2017-7533 dołożone**; CVE-2017-1000112 do weryfikacji (kod CAF inny niż upstream); zostają biuletyny Qualcomma 2016–2021 (KGSL, ION, kamera, Wi-Fi) | duże |
| A9 | ✅ **skrypt gotowy (26.11):** `tools/monthly_update.py` (`check` / `apply`); serwer Updatera czeka na Twoją decyzję o hostingu | — |

### B. Wymaga telefonu z Androidem (po Twojej zgodzie na wgranie)

1. Pełna kopia telefonu (`flash-day/backup_12l.py`), wgranie v7, `verify_12l.py`.
2. `check_12l.py` i czarna skrzynka; poprawki do skutku startu.
3. Regresja wszystkiego, co działało w 18.1 (rozdziały 2–10, wiersze ✅).
4. Odmowy SELinux, przejście na enforcing, potem build `user`.
5. Pomiary: pobór prądu (czuwanie, Glance, mrożenie), kolory (kolorymetr, format PCC), temperatury, GPS na zewnątrz.
6. Kopia EFS modemu, potem za osobną zgodą zapis IMS: VoLTE, VT, Wi-Fi Calling.
7. Glance: sekwencja niskiego poboru z pomiarem prądu.
8. Aparat: porównanie zdjęć i filmów z Windows w tych samych warunkach (R03, R06, R09, R10, R14, R22, R23).
9. Testy akcesoriów: BT (audio, rozmowy), NFC, jack, Qi, szybka ładowarka, MTP/OTG.

### C. Poza zasięgiem 1:1

- **Windows Hello (tęczówka):** algorytm i bezpieczna ścieżka Microsoftu nie są przenośne.
- **Continuum:** to środowisko Windows; odpowiednikiem może być pulpit Androida, gdy będzie obraz na monitorze.
- **Lampa z kontrolą koloru 3 diod (R11):** sprzęt jest podłączony jako jeden przełącznik GPIO.
- **Płatności NFC w aplikacjach bankowych:** wymagają certyfikacji urządzenia, której ROM nie uzyska.
- **Android 13+:** wymaga eBPF.

## Źródła

- Audyt 2.11: `archiwum/sprzet/wyniki/hardware-status-20261102-telefonia/RAPORT-SPRZETU-ANDROID-20261102.md` (+ PDF w `archiwum/raporty-pdf`).
- Dźwięk 4.11: `archiwum/sprzet/LATEST-AUDIO.md`; hotspot 3.11: `archiwum/telefonia/LATEST-HOTSPOT.md`; start sieci: `archiwum/telefonia/wyniki/LATEST-RADIO-STARTUP.md`.
- Aparat: `work/camera-parity-20261113/parity-ledger.json`, `full-plan/progress.md`, `lumia-camera-app/codex-report-9647.md`.
- Port 12L: `work/android-19-port/README.md` i podfoldery (`freezer`, `kernel-maint`, `glance`, `livedisplay`, `memory-user-build`, `volte`, `usability`, `colour`, `flash-day`).
