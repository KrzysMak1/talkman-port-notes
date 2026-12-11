# Lumia 950 — zgodność współrzędnych i trwały rozruch, 6 listopada 2026

Na telefonie działają poprawki systemowe dostępne dla wszystkich aplikacji:

- Naprawiony rzeczywisty odczyt parametrów aparatu. Wcześniej polecenie
  odczytywało identyfikator sesji kernela zamiast parametrów matrycy.
  Obecnie sterownik zwraca 4992×3744 z tyłu i 2592×1944 z przodu.
- Camera2 uwzględnia rzeczywiste przycięcie matrycy. W podglądzie 4:3 jest
  to obszar 176/0/4992/3744 pełnej matrycy, bez rozciągania współrzędnych.
  Cztery pola Camera2 trafiają dokładnie do odpowiadających obszarów sterownika.
  Dla lewego i prawego pola oryginalne okna pomiarowe Windowsa są takie same
  jak przy niezależnym żądaniu przez Camera1.
- Oryginalny autofocus Windowsa i obie usługi kalibracji uruchamiają się
  samodzielnie po restarcie. Potwierdzono to kontrolowanym zwykłym restartem;
  obrazu rozruchowego ani kernela nie zmieniano.

Sprawdzono rzeczywiste działanie obu aparatów, 12 prób po restarcie,
17 natywnych przypadków geometrii oraz oryginalny mechanizm odczytu parametrów.
Podgląd 1280×720 działa; przy tym kadrowaniu autofocus pozostaje natywny,
zgodnie z ograniczeniem zweryfikowanej ścieżki Windowsa.
Testy programowe są opisane osobno i nie udają pomiarów matrycy.
Nie zapisano nowych zdjęć.

To nadal nie jest pełna zgodność 1:1 obrazu i zachowania z Windowsem.
Nie przeniesiono jeszcze pełnej bieżącej automatyki ekspozycji i balansu bieli,
ciągłego autofocusu ani wszystkich elementów przetwarzania obrazu. Oryginalny
pojedynczy autofocus nadal korzysta z domyślnych pomocniczych wejść AE/histogramu/
ruchu oraz natywnego filtra BF. Nie wykonano kontrolowanego porównania optycznego.

Nowy vendor.img zbudowano i sprawdzono: 20 kluczowych plików, system plików,
zgodność z wdrożonymi bibliotekami i brak diagnostycznego programu w obrazie.
Obrazów ROM-u nie flashowano. Kopia zawiera też dokładny odczyt istniejącego
rozruchu telefonu, kalibrację tego egzemplarza i poprzednie trzy biblioteki.

