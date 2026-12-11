# Test A/B ostrości v25 — 10.12.2026

## A — PDAF wyłączony (ustawienia po starcie v25)
Ocena właściciela: ostro tylko z bliska. Soczewka pracowała tylko w zakresie DAC 901–981 (bliża), a pełny zakres to 621–1480 (dal = mniejsze DAC). Na dal nie zjechała ani razu.
Windows AF stale czeka na siatkę 14×14, a dostaje 8×8 (`WAIT_ORIGINAL_WINDOW grid=8x8 expectedGrid=14x14`, 22 z 24).

## C — PDAF + RDI + motor (procedura z camera-re12)
- Transport działa: `PDAF_DIVERT used=965 usable=1 rdi=1` (w v22 było used=0).
- Faza NIE dociera do workera: `PDAF_SHADOW` 0, `PDAF_NIPS` 0.
  Prawdopodobna przyczyna: w `af_live_bridge.c` warunek wymaga `af_pd_rdi_layout(w,h)==FULL/WIDE` dla 5344×3744/3008, a aparat pracuje w 4992×3744 → LEGACY → faza odrzucana.
- Soczewka znów tylko 790–976 (bliża).
- Obraz przejaśniony: AEC siedzi na maksimum (`WIN_GAIN_SPLIT requested=32.0 lines=6625` 35 razy, w A 2 razy). Podejrzenie: `pdafall/pdafbottom` (tabela linii PDAF w sensorze) psuje statystyki ekspozycji.

## Stan po teście
Przywrócone ustawienia sprzed testu (pdaf/pdafrdi/pdafall/pdafbottom/pdafmotor=0, pdafprobe=1, pdafdiag=1).

## Do naprawy
1. Geometria PDAF dla 4992×3744 (crop z 5344): dopuścić ten tryb w `af_pd_rdi_layout` z poprawnym offsetem siatki.
2. Ekspozycja z `pdafall/pdafbottom`: zbadać, czy linie PDAF trafiają do statystyk AEC.
3. CAF nie szuka w stronę dali (DAC < 900) przy zmianie sceny — także bez PDAF.
