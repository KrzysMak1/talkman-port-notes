# Lumia 950 — stan rozmów MO i MT

**Baza:** LineageOS 19.1 / Android 12L, ROM v22 z 6 grudnia 2026 r. Wzorzec to `rom-current-20261124/ROM-12L-v22/README.md`. Notatka z 4 grudnia opisuje v21. Przygotowałem dwie łatki i sprawdziłem je offline. Wynik rozmów i dźwięku po zmianie wymaga testu na Lumii.

## Przyczyna udowodniona

Pierwsze wskazanie stanu rozmowy blokuje wspólny wątek zdarzeń qcril w synchronicznym `AudioSystem::getParameters()`. Proces `rild` używa `/dev/vndbinder` do kontaktu z PeripheralManagerem. `AudioSystem` szuka tam `media.audio_flinger`, które audioserver publikuje na `/dev/binder`. W `AudioSystem.cpp` funkcja `get_audio_flinger()` powtarza wyszukiwanie do skutku. W tym czasie QMI nadal odbiera i kolejkuje wiadomości.

| Przebieg w `android-19-port/telephony-20261206` | Ślad |
|---|---|
| `call1-lumia-to-infinix` | 680 DIAL, 827 nadanie do QMI zwraca 0, 887 CC IN PROGRESS, 902–904 `imperative report 0` i `call_to_atel: 1`. Ostatni log wątku 539/601 to porównanie stanu audio w 970. Od 977 ten TID czeka na AudioFlinger. Odpowiedź QMI nr 32 jest zakolejkowana w 979, kolejne wskazanie w 987. |
| `call2-infinix-to-lumia` | 31748–31749 MT SETUP, 31757 `launch ringer`. TID 536/609 porównuje stan audio w 31824 i czeka od 31826. Następne wskazanie jest zakolejkowane w 31840. |
| `call3-noims` | 36467–36468 MT SETUP. TID 537/607 porównuje stan w 36543 i czeka od 36545. W 36562 jest kolejne wskazanie w kolejce. Próba z wyłączonym klientem IMS daje ten sam mechanizm. |

W analizowanym qcril AArch64 `qcril_qmi_voice_all_call_status_ind_hdlr` woła menedżer audio pod `0x1e2930`, przed odblokowaniem listy rozmów pod `0x1e2938` i standardową ścieżką nadania zmiany stanu pod `0x1e2b24`. `qcril_am_set_call_audio_driver` woła porównanie stanu pod `0x10c9a0`, a ono wywołuje globalne `AudioSystem::getParameters(0, ...)` pod `0x10a7cc`. Odpowiednik zapisu to `AudioSystem::setParameters` pod `0x10e9fc`. Adresy są adresami ELF bez bazy ASLR. [Wyciąg z dezasemblacji](evidence/qcril-voice.txt).

- **DIAL.** `qmi send async res 0` potwierdza nadanie, a `qcril_qmi_voice_command_cb` w wierszu 973 potwierdza osobny callback. Odpowiedź czeka na wykonanie przez zatrzymany wątek `event`. Oversight ma token DIAL 329, czeka na `exp c-state 1` i przy pierwszym zaobserwowanym stanie 4 jeszcze nie kończy żądania (801–922). Nazwa funkcji zawiera „IMS”, choć logi pokazują CS i `call_to_atel: 1`. Kolejne zdarzenia QMI, potrzebne oversight do zakończenia, pozostają w kolejce.
- **Stan i dzwonek.** `imperative report 0` jest flagą w tym wskazaniu. Standardowe nadanie stanu następuje dalej w handlerze, za wywołaniem audio. Przy MT qcril planuje timer ringer w `0x1e120c` z callbackiem `0x1e91d0`. Callback musi zdobyć tę samą blokadę listy w `0x1e93bc`, zanim dojdzie do nadania `CALL_RING` (1018) pod `0x1e9abc`. Handler wskazania wszedł w tę blokadę pod `0x1d8b88` i zatrzymał się przed jej zwolnieniem. `libril/ril_unsol_commands.h` ma wpisy dla obu zdarzeń, a `ril_service.cpp` przekazuje je do HIDL. Brakuje nadania przez qcril jeszcze przed tą granicą.
- **Rozłączanie.** W zapisie MO zacięło się żądanie użytkownika, a RILJ nadal ma oczekujące DIAL. `GsmCdmaCallTracker` ustawia `hangupPendingMO` w wierszu 4128, ponieważ nie ma ustalonego indeksu rozmowy z modemu. W tym przebiegu qcril nie otrzymał `RIL_REQUEST_HANGUP`. Rozłączenie przez stronę zdalną też zależy od opróżnienia kolejki qcril i ponownego odpytania `GET_CURRENT_CALLS`.
- **Start i SIM.** Bieżące `rild.legacy.rc` ustawia diagnostykę z `ril_payload_on=0` i uruchamia skrypt. Normalna ścieżka `talkman-rild-wait.sh:671–684` bez STEP/HOLD ustawia `ss`, startuje UIM i `vendor.ril-daemon`, po czym kończy. Historyczna ścieżka dsds → SET_UICC → ss jest dalej w skrypcie laboratoryjnym. `iradio-on` ma warianty z własnymi callbackami oraz bez przejęcia callbacków Phone. `qcril-recover` sprawdza/odtwarza bazę na /data i nie startuje rild. Poprawne SMS, rejestracja i dane oraz wejście w obsługę MO i MT wskazują sprawną ścieżkę startu i aktywny slot do chwili blokady audio.

