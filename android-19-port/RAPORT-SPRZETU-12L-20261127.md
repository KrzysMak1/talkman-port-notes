# Lumia 950 pod Androidem 12L: raport sprzętu (27.11.2026)

**Stan na 29.11.2026, 21:25.** Na telefonie: LineageOS 19.1 / Android 12L **v16** (podpis `builder11292033`, wgrany 21:14 z kopią `flash-12l-20261126/backup7`, odczyt po wgraniu zgodny co do zawartości) i Aparat 9652. v16 = v15 + Aparat z interfejsem bliższym Windows, warianty aparatu z analizy sterownika Windows (domyślnie wyłączone), wideo 1080p 17,5 Mb/s stereo. **Znany problem:** pętla awarii `com.android.phone` w mostku IMS (naprawa zlecona). Test po wgraniu: `regress-results/v16-20261129/`. Jądro 3.10.108. Wygląd stockowy Lineage.

Zastępuje `RAPORT-SPRZETU-12L-20261125.md` (pisany, zanim 12L w ogóle działało na telefonie). Wszystko oznaczone ✅ zostało sprawdzone **na telefonie pod 12L** (v12 albo v13), przez adb. Wiersze, które działały w 18.1, a na 12L nie były jeszcze sprawdzone, mają osobne oznaczenie 🔁.

| Oznaczenie | Znaczenie |
| --- | --- |
| ✅ | działa, sprawdzone na 12L |
| 🟡 | działa częściowo albo z konkretną luką |
| 🔁 | działało w 18.1 (przed 26.11), na 12L jeszcze nie sprawdzone |
| 🔍 | niesprawdzone, brak dowodu awarii |
| ❌ | nie działa |
| ⛔ | poza zasięgiem |

## Podsumowanie

| Obszar | ✅ | 🟡 | 🔁 | 🔍 | ❌ | ⛔ |
| --- | ---: | ---: | ---: | ---: | ---: | ---: |
| 1. System, stabilność, bezpieczeństwo | 6 | 4 | 0 | 1 | 0 | 1 |
| 2. Telefonia i sieć komórkowa | 1 | 0 | 0 | 4 | 1 | 0 |
| 3. Wi-Fi, Bluetooth, NFC, GPS | 3 | 1 | 0 | 7 | 0 | 0 |
| 4. Ekran, dotyk, kolory, płynność | 8 | 4 | 0 | 0 | 0 | 0 |
| 5. Aparat | 3 | 1 | 3 | 0 | 0 | 1 |
| 6. Dźwięk | 3 | 0 | 0 | 4 | 0 | 0 |
| 7. Czujniki i biometria | 3 | 5 | 0 | 0 | 1 | 1 |
| 8. Pamięć, USB, obraz zewnętrzny | 4 | 1 | 0 | 1 | 1 | 1 |
| 9. Zasilanie, ładowanie, temperatura | 4 | 0 | 0 | 3 | 0 | 0 |
| 10. Przyciski, wibracje, dioda | 2 | 0 | 1 | 2 | 0 | 0 |
| **Razem (86 pozycji)** | **37** | **16** | **4** | **22** | **3** | **4** |

**Najważniejsze teraz:**
1. **Modem działa od v14** (start w 9 s, QMUX, wersja baseband, gniazdo IMS). Modem zgłasza **brak karty SIM**: do sprawdzenia, czy karta jest w telefonie.
2. `thermal-engine` naprawiony w v15 (własna konfiguracja z czujnikiem `msm_therm`): bez restartów, z limitami CPU i GPU.
3. Pobór energii w czuwaniu niezmierzony (wymaga odłączenia kabla).

---

## 1. System, stabilność, bezpieczeństwo

