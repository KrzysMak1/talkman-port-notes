# F7, wykonanie według BRIEF.md
1. E1. Zmierzyć rzeczywistą LUT 0x1013c0cc oraz wybór progu. Porównać pary chromy z 0x1013bd28. Przenieść efekt do NV12 HAL3 po Clarity i wykluczyć drugie nasycenie.
2. E2. Prześledzić slot 0x2e8 i producenta. W odpowiedzi workera przenieść wynik MICOPT przypisany do żądania, po stronie demona połączyć go z wyborem AEC na SOF i wymagać zgodności klatki w konsumencie. Sprawdzić sceny oraz odrzucanie niepoprawnych identyfikatorów i braku danych.
3. D3. Prześledzić dostawcę +0x330, jednostki i ograniczenia interfejsu. Porównać z ARM i zbadać wpływ na AWB. Zachować F6.
4. Po każdym punkcie uzupełnić RAPORT.md. Połączyć testy w run-checks.sh, zbudować przez flock, sprawdzić regresje i łatki na kopiach, uzupełnić LUKI i kolejkę, zwolnić rezerwacje.
