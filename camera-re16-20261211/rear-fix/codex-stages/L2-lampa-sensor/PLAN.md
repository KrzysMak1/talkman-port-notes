# L2 • Codex (L2) • 21.12.2026
- [x] Grafy, dokumentacja L1/E6/E7 i odtworzenie ARM sensora, CCI oraz Hill.
- [x] Porównanie ze schematem, DTS i źródłami. Testy przed zmianą, blokady i kopie.
- [x] Ścieżka stołowa i HAL za domyślnie wyłączonym propem. Zabezpieczenia i obsługa błędów.
- [x] Osobny boot na bazie L1, Ninja vendor z grafu, testy i regresje pod flock.
- [x] Procedura właściciela, LUKI, kolejka, sumy i zwolnienie blokad.

### 18:42 • Po Ghidrze
- [x] Rozdzielić warunkowe tory. Przy max strobe >0 Windows wybiera SMIA, alternatywa CCI GPIO nie obsługuje części still.
- [x] Uruchomić obie funkcje na ARM. Przenieść pojedynczy strobe SMIA dla jawnego czasu, bez sterowania nieustaloną linią GPIO.
- [x] Tylko aktywny tył, ograniczony czas oczekiwania na SOF, OFF niezależnie od wyniku, brak powtórki i późnego fallbacku.
- [x] Test bramek przed zmianą wykazał brak wyzwalacza (logs/before.log). tests/l2.c porówna rejestry i awarie na rzeczywistym kodzie.

22.12 • Kontynuacja od testów. W HAL sterować przez atrybut LED z grupą camera. Dla flashsof=1 żądać REQ i kolejnego PIX SOF w ograniczonym czasie. Odróżnić brak synchronizacji od emisji. Sprawdzić również zamknięcie sesji, zmianę parametrów i odmowę ponownego wyzwolenia.

22.12 • Sonnet (L2). Przegląd diffu: okno uzbrojenia po strobie (było 10 ms), dedup SOF dual-VFE, ograniczone czekanie na mutex sensora, praca ratunkowa OFF dla preflashu. Testy, przebudowa i paczka gotowe.

22.12 • Recenzja L2 (Sonnet).
- [x] Testy wykonawcze przed poprawką (9 z 14 padało), zapasowy OFF, limit 600 mA, odmowa przy budżecie 0, mutacje.
- [x] Procedura, transfer.py w recovery, README. Build pod flock, nowa paczka boot, patch, sumy, blokady zwolnione.
