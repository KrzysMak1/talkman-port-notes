# Jedna strona „Kolory ekranu” (D16, 23.12.2026)

**Stan 23.12.2026: na telefonie.** 6 z 6 trybów przełączonych i odczytanych z telefonu, wygaszanie ekranu OK. Niesprawdzone: mignięcie, obrót, TalkBack, wyszukiwarka. Reszta raportu opisuje stan sprzed wgrania.

Stan: zrobione i spakowane. **NIC nie wgrane na telefon**, nic nie zatwierdzone w git.

## Co się zmieniło dla użytkownika

Ustawienia → Wyświetlacz ma teraz jedną pozycję **Kolory ekranu** zamiast „Profil kolorów” i „Kolory”.
Pod nazwą widać wybór, np. „Windows: Standardowy”. Na stronie: podgląd zdjęć i jedna lista, zawsze z jedną
zaznaczoną pozycją.

| Sekcja | Pozycje | `lumia_color_profile` | tryb Androida |
|---|---|---|---|
| Windows | Standardowy (domyślny), Żywy, Chłodny | 0 / 1 / 2 | 0 |
| Android | Naturalne, Wzmocnione (z `config_availableColorModes`) | -1 (nowe: profil wyłączony) | 0 / 1 |
| Własne ustawienia (Windows) | Zaawansowany, pod nim 3 suwaki | 3 | 0 |

- Tryby Androida pokazują **surowe kolory ekranu** (bez kalibracji Windows), zgodnie z decyzją właściciela.
  Nazwy to zwykłe napisy Androida po polsku: „Naturalne” i „Wzmocnione” (w planie było „Podbite kolory”).
- Suwaki zostają zapamiętane przy przełączaniu.
- Przy inwersji lub korekcji kolorów lista jest wyszarzona, z wyjaśnieniem.
- Stare ustawienie „Wzmocnione + profil Windows” przechodzi raz (osobno dla każdego użytkownika) na sam profil.
  Świeża instalacja: Windows Standardowy, tryb 0.
- Telefony bez `ro.talkman.color_profile`: bez zmian.

## Co się zmieniło w kodzie

Usługa (`frameworks/base/services/core/java/com/android/server/display/color/`):
- `LumiaColorProfileController.java`: wartość -1 zdejmuje cel Windows i macierz profilu (wcześniej -1 było obcinane
  do 0); przejście ze starych ustawień (znacznik `lumia_color_choice_version`); obserwuje też tryb Androida i łączy obie
  zmiany w jedną (czeka 150 ms). Suwaki działają od razu jak dotąd.
- `DisplayTransformManager.java`: `holdUpdates()/releaseUpdates()` = jedna aktualizacja ekranu na jeden wybór; po
  wyłączeniu potoku Windows najpierw zapis macierzy, potem jedno odświeżenie.
- `ColorDisplayService.java`: na talkmanie zmianę trybu Androida obsługuje kontroler (razem z profilem).
- `LumiaColourPipeline.java`: **bez zmian** (brak celu = wyłączenie bloków, bez liczenia jako błąd).

Ustawienia (`packages/apps/Settings`): nowe `LumiaColorFragment`, `LumiaColorChoice`, `LumiaColorPreferenceController`,
`lumia_color_settings.xml`; usunięte `LumiaColorProfileFragment`, `LumiaColorProfilePreferenceController`,
`lumia_color_profile.xml`; stara pozycja „Kolory” i jej strona ukryte (także w wyszukiwarce) tylko na talkmanie;
suwaki mają opis dla TalkBack; teksty PL i EN.

Oryginały: `D16-ustawienia-kolorow/orig/`.

## Co robi wyłączenie potoku w jądrze (profil -1)

Przeczytane w źródłach `k19-port/d10` (kolory + częściowe odświeżanie):
- PCC: zapis zer i wyłączenie; zaraz potem sysfs zapisuje macierz (jednostkową = PCC wyłączone, albo nasycenie 1,1).
- IGC i PGC: wyłączone.
- Ekran włączony: zmiana wchodzi z następną pełną klatką (usługa ją wymusza).
- Ekran zgaszony: konfiguracja zostaje w pamięci jądra z flagą „do zapisu” i wchodzi przy wybudzeniu
  (`mdss_mdp_pp_resume` nie włącza z powrotem bloków, które są wyłączane). To wynik czytania kodu i testu na
  komputerze, nie pomiaru.
- Po ponownym starcie `system_server` z profilem -1 pozostawione bloki są wyłączane.
- -1 nie zwiększa licznika `persist.sys.talkman.colour_win_starts`.