**WNIOSKOWANE.** Po ominięciu oczekiwania na AudioFlinger kolejka powinna obsłużyć prawdziwe odpowiedzi DIAL i wskazania MT/MO. Test telefonu sprawdzi komplet stanów, brak drugiej blokady i właściwy tor rozmowy.

## Porównanie z LineageOS 18.1

Z obrazu `~/Lumia950/archiwum/telefonia/wyniki/telephony-20261028/rom/vendor.img` odczytałem pliki przez `simg2img` i `debugfs`. Porównałem je z istniejącymi plikami 12L w `out/target/product/talkman/vendor`, a qcril także z blobem źródłowym 12L. Archiwum z 2 listopada raportuje działające MO, MT z odebraniem oraz MT z odrzuceniem w `~/Lumia950/archiwum/telefonia/mms-network-fix-20261102/private/call-*fixed*/summary.json`.

| Element | 18.1 → 12L |
|---|---|
| `libril-qc-qmi-1.so`, `libqmi_cci.so`, `libqmiservices.so` | Każdy identyczny SHA-256. Build ID qcril `bc747357a4501ce003ffc1d6761d8244`. |
| `bin/hw/rild`, `lib64/libril.so` | Inne binaria platformy. Skróty SHA-256 rild `aee0b6d9` → `a5219e54`, libril `c4e50308` → `ab172a5a`. Oba libril linkują HIDL Radio 1.0 i 1.1. Kod 12L implementuje `V1_1::IRadio`. |
| Właściwości | Archiwalne `final-props.txt`: `rild.libpath`, `persist.radio.calls.on.ims=1`, `multisim.config=ss`, `no_wait_for_card=1`, `ril_payload_on=0`, `force_nw_search=1`. 12L źródłowo ma `vendor.rild.libpath` wskazujące ten sam blob, dziedziczy wymienione wartości. Nie ma dowodu, że przestawienie `persist.radio.*` lub odpowiednika `persist.vendor.radio.*` naprawia zatrzymanie w AudioSystem. |
| Binder | Jądro 12L dodaje vndbinder względem punktu odniesienia 18.1, a `per_mgr` jest jawnie przeniesiony na ten sterownik. Kod platformy pokazuje domyślny driver vendor oraz fallback do `/dev/binder`, jeśli driver jest niedostępny. Wyjaśnienie działania 18.1 przez wspólny kontekst binder z AudioFlinger pozostaje wnioskiem. Porównanie nie zawiera śladu sterownika z procesu rild podczas połączenia 18.1. |

Źródła archiwum 18.1 mają `hardware/ril=f9587934e6d3b6219ff1d5c0dd914ff65b916e6d` w `repo-heads.tsv` eksportu z 27 listopada. Eksport jest późniejszy od badanego obrazu. Bieżące źródło 12L raportuje `hardware/ril=decca067c5bc0e2eb0c824837506168151d98c10`. [Sumy i zależności ELF](evidence/compare-18-12.txt).

