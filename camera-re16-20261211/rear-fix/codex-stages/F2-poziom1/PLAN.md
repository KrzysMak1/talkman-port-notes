# F2 — plan offline
1. Porównać opisy A3, I1, D1 i D3 z PLAN-GPU-ARC i raportami F1/F1b. Sprawdzić oba dokumenty.
2. Prześledzić wywołanie 0x4977b8 od producenta do NIPS. Sprawdzić sterowanie workera AEC na statystykach obu scen, uwzględnić stary aecawb.
3. Sprawdzić wybór ścieżki E2 i wykluczenie heurystyk na obu sensorach, uruchomić test-winstartdrop i regresje.
4. Od init do masek CPU prześledzić wszystkie procesy aparatu. Sprawdzić domyślne wyłączenie, start i powrót po sesji. Zbudować zmienione moduły, sprawdzić sumy, zapisać rc i testy odłożone.