## LiveDisplay

Na tym telefonie **nie ma drugiego wyboru trybu ani profilu**: `config_enableLiveDisplay=false` (sprawdzone
w zbudowanym `org.lineageos.platform-res.apk`), a manifest zgłasza tylko `IDisplayColorCalibration` (suwaki RGB).
Nic nie zmienione. Niesprawdzone na telefonie: czy wyszukiwarka Ustawień pokazuje jeszcze stronę LiveDisplay
z kalibracją RGB. Kalibracja RGB inna niż 1 działa na wierzchu także przy trybach Androida (i blokuje potok
Windows, jak dotąd).

## Testy (na komputerze)

Wszystko uruchomione po zbudowaniu paczki, na końcowych źródłach. Wszystkie zestawy przeszły (kod wyjścia 0).

| Test | Co sprawdza | Wynik |
|---|---|---|
| `D16…/tests/test_service.py` | prawdziwy kontroler + `DisplayTransformManager` + potok + JNI + funkcje jądra na komputerze: przejście ze starych ustawień, -1 w obu ścieżkach (`colour_win` 1 i 0), resztki po restarcie usługi, jedna aktualizacja na wybór, suwaki, Światło nocne na wierzchu, licznik startów | 8/8 |
| `D16…/tests/test_settings.py` | przypisanie każdej pozycji i odczyt zaznaczonej, `display_settings.xml`, teksty PL i EN, brak martwych resztek | 4/4 |
| `D16…/tests/test_deploy.sh` | paczka na udawanym telefonie: check, zepsute przesyłanie, wgranie, powtórne wgranie, wycofanie, nieznana wersja pliku (odmowa bez zapisu), prawa plików | OK |
| testy D6: `test_java.py`, `test_de.py`, `test_kernel.sh`, `test_pipeline.py`, `test_deploy.sh` | jak w D6 | wszystkie OK (`test_kernel.sh`: porażki na niełatanym jądrze są zamierzoną próbą kontrolną, na łatanym 0) |

Testy D16 powstały przed kodem i na starym kodzie nie przechodziły. Próba kontrolna z celowo zepsutym kodem
(brak wstrzymania aktualizacji, brak 150 ms, brak obsługi -1, brak przejścia, przejście za każdym razem, stara
kolejność odświeżenia): po wzmocnieniu jednego sprawdzenia (kolejność) testy wykrywają każdy z tych błędów.

## Build i paczka

`m -j8 services Settings`: `build completed successfully` (04:32), log `D16-ustawienia-kolorow/build.log`.
W `out/system` i `out/vendor` zmieniło się dokładnie 9 plików i to one są w paczce (porównane sumy 4454 plików
sprzed i po). `framework.jar`, obrazy startowe, `vold`, `libandroid_runtime` i biblioteki w paczce nie występują
i w `system`/`vendor` się nie zmieniły.

Nowe sumy SHA-256 (całe w `deploy/new.sha256`, bazy w `deploy/base.sha256`):

| Plik | SHA-256 (początek) |
|---|---|
| `services.jar` | `b0c5ecda324d20ff` (baza D6: `7bfadfaba06cb5c9`) |
| `services.odex` / `.vdex` / `.art` | `b6efd48d24f3712b` / `824dfbb5818cd117` / `8746bacad3411922` |
| `Settings.apk` | `603b75420006d9e8` (baza: `6b7658906e054c51`) |
| `Settings.odex` / `.vdex` | `eaa0fa0288ddc574` / `b8227e84581237b7` |

**Skąd baza:**
- `services.*`: pliki w `out/` sprzed budowania były identyczne z `D6-kolory/deploy/new.sha256`.
- `Settings.*`: ostatni zbudowany (7.12), bajt w bajt taki sam jak w ROM-ie z 10.12; po nim żadna paczka
  w `k19-port` nie zawierała Ustawień. Kopia z D5 pokazuje, że telefon działa na tym ROM-ie (`framework-res`).
  To wniosek z plików, nie odczyt z telefonu; `./deploy.sh check` to potwierdzi (inna wersja = odmowa).

**Porównanie zawartości** (`python3 compare.py`, wynik w `compare.log`):
- `services.jar`: różnią się tylko klasy `ColorDisplayService`, `DisplayTransformManager`,
  `LumiaColorProfileController` (i ich klasy wewnętrzne). Cztery inne klasy różniły się tylko zapisem kompilatora
  (`const-string/jumbo`), nie działaniem.