| Element | Stan | Szczegóły / co zostało |
| --- | --- | --- |
| Start systemu | ✅ | 12 z 12 restartów bez zawieszenia (jądro v12 z czarną skrzynką), 56–60 s do `boot_completed`; v13 startuje tak samo |
| Okno „problem wewnętrzny” | ✅ | nie występuje: wszystkie partycje mają ten sam podpis kompilacji |
| Priorytety czasu rzeczywistego | ✅ v13 | budżety `cpu.rt_runtime_us` dla grup `cpuctl` (jądro z `RT_GROUP_SCHED`). SurfaceFlinger: 10 wątków SCHED_FIFO, mikser dźwięku: 3. W v12 nie było żadnego |
| Grupy procesów, zatrzymywanie usług | ✅ v13 | `/acct` montowany (cpuacct + freezer), 61 grup UID; init znów zatrzymuje usługi |
| Mrożenie aplikacji w tle | ✅ v13 | `freezer.killable=1`, `use_freezer=true` (działa dopiero po naprawie cgroup) |
| Pętle awarii usług | 🟡 | `configstore` zatrzymany od startu, `cnd` po pierwszej awarii; `qti` i `atfwd` stabilne od v14 (modem); `thermal-engine` stabilny od v15; clearkey 1.2 (pętla co 5 s po użyciu DRM w v14) zastąpiony 1.4 |
| Samoczynne restarty | 🔍 | w 18.1 były; na 12L nie zaobserwowano. Czarna skrzynka gotowa w `klog/` |
| SELinux | 🟡 | permissive; z jednego startu v13: 353 unikalne odmowy → 305 proponowanych reguł, 48 do poprawy etykiet (`selinux/avc-rules-v13.te`, `avc-report-v13.md`) |
| Szyfrowanie danych | 🟡 | brak (`ro.crypto.state=unsupported`); FBE grozi utratą danych, decyzja Twoja |
| Łatki Androida | ✅ | wszystkie repozytoria Lineage 19.1 na najnowszym commicie (do 18.11.2026) |
| Łatki jądra | 🟡 | najgroźniejsze ogólne CVE poprawione; sterowniki Qualcomma (KGSL, ION, Wi-Fi, kamera) mają setki starych CVE |
| Android 13+ | ⛔ | wymaga eBPF, którego jądro 3.10 nie ma |

## 2. Telefonia i sieć komórkowa

**Modem (v14): ✅ działa.** Przyczyna braku startu w v12/v13: menedżer peripheral (`pm-service`, blob z Androida 8) rejestrował się w `/dev/binder`, a jego klienci (`pm-proxy`, RIL) szukali go w `/dev/vndbinder`; nikt nie prosił o start modemu. Shim `libtalkman_pm_vndbinder` (wstępnie ładowany tylko do `pm-service`) przenosi go do `/dev/vndbinder`, jak w Androidzie 11. Teraz: modem ONLINE w 9 s, kanał QMUX `DATA5_CNTL`, RIL zarejestrowany, wersja `.2.5.c4.3-00024-M8994FAAAANAZM-1`, gniazdo IMS `rild_ims0`. Uruchomienie modemu w trakcie pracy systemu (próba ręczna) dawało modem bez kanałów QMUX; ważna jest kolejność startu. Modem używa EFS w partycjach `MODEM_FS1/FS2` (wspólnych z Windows); kopia tylko do odczytu: `flash-12l-20261126/efs-backup-20261127/`.

| Element | Stan |
| --- | --- |
| Modem, QMI, RIL | ✅ |
| SIM | ❌ modem zgłasza brak karty (`ABSENT`, card state 9); karta w telefonie? |
| Rozmowy, SMS/MMS, dane LTE, LTE+, USSD, kontakty z SIM | 🔍 wymagają karty |
| Hotspot przez LTE | 🔍 wymaga karty |
| VoLTE / rozmowy wideo / Wi-Fi Calling | 🔍 gniazdo IMS jest; potrzebne: karta i zapis IMS do modemu za Twoją zgodą (po kopii EFS) |
| Roaming, 3G | 🔍 |

## 3. Wi-Fi, Bluetooth, NFC, GPS

