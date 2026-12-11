# Aparat Lumii 950 — stan 7 listopada 2026

Na telefonie działa nowa, globalna ścieżka oryginalnego autofocusa Windowsa.
Otrzymuje rzeczywisty histogram matrycy z dokładnie tej samej klatki co pomiar
ostrości. Oryginalny kod oblicza z niego analizę jasności, uwzględniając ostatni
zmierzony balans bieli tej sesji. Dotyczy obsługiwanej automatyki pojedynczej
tylnego aparatu, także po wskazaniu obszaru przez aplikację.

Przeniesione obliczenia porównano z niezależnym wykonaniem oryginalnego
sterownika: 61 pełnych odpowiedzi autofocusa, 6344 bajty, zgodność bajt w bajt.
To potwierdzenie tej ścieżki obliczeń; jej próbny kontrast i ruch soczewki były
symulowane poza sterownikiem telefonu. Osobno wykonano siedem rzeczywistych
prób obu aparatów przez Camera1 i Camera2. Po końcowej poprawce przeszły bez
restartu oraz bez awarii usługi aparatu. Potwierdzono także powrót z ręcznej
ostrości do automatu i dostępność kalibracji w publicznych wynikach Camera2.

Usunięto przedwczesne przerywanie pełnego przeszukiwania po sześciu sekundach.
Pozostało zabezpieczenie przed brakiem nowych poprawnych danych oraz osobna
granica całego przeszukiwania. Sterownik przekazuje prawdziwy wynik ostrości,
również niepowodzenie; nie zastępuje go wymuszonym sukcesem.

Wcześniejsza próba wywołała jeden potwierdzony samoczynny restart telefonu.
Nie zachował się zapis wskazujący przyczynę. W końcowej wersji rozdzielono
blokady pomiarów i sterowania ostrością oraz sprawdzono tę zmianę osobnym
testem współbieżności. Brak kolejnej awarii podczas prób nie dowodzi jeszcze
usunięcia wszystkich przyczyn wcześniejszych samoczynnych restartów ROM-u.

Zachowano kalibrację obu egzemplarzy modułów, dotychczasowe przeniesione
kolory i korekcję winietowania, system oraz rozruch. Nowy obraz vendor został
zbudowany i sprawdzony, bez flashowania. Kopia zawiera działające biblioteki,
źródła, wyniki prób, oba obrazy ROM-u i możliwość przywrócenia poprzedniej pary
autofocusa bez kasowania danych.

Pełne zachowanie i jakość obrazu 1:1 względem Windowsa pozostają niepotwierdzone.
Nadal nie przeniesiono całej automatyki ekspozycji i balansu bieli, przestrzennego
pomiaru obrazu, wszystkich trybów ostrości i całego przetwarzania obrazu.
Zdjęcia porównawcze pozostają odłożone zgodnie z prośbą użytkownika.
