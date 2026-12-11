# Aparat Lumii 950 — oryginalne wyliczanie jasności sceny

Przeniesiono i uruchomiono w sterowniku Androida obliczenie jasności sceny
pochodzące z automatyki balansu bieli Windowsa. Autofocus tylnego aparatu
otrzymuje teraz ten wynik, gdy dostępne są zgodne, świeże pomiary, zamiast
zawsze używać stałej wartości domyślnej 300. W rzeczywistej próbie pojawiały
się m.in. wyniki 15, obliczone przez oryginalne instrukcje Windowsa. To wynik
algorytmu; nie wykonywano pomiaru jasności pomieszczenia niezależnym miernikiem.

Zachowano oryginalne zaokrąglanie średnich kanałów histogramu oraz przysłonę
z danych kalibracyjnych Windowsa: f/1,9 z tyłu i f/2,4 z przodu. Histogram jest
z tej samej klatki co pomiar ostrości. Parametry ekspozycji pochodzą z ostatniego
zgodnego żądania automatyki i przygotowanego polecenia sensora; nie potwierdzono
jeszcze, że dotyczą dokładnie tej samej naświetlonej klatki. Przy braku zgodnych
danych zachowana jest jawna wartość domyślna. Początek wyszukiwania, zanim
otrzyma pierwszy zgodny histogram, również korzysta z tej wartości.

Weryfikacja:

- 152 przypadki obu modułów: wynik obliczeń i histogramy zgodne bajt w bajt z niezależnym wykonaniem kodu Windowsa;
- 61 pełnych odpowiedzi autofocusa, 60 analiz histogramu i jasności, 6832 zgodne bajty odpowiedzi;
- odrzucenie 13 niepoprawnych żądań oraz zachowanie odzyskiwania po błędnym potwierdzeniu ruchu i braku pomiarów;
- rzeczywiste próby obu aparatów przez Camera1 i Camera2, powtórne ostrzenie, obszary lewy/prawy i przejście z ręcznej ostrości;
- zachowanie kalibracji obu modułów, weryfikacja obrazów ROM-u i niezmienionej partycji rozruchowej.

Poprawka działa w sterowniku, więc nie wymaga specjalnej wersji aplikacji
Aparat Lumia. Przedni aparat jest sprzętowo stałoogniskowy; jego istniejąca
kalibracja kolorów i cieniowania pozostała bez zmian. Obliczenia jasności
przedniego modułu sprawdzono w izolowanych testach, bez podmieniania jego
działającej automatyki Androida.

Pełne 1:1 nie jest osiągnięte. Nadal nie przeniesiono kompletnych algorytmów
sterowania ekspozycją, wyboru balansu bieli, ciągłego autofocusa oraz całego
przetwarzania obrazu Windowsa. Ta poprawka przenosi konkretne oryginalne
obliczenie jasności; nie zastępuje całej automatyki. Kontrolowane porównanie
zdjęć pozostaje odłożone zgodnie z wcześniejszą decyzją użytkownika.

Nie zmieniano danych użytkownika, kalibracji NVM, sensora ani kernela.
Zaktualizowano wyłącznie dopasowaną parę obsługi autofocusa. Obrazy ROM-u
zostały zbudowane i sprawdzone, bez wgrywania całych partycji.
