# Niezależna kontrola odtworzonego vendor

Kontrola wykonana 25 października 2026 na bieżących źródłach. Zakres: fragmenty vendor, pochodzenie payloadów, relokacja firmware i eksport dokumentacji. Nie uruchamiano kompilacji ani nie kontaktowano się z telefonem.

## Potwierdzone

- Wszystkie cztery wymagane fragmenty istnieją i wskazują niepuste pliki. Każda para źródło/cel fizyczny z 483 reguł zgadza się z bieżącym ledgerem pochodzenia. Cztery XML mają odrębne moduły w device tree i nie są kopiowane drugi raz.
- `setup-makefiles.sh`: 487 logicznych ścieżek = 487 pozycji manifestu; 19 ścieżek systemowych = 19 runtime aliasów. Brak duplikatów reguł i brak nierozwiązanych źródeł modułów.
- `verify_workspace.py --vendor-only --check-staging`: PASS; 19 rzeczywistych dowiązań w vendor staging ma dokładne cele `/system/etc/firmware/talkman/<nazwa>`. Odpowiadające im regularne pliki w system staging mają właściwy SHA-256. Nie śledzono absolutnych dowiązań do hostowego `/system`.
- `validate_vendor.py`: 494 unikalne payloady, 347 bibliotek `.so`, 26 wykonywalnych ELF i 8 archiwów APK/JAR; brak błędów SHA/architektury/CRC oraz brak kolizji instalacji. Kontrola MDT potwierdza rozmiary segmentów, nie podpis zaufanego urządzenia.
- Ponownie uruchomiono `check_modem_relocation.py`: payload_source_and_sha_changes = 0, relokowanych plików = 19, bajtów = 45 969 951. Wszystkie 7 scenariuszy ekstraktora i 19 konkretnych reguł standardowego makra Make mają poprawny wynik. Testy ADB używały wyłącznie lokalnej atrapy sprawdzającej operację pull.
- W trakcie kontroli zewnętrzny checker potwierdził reverse-check dla 8 zarejestrowanych patchy GPS/media/display/SystemUI. Szczegółowy wykaz i hashe zawiera `final-source-patch-checks.json`; ten wykaz nie jest oddzielnym testem całej kompilacji.
- Audyt ELF: 385 wpisów, zero replacement_symbol_regressions. Bezpośrednie zależności DT_NEEDED bez dostarczonej kopii vendor sklasyfikowano jako biblioteki źródłowe platformy/HIDL albo jeden z pięciu znanych opcjonalnych silników foto. Nie stwierdzono dodatkowych niesklasyfikowanych brakujących bezpośrednich bibliotek.

## Poprawiona metryka

Pomocniczy walidator wcześniej sumował partycje według logicznego `destination`, dlatego po relokacji błędnie przypisywał firmware modemu do vendor. Metryka używa teraz `storage_destination`, gdy występuje, a w pozostałych przypadkach `destination`. Nie zmienia to źródeł, payloadów ani reguł budowania.

Aktualne dolne granice payloadów: vendor 183 163 951 B, system 47 731 178 B, product 48 576 B. Pominięto narzut dowiązań, filesystemu i modułów budowanych ze źródeł. Miarą dopasowania do partycji są zweryfikowane finalne obrazy, nie te sumy.

## Eksport i ograniczenia

Poprzedni katalog dokumentacji zachowano w `work/vendor-audit/export-history/20261025T174404Z`. Odświeżono bieżące pliki definicji, manifest 19 modemów, ledger pochodzenia, podsumowanie 487 pozycji, wyniki kontroli i README. Dodano rzeczywiste skrypty setup/ekstrakcji oraz raport kompatybilności modemu. Eksporter `$PROJECT/archiwum/rom-18.1/export_vendor.py` sprawdza hashe payloadów przed kopiowaniem oraz zgodność eksportu ze źródłami i tworzy nowy manifest SHA-256. Nie kopiuje całego Androida ani binariów proprietary.

Brak wykrytych źródłowych blokad vendor nie dowodzi poprawności ABI, kalibracji, przestrzeni linkera, dynamicznego dlopen ani sprzętu. Pięć opcjonalnych silników foto pozostaje niedostępnych; zaawansowane efekty nie są kompletne. Nowy system i vendor muszą pozostać spójną parą ze względu na cele 19 dowiązań. Status pełnej kompilacji i końcowych obrazów pozostaje w gestii głównej weryfikacji zadania.
