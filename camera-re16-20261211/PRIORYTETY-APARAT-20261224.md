# Aparat 19.1: od czego zacząć (24.12.2026)

Dla agenta, który pracuje tylko na repo z GitHuba, bez telefonu i komputera właściciela.
Cel bez zmian: aparat 1:1 z Windows 10 Mobile. Pełna lista różnic: [LUKI.md](rear-fix/neon-p3/LUKI.md).
Ścieżki `codex-stages/...` liczone od `work/camera-re16-20261211/rear-fix/` w `talkman-private`; w publicznych notatkach są nie wszystkie raporty.

## Stan wyjściowy
Kod: `android_device_msft_talkman`, gałąź `lineage-19.1`; aplikacja: `talkman_camera_app`, gałąź `talkman`.
Na telefonie działają zdjęcia i filmy z obu aparatów. Film 1080p: tył 29,5-29,7 kl./s, przód 30,0 kl./s.

## Kolejność

### 1. Ekspozycja Windows przy lampie AUTO i WŁĄCZONEJ (tył)
Największa znana różnica w zwykłych zdjęciach. Przy lampie wyłączonej tył liczy ekspozycję kodem Windows.
Przy AUTO i WŁĄCZONEJ steruje Qualcomm (`flashnative=1`, w logu `ORIGINAL_AEC_ROUTE route=native reason=6`),
także wtedy, gdy lampa w końcu nie błyśnie. Nie działa wtedy również ochrona przed migotaniem z tyłu.
- Miejsce: `camera/windows_aec/aec_live.c` (`native_metering`). Plan: `codex-stages/B1-aparat-windows/raporty/stany.md`, „Wspólny stan lampy”.
- Bez telefonu: ślad trybów 1 -> 3 -> 2 oryginalnego kodu w Unicornie, potem tryb „cienia”: Windows tylko liczy i loguje, steruje nadal Qualcomm.
- Uwaga: samo wyłączenie `flashnative` już zawiodło, decyzja o błysku przeskakiwała 0/1.
- Gotowe, gdy: cień zgadza się z emulatorem, a prop jest domyślnie wyłączony. Prądów lampy nie zmieniać.

### 2. Stabilizacja filmu
Kod Windows jest w porcie, ale nigdy nie wystartował. Przełącznik `re16.eiscap=1` gotowy, nieuruchamiany.
- Bez telefonu: sprawdzić w emulatorze znaki osi żyroskopu, przesunięcie czasu, margines kadru 0,1 i brzegi obrazu.
- Potem próba z telefonem w ruchu. Do tego czasu zostaje wyłączona.

### 3. Zgubiona klatka przy starcie nagrywania: znaleźć przyczynę
Zabezpieczenie `re16.rescue` ratuje nagranie, ale kosztuje ok. 1,5-2 s i nie usuwa przyczyny.
- Trop: demon oddaje kolejne bufory podglądu, a ostatni zostaje do wyłączenia strumienia. Zależy od tempa oddawania buforów: z filtrami 2 na 25, bez filtrów 0 na 30.
- Opis i próby: `codex-stages/X4-wideo-plynnosc/RAPORT.md`.

### 4. Bloki obrazu nieporównane z Windows
Praca w całości w emulatorze: mapa winietowania (LSC), okna statystyk BF i BHIST, SkinTone, LA `0x8090000f`, LTM `0x5259e4`.
Dalej filtry szumu CPP: błąd ok. 12 %, bo sprzęt interpoluje liniowo (`re16.cppknots`).

### 5. Pytania o działanie Windows
Czy drugi przebieg ekspozycji (A7) zmienia zapisane zdjęcie. Gdzie w torze jest odszumianie BM3D (A9). Najpierw dowód, potem kod.

## Czeka na telefon, nie na kod
Napisane, wgrane i wyłączone: `cafwait` (ostrość przed zdjęciem), `touchae` (dotyk ustawia jasność, wymaga `face3a=0`),
`richon`, `cover`, `asfds`, `cppknots`. Nie pisać ich drugi raz. Tak samo błysk lampy (latarka działa, błysk nie daje światła)
i pomiar czasu zdjęcia: bez telefonu nie da się ich domknąć.
`arcface` i `fnfstats` wymagają przebudowy rendererów na komputerze właściciela.

## Zasady
- Jeden temat = jedna gałąź `agent/<temat>` i PR do `lineage-19.1` (aplikacja: `talkman`). Nie wypychać wprost na główne gałęzie.
- Nowe zachowanie za propem, domyślnie wyłączone. Co nie odtwarza kodu Windows: „NIE 1:1 z Windows” i wpis do LUKI.md.
- W publicznych repo żadnych plików, tabel ani dekompilacji Microsoftu i żadnych danych osobowych, także w adresie autora commita (używać adresu noreply).
- W opisie PR: co sprawdzono, wynik testów i co wymaga telefonu. Bez „działa”, jeśli nie było na telefonie.
- Gałąź 24 i jądro prowadzi osobna praca, nie ruszać.
