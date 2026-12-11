# Lumia 950 RM-1104 · ekrany aparatu §7.4

Łatka do bieżącego Aparatu 9653 dla LineageOS 19.1. `persist.debug.lumia.ui3=1` włącza zmiany. Brak wartości lub inna wartość wybiera zachowanie 9653. Właściwość jest odczytywana przy tworzeniu wizjera i ekranu przycinania. Próby A/B wymagają zatrzymania i ponownego uruchomienia aplikacji. Wizjer korzysta z rozszerzenia przy wybranym wyglądzie Windows.

- [ui3.patch](ui3.patch) stosuje się z `lumia-camera-app/opencamera`. [ui3-workspace.patch](ui3-workspace.patch) zawiera ten sam diff z prefiksem drzewa roboczego. Wystarczy jeden z nich.
- [src](src) zawiera zmienione pliki w układzie projektu. Zakres to pakiet `lumiaui` i jego testy. Manifest nadal wskazuje 9653. Patch wykorzystuje zasoby już dostarczone w 9653.

```sh
out=camera-re4-20261130/ui3
patch -d lumia-camera-app/opencamera -p1 --dry-run --fuzz=0 < "$out/ui3.patch"
patch -p1 --dry-run --fuzz=0 < "$out/ui3-workspace.patch"
python3 "$out/tests/java_offline.py"
```

Oba dry-runy przeszły na bieżącym drzewie. Javę skompilowano ze źródłami 9653 i podmienionymi kopiami, używając lokalnego JDK, SDK, R.jar i cache Gradle jak w `camera-re2-20261129/ui/tests/java_offline.py`. Przeszło **161 testów JUnit**, w tym sześć nowych, oraz niezależna próba metryki ostrości. Testy obejmują priorytet stanu, powrót po gotowości, granice animacji i kolejki panoramy, cykl SD oraz geometrię i strefy uchwytów filmu. Weryfikacja renderowania i integracji czeka na telefon. [Log kompilacji i testów](tests/java_offline.log) · [Weryfikacja patchy](tests/patch-check.log)

## PROVEN · referencje lokalne

Pozycje heksadecymalne wskazują początek XBF w `WindowsCamera/resources.pri` według istniejącego indeksu dekodera. Wykorzystano wcześniejszy dekod XBF, indeks węzłów i pomiary pikseli oraz obejrzano wskazane zrzuty. Zakres dowodu to zasoby i widoczne stany. Nie wykonano nowego replayu Unicorn ani porównania bajtowego renderera. Istniejące replaye R01 i sterownika dotyczą toru obrazu.

| Ekran | Potwierdzone w Windows |
| --- | --- |
| Panorama | `wp_ss_20261124_0019.png` pokazuje gotowość, 0059–0062 pokazują pas 504 px, częściowy obraz z lewej, strzałkę, czerwony stop oraz instrukcje obrotu i pochylenia. `PanoramaPreviewControl.xaml` (`0x26810`) deklaruje przejście ramki 500 ms i opóźnione wejście częściowego obrazu. `GuidanceText.xaml` (`0x1D160`) deklaruje 200 ms wejścia i wyjścia. `SavingImageText.xaml` (`0x1B030`) definiuje półprzezroczystą czarną warstwę i tekst 42 epx przy dole. |
| Film | `VideoTrimPage.xaml` (`0xDE8C`, wiersze 64–179) deklaruje centralny Play 108 epx, animacje 200 ms, oś 3 epx, uchwyty 30 epx, wskaźnik 40 epx przesunięty o 30 epx oraz pole dotyku 70 epx. Akcje mają glify Accept i Redo. Zrzut 0067 przedstawia edytor systemowych Zdjęć. |
| FTU | `FTUScreen.xaml` (`0x1D674`, wiersze 3–52) zawiera czarną warstwę z końcową alfą 0,8, centralne obrócone płótno i przycisk na całej powierzchni. Wcześniejsza analiza ARM potwierdza ścieżki Moment Capture, HDR/Rich i Subzero, z flagami DLL od `0x21BE54`, `0x21BE90` i `0x21BEC8`. |
| Błąd i zawieszenie | `ErrorOverlay.xaml` (`0x1ECF8`) daje tło #CC000000, górny margines 80 epx, margines poziomy tekstu 50 epx i przycisk min. 160 × 36 epx. `SuspendedPage.xaml` (`0xF28C`) daje czarne tło i wyśrodkowany komunikat. Warunki wyboru komunikatu zależą od kodu. |
| SD | `SDCardIcon.xaml` (`0x1AB10`) daje U+E7F1, 25 epx, marginesy 12 i 8 epx, opóźnienie 200 ms i cykl 500 ms z odwróceniem. |
| Galeria | Zrzuty 0063–0066 i `blok11.mp4` pokazują trasę do systemowych Zdjęć. `PreviewButton.xaml` (`0x1B454`) opisuje miniaturę Aparatu. |

