# Kontrola Lumia 950 po flashowaniu

Skrypt wymaga Linuksa, Pythona 3.8 lub nowszego i ADB. Podaj numer wybranego telefonu.

```sh
python3 talkman_regress.py --serial NUMER_ADB --out ./wynik --wait-boot 180 --soak 30
python3 talkman_regress.py --serial NUMER_ADB --out ./nowy --baseline ./wynik/result.json
```

Skrypt zapisuje `result.json`, polską tabelę w `result.md` oraz wybrane
pola diagnostyczne w `raw/`. Przy porównaniu z bazą oznacza zmiany
`PASS → WARN`, `PASS → FAIL` i `WARN → FAIL` jako regresje.
`SKIP` oznacza pominięcie kontroli lub brak porównywalnego pomiaru.
Kod 0 oznacza brak `FAIL`, 1 oznacza co najmniej jeden `FAIL`, a 2 oznacza
problem z dostępem przez ADB, argumentami lub plikami raportu.

Początek rozruchu jest szacowany według zegara telefonu i `/proc/uptime`.
Skok zegara telefonu po starcie może wpłynąć na kwalifikację wpisów
logcat i plików tombstones z tego okresu. Bez uid 0 skrypt pomija
tombstones, harmonogram SurfaceFlingera oraz źródło AVC `dmesg`. Kontrola
tombstones liczy pliki tekstowe. Towarzyszące im pliki `.pb` opisują
te same awarie.

Próba kompozycji oblicza różnicę między dwoma odczytami TimeStats
oddzielonymi 10 s. Dostępność liczników zależy od SurfaceFlingera.
Brak dostępnych liczników daje `SKIP`, a brak klatek w próbie daje `WARN`.

Testy offline uruchom poleceniem `python3 -B -m unittest discover -s tests`.