| Element | Stan | Szczegóły / co zostało |
| --- | --- | --- |
| Wi-Fi: połączenie, internet | ✅ | 2,4 GHz, RSSI −47, 173 Mb/s |
| Wi-Fi 5 GHz jako klient | ✅ v16 | połączenie 5180 MHz, 866 Mb/s, RSSI −55 |
| Wi-Fi Direct, Miracast | 🔍 | Miracast (źródło AOSP) jest w ROM-ie |
| Bluetooth: włączanie | ✅ v13 | stos startuje (w v12 padał: `alarm.cc(169)`, brak SCHED_FIFO); skanowanie się uruchamia. Wyłączony z powrotem |
| Bluetooth: parowanie, audio, rozmowy, BLE | 🔍 | potrzebne Twoje akcesorium |
| NFC: włączanie | ✅ v13 | `mState=on` (w v12 nie dawało się włączyć) |
| NFC: tagi, HCE | 🔍 | test z tagiem |
| GPS: HAL | 🟡 | GNSS 1.0 zarejestrowany, dostawca `gps` aktywny; lokalizacja wyłączona w ustawieniach |
| GPS: fix | 🔍 | test na zewnątrz z włączoną lokalizacją i aplikacją z uprawnieniem lokalizacji |
| Wspomaganie XTRA/SUPL | 🔍 | silnik GNSS jest w modemie, modem działa od v14; test wymaga aplikacji z uprawnieniem lokalizacji (Twoja zgoda) |
| Lokalizacja z sieci (microG) | 🔍 | |

## 4. Ekran, dotyk, kolory, płynność

| Element | Stan | Szczegóły / co zostało |
| --- | --- | --- |
| Obraz 1440×2560, 60 Hz | ✅ | panel Duke, tryb poleceń, częściowe odświeżanie |
| Dotyk | ✅ podstawowy | multitouch niesprawdzony |
| Wygląd | ✅ | stockowy Lineage 19.1, tapeta domyślna |
| **Profil kolorów Lumii** (Standardowy/Żywy/Chłodny/Zaawansowany) | ✅ v13 | kalibracja fabryczna z DPP kopiowana (w v12 init ją odrzucał); aktywny Standardowy 6500 K, jak w Windows. Część nieliniowa sterownika Windows (wielomian, LUT, PA) nieodtworzona |
| **Kolory w sprzęcie (PCC)** | ✅ v13 | cała macierz (profil × tryb „Wzmocnione” 1,1) liczona w bloku PCC wyświetlacza zamiast na GPU. Format `twos` potwierdzony fabrycznymi danymi PCC Windows tego egzemplarza (ujemne wyrazy zapisane z rozszerzeniem znaku). Różnica względem GPU: zaokrąglenie Q15, do ok. 1/255 |
| Płynność | 🟡 | v13: 6–11 pominiętych klatek na ok. 2300 (v12: 18–25), na GPU składane 13% klatek (v12: 99%), czas składania 8,6 ms (v12: 10,8). Podwójne odstępy 2,4–3,3% (bez wyraźnej zmiany, szum) |
| Światło nocne | ✅ v13 | idzie do PCC (rzędy G i B obniżone), po wyłączeniu powrót do profilu |
| Dodatkowe przyciemnienie | ✅ v15 | w v14 włączenie dawało czarny ekran (usługa nie budowała macierzy); w v15 idzie do PCC (×0,62 przy 40%), po wyłączeniu powrót |
| Automatyczna jasność | 🟡 | czujnik światła działa; krzywa i kalibracja lux niesprawdzone |
| Glance (ekran zawsze włączony) | 🟡 | bez trybu niskiego poboru panelu |
| Stuknij dwukrotnie, aby wybudzić | 🟡 | ustawienie poprawnie włącza węzeł Synaptics `wake_gesture` (1/0); wybudzenie palcem niesprawdzone; zostawione wyłączone |
| Widevine | ✅ v15 | L3, CDM v5.1.0 odpowiada, żądanie rejestracji urządzenia tworzone poprawnie (rejestrację robi aplikacja przy pierwszym filmie); ClearKey 1.4 otwiera sesję. W v14 każde zapytanie DRM wisiało (`drm-20261129/`) |

