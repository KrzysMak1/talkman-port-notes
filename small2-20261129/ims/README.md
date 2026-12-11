# Lumia 950 (talkman) — pętla awarii IMS w LineageOS 19.1

Patch [talkman-ims-12l.patch](talkman-ims-12l.patch) porządkuje publikację stanu mostka compat i pozwala poprawnie ponownie otworzyć połączenie MMTEL po jego zamknięciu. Obejmuje `TalkmanImsBridge` i `ims-common`.

## Przyczyna

**Pojedyncze przejście mostka do `READY` powoduje dwa wywołania `connectionReady()`.** W tym porcie mostek, adapter i telefonia działają lokalnie w `com.android.phone`. Odwołania poniżej wskazują linie kodu sprzed poprawki.

1. `ImsServiceController` tworzy funkcję, publikuje jej `ImsFeatureContainer` w repozytorium i dopiero wtedy rejestruje callback stanu (linie 688–699, 749–753, 790–801). Podczas tworzenia `ImsService.setupFeature()` wywołuje `LegacyMmTel.onFeatureReady()`, a mostek ustawia `INITIALIZING` i już kolejkuje `refresh()` na głównym looperze (compat `ImsService.java:180–184`, `TalkmanImsService.java:53,72–76`). Callback po rejestracji natychmiast przekazuje bieżący stan `INITIALIZING` (compat `ImsFeature.java:88–104`).
2. `ImsFeatureBinderRepository` kolejkuje powiadomienie o utworzeniu z **referencją do mutowalnego kontenera**, a powiadomienia o stanie z **wartością** stanu (linie 62–91, 146–154, 201–217). Oba są wysyłane przez `HandlerExecutor` na głównym looperze (`ImsResolver.java:446,526,764–765`, `HandlerExecutor.java:39–43`). `refresh()` jest w kolejce przed tymi powiadomieniami. Jeśli znajdzie Binder `ims`, ustawia `READY` (mostek, linie 78–109), co synchronicznie aktualizuje kontener i dopisuje powiadomienie `READY` do kolejki (`ImsServiceController.java:269–277`, repozytorium, linie 201–217).
3. Kolejność widziana przez `FeatureConnector` to wtedy **`created(READY)` → `INITIALIZING` → `READY`**. `imsFeatureCreated()` odczytuje stan z kontenera dopiero przy dostarczeniu i raz tworzy połączenie. Późniejszy callback aktualizuje stan tego samego `MmTelFeatureConnection` (`FeatureConnector.java:118–127,154–188`, `ImsManager.java:2660–2662,2813–2821`). Tracker obserwuje tylko `READY` (`ImsManager.java:490–497`). Zmiany flagi gotowości kolejkują kolejno start, stop i start. Każdy start wywołuje `startListeningForCalls()` → `ImsManager.open()` → `openConnection()` (`ImsPhoneCallTracker.java:957–971,1003–1015`, `ImsManager.java:2012–2024`).
4. `openConnection()` najpierw ustawia listener, dopiero potem sprawdza ECBM i MultiEndpoint (`MmTelFeatureConnection.java:296–305`). Każde ustawienie niepustego listenera uruchamia **`onFeatureReady()` adaptera**, który wywołuje `startSession()` (nowy `MmTelFeature.java:451–456`, `MmTelFeatureCompatAdapter.java:449–462`, `MmTelInterfaceAdapter.java:48–50`, compat `MMTelFeature.java:59–63`). Drugie wywołanie mostka zamyka i otwiera sesję od nowa (`TalkmanImsService.java:147–182`). Log pokazuje dwukrotnie ID **vendorowe** `1`, mimo że mostek za każdym razem przydziela nowy własny ID.
5. Vendorowy APK zwraca `null` w `org.codeaurora.ims.ImsService$1.getMultiEndpointInterface(int)` (potwierdzone lokalnym `dexdump -d`). Pierwszy start zapisuje więc `STATE_NOT_SUPPORTED`. Pośredni stop wywołuje `close()`, ale `closeConnection()` resetuje tylko stan `STATE_AVAILABLE`. Drugi start zdąży zatem otworzyć sesję vendorową i kończy się wyjątkiem na pozostawionym `STATE_NOT_SUPPORTED` (`ImsPhoneCallTracker.java:1082–1097`, `ImsManager.java:2284–2286`, `MmTelFeatureConnection.java:312–330,480–495`). `FeatureConnector` obsługuje tu `ImsException`. Nieobsłużony `IllegalStateException` kończy główny wątek.

