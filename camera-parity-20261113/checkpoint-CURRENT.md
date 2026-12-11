# Lumia 950 — zapis sprawdzonego stanu aparatu, 13 listopada 2026

Telefon: RM-1104 / talkman, ADB <SERIAL>. Punkt bazowy: `../camera-original-AEC-20261108`.

**R12 zamknięty w zakresie raportu:** rzeczywista blokada oryginalnego WB jest zgodnie raportowana w Camera2 jako AWB_LOCK=true, AWB_STATE=LOCKED. Sprawdzone oba aparaty, zamrożenie wzmocnień i odblokowanie; nie jest to deklaracja zgodności całego aparatu.

**R10 wdrożony, porównanie optyczne pozostaje otwarte:** oryginalny tryb 6 Windowsa przelicza 2000–10000 K z fabrycznej kalibracji każdego modułu. Działa globalnie w Camera1 i Camera2 oraz w zainstalowanej aplikacji Aparat Lumia 9608. Dodano Camera2 `org.lineageos.lumia.camera.kelvin` typu int32[1] (w SDK `int[]`) oraz `kelvinRange`. Kelvin wymaga AWB_OFF, wartość 0 zachowuje zwykłe sterowanie WB. Publiczny AWB_OFF z ręcznym RGB również działa; poprawiono błędne przekazywanie drugiej zieleni jako niebieskiego.

Dowody: 60 wyników oryginalnego WB, 32 kompletnych wyników WB/CCM, 528 niezmienionych wcześniejszych odpowiedzi AWB, oba publiczne API, rzeczywisty JPEG dekodowany w pamięci. Publiczne mapy LSC po 884 float32 na aparat są identyczne bitowo z niezależnym wykonaniem oryginalnego PE dla sprawdzonych nastaw. Dwa niezainicjalizowane bajty paddingu oryginalnej struktury są jawnie zerowane; nie zmienia to żadnego z 110 zdefiniowanych bajtów WB. `parity-ledger.json` zawiera dokładne granice tych twierdzeń.

`live/` zawiera pięć zainstalowanych plików vendor i podpisany APK. `sources/` zachowuje rzeczywiste źródła, także wcześniej nieśledzone przez Git. `evidence/` zawiera próby dodatnie, ujemne i wcześniejsze nieudane kandydaty. Jednego wcześniejszego odrzucenia CCM nie odtworzono na finalnym pliku; aktualne próby z zimnym procesem obliczeń i oboma modułami przeszły, bez osłabienia walidacji.

`images/vendor.img` jest zbudowany i sprawdzony przez e2fsck oraz ekstrakcję 27 plików aparatu. Pięć zmienionych plików jest identycznych z telefonem. Obraz zachowuje wcześniejsze różnice obrazu/live w aktuatorze i procesie AF; nowy helper AF różni się wyłącznie build-id. Dlatego obrazu nie przedstawiamy jako bitowego zrzutu aktualnego vendor telefonu. **Obrazu nie flashowano.** Kernel, boot, system, NVM i zdjęcia użytkownika nie zostały zmienione.

`rollback/rollback_five.py` bez argumentów sprawdza wyłącznie sumy pięciu plików i kopii poprzedniej wersji. Dopiero `--apply` je przywraca i restartuje usługi aparatu, bez restartu całego telefonu. Osobno zachowano APK 9607; skrypt nie zmienia danych aplikacji. Nie uruchamiać starszego rollbacku z poprzedniego punktu na obecnych plikach.

Następny otwarty zakres R01: właściwe krzywe gamma/tonów Windowsa, rozpoznanie wejścia autotunera i rzeczywistego formatu VFE. Krzywa NIPS 8-bit nie jest dowodem końcowej krzywej ISP; nie wdrożono jej arbitralnego skalowania. FE9C ma mylącą historyczną nazwę pliku „hardware_tuning”, lecz oryginalny dekoder ujawnia dane profilu DNG/ARC; właściwe podbloki sprzętowe pochodzą z DCC 0006.

Pozostałe wymagania raportu są nadal otwarte zgodnie z rejestrem. Nie stwierdzono pełnej zgodności 1:1 całego toru zdjęć i filmów z Windowsem.
