# Aparaty Lumii 950 — oryginalna automatyka balansu bieli

Oryginalny algorytm automatycznego balansu bieli Windowsa działa globalnie dla
przedniego i tylnego aparatu w Androidzie. Korzysta z oryginalnego strojenia
oraz kalibracji obu fizycznych modułów tego telefonu. Jego wyniki sterują
wzmocnieniami kolorów i temperaturą barwową przed przetwarzaniem obrazu;
korzystają z nich również inne aplikacje przez Camera1 i Camera2.

Przeniesiono normalizację rzeczywistych regionalnych pomiarów Bayera,
histogramy oraz pełne obliczenia oryginalnego algorytmu AUTO. W 80 porównaniach
z niezależnym wykonaniem kodu Windowsa wszystkie 10560 bajtów odpowiedzi były
identyczne. Próby używają zapisanych pomiarów obu sensorów oraz jawnie zadanych
parametrów testowych ekspozycji. To potwierdza obliczenia, bez deklarowania
identycznej jakości całego zdjęcia.

Blokada balansu bieli zatrzymuje ostatnie rzeczywiście użyte nastawy.
Ustawienia ręczne/dzienne i obsługa błysku zachowują dotychczasowy sterownik.
Obliczenia działają asynchronicznie, żeby dostarczanie histogramów do
oryginalnego autofocusa nie czekało na ich zakończenie. Usługi uruchamiają się
samodzielnie po restarcie, co sprawdzono rzeczywistym ponownym uruchomieniem.
Dotychczasowe kalibracje kolorów i cieniowania, autofocus tylny, jego sensor,
partycja rozruchowa oraz dane użytkownika zostały zachowane. W przednim
sterowniku dodano wyłącznie odczyt przygotowanych nastaw; w 55 próbach
obliczenia ekspozycji i wszystkie osiem zapisów rejestrów pozostały identyczne.

Pozostają rzeczywiste ograniczenia: pełna automatyka ekspozycji Windowsa,
obsługa balansu bieli błysku i ręcznych presetów po stronie Windowsa,
ciągła automatyka ostrości i kompletne przetwarzanie obrazu nie są jeszcze
odtworzone. Nie ma też potwierdzonego powiązania ekspozycji z dokładnie tą
samą naświetloną klatką. Android nadal błędnie raportuje w Camera2 flagę
blokady balansu bieli jako wyłączoną; zastane wcześniej zachowanie potwierdzono
oddzielnie od rzeczywistego, sprawdzonego zatrzymania wzmocnień.
Pełne 1:1 całego aparatu nie jest osiągnięte. Porównanie kontrolowanych zdjęć
pozostaje odłożone zgodnie z decyzją właściciela.

Podczas wcześniejszej diagnostyki, jeszcze przed włączeniem nowej automatyki,
usługa aparatu przerwała pracę po braku klatek sensora. Telefon wtedy nie
uruchomił się ponownie; zachowano logi. Przyczyna nie jest udowodniona.
Późniejsze próby obejmują kontrolowane restarty usługi i jeden jawny restart
Androida; ich wyniki i obserwacja stabilności są w evidence/ oraz phone-state.json.

Sprawdzone źródła, obrazy ROM-u, dowody testów i komplet cofnięcia poprawki są
w tym archiwum. Całych partycji nie wgrywano. Oryginalne NVM nie były zmieniane.
