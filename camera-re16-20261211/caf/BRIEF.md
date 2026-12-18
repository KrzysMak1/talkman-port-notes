# Zadanie: pętla CAF (Lumia 950, port Windows AF na Android)

## Objaw (log z telefonu: logs/C1-caf.logcat.txt, scena statyczna, 30 s, afdiag=1)
Ciągły AF (mode=continuous) nigdy nie robi pełnego szukania. Cykl co ~6 klatek:
`ORIGINAL_AF_STATE state=1` → `state=2` (jeden krok ±18 DAC) → `state=6` (monitor) →
`NATIVE_CAF_RETRIGGER source=NIPS` → od nowa. Soczewka dryfuje 886..922 wokół 901,
186 retriggerów na 187 ruchów. Soczewka FIZYCZNIE działa (zweryfikowane), tap AF (mode=single)
zbiega się poprawnie w ~1,5 s do DAC 1081–1152 na tej samej scenie.

## Hipoteza z RE Windows (specs/af-pdaf-caf.md pkt 5, ../specs/af-pdaf-caf.md)
- Klatki z czasu ruchu soczewki (busy) są odrzucane zamiast przekazywane z `busy=1`,
  więc historia ruchu RGB 2-klatkowa (Windows 0x004f26f0) widzi ruch soczewki jako zmianę sceny
  → NIPS retrigger. Windows przekazuje te klatki z busy=1.
- `original_af_worker.c:192`: pole motion jest nadpisywane (znany błąd z przeglądu RE16).
- Gate `:513` na af_video_enabled(); controls |= 2 przy aktywnym PDAF.
Najpierw potwierdź przyczynę w kodzie (gdzie powstaje NATIVE_CAF_RETRIGGER: src/af_live_bridge.c:253,
co decyduje o retriggerze, czy ruch własnej soczewki to wyzwala). Nie zgaduj.

## Gdzie pracować
- Edytuj TYLKO pliki w `src/` (kopia `device/msft/talkman/camera/windows_af`). `orig/` = oryginał, nie ruszaj.
- Kontekst RE (tylko do czytania): `../specs/af-pdaf-caf.md`, `../v2/specs/af-posture-esp-and-tapaf.md`,
  `../v2/decomp/`, `../p0-af/`.
- Nie dotykaj ROI dotyku/AF single (robi to inny wykonawca w innym katalogu).

## Wymagania
- Zmiana minimalna, domyślnie WŁĄCZONA tylko jeśli jest zgodna z Windows i nie zmienia AF single;
  w razie wątpliwości za propem `persist.camera.talkman.cafbusy` (domyślnie 1 jeśli pewne, 0 jeśli nie).
- Nowy log diagnostyczny przy retriggerze: przyczyna (motion/fv/lux) i czy soczewka była busy.
- C, ARM32 Android, kompiluje się z -Wall -Wextra -Werror. Sprawdź składnię hostowym clang/gcc
  z prostymi stubami (np. `cc -fsyntax-only -I src ...`), testy jednostkowe w `tests/` jeśli się da.
- Na koniec: `diff -ruN orig src > patches/01-caf-loop.patch` i `README.md` po polsku:
  przyczyna (z dowodem: plik:linia), co zmieniono, jakie logi spodziewane na telefonie, ryzyka.

## Fakty już ustalone przez koordynatora (zacznij od nich)
- `NATIVE_CAF_RETRIGGER` to tylko log w `src/af_live_bridge.c:251` (publish_result): pojawia się, gdy SILNIK
  (oryginalny kod Windows uruchamiany przez `original_af_worker.c` / `original_af_engine.h`) zwraca stan 1/2 po stanie 6.
  Decyzja o retriggerze zapada więc w silniku na podstawie wejść z mostka: `busy`, `motion[2][3]` (flags 8/16),
  `analysis`, BF, `physical`.
- Mostek: `move()` `src/af_live_bridge.c:229-247` ustawia `s->settling`; `src/af_live_bridge.c:481-482` `motor_ready`
  (settling + af_lens_frame_accept, gdy `persist.camera.talkman.afframe=1`, które JEST włączone na telefonie).
  Sprawdź, jak klatki w czasie settling/busy są traktowane (odrzucane? wysyłane z busy=1? z jakim motion?).
- Worker: `src/original_af_worker.c:181` walidacja (busy<=1), `:211` zapis busy do stanu silnika, `:218` bind BF,
  `:185-192` motion/flags (znany błąd: pole motion nadpisywane ok. :192).
- Na telefonie: krok CAF to ±18 DAC co ~6 klatek; settling_ms w logu ORIGINAL_LENS_ACK = 0.
Wydajnie: nie czytaj całych specyfikacji, użyj rg po nazwach. Celuj w działającą łatkę w ~20 min.
