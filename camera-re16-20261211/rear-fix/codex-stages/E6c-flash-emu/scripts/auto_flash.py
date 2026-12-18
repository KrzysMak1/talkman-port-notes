#!/usr/bin/env python3
"""auto_flash.py - E6c cele 2 i 4: decyzja AUTO lampy (qccamcore AEC) i timeout preflashu - wzory wyprowadzone z dekompilacji,
POTWIERDZONE wykonaniem ORYGINALNYCH funkcji (0x63ceb4, 0x63cef0, 0x63c518, 0x63c0ec, 0x64469c) w Unicorn na syntetycznej strukturze AEC.
Wynik: calib/flash-ae-auto.json (sklejany do flash-ae.json przez flash_ae.py)."""
import json, random, struct, sys
from pathlib import Path
sys.path.insert(0, str(Path(__file__).resolve().parent))
from core_emu import *

OUT = Path(__file__).resolve().parent.parent / 'calib' / 'flash-ae-auto.json'
F32 = lambda x: struct.unpack('<f', struct.pack('<f', x))[0]


def mk():
    c = Core(); aec = c.alloc(0x9700); tbl = c.alloc(0x15e0); c.w32(aec + 0x2a4, tbl)
    return c, aec, tbl


def wf(c, a, v): c.uc.mem_write(a, struct.pack('<f', v))
def wh(c, a, v): c.uc.mem_write(a, struct.pack('<H', v))


def led_auto_py(thr, lux, led_state): return 0 if (F32(lux) < F32(float(thr)) and led_state != 1) else 1   # 0x63ceb4: return 0 gdy lux_idx < prog i led_state != 1


def flash_mode_py(strobe_en, strobe_mode, strobe_need, led_mode, led_need):
    if strobe_en == 1 and (strobe_mode == 2 or (strobe_mode == 1 and strobe_need)): return 2
    if led_mode == 2 or (led_mode == 1 and led_need): return 1
    return 0


