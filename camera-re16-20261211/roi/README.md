# ROI dotyku w single AF (Lumia 950, windows_af)

Zmieniony plik: `src/af_live_bridge.c` (patch: `patches/01-touch-roi.patch`, `diff -ruN orig src`).

## Przyczyna (plik:linia, numeracja z `orig/`)

Dotyk **dochodzi** do bridge'a przed `begin()` (`talkman_af_set`, type 13: `af_live_bridge.c:353`
ustawia `s->roi_active`/`s->roi`; log pokazuje `touch=1 requested=...`). Problemem jest to, skąd
`begin()` bierze geometrię `g`:

1. `begin()` wysyła `command=1` (reset) – `exchange()` dokłada ROI (`:161-166`, `flags|=1`) – ale
   geometria `g` jest budowana wyłącznie z **odpowiedzi na reset**: `af_geometry_make(&g,&r,...)` (`:290`).
2. Na `command=1` silnik oryginalny (`original_af_worker.c:194` `reset_af()` → `:279`
   `0x48b9d8`) zwraca okno domyślne 55×55% (`560/420/1372/1029`), bo okno wokół ROI
   przeliczane jest dopiero przy pierwszej ramce pomiarowej (`command=2`, RE: `0x48b9d8 → 0x4f62c0 →
   0x4b5434`, `../v2/specs/af-posture-esp-and-tapaf.md`). `s->roi` nie ma w `begin()` żadnego
   wpływu na `g` (log w `:306` drukuje `g` i `s->roi` obok siebie – stąd pozorna „ignorancja").
3. `g` trafia do `af_geometry_config()` → `config_output()` (`:302`), więc **pierwsza konfiguracja BF
   (generation=klatka begin) jest środkowa**. Dopiero po kilku klatkach `WAIT_ORIGINAL_WINDOW`
   pierwsza przyjęta ramka (command 2) daje w odpowiedzi okno dotyku i `:540` loguje
   `ORIGINAL_AF_WINDOW`.

Dowód w `logs/T3-tap.logcat.txt` (pierwszy single, 11:41:40):
- l.5776 `BEGIN mode=single ... ROI=560/420/1372/1029 ... touch=1 requested=1298/568/535/656`
- l.5780-5790 `WAIT_ORIGINAL_WINDOW` (klatki 233-235)
- l.5857 `ORIGINAL_AF_WINDOW frame=237 ROI=1314/568/499/655` (okno dotyku dopiero tu, ~100 ms / 5 klatek później)
- to samo dla pozostałych tapnięć: l.10276→10349 (88/448/499/655), l.14731→14802 (1794/1026/499/655).
- `mode=continuous` ma ROI dotyku już w BEGIN (l.7416), bo CAF startuje po single, gdy silnik ma już
  to okno – stąd wrażenie „dotyk dochodzi za późno / nie do single".

Wniosek: single AF **nie ignoruje** dotyku całkowicie, ale (a) początkowy start (konfiguracja BF,
klatki rozjazdu, pierwszy FV) jest ze środka i (b) w `BEGIN` widać okno środkowe. Hipoteza
„ROI ustawiane po begin" jest **odrzucona** (log: `touch=1` już w `BEGIN`); przyczyna to wyłącznie źródło
`g` w `begin()` (`:290`).

## Zmiana

- Nowa funkcja `af_touch_window()` (przed `find()`): okno Windows **20% × 35%** widoku (DCC 0AEACA05,
  w zgodzie z silnikiem: 499×655 w 2496×1872), wyśrodkowane na prostokącie dotyku (`s->roi` przycięty
  do widoku/viewportu), przesunięte tak, by zmieściło się w kadrze. Format = `af_reply.window`
  (znormalizowany środek + rozmiar, względem sensora).
- `begin()`: dla `!caf` i aktywnego dotyku (`s->roi_active`) nadpisuje `r.window` oknem dotyku **przed**
  `af_geometry_make()` (`:290`). Dalej bez zmian (kwantyzacja do parzystych pikseli, siatka 14×14, `x>=20`).
  Dodatkowy log `ORIGINAL_AF_TOUCH_WINDOW`.
- Decyzja o rozmiarze: zawsze 20×35% (żądanie z HAL ma ~21,4×35%: 535×656), tak jak liczy go silnik –
  dzięki temu okno w BEGIN jest identyczne z tym, które silnik i tak potwierdzi w pierwszej ramce,
  więc nie ma dodatkowego `ORIGINAL_AF_WINDOW`/rekonfiguracji.
- Bez dotyku (`roi_active==0`, albo ROI poza widokiem) i dla CAF: zachowanie jak dotąd.
- Nie ruszono logiki CAF/NIPS retrigger ani `exchange()`.

## Weryfikacja (host)

- `cc -fsyntax-only -m32 -std=gnu11 -Wall -Wextra -Werror` (stuby `android/log.h`,
  `sys/system_properties.h`, `native_modes.h`, `talkman_nvm_check.h`; reszta nagłówków z archiwum projektu):
  OK (z `-Wno-misleading-indentation` (ostrzeżenie gcc dla istniejącego kodu w `:113`; clang Androida go nie zgłasza)).
- Test liczbowy `af_touch_window()` + `af_geometry_make()` na żądaniach z logu:
  `1298/568/535/656 → 1314/568/499/655`, `72/449/535/655 → 88/448/499/655`,
  `1778/1026/534/656 → 1794/1026/499/655` (pixels=1564) – **dokładnie** okna, które silnik zwrócił w
  `ORIGINAL_AF_WINDOW`. Róg `0/0/100/100 → 20/2/479/653` (przycięcie przez istniejące limity x>=20, y>=2),
  prawy-dolny róg mieści się w kadrze, viewport przycięty i dotyk poza widokiem obsłużone.
- Nie uruchamiano buildu Androida ani testu na telefonie.

## Spodziewany log na telefonie

```
ORIGINAL_AF_TOUCH_WINDOW mode=single window=0.6272/0.4786/0.2000/0.3500
ORIGINAL_AF_BEGIN mode=single ... ROI=1314/568/499/655 grid=14x14 pixels=1564 ... touch=1 requested=1298/568/535/656
```
(ROI w `mode=single` = okno dotyku, `pixels=1564`), bez późniejszego `ORIGINAL_AF_WINDOW` przy tym samym
dotyku, a `WAIT_ORIGINAL_WINDOW` jak dotąd 2-4 klatki (reconfig BF). Bez dotyku: `ROI=560/420/1372/1029`.

## Ryzyka

- Okno przy samej krawędzi: silnik może przycinać zamiast przesuwać; wtedy pojawi się jeden
  `ORIGINAL_AF_WINDOW` (samoleczenie, linia `:540`), bez błędu. Wartości bliskie krawędzi niezweryfikowane na urządzeniu.
- Jeśli float z silnika różni się o ≤1 px kwantyzacji, wystąpi jeden dodatkowy `ORIGINAL_AF_WINDOW` – nieszkodliwe.
- Gdy `af_geometry_make()` odrzuci okno, `begin()` zwraca 0 i AF wraca do natywnego (jak dla innych błędów geometrii).
- Zmiana ROI w trakcie single nadal powoduje `restore()` (`ROI-change`, `:350`) – nie dotykane.
- Nie sprawdzono w locie cropped viewport (`persist.camera.talkman.afregions=1`) – tylko test na liczbach.