## Łatki i ustawienia

1. [0001 — parametry audio qcril](patches/0001-qcril-voice-audio-hal.patch). Istniejący preload `libaudioclient_shim.so` przechwytuje dwa importy qcril i przekazuje parametry urządzenia do audio HIDL 6.0 `IDevicesFactory/default` na `hwbinder`. Używa primary HAL, którego implementacja Qualcomm obsługuje `all_call_states`, `vsid` i `call_state`. Primary w tym HAL jest współdzielony z licznikiem referencji. Zostają oryginalne identyfikatory VSID przekazane przez qcril, bez mapowania po slocie. AudioHIDL używa `tryGetService` i przy braku primary zwraca błąd lub pustą odpowiedź. Po awarii transakcji porzuca uchwyt i ponownie otwiera primary na następnym wywołaniu. Przełącznik `persist.vendor.talkman.ril.audio_hal=1` jest dodany do `vendor.prop` wydania testowego. Kod ma domyślne `false`. Wartość `0` przy przywracaniu oryginalnego AudioSystem wymaga restartu rild, najlepiej w ramach restartu telefonu.
2. [0002 — odpowiedzi RILJ](patches/0002-rilj-no-pending-legacy-requests.patch). Na HAL przed 1.2 RILJ dodawał osiem LCE do kolejki przed sprawdzeniem wersji i w gałęzi braku obsługi jedynie logował. Teraz przekazuje `REQUEST_NOT_SUPPORTED` przed alokacją, podobnie dla NGRAN w 1.2–1.4. Na legacy przed 1.4 `SET_DATA_PROFILE` wysyła wyłącznie profile trwałe. Gdy po filtrowaniu jest ich zero, kończy lokalnie z sukcesem jako operację pustą. Ślad v22 pokazuje oczekujący identyfikator, i brak dyspozycji 128 do qcril. Istniejące mapowanie dla niepustej listy pozostaje aktywne. Blob ma handler 128 `qcril_data_request_set_data_profile` pod `0x7ce884`. Poza tymi dwoma typami i DIAL nie stwierdziłem kolejnych pozycji w zapisanych listach pending. Dla widocznych w logach kryteriów siły sygnału metoda `setSignalStrengthReportingCriteria` kończy się przed alokacją żądania na HAL 1.1. Poprawka Java sprawdza faktyczną wersję HAL i nie wymaga właściwości.

**Ryzyko integracji.** Bez audio HAL rozmowa może działać sygnalizacyjnie bez działającego dźwięku. Wyszukiwanie fabryki nie czeka na publikację brakującej usługi. Transakcje do działającego Audio HAL pozostają synchroniczne i zacięcie samego HAL nadal mogłoby blokować qcril. Należy sprawdzić SELinux, dostępność `android.hardware.audio@6.0` w przestrzeni linkera oraz dźwięk przed oznaczeniem wydania jako użytkowego. W v22 normalny start twardo ustawia `ss`, a manifest ogłasza `slot1`. Łatki nie zakładają konkretnej liczby SIM i mogą obsłużyć istniejące instancje RM-1118, ale samo uruchomienie drugiego slotu wymaga osobnego poprawnego produktu DSDS. Sprzętowo pozostają do potwierdzenia RM-1104, RM-1105 i RM-1118. Nie zmieniono właściwości IMS ani konfiguracji modemu.

| Pochodzenie | Użycie |
|---|---|
| LineageOS, istniejący `libaudioclient_shim`, Apache 2.0 | Zachowana kompatybilność symbolu `setErrorCallback` i dotychczasowe ładowanie w rild. |
| AOSP Audio HIDL 6.0, libmedia_helper, AudioFlinger oraz LineageOS/AOSP RILJ | Użyte istniejące interfejsy konwersji parametrów i obsługi odpowiedzi. |
| Qualcomm qcril i primary audio, archiwum portu archienz | Analiza ABI i ścieżki VSID, odczyt binariów i zachowanie istniejącego HAL. Kopie blobów nie wchodzą w skład dostawy. |
| Zmiany lokalne w tej dostawie | Połączenie istniejącego preloada z Audio HIDL i obsługa lokalnego zakończenia dwóch żądań RILJ. |