def main():
    c, aec, tbl = mk(); res = {}
    # --- (A) LED AUTO: 0x63ceb4 (prog lux_idx aec+0x7c0 vs lux_idx aec+0x80e0)
    rows = []; bad = 0
    for thr in (150, 250, 350):
        for lux in (0, 100, 200, 249, 250, 251, 260, 300, 400, 500):
            for st in (0, 1):
                wh(c, aec + 0x7c0, thr); wf(c, aec + 0x80e0, float(lux)); c.w32(aec + 0x244, st)
                r = c.call(0x63ceb4, aec); p = led_auto_py(thr, lux, st); bad += (r != p)
                rows.append(dict(threshold=thr, lux_idx=lux, led_state=st, led_needed=r))
    res['led_auto'] = dict(formula='aec_get_flash_mode (0x63c518): LED=ON(2) -> blysk; LED=AUTO(1) -> blysk gdy 0x63ceb4: NIE(lux_idx < prog_lux_idx AND led_state != 1). Czyli AUTO wlacza lampe gdy lux_idx >= prog (ciemniej niz prog); w trakcie preflashu (led_state=1) zawsze TAK.',
                           fields='aec+0x80e0 = lux_idx (float, 0x640f64/0x64054c, im wyzszy tym ciemniej), aec+0x7c0 = prog lux_idx (u16, z tuningu: pole +0xd4e4 struktury parametrow AEC), aec+0x244 = led_state (0 OFF,1 preflash), aec+0x248 = tryb LED (0 OFF,1 AUTO,2 ON,3 torch)',
                           emulation_vs_formula_mismatches=bad, samples=len(rows), table_threshold_250=[r for r in rows if r['threshold'] == 250 and r['led_state'] == 0])
    # --- (B) aec_get_flash_mode 0x63c518 - wszystkie kombinacje trybow
    bad = 0; fm = []
    for sen in (0, 1):
        for sm in (0, 1, 2):
            for lm in (0, 1, 2, 3):
                for sneed in (0, 1):
                    for lneed in (0, 1):
                        # ustaw: strobe_needed przez 0x63cef0 (sneed) i led_needed przez 0x63ceb4 (lneed)
                        wh(c, aec + 0x7c0, 250); wf(c, aec + 0x80e0, 400.0 if lneed else 100.0); c.w32(aec + 0x244, 0)
                        c.uc.mem_write(aec + 0x25c, bytes([sen])); c.w32(aec + 0x270, sm); c.w32(aec + 0x248, lm)
                        c.uc.mem_write(tbl, struct.pack('<HHI', 256, 0, 100)); c.w32(aec + 0x338c, 2000); c.w32(aec + 0x337c, 30 * 256); c.w32(aec + 0x3380, 15 * 256)
                        c.w32(aec + 0x2dc, 40000 if sneed else 1); wf(c, aec + 0x2e0, 1.0)
                        r = c.call(0x63c518, aec); p = flash_mode_py(sen, sm, sneed, lm, lneed); bad += (r != p)
    res['flash_mode_dispatch'] = dict(mismatches=bad, combos=2 * 3 * 4 * 2 * 2, meaning='wynik 2 = stroboskop (xenon), 1 = LED, 0 = brak; Hill = LED => liczy sie galaz LED (0x63ceb4)')
    # --- (C) wzor stroboskopu (xenon, 0x63cef0) - NIE dotyczy Hill, dla kompletnosci (400 probek)
    bad = 0; n = 0; one = 0
    random.seed(5)
    for _ in range(400):
        a = dict(lines_per_frame=random.choice([2000, 3000, 4000]), preview_fps_q8=random.choice([30 * 256, 24 * 256, 15 * 256]), snap_fps_q8=random.choice([15 * 256, 10 * 256, 30 * 256, 7 * 256]),
                 gain0_q8=random.choice([256, 250, 512]), cur_lines=random.randint(50, 40000), cur_gain=random.choice([1.0, 1.5, 2, 4, 8, 16]))
        c.uc.mem_write(tbl, struct.pack('<HHI', a['gain0_q8'], 0, 100)); c.w32(aec + 0x338c, a['lines_per_frame']); c.w32(aec + 0x337c, a['preview_fps_q8']); c.w32(aec + 0x3380, a['snap_fps_q8'])
        c.w32(aec + 0x2dc, a['cur_lines']); wf(c, aec + 0x2e0, a['cur_gain'])
        r = c.call(0x63cef0, aec); p = strobe_py(a)[0]; n += 1; one += r; bad += (r != p)
    res['strobe_xenon'] = dict(formula='1 gdy (g0_q8/snap_fps_q8) <= (cur_lines*256/(lines_per_frame*preview_fps_q8)) * cur_gain; g0 = pierwsza pozycja tabeli ekspozycji (aec+0x2a4)', mismatches=bad, samples=n, ones=one,
                               note='Hill to LED, nie xenon: galaz stroboskopu wymaga aec+0x25c==1 (SetFlashType strobe) - nie dotyczy lampy Hill')
    # --- (D) timeout preflashu 0x64469c: x = aec_get_preview_fps (0x63c0ec); timeout gdy fps*1.5+3 < licznik_klatek (aec+0x80e8) i (klatki<4 lub ustalone<3)
    tl = []; bad = 0
    ahook = {'n': 0}
    # hook na 0x6459f8 (zatrzymanie preflashu) i 0x559c9c (atrapa)
    def hook(uc, addr, size, ud):
        if addr == 0x6459f8: ahook['n'] += 1; uc.reg_write(UC_ARM_REG_PC, uc.reg_read(UC_ARM_REG_LR) & ~1 | 0) if False else None
    c2, aec2, tbl2 = mk()
    for a_ in (0x6459f8, 0x559c9c):
        c2.uc.mem_write(a_, b'\x70\x47')                        # bx lr: atrapa (zlicz wywolania przez hook)
    c2.uc.hook_add(UC_HOOK_CODE, hook, begin=0x6459f8, end=0x6459f8)
    for fps in (30, 24, 15, 10, 7.5):
        first = None
        for frames in range(0, 120):
            for settled in (0,):
                ahook['n'] = 0
                c2.w32(aec2 + 0x244, 1); c2.w32(aec2 + 0x80c0, settled); c2.w32(aec2 + 0x80e8, frames)
                c2.w32(aec2 + 0x338c, 2000); c2.w32(aec2 + 0x337c, int(fps * 256)); c2.w32(aec2 + 0x2dc, 1)      # cur_lines < lines_per_frame -> fps = fps_q8/256
                c2.uc.mem_write(aec2 + 0x362c, b'\x00'); c2.w32(aec2 + 0x80f0, 0)
                c2.call(0x64469c, aec2)
                fired = ahook['n'] > 0
                pred = (frames < 4 or settled < 3) and (F32(F32(fps) * 1.5 + 3) < frames) or (not (frames < 4 or settled < 3))
                bad += (fired != pred)
                if fired and first is None: first = frames
        tl.append(dict(preview_fps=fps, timeout_after_frames=first, timeout_s=round(first / fps, 2) if first else None))
    res['preflash_timeout'] = dict(formula='aec_process_check_luma_settle (0x64469c): przy led_state=1 preflash konczy sie gdy (>=4 klatek i >=3 klatki z luma w tolerancji) ALBO timeout: licznik_klatek > 1,5*fps_preview + 3 ("LED pre-flash timeout!"); x z 0x63c0ec = aec_get_preview_fps = fps (gdy czas ekspozycji <= klatka) lub fps*linie_na_klatke/linie_ekspozycji',
                                   mismatches=bad, table=tl)
    res['cooldown'] = dict(source='NokiaElfsPlugIn Config (0x53a238): gdy ELFS+0x358 != 0 i +0x35c == 0 -> log "Flash is in cooldown mode. Config Flash to Forced off!" i SetFlashMode(1 = Forced Off) (0x443680)',
                           note='flaga cooldown ustawiana poza tym kodem (termika/licznik lampy); sterownik KMD ma wlasne wiadro 420 ms/14,8 s (E6b)')
    OUT.write_text(json.dumps(res, indent=1, ensure_ascii=False) + '\n')
    print('led_auto mism', res['led_auto']['emulation_vs_formula_mismatches'], '| dispatch', res['flash_mode_dispatch']['mismatches'], '| strobe', res['strobe_xenon']['mismatches'], '| timeout', res['preflash_timeout']['mismatches'])
    print(tl)


if __name__ == '__main__': main()