[Indeks XBF](../../camera-parity-20261113/full-plan/ui-windows-20261122/xaml/index.json) · [Specyfikacja](../../camera-parity-20261113/full-plan/ui-windows-20261122/screens-spec.md) · [Dodatki](../../camera-re-20261129/screens-spec-additions.md) · [Pomiary zrzutów](../../camera-parity-20261113/full-plan/ui-fullres3-20261124/README.md) · [Dowody FTU](../../camera-parity-20261113/full-plan/ui-ftu-20261123/README.md)

## INFERRED · zachowanie portu i ryzyka

- **Panorama.** Dwa niezależne wiersze wskazówek przenikają w 200 ms. Geometria pasa, stop i klatki pochodzą z istniejącego wizjera. Po stop powraca ramka, a nakładka zapisu blokuje dotyk do upływu 500 ms i opróżnienia kolejki. Anulowanie Wstecz pomija wykańczanie. Kolejka jest wspólna dla zdjęć, więc obcy zapis może przedłużyć komunikat. Częściowy obraz korzysta z klatek podglądowych portu. Progi ruchu, obsługa żyroskopu i stan stop na RM-1104 wymagają próby.
- **VideoTrimPage.** Film oraz Play są centrowane w obszarze strony, pasek leży nad filmem. Uchwyt kursora ma trójkąt nad obręczą, a drugi palec nie przejmuje przeciągania. Ścieżka wejścia to istniejące przytrzymanie miniatury lub akcja przeglądarki filmu. Zachowano osobny rząd przycisków, aby akcje i uchwyty nie kolidowały. Na wąskim ekranie zmniejsza się wewnętrzny margines napisów. Kolory motywu i wysokość rzędu akcji korzystają z przybliżeń 9653. Redo kończy edycję, a zaakceptowanie zapisuje kopię z poprzednią klatką kluczową jako początkiem, przy minimalnej selekcji 1 s. W praktyce kopia może trwać dłużej niż zaznaczenie.
- **FTU.** Wariant 9653 zachowuje kontekstowe wyzwalacze, zasoby i flagi. W nowej ścieżce widać jedną nakładkę naraz, a dotyk lub Wstecz działa również podczas wejścia. Zapamiętanie następuje po zakończeniu zamykania. Utrata aktywności usuwa nakładkę i pozwala powtórzyć niewyświetlony do końca wariant. Warunek wyzwolenia slow motion jest decyzją portu. Zidentyfikowane nakładki nie ustalają zawartości osobnego ekranu po czystej instalacji.
- **Błąd, zawieszenie i zajęty aparat.** Błąd jawny ma pierwszeństwo. Przy wolnym otwieraniu lub powrocie z galerii po 1500 ms pojawia się wyśrodkowany komunikat. Nieudane otwarcie z niedostępnością wybranego ID z Camera2 daje komunikat zajętości. Po zgłoszeniu dostępności wykonywana jest jedna ponowna próba dla tej zmiany dostępności. Brak sygnału dostępności daje ogólny błąd z możliwością ponowienia po zatwierdzeniu. Sygnał systemu może oznaczać też odłączenie lub zmianę stanu usługi. Camera1 używa ścieżki ogólnego błędu. Obrót treści ErrorOverlay śledzi orientację raportowaną przez istniejący Preview.
- **SD.** Ikona miga przy nagrywaniu i gdy kolejka zapisuje na rozpoznany nośnik wymienny. SAF jest rozpoznawany po UUID woluminu dostawcy ExternalStorage, a ścieżka bez SAF tylko dla bezpośredniego zapisu do bezwzględnej ścieżki woluminu. Próba krótsza od opóźnienia może przebiec bez widocznej ikony. Własności woluminu opisują cel zapisu, poszczególne bajty i końcowy zapis muxera pozostają poza tym pomiarem.
- **Galeria.** Wizjer oznacza przejście po stuknięciu miniatury i rzeczywistym `onPause` w ciągu 2 s. Po wznowieniu czeka na gotowy podgląd. Szybki powrót pomija czarną planszę. Trasa do obecnego systemowego lub lokalnego odbiorcy galerii i reguły sesji ekranu blokady pochodzą z 9653. Przejście jest śledzone w żyjącej instancji aparatu.

