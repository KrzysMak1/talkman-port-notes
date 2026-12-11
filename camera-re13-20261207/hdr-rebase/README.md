# Łatka 04 · wspólny render HDR dla ROM v22

Łatka ma kontekst `-U3` z drzewa po poprawkach 01–03 i integracji temp2.
W `talkman_icarosd.c` zmiany są osadzone przy tablicy wejść, uruchomieniu
workera, kopiowaniu NV12 i bloku HDR Artistic. Wybór workera HDR-pair
następuje po przygotowaniu danych temperatury, a dotychczasowe zarządzanie
próbką pozostaje w kodzie demona. `Android.mk` rejestruje prebuilt HDR-pair
obok modułu DNG. Plik `talkman_hdr_pair_worker.inc` jest bajtowo identyczny
z plikiem z oryginalnej łatki 04.

HDR-pair renderuje Natural i Artistic w jednym przebiegu. Błąd renderowania
lub kopiowania którejkolwiek połówki uruchamia dotychczasowe dwa przebiegi.

## Integracja

W katalogu zawierającym `android-19/` zastosuj łatkę i zainstaluj helpera.

```bash
o=camera-re13-20261207/hdr-rebase
git apply --check -p1 "$o/04-hdr-shared-render-rebased.patch"
git apply -p1 "$o/04-hdr-shared-render-rebased.patch"
install -m755 "$o/talkman-icaros-hdr-pair" \
    android-19/device/msft/talkman/camera/windows_arc/rom/talkman-icaros-hdr-pair
```

Dla domyślnie aktywnego HDR-pair w ROM v22 ustaw
`persist.camera.talkman.hdr_pair=1` w konfiguracji obrazu
i w skrypcie po flashowaniu, jeśli przywraca właściwości.
Zachowaj `persist.debug.lumia.hdr_artistic=1` i `persist.camera.talkman.sensortemp=1`.
Do porównania dwóch osobnych przebiegów ustaw `persist.camera.talkman.hdr_pair=0`.

Helper ARM32 odtworzono dotychczasowym skryptem z przypiętych źródeł temp2.
Po nałożeniu łatki można powtórzyć kompilację z katalogu workspace.

```bash
bash camera-re13-20261207/known-fixes/tests/build-hdr-worker.sh \
    android-19 /tmp/talkman-icaros-hdr-pair
```

## Weryfikacja

`git apply --check -p1` przeszedł na kopiach obu plików w sandboxie
z pełną strukturą ścieżek oraz na żywym drzewie, z którym kopie są bajtowo
zgodne. W sandboxie przeszły także nałożenie łatki, `git diff --check`,
kompilacja i linkowanie demona i helpera ARM32 oraz test hosta kontraktu HDR.
SHA-256 helpera jest identyczne z binarium w `known-fixes/arm32/`.
Wynik renderowania na telefonie pozostaje do sprawdzenia.