## Weryfikacja offline i integracja

Z katalogu `work` poniższe polecenia sprawdzają dostawę.

```bash
o=tel1-20261206/rilcalls
for p in "$o"/patches/*.patch; do
    patch -p1 --dry-run --fuzz=0 < "$p" || break
done
python3 "$o/tests/voice_trace.py"
python3 "$o/tests/rilj_replay.py" \
    "$o/src/android-19/frameworks/opt/telephony/src/java/com/android/internal/telephony/RIL.java"
python3 "$o/tests/compile_offline.py" java
python3 "$o/tests/compile_offline.py" native
```

- Obie łatki przeszły `patch -p1 --dry-run --fuzz=0` przeciwko v22 bez przesunięcia.
- Odtworzenie trzech śladów sprawdza PID/TID, kolejność wskazań, zatrzymanie konsumenta kolejki, listę LCE oraz brak dyspozycji HANGUP i profili w zaobserwowanych miejscach.
- Przed zmianą odtworzenie metod Java wykazało dwa wiszące żądania i wyjątek NGRAN w 1.2. Po zmianie wszystkie trzy wektory przechodzą. Test sprawdza też profile trwałe, pustą listę w 1.4, NGRAN w 1.5 i brak callbacka.
- Z istniejącymi nagłówkami i JAR-ami skompilowałem pojedynczy `RIL.java` przez javac oraz shim przez clang dla AArch64. LLD zlinkował shim z `--no-undefined`, a tablica dynamiczna ELF zawiera dokładnie trzy wymagane symbole AudioSystem eksportowane przez shim. Artefakt z tego linku służy wyłącznie weryfikacji offline. Brak pełnego buildu i brak wykonania na telefonie.
- Claude integruje obie łatki, pakuje moduły `libaudioclient_shim` i `telephony-common` wraz z polityką vendor i właściwością testową. Przy własnej kontroli produktu sprawdza VINTF i kompilację polityki SELinux. W katalogu `src/` są kopie zmienionych plików. [Zapis końcowej weryfikacji](evidence/verification.txt).

## Dokładny scenariusz telefonu dla Claude

Po zatwierdzonej instalacji wydania testowego użyj Lumii i Infinixa właściciela. Potwierdź przypisanie urządzeń według `adb devices -l`. Ślady z 6 grudnia używały odpowiednio `<SERIAL>` i `<SERIAL>`. Przypisz je do `L` i `I`, a własne numery w E.164 wprowadź prywatnie jako `L_NUM` i `I_NUM`. Nie dołączaj numerów, IMSI, ICCID ani IMEI do raportu. Pełne logi zostają w prywatnym katalogu. Zgody na numery testowe obejmują tylko te dwa telefony. Do IVR lub trzeciej strony użyj wyłącznie numeru osobno wskazanego przez właściciela.

### Przygotowanie i pomiar

1. Na obu telefonach wyłącz tryb samolotowy, odblokuj ekran i potwierdź rejestrację. Na Lumii wyłącz Wi‑Fi na czas testu CSFB i danych. Zapisz dotychczasowe ustawienia Wi‑Fi i SIM, aby je przywrócić. W obu kierunkach używaj systemowego dialera z właściwą domyślną SIM i Wiadomości w trybie SMS. Uruchom rejestrację logów od początku prób.

   ```bash
   L=<SERIAL>
   I=<SERIAL>
   RUN="test-rozmow-$(date +%Y%m%d-%H%M%S)"
   mkdir -p "$RUN"
   adb -s "$L" shell getprop persist.vendor.talkman.ril.audio_hal
   adb -s "$L" shell getprop init.svc.vendor.ril-daemon
   adb -s "$L" shell getprop gsm.sim.state
   adb -s "$L" shell lshal > "$RUN/lshal.txt"
   adb -s "$L" logcat -T 1 -v threadtime -b radio -b main -b system \
       > "$RUN/lumia-raw.log" &
   L_LOG=$!
   adb -s "$I" logcat -T 1 -v threadtime -b radio -b main -b system \
       > "$RUN/infinix-raw.log" &
   I_LOG=$!
   ```