## Telefon · plan A/B

Komendy poniżej są do późniejszej próby na RM-1104 z wgraną wersją 9653 zawierającą patch i autoryzowanym dostępem adb. `setprop` wymaga uprawnienia ROM-u do zapisu właściwości `persist.debug.*`. Najpierw zapisać wcześniejszą wartość. W Aparacie wybrać wygląd Windows i katalog zapisu **DCIM/LumiaCameraTest** przed wykonaniem zdjęć lub filmów. Dla próby z kartą wybrać przez SAF **DCIM/LumiaCameraTest** na karcie. Próbki przycinania nagrać w tym samym katalogu, bo kopia trafia obok źródła.

```sh
pkg=org.lineageos.lumiacamera
component="$pkg/net.sourceforge.opencamera.MainActivity"
adb shell getprop persist.debug.lumia.ui3
adb shell dumpsys package "$pkg" | grep 'versionCode='
adb shell mkdir -p /sdcard/DCIM/LumiaCameraTest

# A: punkt odniesienia
adb shell setprop persist.debug.lumia.ui3 0
adb shell am force-stop "$pkg"
adb shell am start -W -n "$component"
adb exec-out screencap -p > A-wizjer.png

# B: włączony wariant
adb shell setprop persist.debug.lumia.ui3 1
adb shell getprop persist.debug.lumia.ui3
adb shell am force-stop "$pkg"
adb shell am start -W -n "$component"
adb exec-out screencap -p > B-wizjer.png

# W osobnym terminalu podczas prób
adb logcat -v threadtime -s LumiaUi3:I LumiaVideoTrim:W CameraService:W CameraManagerGlobal:W AndroidRuntime:E
# Wstecz z galerii
adb shell input keyevent KEYCODE_BACK
# Zrzut każdej pozycji poniżej, z numerem i nazwą próby
adb exec-out screencap -p > B-01-panorama-gotowosc.png

# Po próbie wrócić do zapisanej wartości, 0 wyłącza wariant
adb shell setprop persist.debug.lumia.ui3 0
adb shell am force-stop "$pkg"
```

