# Lumia 950 — diagnostyka braku odpowiedzi na EFS2 PUT

Stan odniesienia z 6.12.2026 to ROM v23 na telefonie i drzewo v22. Zakres obejmuje wyłącznie analizę i sondę odczytową.

## Wstępny wynik

**POTWIERDZONE według prób na telefonie:** OPEN w trybie odczytu, READ, STAT i CLOSE działają przez DCI i lokalną odpowiedź `/dev/diag`. Dla EFS2 PUT (0x26) wystąpił brak odpowiedzi, a `IMS_enable` pozostało 00.

**HIPOTEZY:** selektywne filtrowanie polecenia, ograniczenie autoryzacji lub semantyka PUT dla pliku typu item. Sam timeout nie rozstrzyga, który mechanizm zadziałał.

## Do weryfikacji offline

Ramki i routing w obu próbach, tablica poleceń EFS2 w firmware, stan zabezpieczeń dostępny przez bezpieczne zapytania, testy sondy i plan poleceń dla Claude’a.
