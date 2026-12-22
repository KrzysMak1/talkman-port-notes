# W11: dalsze zamykanie luk zgodności z Windows (offline)

Decyzja właściciela z 21.12.2026 („Ma zamykać luki”): Codex kontynuuje eliminowanie luk zgodności z Windows. W11 kontynuuje W8–W10.

- Wykonawca: Codex, podpis „Codex (W11)”.
- Katalog roboczy: `$WORK`.

## Przeczytaj najpierw
- `neon-p3/LUKI.md` (cała lista; ~95 pozycji „NIE 1:1 z Windows”) oraz sekcje W8, W9, W10.
- `W9-czas-analyzer/RAPORT.md` §8 (audyt luk po W8) i `PROCEDURA-TESTU.md`.
- `W10-zsl-aplikacja/RAPORT.md` („Wynik i ograniczenia”).
- `camera-re16-20261211/DO-TESTOW-20261220.md` (co już czeka na test na telefonie — nie dubluj).
- Emulator: `w10m-emulator-20261214/README.md`. Ścieżka A (Unicorn, oryginalny ARM) do aparatu; ścieżka B (SDK QEMU) tylko system.

## Zadanie
1. **Inwentaryzacja (PLAN.md).** Z LUKI.md zrób tabelę wszystkich otwartych luk: id, obszar, czy domykalna offline (dekompilacja + Unicorn dają pełną logikę i dane wejściowe), szacowany koszt, wpływ na zdjęcie. Posortuj wg (domykalna offline) × (wpływ na obraz/zachowanie). Zapisz w PLAN.md przed zmianami w kodzie.
2. **Domykanie.** Kolejno z góry listy domykaj luki tak jak w W8: zachowanie 1:1 z kodem Windows, dowód testem (Unicorn na oryginalnym ARM vs port, porównanie bajtowe/decyzyjne), każda zmiana zachowania za nowym propem `persist.vendor.camera.talkman.re16.<nazwa>` domyślnie 0 (chyba że to czysta poprawka błędu bez zmiany domyślnego wyniku — wtedy opisz dowód). Priorytet: AE/AWB/AF/LSC/kolor/szum/ostrość i czas zdjęcia; potem lampa (bez zmian limitów prądu: >600 mA wymaga decyzji właściciela, `hill_nvm_force` nie zmieniać), wideo/EIS/OIS, przód.
3. **Luki niedomykalne offline.** Dopisz do `PROCEDURA-TESTU.md` dokładne pomiary na telefonie (co włączyć, co zebrać, oczekiwany wynik), bez powtarzania tego, co już jest w W9/W10 i DO-TESTOW.
4. **Paczka `deploy/`.** Wzór W10: baza = W10 (a pod nią W9). Pliki zmieniane też przez W9/W10 buduj na ich wersjach; kontrola SHA bazy i zależności, transfer/rollback testowany lokalnie (tests/transport.sh). APK tylko jeśli konieczne, nowy versionCode, podpis wyłącznie `sign-apk-re16.py`.
5. Pracuj etapami: po każdej domkniętej luce aktualizuj RAPORT.md, LUKI.md i PLAN.md (postęp), żeby przerwanie przez limit nic nie gubiło.

## Ograniczenia
- Graf przed grep. Komendy `graphify` uruchamiaj z `$PROJECT`, kolejno: domyślny, `-src`, `-full`.
- Build tylko pod `flock $WORK/.android-build.lock`; Ninja z grafu (Soong w piaskownicy pada).
- Bez adb, telefonu, fastboot i commitów. Bez zmian w `kernel/**`, chyba że absolutnie konieczne i opisane osobno (osobny boot.img, nie mieszać z resztą paczki).
- APK podpisuj tylko przez `sign-apk.py` lub `sign-apk-re16.py`. Hasło czytaj z pliku, nigdy go nie wypisuj ani nie loguj.
- Kopie zmienianych plików współdzielonych do `orig/`. Sprawdź i zwalniaj `rear-fix/LOCKS.md`.
- Heurystyki oznaczaj „NIE 1:1 z Windows” i dopisuj do LUKI.md. Nie zgadywać wartości — bez dowodu z kodu Windows zostaw lukę otwartą i opisz pomiar.
- Materiały Microsoftu, zrzut NVM i pliki dekompilacji zostają lokalnie.
- Raport po polsku w `RAPORT.md`, na bieżąco.
- Na końcu dopisz w RAPORT „STAN ETAPU W11: zakończony offline” i wiersz W11 w `camera-re16-20261211/KOLEJKA-1do1.md`.
- Jeśli w tym katalogu pojawi się `UWAGI-RECENZJI.md` (dopisek Opusa z recenzji W9/W10), uwzględnij go przy dotykaniu tych plików.
