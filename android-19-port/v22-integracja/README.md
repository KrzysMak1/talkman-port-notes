# Integracja v22: kolejność łatek i ręczne scalenia (Claude, 5.12.2026)

Spis rzeczy do zrobienia przy budowie v22. Budowa czeka na zgodę właściciela.

## Kolejność nakładania (sprawdzona)
1. re8: detail2, eiswarp, toneidx, colour3, gainstats
2. re9: pdaf2, temp2 (03: jądrowy odczyt temperatury wyłączony, decyzja właściciela), flash2, toneidx2
3. re10: pdafall, frontcol, modes, blacklevel
4. re11: srgb (01, 02; jądro 03 osobno), potem speed i quality, gdy będą gotowe.
5. hill (osobny obraz z jądrem, `TALKMAN_HILL_FLASH`). Patrz uwaga niżej.

## Ręczne scalenia
- **`windows_aec/aec_live.c`:** flash2 `03-aec-native-flash` i toneidx2 `01-wintoneidx-shadow` zmieniają sąsiednie linie przy wyborze trasy AE. Rozwiązanie: zostawić linię `fallback` z flash2 (z `native_metering`), a log `WIN_TONE_SOF` z toneidx2 wstawić po `if(fallback!=s->fallback)…`.
- **`sensors/imx230_long_exposure/imx230_longexp_wrapper.c` i `Android.mk`:** hill `02-vendor-hill-clark` koliduje z pdafall (funkcja PDAF ma nową nazwę, a `original_library` jest ustawiany wcześniej) i z modes (lista źródeł). Gotowa wersja po stosie gainstats → pdaf2 → pdafall → modes: `hill-02-wrapper-mk-po-stosie.patch`. Pozostałe pliki z hill/02 nakładają się bez zmian. Scalona otoczka kompiluje się dla ARM32 z `windows_geometry.c` i `winmodes.c` (5.12).
- **`windows_gamma/isp_ioctl_observer.c`:** colour3 i blacklevel łączą się w obu kolejnościach bez zmian.

## Jądro (osobne łatki, wymagają wgrania boot)
- pdaf2 `02`, temp2 `02`, modes `02` (`msm_sensor.c`, łączą się w każdej kolejności), pdafall `02` (`msm_csid.c`, `msm_isp_axi_util.c`), blacklevel `02` (CPP TNR, diagnostyka).
- hill `01` to osobny boot z własnym DTB.

- **re11 srgb:** nakładać PO colour3, blacklevel i frontcol. W tej kolejności `isp_ioctl_observer.c` i `original_color_math.h` łączą się bez zmian; w odwrotnej nie (sprawdzone 5.12).

## Zgoda właściciela (6.12.2026)
„Po tej rundzie Codexa i po wprowadzeniu jego poprawek zainstaluj nowy system na telefon i wykonaj testy.”
- Zakres: re8, re9, re10 (bez osobnego obrazu Hill) i re11 (srgb, speed, quality, speed2), wszystkie przełączniki włączone jak w wydaniu testowym. Wyjątki: `cppreproc=0` i jądrowy odczyt temperatury wyłączony. Łatki jądra diagnostyczne wchodzą do zwykłego boot v22 i są domyślnie wyłączone (parametry sysfs = 0).
- Procedura jak v21:
  1. kopia oryginałów do `android-19-port/fixes-20261129-orig/v22/`;
  2. budowa, checkvintf, hiv i `verify_12l reference`;
  3. pełna kopia zapasowa przed wgraniem;
  4. readback i weryfikacja;
  5. `after-flash-props.sh`;
  6. smoke, regresja i pomiary z planów A/B (to, co da się zrobić bez scen właściciela).
