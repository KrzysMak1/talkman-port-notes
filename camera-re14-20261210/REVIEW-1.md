# Review RE14 (reviewer Sonnet, 10.12) — do poprawy
Werdykt: przy nativemodes=0 i nativepdaf=0 zachowanie niezmienione (zachować to!).
1. [WAŻNE] winmodes_native.inc install_native_modes: memcpy(native_regs[i],…,size*8) bez sprawdzenia size>256 (bufor 256) i bez sprawdzenia slave.sensor=="mot_imx230" jak w install_dpcm_modes; tabela donor=0 też niesprawdzana. Dodać oba warunki, przy błędzie NATIVEMODES_REJECT bez zmian w pamięci.
2. [WAŻNE] QCamera3HWI.cpp ~1516: HAL uznaje zdjęcie za natywne tylko dla 5344x3008/4992x3744, a selektor (winmodes_policy.h win_native_dcc) przenosi też inne 4:3/16:9 (np. 4000x3000) → ARC aktywny przy natywnym trybie. Plus HAL i AF patrzą tylko na property, nie na native_modes_installed (gdy REJECT, HAL już porzucił ARC). Jeden wspólny predykat rozmiaru po obu stronach i bramka na flagę instalacji (np. property ustawiane przez wrapper po udanej instalacji albo inny pewny kanał).
3. [SPRAWDZIĆ] winmodes_native.inc zapisuje 0x3121=1 we wszystkich tablicach natywnych także przy nativepdaf=0. Jeśli donor ma 0 — pisać tylko przy phase=1 (albo udowodnij z DCC, że Windows ma 1 zawsze, i opisz).
4. [DIAG] af_pdaf.h af_pd_native_geometry: dodać jednorazowy log ważności komórek siatki (komórki poza obszarem PD).
5. [NIT] af_lens_command.h / af_live_bridge.c move(): odwrotność DAC nadal /1000, a wprost /999 — ujednolicić.
6. [NIT] original_af_worker.c:67-69 PDAF_SHADOW liczy defocus geometrią Clark dla układów natywnych — użyć natywnej geometrii.
7. [NIT] move() czyta nativepdaf na żywo zamiast s->native_pdaf z otwarcia — użyć zbuforowanej wartości.
Po poprawkach: zaktualizować patches/ (jedna łata lub 02-review-fixes.patch), README (sekcja Review), rerun tests/offline.sh + clang -fsyntax-only, verification.txt.
