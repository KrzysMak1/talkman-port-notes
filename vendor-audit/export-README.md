# Odtworzone pliki vendor — talkman

W tym katalogu znajdują się aktualne cztery fragmenty `.mk`, definicje modułów, skrypty ekstrakcji oraz raporty pochodzenia przygotowanego vendor LineageOS 18.1. Pełne drzewo z blobami znajduje się w `work/android/vendor/msft/talkman` bieżącego zadania; ten eksport nie dubluje wszystkich binariów.

- 487 logicznych ścieżek instalacji: 483 reguły kopiowania oraz 4 XML instalowane przez istniejące moduły device tree. Wszystkie wymagane źródła są dostępne; zdefiniowano 9 modułów prebuilt.
- 494 zweryfikowane unikalne payloady: kontrola SHA-256, architektury 347 bibliotek ARM/ARM64, 26 wykonywalnych ELF i CRC 8 archiwów APK/JAR zakończyła się bez błędów.
- `talkman-dsp.mk` zawiera 35 reguł, `talkman-ois.mk` 4, `talkman-camera-xml.mk` 143, `talkman-vendor.mk` 301. Zestaw zgadza się z manifestem po normalizacji 19 modemowych aliasów.
- Cztery właściwe pliki OIS wydobyto z bloków DTI w oryginalnych DCC. MBA i modem pochodzą z zasobów tego telefonu/instalatora; raporty zachowują hashe i opis każdej transformacji.
- Stos mm-camera pochodzi z jednego Clark lineage-17.1. Lokalne wspólne biblioteki GPU/RIL/audio zachowano tam, gdzie pokrywają wymagane symbole. Audyt nie wykazał nowych regresji symboli wynikających z wymiany providerów.

## Przeniesienie miejsca przechowywania modemu

Po potwierdzonym przepełnieniu `vendor.img` dokładnie 19 niezmienionych payloadów `modem.*`, łącznie **45 969 951 B**, jest instalowanych w `/system/etc/firmware/talkman/`. Ich dotychczasowe nazwy `/vendor/firmware/modem.*` pozostają dostępne przez dowiązania symboliczne. Każde dowiązanie ma jawną zależność od pliku systemowego w grafie budowania. Lista znajduje się w `modem-firmware-files.txt`.

Nie zwiększono limitu partycji ani nie zmieniono rozkładu telefonu. Źródła i binarna polityka SELinux zostały sprawdzone oddzielnie w `modem-storage-compatibility.md`; dla przeniesienia nie dodano reguł SELinux. Kontrola stagingu potwierdziła 19 właściwych linków i SHA-256 odpowiadających im plików systemowych. Siedem izolowanych scenariuszy ekstraktora, w tym starszy dump, system-as-root oraz odrzucanie linków wychodzących poza dump, zakończyło się zgodnie z oczekiwaniem; atrapy ADB nie kontaktowały się z telefonem.

**Nowe obrazy system i vendor tworzą parę. Nowy vendor wymaga plików z odpowiadającego mu systemu.** Sam eksport plików `.mk` ani poprawne linki w stagingu nie zastępują weryfikacji końcowych obrazów i paczki ROM.

Dolne granice samych fizycznie instalowanych payloadów wynoszą: vendor **183 163 951 B**, system **47 731 178 B**, product **48 576 B**. Nie zawierają pozostałego Androida, źródłowo budowanych HAL ani narzutu filesystemu; nie są rozmiarami gotowych obrazów.

## Pozostałe ograniczenia

Nie uzyskano pięciu opcjonalnych silników zaawansowanych efektów foto, których nie publikuje dokładnie dopasowany Clark17.1: `libchromaflash.so`, `liboptizoom.so`, `libseemore.so`, `libtrueportrait.so`, `libubifocus.so`. Nie zastąpiono ich przypadkowymi blobami z innego modelu. Szczegóły w `optional-camera-engines.md`.

Nie wykryto innych niesklasyfikowanych bezpośrednich braków DT_NEEDED poza tymi silnikami oraz zależnościami od bibliotek budowanych ze źródeł platformy/HIDL. To nie sprawdza całego zachowania dlopen, widoczności przestrzeni linkera, ABI ani działania sprzętu. Nie jest to deklaracja sprawności aparatu, OIS lub radia na telefonie. Wyniki całej kompilacji i weryfikacji obrazów są opisane w głównym raporcie zadania.

`SHA256-manifest.json` obejmuje wszystkie pliki tego eksportu poza samym manifestem. `independent-vendor-audit.md` opisuje dodatkowy audyt. Wszystkie operacje tej kontroli odbyły się na komputerze, bez dostępu do telefonu.

## Wynik końcowych obrazów i OTA

**Końcowy zestaw ROM ma PASS czterech obrazów oraz pełnej kontroli firmware/OTA.** Finalny `vendor.img` ma **226 680 956 B** (sparse)  SHA-256 `7a343e891e2475f8e77bbe236d2cd9f89c5c8c949c53528b68e741a8aaf94308`  a po rozwinięciu **260 046 848 B / 248 MiB**; mieści się w istniejącej partycji 260 MiB z marginesem **12 MiB**. Finalny system ma po rozwinięciu **3 221 225 472 B / 3 GiB**  zgodnie z dotychczasowym limitem i partycją.

Wszystkie 19 linków w rzeczywistym vendor i odpowiadające 19 payloadów w rzeczywistym system mają poprawne cele, SHA-256, etykiety SELinux i prawa. Target-files zachowuje symlink modes/text i identyczne payloady; jego cztery obrazy są bajtowo zgodne z dostarczonym zestawem. Oba pełne strumienie OTA Brotli porównano bajt po bajcie z zakresami `new` końcowych obrazów, sprawdzono też `zero` i pełne, rozłączne pokrycie `new/zero/erase`. Zakresy `erase` są danymi nieistotnymi dla nowego filesystemu.

Dowody: [image-validation.md]($PROJECT/archiwum/rom-18.1/wyniki/image-validation.md), [final-firmware-validation.md]($PROJECT/outputs/final-firmware-validation.md). Finalne obrazy pochodzą z ukończonego `target-files`, a nie z wcześniejszego samodzielnego etapu `vendorimage`. Nowy system i vendor tworzą **pasującą parę**. Nie wykonano testu startu ani działania sprzętu i niczego nie zapisano na telefonie.