| Zrzuty Android do zebrania | Próba i oczekiwane logi | Brakujące zrzuty Windows |
| --- | --- | --- |
| B-01–05 Panorama gotowa, przechwytywanie, pochylenie, stop/wykańczanie i ponowna gotowość | Tylny aparat, pion, jasna scena z pionowymi krawędziami i szczegółami. Obrócić w prawo na tyle, by zebrać kilka klatek. Przyspieszyć i przechylić telefon w obu kierunkach. Nacisnąć stop. Powtórzyć i użyć Wstecz po co najmniej dwóch klatkach. Oczekiwać `panorama capturing` → `panorama finishing` → `panorama ready` oraz osobno `panorama cancelled`. Gdy tryb jest niedostępny, zebrać komunikat i wynik `adb shell dumpsys sensorservice`. | Sekwencja tuż po stopie, w trakcie wykańczania, po gotowości i po anulowaniu. |
| B-06–10 Film, oba uchwyty podczas gestu, znacznik, zapis i błąd otwarcia/zapisu | Nagrać 10–15 s z sekundnikiem albo liczbami w kadrze i klaśnięciem. Otworzyć film, przytrzymać miniaturę po zatrzymaniu lub wejść akcją Przytnij z podglądu. Ustawić ok. 2–7 s, przesunąć kursor, dodać drugi palec, obrócić ekran, sprawdzić Play, zaakceptować i odtworzyć kopię. Powtórzyć z Redo i sprawdzić powrót. Oczekiwać `trim opened`, `trim saving`, `trim saved` albo `trim failed`. Błąd eksportu można sprawdzić na nagraniu SAF bez odpowiadającego wpisu MediaStore, jeżeli takie źródło jest dostępne. | Ekran **VideoTrimPage Aparatu** w spoczynku, podczas odtwarzania i przesuwania uchwytów, przy zapisie i błędzie. |
| B-11–14 FTU Moment, HDR/Rich, slow motion, Subzero | Użyć świeżego profilu testowego z uprawnieniami aparatu. Ustawić nagrywanie przez przytrzymanie i przytrzymać fizyczny spust. W trybie zdjęć przełączyć Rich/HDR; w trybie wideo włączyć slow motion. Dla Subzero potrzebny warunek odczytany przez istniejący monitor baterii. Oczekiwać `ftu show <PAGE>` i `ftu dismissed <PAGE>`, sprawdzić dotyk i Wstecz oraz brak powtórki w tym samym kontekście. | Czysty start, Moment, oba opisy HDR/Rich, Subzero i ewentualny slow motion/Living. Ująć wejście, zamknięcie i orientację. |
| B-15–17 Błąd modalny, zajęta kamera i zawieszenie | W Camera2 pozostawić tylny aparat otwarty w drugim kliencie utrzymującym kamerę w trybie podzielonego ekranu. Uruchomić Aparat podanym `am start`, zebrać `camera page=BUSY`, zamknąć drugi podgląd, sprawdzić `camera retry after busy` i `camera page=VIEWFINDER`. Dla sprawdzenia błędu ogólnego użyć próby otwarcia z wyłączonym dostępem do aparatu w szybkich ustawieniach, zachowując uprawnienie aplikacji. Zarejestrować `camera page=ERROR` / `camera error overlay`, włączyć ponownie dostęp i użyć OK. ROM może zwrócić czarną klatkę lub dialog systemowy, wtedy przypadek błędu wymaga kontrolowanej awarii otwarcia w teście instrumentacyjnym. Dla opóźnionego otwierania lub powrotu >1500 ms oczekiwać `camera page=SUSPENDED`, potem `camera page=VIEWFINDER`. | Zajęcie przez inny proces i jego zwolnienie, ogólny błąd i akcja, wolne otwarcie/zawieszenie i wznowienie. |
| B-18–20 Ikona SD widoczna, wygaszona i zniknięta | Włożyć kartę, wybrać katalog SAF na karcie, nagrać klip ok. 5 s i sprawdzić położenie w obu orientacjach. Zrobić też zdjęcie dające dłuższy zapis, np. panoramę. Powtórzyć na pamięci wewnętrznej. Oczekiwać pary `sd writing` / `sd idle` przy karcie, bez pary przy zapisie wewnętrznym. | Pełny cykl ikony podczas rzeczywistego zapisu na kartę, pion i poziom. |
| B-21–24 Galeria foto/wideo, powrót i nowe zdjęcie | Po zdjęciu stuknąć miniaturę. Wrócić klawiszem Wstecz, nadal w tym samym trybie, sprawdzić ostrość dotykiem i wykonać nowe zdjęcie. Powtórzyć dla filmu, Living/Rich i przy uruchomieniu z blokady na osobnej sesji testowej. Sprawdzić `gallery opened`, `gallery returning`, `gallery preview ready`. | Przejście Wstecz ze Zdjęć do Aparatu w pionie i poziomie, pierwsza gotowa klatka oraz zachowanie po dłuższym powrocie. |

W obu wariantach porównać położenie wizjera, migawki i miniatury przed użyciem nowych ścieżek. Podczas odbioru zbierać lokalnie tylko zrzuty i próbki scen testowych.