2. Oczekuj `1`, `running`, załadowanej SIM oraz HIDL Radio `@1.1::IRadio/slot1` i Audio `@6.0::IDevicesFactory/default`. Jeżeli właściwość ma inną wartość, wróć do konfiguracji wydania i włącz `1` przed testem. Zapisz też `adb -s "$L" shell dumpsys telephony.registry` do prywatnego katalogu. Na pierwszą rejestrację daj do 120 s. Przy braku usługi lub awarii rild zbierz log i przerwij próbę rozmów. Nie resetuj danych sieci ani modemu.
3. Przed każdą próbą wstaw etykietę przez `adb -s "$L" shell log -t TALKMAN_CALLTEST MO_REMOTE_END` z podmienioną nazwą. Zapisuj `adb -s "$L" shell dumpsys telecom` i odpowiednik dla Infinixa przed akcją końcową i po powrocie do bezczynności. Stany sprawdzaj co sekundę. Dobieraj widoczne przyciski Rozmowa/Odbierz/Odrzuć/Zakończ po etykietach w `uiautomator dump` lub obrazie ekranu. Nie naciskaj w ciemno współrzędnych z innego urządzenia.

### Przypadki i kryteria

| Etykieta | Akcja i pomiar |
|---|---|
| `MO_REMOTE_END` | Na Lumii otwórz `adb -s "$L" shell am start -a android.intent.action.DIAL -d "tel:$I_NUM"` i naciśnij Rozmowa raz. Infinix ma dzwonić w ciągu 25 s. Odbierz na Infinixie. W ciągu 5 s po odebraniu oba końce mają mieć ACTIVE. Po 10 s zakończ na Infinixie. Lumia w ciągu 10 s ma wrócić do bezczynności bez utrwalonego DISCONNECTING. Sprawdź `< DIAL`, wskazania stanu oraz odpowiedź `GET_CURRENT_CALLS` z ACTIVE, potem bez połączenia. |
| `MO_LOCAL_END` | Powtórz MO, odbierz na Infinixie, poczekaj na ACTIVE i zakończ przyciskiem na Lumii po 10 s. Oba końce bezczynne w ciągu 10 s. W logu Lumii oczekuj żądania i odpowiedzi legacy HANGUP lub odpowiedniego wariantu `HANGUP_FOREGROUND_RESUME_BACKGROUND`. |
| `MT_ANSWER` | Na Infinixie otwórz `adb -s "$I" shell am start -a android.intent.action.DIAL -d "tel:$L_NUM"` i naciśnij Rozmowa raz. Lumia ma wejść w RINGING w ciągu 25 s. Odczekaj 3 s, odbierz na Lumii i potwierdź ACTIVE po obu stronach w ciągu 5 s. Zakończ na Lumii po 10 s. Sprawdź odpowiedź ANSWER i powrót do bezczynności. Sprawdź normalną głośność oraz głośnik, z człowiekiem mówiącym i słuchającym kolejno po obu stronach. |
| `MT_REJECT` | Ponownie zadzwoń z Infinixa na Lumię. Po 3 s RINGING naciśnij Odrzuć na Lumii. Sprawdź odzew `HANGUP_WAITING_OR_BACKGROUND` lub `REJECT_CALL`, brak przejścia przez ACTIVE i zniknięcie rozmowy na Lumii w 10 s. Przekierowanie do poczty może zależeć od sieci. |
| `CALL_WAITING` | Sprawdź ustawienie usługi rozmowy oczekującej w dialerze Lumii, zapisz stan i włącz ją na czas próby, jeśli operator ją obsługuje. Z Lumii zestaw ACTIVE z autoryzowanym trzecim końcem lub zgodnym IVR. Z Infinixa zadzwoń na Lumię. Sprawdź WAITING, wybierz „Wstrzymaj i odbierz”, potwierdź HOLDING dla pierwszej rozmowy i ACTIVE dla drugiej. Zamień rozmowy raz, zakończ drugą, wróć do pierwszej i ją zakończ. Sprawdź odpowiedzi `SWITCH_WAITING_OR_HOLDING_AND_ACTIVE` i kolejne `GET_CURRENT_CALLS`. Przywróć ustawienie operatora. Przy dwóch dostępnych numerach i braku autoryzowanego IVR oznacz pełną próbę jako SKIP. |
| `DTMF` | W ACTIVE na Lumii otwórz klawiaturę i naciśnij trzy cyfry pojedynczo, z odstępem sekundy. Wymagaj trzech poprawnych sekwencji `DTMF` lub `DTMF_START`/`DTMF_STOP` i utrzymania rozmowy. Do potwierdzenia tonu po stronie sieci użyj autoryzowanego IVR z jednoznaczną reakcją na wybór. W próbie z samym Infinixem raportuj osobno wynik sygnalizacji i brak potwierdzenia odbioru tonu. |
| `SMS_MO`, `SMS_MT` | Otwórz Wiadomości przez `am start -a android.intent.action.SENDTO -d "sms:$NUM" --es sms_body "$BODY"` na stronie nadawczej, z numerem drugiej strony i unikalną treścią. Wyślij raz wiadomość SMS z każdego telefonu. W 60 s odbiorca ma dostać zgodną treść. Dla Lumii sprawdź wynik `SEND_SMS` i wskazanie `UNSOL_RESPONSE_NEW_SMS`. |
| `LTE_AFTER_CSFB` | Po ostatniej rozmowie, przy wyłączonym Wi‑Fi, wymagaj powrotu do wyjściowego LTE i danych w 60 s. Zapisz `adb -s "$L" shell dumpsys connectivity` oraz `adb -s "$L" shell ip addr`. Sprawdź aktywną sieć komórkową i 464XLAT dla IPv6-only. Użyj `adb -s "$L" shell ping -c 4 -W 2 8.8.8.8` oraz `adb -s "$L" shell ping -c 4 -W 2 example.com` dla IPv4 i rozwiązywania nazwy. Jeżeli sieć blokuje ICMP, sprawdź IPv4 i DNS przy użyciu dostępnego klienta HTTP w istniejącym ROM-ie. |