W zapisie v16 dla PID 10284 jest jedno `INITIALIZING`, jedno przejście mostka do `READY`, otwarcie sesji, `connectionUnavailable: 1` (czyli `NOT_READY`), drugie otwarcie i `am_crash` (linie 31932–32631). Dla PID 8317 pełny stos i oba otwarcia są w liniach 15766–15907. Po awarii system od razu wznawia proces telefonii, który odtwarza obie strony mostka i tę samą kolejność startową. Brak SIM pozwala nadal wybrać dostawcę MMTEL z konfiguracji urządzenia (`ImsResolver.java:79–87`, overlay Talkmana `packages/services/Telephony/res/values/config.xml:41`). Gotowość funkcji oznacza tutaj dostęp do lokalnego Bindera, a rejestracja IMS w sieci jest osobnym zdarzeniem.

## Dlaczego v15 wyszedł z pętli

- **v15.** Lokalny zapis `camera-12l-20261129/iso-exp/logcat.txt` zawiera 16 wpisów `am_crash` z tą sygnaturą między 15:20:00.510 a 15:20:45.722 (linie 1099–2495). System uruchomił proces ponownie o 15:20:45.833 jako PID 8008 (linia 2504). Ten PID obsługiwał RIL jeszcze o 15:49:35 (linie 20198–20257). System kontynuował restart także po szesnastej awarii.
- **v16.** Surowy plik `small2-20261129/inputs/v16-phone-crashloop-logcat.txt` zawiera 166 takich wpisów, licząc pierwszą awarię i 165 kolejnych, od 21:14:46.380 do 21:22:22.362 (linie 1096–32631). Po ostatnim wpisie nastąpił kolejny restart (linia 32795).
- **Porównanie.** SHA-256 plików wyjętych przez `debugfs` z lokalnych obrazów referencyjnych obu ROM-ów jest identyczne dla `TalkmanImsBridge.apk`, vendorowego `ims.apk`, `TeleService.apk`, `framework.jar`, `ims-common.jar` i `telephony-common.jar`. Kod wyjaśnia, jak ten sam ROM może wyjść z pętli. Jeśli pierwsze `refresh()` nie znajdzie jeszcze Bindera, obsługa `created` i `INITIALIZING` zdąży przed późniejszym `READY`, więc start następuje tylko raz. W v16 zarejestrowano odwrotną kolejność w kolejnych procesach. Dla ocalałego PID v15 zachowany log pokazuje działający RIL, ale nie ma szczegółowych logów zestawienia MMTEL. Stan Bindera w tym konkretnym cyklu i powód różnicy czasowej między bootami pozostają nieustalone.

## Poprawka i ryzyko

- Mostek rozpoczyna wyszukiwanie vendorowego Bindera po zarejestrowaniu callbacku stanu i zakolejkowaniu początkowego powiadomienia przez `super`. Wtedy `created` i `INITIALIZING` są już przed `refresh` w tej samej kolejce. Wczesne `turnOnIms()` lub `turnOffIms()` zapisuje żądanie do wykonania przez pierwszy `refresh()`. Rozwiązanie opiera się na wspólnym procesie i głównym looperze w konfiguracji Talkmana 12L. Po zmianie procesu usługi lub sposobu dostarczania callbacków trzeba ponownie sprawdzić tę gwarancję.
- `startSession()` dla tego samego aktywnego `PendingIntent` zachowuje ID sesji i wymienia listener. Adapter prosi o ten sam broadcast przy każdym podpięciu (`MmTelFeatureCompatAdapter.java:519–525`, porównanie operacji w `PendingIntent.java:1273–1285`). Po rzeczywistym odłączeniu mostek nadal sygnalizuje utratę gotowości, odtwarza sesję vendora i używa zachowanego ID compat. Inny `PendingIntent` nadal wymienia sesję. To pozwala zachować przekazywanie rejestracji i połączeń VoLTE do `org.codeaurora.ims`.
- Framework zeruje stan obu interfejsów w `closeConnection()`, również gdy interfejs jest nieobsługiwany lub zdalne odpięcie listenera zwróciło wyjątek. Tego stanu mostek nie może zresetować. Jest to potrzebne przy prawidłowym ponownym otwarciu, np. po utracie i odzyskaniu vendora. Odpięcie listenerów nadal jest wykonywane wyłącznie dla dostępnych interfejsów, a próba podwójnego otwarcia bez zamknięcia nadal podlega istniejącym kontrolom.

