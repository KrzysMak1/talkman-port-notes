# Oryginalny regulator ekspozycji — Lumia 950, 8 listopada 2026

Oryginalny kod Windowsa steruje teraz czasem ekspozycji i całkowitym wzmocnieniem tylnego i przedniego aparatu w zwykłym trybie AUTO. Działa globalnie przez Camera1 i Camera2. Korzysta z oryginalnych plików DCC i kalibracji tego egzemplarza; nie jest to tabela imitująca regulator.

Potwierdzone wyniki:

- 64 końcowe rzeczywiste odpowiedzi zgadzają się bajt w bajt z niezależnym wykonaniem oryginalnego kodu Windowsa: pełne 116 bajtów ekspozycji, 112 bajtów WB i wyniki podziału wzmocnienia.
- 57 rzeczywistych programów rejestrów odpowiada przekazanym decyzjom regulatora: 30 tylnych i 27 przednich. Publiczne odczyty czasu i ISO również je odzwierciedlają. To kontrola programu rejestrów i odczytów systemowych; nie pomiar potwierdzenia I2C ani dokładnego numeru klatki fizycznej.
- Przeszły próby AUTO/ręczne/AUTO, komunikatów EV ±1 i blokowania/odblokowania ekspozycji, JPEG 4992×3744 i 2592×1944 w pamięci, autofocusu przez Camera1/Camera2 oraz ręcznej ekspozycji 0,8 s i jej oryginalnego WB.
- Po kontrolowanym zatrzymaniu procesu obliczeń na 1,5 s działał automatyczny powrót do natywnego regulatora, następnie wznowienie oryginalnego, bez restartu telefonu ani procesów aparatu.
- Pełne publiczne mapy LSC obu matryc — po 884 liczby float — są identyczne z wynikiem kodu Windowsa. Sprawdzono też źródło oryginalnego WB i pierwszy wiersz publicznej macierzy koloru.
- Oddzielne testy odrzucają 22 błędne żądania i 22 błędne odpowiedzi na sensor. Po 50 odtworzeniach stanów nie przybywa aktywnych alokacji oryginalnego kontrolera. AEC i dotychczasowy AWB działają równolegle.

Włączone ustawienie: `persist.camera.talkman.windowsae=2`. Jest zapisane na telefonie oraz w źródłach i sprawdzonym obrazie vendor. Diagnostyka jest wyłączona. Kopia poprzednich pięciu plików i skrypt ich kontrolowanego przywrócenia znajdują się w `rollback/`; zwykłe uruchomienie skryptu tylko sprawdza kopie.

Zakres: zwykła automatyczna ekspozycja. Błysk i sterowanie ręczne zachowują dotychczasowy tor Androida. Oryginalne ISO80/110 wewnątrz algorytmu jest tłumaczone na istniejącą skalę API Androida z bazą50, bez zmiany fizycznego żądanego wzmocnienia. Nie potwierdzono pełnego odwzorowania specjalnych trybów, meteringu twarzy/obszarów ani optycznej identyczności całego aparatu z Windowsem. Próby EV potwierdzają przekazanie sterowania i działanie aparatu; nie są pomiarem fotometrycznym dokładnej różnicy jednego stopnia.

Nie flashowano obrazów, nie restartowano całego telefonu, nie zmieniano NVM ani zdjęć użytkownika. Usługi aparatu były celowo ponownie uruchamiane przy instalacji bibliotek; sprawdzono niezmienność uruchomienia telefonu. Obrazy vendor i kopie źródeł służą do kontynuacji oraz odtworzenia tej wersji.