### Zamknięcie

- Oczekuj pojedynczego komunikatu `TalkmanRilAudio: Using primary Audio HAL for legacy RIL parameters` przy pierwszym otwarciu, później zwykłych odpowiedzi i wskazań qcril. Jeżeli audio HAL restartuje się, ponowne otwarcie może zapisać ten komunikat jeszcze raz. `UNSOL_RESPONSE_CALL_STATE_CHANGED` i następująca lista z INCOMING/WAITING to główny warunek dla MT. Zapisz też obecność `CALL_RING`. Gdy modem powtórzy SETUP z `launch ringer` i zabraknie tego wskazania, odnotuj je osobno jako odchylenie nawet przy działającym UI.
- Wykonaj `adb -s "$L" shell dumpsys activity service com.android.phone/.TelephonyDebugService` na bezczynnym urządzeniu po 60 s i sprawdź sekcję RILJ. Użyj dodatkowo logów `RILJ` i `RILQ`. W listach oczekujących nie mogą pozostać osiem LCE, `SET_DATA_PROFILE` lub zakończone połączenia. Dla lokalnie odrzuconych żądań LCE nie będzie numeru seryjnego HAL. Sprawdź brak pętli `Waiting for service 'media.audio_flinger' on '/dev/vndbinder'` w rild oraz nowych AVC audio i powtórnych startów rild.
- Jeżeli znów wystąpi blokada, zakończ połączenie z drugiej strony, zapisz stan telecom, log i świeży PID/TID rild, a dopiero potem odzyskaj telefon przez zwykły restart. Przy regresji audio lub startu przywróć poprzednie wydanie zgodnie z uzgodnioną procedurą. Wartość `0` służy do odtworzenia ścieżki v22, która już blokowała rozmowy.
- Przywróć Wi‑Fi i ustawienia użytkownika. Zatrzymaj tylko własne dwa procesy logcat przez `kill "$L_LOG" "$I_LOG"`. Uzupełnij PASS/FAIL/SKIP dla każdej etykiety, czasy, numer slotu, odpowiedzi i zanonimizowane wycinki logu. Jeżeli dostępny jest działający produkt RM-1118, powtórz MO, MT, SMS i dane osobno dla obu slotów i sprawdź zgodność nadawanych callbacków. Nie zmieniaj `multisim.config` ręcznie na testowanym RM-1104.