## 5. Aparat

| Element | Stan | Szczegóły |
| --- | --- | --- |
| Aparat tylny (Aparat Lumia) | ✅ | 2 kamery w systemie, podgląd daje klatki |
| Koder wideo (venus) | ✅ | `screenrecord` 3 s, venus ONLINE |
| Aparat przedni na 12L | ✅ | podgląd daje klatki (Device 1) |
| Nagrywanie filmu (R21), dźwięk stereo (R24) | 🔁 | |
| Spust i półspust, start z blokady (R25) | 🔁 | |
| Living Images, DNG, opcje (R16, R19, R20) | 🔁 | |
| Strojenie 1:1 z Windows (R01–R18, R22, R23) | 🟡 | jak w rejestrze `camera-parity-20261113/parity-ledger.json`; wymaga porównania zdjęć. Stan 29.11 (zrobione, warianty v16 do testu A/B, dalsze kroki z analizy sterownika Windows): `camera-parity-20261113/full-plan/STAN-APARATU-20261129.md` |
| Lampa z kontrolą 3 diod (R11) | ⛔ | sprzętowo jeden przełącznik |

## 6. Dźwięk

| Element | Stan | Szczegóły |
| --- | --- | --- |
| HAL dźwięku, wątki wyjścia | ✅ | otwarte, mikser z SCHED_FIFO w v13 |
| Głośnik multimedialny | ✅ | pętla głośnik→mikrofon (`tools/audioloop`): ton 1 kHz +79 dB ponad szum (GENERIC) |
| Mikrofony | ✅ | GENERIC, rozpoznawanie mowy (+100 dB), kamera (osobny mikrofon, +45 dB); UNPROCESSED tylko +12 dB (do sprawdzenia) |
| Słuchawka i mowa w rozmowie | 🔍 | wymaga modemu |
| Głośnomówiący | 🔍 | wymaga modemu |
| Gniazdo 3,5 mm | 🔍 | wykrywanie (`Headset Jack`, `Button Jack`) jest |
| Radio FM | 🔍 | niski priorytet |

## 7. Czujniki i biometria

| Element | Stan | Szczegóły |
| --- | --- | --- |
| Akcelerometr ICM-206xx | ✅ | dane płyną |
| Hall (klapka, tył) | ✅ | czujniki w systemie |
| Temperatura ZPA2326 | ✅ | |
| Żyroskop | 🟡 | dostępny; skala i dryft niesprawdzone |
| Magnetometr AK09912 | 🟡 | kalibracja kompasu |
| Światło QPDS-T900 | 🟡 | kalibracja lux |
| Zbliżeniowy QPDS-T900 | 🟡 | test przy uchu wymaga rozmowy |
| Barometr ZPA2326 | 🟡 | |
| Kroki (SensorCore na DSP) | ❌ | duży projekt |
| Skaner tęczówki | ⛔ | |

## 8. Pamięć, USB, obraz zewnętrzny

| Element | Stan | Szczegóły |
| --- | --- | --- |
| eMMC 32 GB | ✅ | |
| microSD | ✅ | karta 233 GB (FAT) zamontowana |
| USB: ADB | ✅ | High-Speed |
| USB: MTP/PTP | ✅ | komputer widzi urządzenie MTP + debugowanie |
| USB: SuperSpeed | 🔍 | |
| USB OTG | 🟡 | rola wymuszona na peripheral (FPGA UC120) |
| Display Dock | ❌ | |
| Continuum | ⛔ | |

## 9. Zasilanie, ładowanie, temperatura

