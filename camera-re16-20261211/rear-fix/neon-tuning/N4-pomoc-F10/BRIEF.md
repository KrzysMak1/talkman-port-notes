# N4 (Neon) — pomoc dla Codexa w F10: dowody z Windows dla stałego workera ARC i ZSL (tylko analiza)

Katalog roboczy: $WORK. Twój katalog: camera-re16-20261211/rear-fix/neon-tuning/N4-pomoc-F10/ (DOWODY.md, tests/, logs/).

## Kontekst
Codex robi F10 (codex-stages/F10-architektura-plan/BRIEF.md – przeczytaj; katalog jest ZABLOKOWANY przez Codexa w LOCKS.md – NIE edytuj niczego w nim). Codex przerwał na limicie o 12:49 i wróci ok. 16:47. Jego ostatnia notatka: „W kodzie Windows znalazłem osobne ścieżki asynchronicznego startu ARC i przygotowania shaderów oraz obsługę historii klatek i czasu wyzwolenia. Sprawdzę je na oryginalnym kodzie ARM. W prototypie porównam zimny i przygotowany proces na tych samych danych RAW, z kontrolą całego obrazu NV12.” Twoje wcześniejsze notatki do F10: codex-stages/F10-architektura-plan/agy-neon.json (tylko odczyt).

## Zadanie (tylko analiza, bez zmian w kodzie produktu)
Przygotuj DOWODY.md, z którego Codex skorzysta w PROJEKT.md:
1. Windows (Icaros.dll / pipeline aparatu Lumia, ARM): asynchroniczny start ARC, przygotowanie/kompilacja shaderów (rozgrzewanie), bufor historii klatek (ZSL / Rich Capture), pomiar czasu wyzwolenia migawki – dla każdego: adresy funkcji, krótki opis logiki, dowód (dekompilacja ReVa/Ghidra lub emulacja Unicorn ścieżki A wg COMMON.md), czy działa domyślnie.
2. Liczby: rozmiar historii klatek, liczba buforów, rozdzielczość/format, czasy (jeśli są stałe w kodzie lub rejestrze Windows z dcc-decoded/windows-registry-camera.json).
3. Odwzorowanie na nasz port: gdzie dziś liczymy zimny start ARC (talkman-icarosd, RE16_ARC_TIME), co by dał stały worker; nic nie implementuj.
4. Tabela: element Windows | adres | 1:1 możliwe u nas? | koszt/ryzyko | uwagi.
Na końcu „STAN” i lista rzeczy niepewnych.

## Zasady
Nie edytuj android-19/**, F10-architektura-plan/**, lumia-camera-app/**. Bez buildów, adb, telefonu, commitów. Materiałów Microsoft nie wysyłaj na zewnątrz; dekompilaty .c zostają lokalnie. Po polsku.