## Weryfikacja offline

`patch -p1 --dry-run --fuzz=0` z katalogu `work` przeszedł dla obu plików. Oba pełne zmienione pliki Java skompilowano przez `javac --release 11` z istniejącymi `classes.jar` z `framework-minus-apex`, `ims-common` i `telephony-common` w `android-19/out`.

[Test JVM](test-offline.py) kompiluje odpowiednie metody Java z drzewa i podstawia prostą kolejkę oraz atrapy Androida. Sprawdza kolejność startu, wcześniejsze żądanie włączenia IMS, ponowne podpięcie do tej samej sesji oraz otwarcie po zamknięciu z nieobsługiwanym MultiEndpoint i po błędzie odpięcia ECBM. Pięć przypadków przechodzą po nałożeniu patcha. Sprawdzono też, że testy odtwarzają błędy w kodzie sprzed zmian. Uruchomienie na osobnej kopii drzewa z nałożonym patchem:

```sh
python3 -B small2-20261129/ims/test-offline.py /ścieżka/do/kopii/work
```

## Weryfikacja na telefonie po wgraniu poprawionego ROM-u

1. W obrazie muszą być zaktualizowane oba moduły, `TalkmanImsBridge` i `ims-common`. Uruchom telefon bez SIM, obserwuj od początku przez co najmniej 10 minut i powtórz po kolejnym zimnym starcie.
2. W logcat oczekuj jednego `Connected to ims for slot 0`, jednego początkowego `READY`, jednego `MmTelFeatureCompat: onFeatureReady called!` i jednego `Opened legacy session 1 for slot 0` na uruchomienie funkcji, gdy vendor jest dostępny. Bez rzeczywistej utraty Bindera po starcie nie powinno być pary `connectionUnavailable: 1` i drugiego otwarcia. PID `com.android.phone` powinien pozostać stabilny.
3. Dla bufora zdarzeń oczekiwany wynik liczenia **wszystkich** `am_crash` procesu `com.android.phone` od początku próby to **0**. Do lokalnej kontroli wystarczą filtry wybierające zdarzenia i tagi IMS:

   ```sh
   adb logcat -b events -d -s am_crash:I am_proc_start:I am_proc_died:I |
     grep -E '(am_crash|am_proc_start|am_proc_died):.*[, ]com\.android\.phone,'
   adb logcat -b main -b system -d -s TalkmanImsBridge:I ImsFeatureBinderRepo:I MmTelFeatureCompat:I ImsPhoneCallTracker:I AndroidRuntime:E
   ```

   Można też policzyć wyłącznie awarie przez `adb logcat -b events -d -s am_crash:I | grep -cE 'am_crash:.*[, ]com\.android\.phone,'`. Przy zerowej liczbie dopasowań `grep -c` wypisuje `0` i kończy się kodem 1.
4. Z aktywną kartą SIM sprawdź osobno rejestrację IMS na LTE i zwykłe połączenia wychodzące oraz przychodzące, w tym odbiór i rozłączenie. Po powrocie z trybu samolotowego sprawdź powrót rejestracji i powtórz połączenia. To weryfikuje współpracę z modemem i operatorem. Próby na urządzeniu pozostają do wykonania.