- `Settings.apk`: tylko nowe i usunięte klasy `LumiaColor*`, `LumiaSliderPreference`, dwie klasy `ColorMode*`,
  moje zasoby oraz pliki `display_settings.xml`, `lumia_color_preview.xml`, `lumia_slider_preference.xml`
  i nowy `lumia_color_settings.xml`. Reszta różnic to same numery zasobów. Podpis ten sam.
- Sumy kontrolne klas startowych zapisane w `services.odex` i `Settings.odex` są takie same jak w starych,
  więc nowe pliki pasują do frameworka na telefonie.
- Numery zasobów `framework-res` są takie same w ROM-ie, D5 i D7, więc nowe Ustawienia nie zależą od D7.

## Wgranie (po zgodzie właściciela)

```
cd work/k19-port/D16-ustawienia-kolorow/deploy
LUMIA=<serial> ./deploy.sh check     # tylko sumy
LUMIA=<serial> ./deploy.sh           # potem restart telefonu
adb shell pm clear com.android.settings.intelligence   # po restarcie
LUMIA=<serial> ./rollback.sh         # powrót, potem restart
```

`pm clear` czyści indeks wyszukiwarki Ustawień (i historię szukania). Bez tego wyszukiwarka może dalej pokazywać
martwą pozycję „Profil kolorów”, bo przebudowuje indeks dopiero po zmianie wersji systemu.

**Kolejność cofania:** najpierw D16, dopiero potem ewentualnie D6. Cofnięcie samego D6 przy wgranym D16 przywróci
starą usługę, która -1 traktuje jak „Standardowy”.

Po cofnięciu D16 ustawienia zostają: stary kod czyta -1 jako „Standardowy”, a tryb Androida zostaje ten wybrany
ostatnio. Znacznik przejścia też zostaje: przy ponownym wgraniu D16 przejście się nie powtórzy (gdyby w międzyczasie
wybrano „Wzmocnione” w starym menu, kliknięcie pozycji na nowej stronie to naprawia).

## Do sprawdzenia na telefonie

1. Ustawienia → Wyświetlacz: jedna pozycja „Kolory ekranu”, pod nią „Windows: Standardowy” (po przejściu).
2. Każda z 6 pozycji: zaznaczona dokładnie jedna; `adb shell dumpsys color_display` pokazuje `profile=0/1/2/3` albo
   `profile off (Android colour mode)` oraz `Color mode: 0/1`.
3. `adb shell cat /sys/class/graphics/fb0/talkman_pp` przy `colour_win=1`: profil Windows `1 7`, tryb Androida `1 0`.
4. Czy przy przełączaniu nic nie miga (zwłaszcza Windows ↔ Android) i nie zostają prostokąty w starych kolorach.
5. Zaawansowany: suwaki działają; po przejściu na Android i z powrotem mają te same wartości.
6. Światło nocne i „Dodatkowe przyciemnienie” działają w trybie Windows i Android.
7. Włączyć inwersję, potem korekcję kolorów: lista wyszarzona z wyjaśnieniem, strona się nie zamyka i nie pada.
8. Obrót ekranu, ciemny motyw, TalkBack (stan „zaznaczone”, nazwy suwaków).
9. Zmiana trybu, wygaszenie, wybudzenie; restart telefonu przy wybranym trybie Androida (ma zostać).
10. Wyszukiwarka: „kolory”, „profil kolorów”, „colors” prowadzą do „Kolory ekranu”, bez martwych wyników.
11. Wygląd strony i kolorów okiem właściciela.

## Ryzyka i ograniczenia

- **Nic nie widziane na telefonie ani w emulatorze:** układ strony, TalkBack, obrót, ciemny motyw i brak mignięcia
  są sprawdzone tylko z kodu i testów na komputerze.
- Łączenie dwóch zmian opiera się na czasie (150 ms). Gdyby system był bardzo przeciążony i drugi zapis przyszedł
  później, będzie widać przez chwilę stan pośredni, a potem poprawny.
- Jeśli coś spoza tej strony (adb, przywracanie kopii, inna aplikacja) ustawi tryb „Wzmocnione” przy profilu
  Windows, zadziałają oba naraz, a strona pokaże pozycję Windows. Kliknięcie jej to naprawia.
- Między wyłączeniem bloków w jądrze a zapisem macierzy są osobne zapisy sprzętu; pojedyncza klatka może trafić
  między nie (jak w D6).
- Dodatek nasycenia PA Windows (+1/+2) nadal nie jest zrobiony (wymaga jądra).

## Kto to robił

Claude (Sonnet, jeden agent). Bez zleceń do innych modeli.
