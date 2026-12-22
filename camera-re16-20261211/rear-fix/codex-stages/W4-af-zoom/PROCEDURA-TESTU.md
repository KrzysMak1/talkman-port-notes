# W4 · Próba ostrości tylnego aparatu dla Opusa i właściciela

**Odłożona do pracy z telefonem.** W4 zawiera W5 w obu modułach AF. Nie wgrywać potem starszej pary W5. Zmieniać tylko jeden prop na serię. Zachować identyczną wersję APK, HAL3, TNR, ustawienia ARC i oświetlenie.

## Instalacja i możliwość powrotu

1. Zamknąć aparat, naładować telefon. Z katalogu W4 sprawdzić bazę. Skrypt obsługuje zgodną parę AF W1 lub W5 i wznowienie własnej instalacji. Inny zestaw, w tym mieszany W1/W5, wymaga wyjaśnienia. Bez wymuszania.
2. Operator wykonuje na komputerze po uzgodnieniu próby z właścicielem

```bash
export LUMIA=<PHONE-IP>:5555
(cd deploy/new && sha256sum -c ../new.sha256)
bash deploy/deploy.sh
(cd deploy/phone-backup && sha256sum -c backup.sha256)
```

Skrypt kopiuje z telefonu bibliotekę i worker, zachowuje propy, sprawdza SHA-256 przed i po podmianie, ustawia prawa i konteksty, uruchamia usługi. Wymaga roota i możliwości zapisu vendor. Brak zmian boot, APK i propów. Zachować cały katalog deploy z kopią telefonu. W razie przerwania między podmianami wznowić z tego samego katalogu lub wykonać rollback. Przy niezgodności sumy przerwać.

## Próba A/B/A

- Użyć [sceny A](../../../SCENA-TESTOWA.md), telefon na statywie 40–60 cm od płaskiego, drobnego druku ze skośnymi i pionowymi kreskami. Ta sama kartka, światło bez migotania, odległość i orientacja przez całą serię. Lampa wyłączona, EV 0, stały rozmiar JPEG 4:3. Wybrać taki napis, który cały mieści się również przy 4×. Wyłączyć zmianę sceny i automatyczny dobór filtrów, jeśli były włączone.
- Zanotować wyjściowe wartości, zwłaszcza afdiag, afzoom i afaedark. Porównać z `phone/AFZOOM-20261219.props.txt`. W grupie `persist.camera.talkman.` wymagane windowsaf, windowscaf, afregions i afvideocaf po 1. Dla odtworzenia zostawić cafrgb, cafsweep, afframe i afhpf po 1 oraz `persist.vendor.camera.talkman.re16.` z nativemodes, afresume i videocropaf po 1. W5 afaedark utrzymać na 0 w pierwszym porównaniu. Nie odtwarzać wszystkich starych propów hurtowo.
- Po zamknięciu aparatu ustawić diagnostykę i kolejno afzoom 0 → 1 → 0. Uruchamiać nową sesję po każdej zmianie. Przykład dla środkowej próby

```bash
adb -s "$LUMIA" shell setprop persist.camera.talkman.afdiag 1
adb -s "$LUMIA" shell setprop persist.vendor.camera.talkman.re16.afzoom 1
adb -s "$LUMIA" shell getprop persist.vendor.camera.talkman.re16.afzoom
```

