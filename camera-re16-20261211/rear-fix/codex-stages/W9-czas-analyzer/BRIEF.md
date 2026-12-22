# W9: czas zdjęcia i dalsze luki domykalne offline (bez telefonu)

Decyzja właściciela z 20.12.2026: Codex po bieżących zadaniach skupia się na eliminowaniu luk zgodności z Windows. W9 kontynuuje W8.

- Wykonawca: Codex, podpis „Codex (W9)”.
- Katalog roboczy: `$WORK`.

## Przeczytaj najpierw
- `W8-zgodnosc-windows/RAPORT.md`, zwłaszcza §4 „Czas zdjęcia” i „Propozycja do pomiaru”.
- `W8-zgodnosc-windows/PLAN.md`.
- `neon-p3/LUKI.md`, sekcja W8.
- Emulator: `w10m-emulator-20261214/README.md`. Ścieżka A (Unicorn, oryginalny ARM) służy do aparatu. Ścieżka B (SDK QEMU) zawiera tylko system.

## Zadanie
1. **Rozgrzanie Analyzera jak Windows.** Wzór to LumiaDeviceMFT: 0x10008aa4 utrzymuje jedną sesję od otwarcia, a 0x10008f48 przygotowuje ją po starcie podglądu.
   - W porcie, czyli w workerze N5/W2 i ewentualnie w talkman-icarosd, utrzymaj sesję i zawczasu zlinkuj programy GLES, których naprawdę używa pierwszy Feed (22 programy). Zrób to po starcie podglądu, przed pierwszym zdjęciem.
   - Całość za nowym propem `re16.arcprewarm`, domyślnie 0.
   - Testy:
     - liczba linkowań przy pierwszym Feed spada do 0,
     - obraz jest bitowo identyczny z wariantem 0 na tym samym wejściu A (llvmpipe/Mesa jak w W8 tests/hal.sh),
     - przerwanie lub zamknięcie aparatu w trakcie rozgrzewania niczego nie psuje,
     - pamięć (RSS) jest zmierzona i opisana.
2. **Koszt samego Feed (~4,3 s).** Na podstawie śladu 1314 wywołań rysowania z W8 ustal, które etapy w porcie odbiegają od Windows (rozmiary, pasy, readback, synchronizacja, harmonogram wątków 12 zadań Icaros) i ile kosztują.
   - Zmiany wykonaj tylko tam, gdzie są 1:1 z Windows albo dają bitowo ten sam obraz.
   - Wszystko za propem `re16.arcfeedopt`, domyślnie 0.
   - Bez podnoszenia zegarów i limitów termicznych.
3. **Pozostałe luki z W8.** Przejrzyj pozycje oznaczone „wymaga telefonu”. Jeśli któraś da się jednak domknąć offline (dekompilacja i Unicorn dają pełną logikę), domknij ją tak samo jak w W8. Pozostałe opisz w `PROCEDURA-TESTU.md` jako dokładną listę pomiarów do zrobienia na telefonie: co włączyć, co zebrać i jakiego wyniku oczekiwać.
4. **Paczka `deploy/`.** Wzór W8. Wgrywana po W8. Pliki, które W8 też zmienia, buduj na bazie W8. W `PROCEDURA-TESTU.md` umieść próbę A/B czasu: pierwsze i kolejne zdjęcie, liczba linkowań, temperatura i RSS.

## Ograniczenia
- Graf przed grep. Komendy `graphify` uruchamiaj z `$PROJECT`, kolejno: domyślny, `-src`, `-full`.
- Build tylko pod `flock $WORK/.android-build.lock`. Soong w piaskownicy pada, więc używaj Ninja z grafu.
- Bez adb, telefonu, fastboot i commitów. Bez zmian w `kernel/**`, chyba że jest to absolutnie konieczne i opisane osobno.
- APK podpisuj tylko przez `sign-apk.py` lub `sign-apk-re16.py`. Hasło czytaj z pliku i nigdy go nie wypisuj.
- Kopie zmienianych plików współdzielonych odkładaj do `orig/`. Sprawdź `rear-fix/LOCKS.md`.
- Heurystyki oznaczaj „NIE 1:1 z Windows” i dopisuj je do LUKI.md.
- Materiały Microsoftu i pliki dekompilacji zostają lokalnie.
- Raport po polsku w `RAPORT.md`. Zapisuj postęp na bieżąco.
- Na końcu dopisz w RAPORT „STAN ETAPU W9: zakończony offline” i wiersz W9 w `camera-re16-20261211/KOLEJKA-1do1.md`.

## Uwagi z recenzji W8 (Opus 20.12) — popraw przy okazji, jeśli dotykasz tych plików
- talkman_arc_hal.cpp:716-721 `useWindowsScaler` — dodać sprawdzenie parzystości w/h (demon i tak odrzuca, ale HAL ma być samowystarczalny).
- talkman_arc_hal.cpp:1028 i ARC_APPLIED — na ścieżce scaled nie logować nieużywanego okna rx/ry/rw/rh.
- Ścieżka arcwinscale dla 16:9: test syntetyczny 1920×1080 2× (czy Analyzer przycina, a nie rozciąga); jeśli nie da się offline — kryterium w PROCEDURA-TESTU.

## Dodatkowo po wgraniu W7 na telefon (Opus 20.12 18:36) — mała poprawka SELinux, osobny plik paczki
Na telefonie aparat działa w domenie `lumia_camera_app` (OK), ale nadal jest AVC `connectto` do `talkman_arc` (scontext lumia_camera_app:s0:c95,c256,c512,c768, tcontext camera:s0, unix_stream_socket). Reguła allow jest w polityce; blokuje ograniczenie MLS `system/sepolicy/private/mls:37` (l1 eq l2 or mlstrustedsubject). Przygotuj poprawkę: preferowane osobna domena dla talkman-icarosd (lub minimalnie `typeattribute` dla właściwego podmiotu) tak, by connectto przechodził przy levelFrom=all, bez poszerzania innych domen; sprawdź neverallow (te same 11) i checkseapp jak w W7, zbuduj precompiled_sepolicy, test offline. Wejdzie do paczki W9. Odczyt vendor_default_prop przez AsyncTask — nie przyznawać (jak W6).
