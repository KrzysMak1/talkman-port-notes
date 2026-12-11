# Funkcje i użyteczność ROM-u 12L (25.11.2026)

Rozpoznanie sprzętu: Codex (tylko odczyt), wykonanie i budowanie: ja. Codex nie mógł zapisywać w drzewie urządzenia.

| Funkcja | Stan w ROM-ie | Test na telefonie |
| --- | --- | --- |
| **Rozmowy wideo (VT)** | v11: `Surface` (v5) i 7 dalszych symboli Oreo (`GraphicBuffer`, `MediaBuffer`, `BufferQueue`, `Fence`) w `libtalkman_imsvt_shim`, alokacje w blobie podniesione do rozmiarów 12L; wszystkie symbole `lib-imsvt.so` rozwiązane (`vt/README.md`). VT dozwolone u wszystkich operatorów. | Rozmowa wideo w VoLTE; logcat `ImsVideoCallProvider`, `VideoReceiver`; brak komunikatu `talkman imsvt shim`. |
| **Rozmowy przez Wi-Fi (WFC)** | Klient ePDG jest w modemie, ścieżka `r_rmnet` w `netmgrd`, potrzebne moduły netfilter w jądrze są. `config_device_wfc_ims_available=true`, WFC dozwolone u wszystkich (domyślnie wyłączone, tryb „komórkowa preferowana”). Do działania potrzebne są pozycje WFC w modemie (`volte/modem-ims-plan.md`). | Ustawienia → Połączenia przez Wi-Fi; tryb samolotowy z Wi-Fi; rejestracja IMS przez IWLAN. |
| **microG** | Usługi i Companion v0.3.18 jako aplikacje uprzywilejowane, bajt w bajt (podpis nienaruszony); uprawnienia dokładnie według manifestów; zezwolenia domyślne; wyjątki od Doze i oszczędzania danych; lokalizacja sieciowa przez microG. Wbudowane, ograniczone podszywanie Lineage (`microg/README.md`). | microG Settings → Self-Check (wszystko zielone); rejestracja konta Google; powiadomienia push; lokalizacja z sieci. |
| **Aktualizacje bez komputera** | Updater z adresem zastępczym `https://updates.invalid/...` (nie wraca do serwera Lineage) i generator listy `device/msft/talkman/updater/make_updater_json.py`. Podpis paczki TWRP zgodny z `otacerts`. | Po ustawieniu prawdziwego serwera: Ustawienia → Aktualizacje; instalacja przez TWRP. |
| **Stuknij dwukrotnie, aby wybudzić** | Power HAL zapisuje `wake_gesture` sterownika Synaptics RMI4 (`1-004b`), uprawnienia w ueventd, etykieta SELinux, opcja w Ustawieniach. | Wyświetlacz → Stuknij, aby wybudzić; uśpienie i podwójne stuknięcie; `getevent` pokazuje `KEY_WAKEUP`; pobór prądu z opcją i bez. |
| **Glance (ekran zawsze włączony)** | Opcja dostępna, domyślnie wyłączona. HWC wysyła tryb DOZE jako MDSS LP1, ale panel Duke nie ma jeszcze komend trybu niskiego poboru, więc to przyciemniony ekran z większym poborem niż w Windows. | Wyświetlacz → Ekran blokady → Zawsze włączony; pomiar poboru; potem dobranie sekwencji LP panelu. |
| **Światło nocne, dodatkowe przyciemnienie, kolory Naturalne/Wzmocnione** | Przez GPU (adapter HWC2on1 gubi macierz koloru, więc `config_setColorTransformAccelerated=false`). | Wyświetlacz → Światło nocne / Kolory; płynność przy włączonym filtrze. |
| **Profil kolorów jak w Windows** | Wyświetlacz → Profil kolorów: Standardowy / Żywy / Chłodny / Zaawansowany (temperatura, odcień, nasycenie), teksty i podgląd z Windows, macierz z kalibracji DPP (`colour/README.md`). | `dumpsys color_display`; porównanie plansz z Windows kolorymetrem. |
| **Wydajność** | Bez zmian: profil sterty xhdpi 2 GB, `verify` przy pierwszym starcie, `speed-profile` w tle, LMK w jądrze, zram 1 GiB. Dla 3 GB nie ma lepszego gotowego profilu. | Pomiary po starcie. |

## Odłożone (potrzebny telefon)

- **LiveDisplay z kalibracją RGB:** nowy węzeł `fb0/rgb` w jądrze (PCC MDSS) i wyłączenie częściowych aktualizacji ekranu. Ma sens dopiero z pomiarem poboru i kolorów.
- **Prawdziwy Glance:** komendy wejścia i wyjścia z trybu niskiego poboru panelu Duke oraz LP2.
- **SELinux enforcing:** odmowy z pierwszych startów i `selinux/avc_to_rules.py`.
