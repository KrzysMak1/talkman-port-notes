# W13 • Sonnet (W13) • plan i stan

Start i koniec 2026-12-22. Offline. Baza: aplikacja W12 (9668), HAL po L2, demon i worker W12.

| nr | zadanie | stan |
|----|---------|------|
| 1 | spust w trakcie CAF: test odtwarzający, poprawka | zrobione (cafwait, dom. 0); brak JPEG z w21-clar1-0 nadal nieustalony |
| 2 | 6 uwag recenzji W12 | zrobione (5 i 6 jako kopie w deploy-poprawione/) |
| 3 | diagpack | zrobione w zakresie z RAPORT §3; część danych niezbierana |
| 4 | phone/w13-sesja.sh | zrobione, sprawdzone na atrapie |
| 5 | tests/analiza/ | częściowo: pomiary bez replayu Unicorn |
| 6 | deploy/ | zrobione, sprawdzone na atrapie |

Odtworzenie: `bash build.sh` (moduły), `bash build-worker.sh` (worker), `bash build-apk.sh` (APK), `bash run-checks.sh` (testy). Kopie sprzed zmian w `orig/`, różnice w `logs/w13-native.patch` i `logs/w13-app.patch`.
