# Stan aparatu Lumii 950 — 7 listopada 2026

Wdrożono globalną poprawkę autofocusa oraz dodatkowe rzeczywiste wejścia
ekspozycji do oryginalnego algorytmu Windowsa. Dotyczy sterownika, więc korzystają
z niej zgodne aplikacje Camera1 i Camera2, a nie tylko aplikacja Aparat Lumia.

Usunięto powtarzanie poprzedniego wyniku ostrości. Wcześniej druga próba Camera1
mogła otrzymać odpowiedź, zanim rozpoczęło się nowe wyszukiwanie. Teraz każde
zakończenie musi następować po własnym uruchomieniu i końcowej decyzji oryginalnego
algorytmu. Utrzymano rzeczywistą informację o powodzeniu lub niepowodzeniu.

Odtworzono dokładne typy 20-bajtowego wejścia ekspozycji z Windowsa. Autofocus
otrzymuje świeży czas ekspozycji, stan ustalenia ekspozycji i dostępne wzmocnienie
analogowe. Składowe wzmocnienia pochodzą z niezmienionego kalkulatora sensora,
powiązane z parą rejestrów, liczbą linii i żądaniem wzmocnienia. Nie zastępujemy
wzmocnienia analogowego całkowitym. Nie utożsamiamy przygotowania polecenia dla
sensora z potwierdzeniem jego wykonania ani z konkretną naświetloną klatką.

Weryfikacja obejmuje:

- 370 bloków wejściowych zgodnych bajt w bajt z oryginalnymi instrukcjami Windowsa;
- 61 pełnych odpowiedzi oryginalnego AF i 60 analiz histogramu, zgodnych z niezależnym wykonaniem sterownika;
- 256 obliczeń sensora i 28 672 bajty jego dotychczasowych poleceń bez zmian;
- odrzucanie niezgodnych i przeterminowanych danych oraz odzyskiwanie po błędnym potwierdzeniu ruchu;
- rzeczywiste próby obu aparatów przez Camera1 i Camera2, powtórne ostrzenie, lewy/prawy obszar i przejście z ręcznej ostrości;
- sprawdzenie obrazów ROM-u, zachowania kalibracji właściciela i niezmienionej partycji rozruchowej.

Przedni aparat pozostaje zgodnie ze sprzętem stałoogniskowy. Jego dotychczasowa
kalibracja kolorów i korekcja cieniowania nie były zmieniane. Wynik "ostrość
uzyskana" w dowolnym kadrze nie dowodzi jakości optycznej; zdjęcia porównawcze
pozostają do wykonania zgodnie z wcześniejszą decyzją użytkownika.

Pełne 1:1 z Windowsem nie jest osiągnięte. Brakuje m.in. oryginalnej kompletnej
automatyki ekspozycji i balansu bieli, wynikającego z niej pomiaru luksów,
pełnej obsługi ciągłej ostrości oraz pozostałego przetwarzania obrazu Windowsa.
Nieznane wejścia zachowują jawne wartości domyślne zamiast wymyślonych pomiarów.

Nie zmieniano danych użytkownika, kalibracji NVM, kernela ani partycji rozruchowej.
Nie wgrywano obrazów całego ROM-u i nie zapisywano nowych zdjęć testowych.
Dokładne wyniki prób, sumy kontrolne i ograniczenia są w zapisanym stanie prac.