| Element | Stan | Szczegóły |
| --- | --- | --- |
| Ładowanie USB | ✅ | ładuje (230 mA przy 99%), 27,7 °C |
| Odczyty baterii | ✅ | poziom, napięcie, temperatura, stan |
| Stany uśpienia CPU | ✅ | rdzenie używają C3 (power collapse); retention C1/C2 wyłączone celowo, jak w referencyjnej konfiguracji msm8992 (Nexus 5X) |
| `thermal-engine` | ✅ v15 | własna konfiguracja (`configs/thermal-engine-talkman.conf`): czujnik `msm_therm` w trybie odpytywania, progi 48/52/56 °C, limity klastrów CPU i GPU; 0 „lockup” (w v14 co minutę). Przyczyna: licznik czuwania rósł tylko przy czujnikach odpytywanych, a konfiguracja z Nexusa 5X miała same nieznane tu czujniki |
| Pobór w czuwaniu | 🔍 | niezmierzony |
| Szybkie ładowanie QC 2.0 | 🔍 | |
| Qi | 🔍 | |

## 10. Przyciski, wibracje, dioda

| Element | Stan | Szczegóły |
| --- | --- | --- |
| Power, głośność, przycisk aparatu | ✅ urządzenia wejścia | `gpio-keys`, `qpnp_pon` |
| Wibracja | ✅ polecenie przyjęte | siła i wzory niesprawdzone wzrokowo/dotykiem |
| Przycisk aparatu (półspust/spust) | 🔁 | |
| Dioda RGB | 🔍 | węzły `red/green/blue` przyjmują wartości; efekt niesprawdzony wzrokowo |
| Latarka | 🔍 | |

---

## Lista napraw z 27.11: stan po v14

| # | Zadanie | Stan | Co dalej |
| --- | --- | --- | --- |
| 1 | Uruchomienie modemu | ✅ modem, QMI, RIL, IMS socket (v14) | karta SIM: modem jej nie widzi; sprawdzić, czy jest włożona |
| 2 | Dźwięk i aparat przedni | ✅ głośnik, mikrofony, przedni aparat | rozmowa (słuchawka, głośnomówiący) po karcie SIM |
| 3 | Pobór w czuwaniu, C1/C2 | 🟡 C1/C2 zostają wyłączone (referencja msm8992) | pomiar wymaga odłączenia kabla USB |
| 4 | `thermal-engine` | ✅ v15 | sprawdzić zachowanie przy długim obciążeniu (gra, film 4K) |
| 5 | SELinux enforcing | 🟡 pierwsza runda reguł | kilka dni zbierania, przegląd, próba enforcing z cofnięciem |
| 6 | Glance niskiego poboru | ❌ nie zaczęte | wymaga pomiaru prądu i sekwencji DSI panelu |
| 7 | GPS | 🟡 silnik GNSS w modemie dostępny od v14 | test na zewnątrz, aplikacja z uprawnieniem lokalizacji (Twoja zgoda) |
| 8 | Drobne funkcje | ✅ Światło nocne (PCC), MTP; 🟡 stuknij dwukrotnie (węzeł działa) | multitouch, wybudzenie palcem |
| 9 | USB OTG, Display Dock | ❌ nie zaczęte | duży projekt (FPGA UC120, mux HD3SS460) |
| 10 | VoLTE / Wi-Fi Calling | 🟡 gniazdo IMS `rild_ims0` jest | karta SIM, potem zapis IMS do modemu za Twoją zgodą (kopia EFS już jest) |

## Źródła

- Przegląd 27.11: `android-19-port/RAPORT-12L-v12-20261127.md`; seria restartów `klog/reboot-series-20261127/`; pomiary płynności `perf-20261127/results-ts.jsonl`; test formatu PCC `pcc-misr-20261127/`.
- ROM: `rom-current-20261124/ROM-12L-v13/README.md`; odczyt po wgraniu `flash-12l-20261126/readback-v13/`.
- Poprzedni raport: `RAPORT-SPRZETU-12L-20261125.md`.