1. W każdej sesji wykonać 1× → 2× → 4× → 1×. Dodatkowo odtworzyć około 2,1× płynnym gestem. Poczekać 5 s po zmianie bez dotyku. Sprawdzić ciągłe ustawianie ostrości przez krótkie zasłonięcie tekstu bliższą kartką i jej usunięcie.
2. Przy każdej skali dotknąć tych samych liter, poczekać na decyzję AF i zrobić trzy zdjęcia z ponownym ustawieniem ostrości. Osobno dotknąć blisko brzegu i zwiększyć zoom tak, by poprzedni punkt wyszedł z kadru. Sprawdzić ostrość widocznego tekstu oraz brak zawieszenia CAF. Powtórzyć w trybie wideo 1080p, nagrać 10 s z zoomem i wrócić do zdjęć. W osobnej próbie sprawdzić współpracę z afaedark=1.
3. Dla każdej serii zapisać osobno pełny logcat od otwarcia, dmesg, getprop, PNG podglądu po ustaleniu AF, oryginały JPEG z EXIF, czas i położenie dotyku, film ekranu oraz MP4. Zestawić klatki z logami po numerze ramki i generacji. Sprawdzić AVC i restarty. Nie publikować materiałów.

## Czego szukać w logach

Przy 0 oczekiwane poprzednie zachowanie, bez RE16_AF_ZOOM. Dla zgodnego z 19.12 cropu z PP możliwe odmowy reason=viewport. Przy 1 dla tych samych wejść oczekiwane

```text
ORIGINAL_AF_CROP enabled=1 video=0 crop=1092/819/2808/2106 pp=116/84/1206/910 out=1440/1080
RE16_AF_ZOOM view=1318/983/2352/1774 sensor=4992x3744
ORIGINAL_AF_TOUCH_WINDOW mode=single
ORIGINAL_AF_BEGIN mode=single … ROI=2010/1908/470/620 grid=14x14 … touch=1 requested=1993/1908/508/622
RE16_AF_ZOOM view=1870/1402/1248/936 sensor=4992x3744
ORIGINAL_AF_BEGIN mode=continuous … ROI=2150/1612/686/514 grid=14x14 … touch=0
```

Liczby zależą od rzeczywistych VFE, PP, trybu odczytu i miejsca dotyku. Ostatnie dwie linie dotyczą PP 399/299/640/480. Po zmianie kadru dopuszczalne RESTORE_NATIVE reason=crop-change i krótkie WAIT do echa. Wymagać RE16_AF_BF z nową generacją, 196 polami dla 14×14, ORIGINAL_AF_STATE inputAccepted=1 i po rzeczywistym ruchu ORIGINAL_LENS_ACK. Dla CAF śledzić też ORIGINAL_AF_RGB sameFrame=true, o ile nie wyczerpano limitu logów. Po resecie skanu przy zoomie oczekiwane RE16_AF_ZOOM_RESET grid=14x14. Brak skanu nie jest błędem. Odrzucić serię przy powtarzalnej odmowie poprawnego widoku, pętli expected=1x1, watchdogu, błędzie sterownika lub utracie strumienia. Oddzielnie odnotować moment ewentualnego AEC invalid crop info.

## Kryterium i powrót

Wyrównać ten sam fragment druku po narożnikach i przeskalować wycinek 1× do rozmiaru tego fragmentu w porównywanym JPEG, tą samą interpolacją bez dodatkowego wyostrzania. Używać rzeczywistej skali z obrazu. Porównać czytelność najmniejszych liter i szerokość przejścia 10–90% na tych samych kontrastowych krawędziach przy porównywalnym ET i ISO. Policzyć mediany z trzech zdjęć. **Przy 2× i 4× ostrość musi być co najmniej taka jak w powiększonym wycinku 1×**. Litery nie mogą tracić czytelności, a przejście nie powinno być szersze. Sprawdzić też brak regresji 1× i powtarzalność trafienia. Sam stan 4 w logu nie rozstrzyga jakości.

Po próbie zamknąć aparat i odtworzyć wartości propów sprzed testu (dla wcześniej nieustawionego afzoom użyć 0). W razie regresji lub po zakończeniu testu wymagającego przywrócenia bazy wykonać `LUMIA=<PHONE-IP>:5555 bash deploy/rollback.sh`. Sprawdzić SHA pary względem kopii, stan usług i otwarcie obu kamer. Skrypt przywraca pliki, nie zmienia propów.
