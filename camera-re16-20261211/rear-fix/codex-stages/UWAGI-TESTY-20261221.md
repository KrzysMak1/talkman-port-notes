# Obserwacje z testów na telefonie 21.12.2026 (system po W8) — do kolejnego etapu Codexa

1. **Spust w trakcie skanu CAF** (logi `phone/w21-scena0.*`, `phone/w21-clar1-0.*`):
   - w21-scena0 (17:59:26): zdjęcie zrobione, gdy ORIGINAL_AF_STATE przechodził 2→3→4 → całe zdjęcie rozmyte (sharp 0,89 vs 3,0 kolejnych).
   - w21-clar1-0 (18:03:51): po naciśnięciu `TALKMAN_FLASH_SUBMIT afTrigger=2` (cancel), AF dochodzi do state=4 o 18:03:55, ale aplikacja nie robi zdjęcia (brak żądania still, brak ARC) — zawieszenie do zamknięcia aplikacji.
   - Dotyczy pierwszego zdjęcia po otwarciu aparatu (skrypt restartuje usługi przed każdym zdjęciem). Sprawdzić interakcję z W12 `fastshot` i porównać z Windows (czy Windows czeka na koniec skanu CAF).
2. **clarity**: działa tylko na podglądzie 1440×1080 (ok. 26–28 ms/klatkę, 24 kl./s bez spadku); na zdjęcie ARC nie wpływa (sharp 2,97 vs 2,96). Właściciel: podgląd z clarity=1 lepszy → **włączony na stałe**. Pomiar temperatury 60 s nie wykonany (przerwany).
