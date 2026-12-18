#!/usr/bin/env python3
"""flash_ae.py - E6c cele 2-5: sklada calib/flash-ae.json i .md (AUTO, preflash/main, red-eye, AWB/LSC).
Wejscia: calib/flash-ae-auto.json (auto_flash.py, wyniki emulacji), DCC wlasciciela (parser-port, tylko odczyt). Wszystko co nie potwierdzone -> pole status."""
import json
from pathlib import Path
HERE = Path(__file__).resolve().parent; ROOT = HERE.parent
DCC = Path('$WORK/windows-rear-camera-20261030/parser-port/complete-parameters-0006.json')


def dcc_vals():
    j = json.load(open(DCC)); out = {}
    for ci, c in enumerate(j['components']):
        for f in c['fields']:
            out[(ci, f['name'])] = f.get('value', f.get('values'))
    return out


def main():
    a = json.load(open(ROOT / 'calib' / 'flash-ae-auto.json')); v = dcc_vals()
    g = lambda ci, n: v.get((ci, n))
    r = dict(meta=dict(stage='E6c', core='qccamcore8992.sys SHA-256 3c36766d...389b (MainOS RM-1104)', dcc='0006-hardware_configuration.bin (rear, owner), via parser-port/complete-parameters-0006.json',
                       not_1to1=['wartosci progu AUTO (aec+0x7c0) dla Hill nie sa odczytane z tuningu - tylko wzor i kod; iFlashUseThreshold=250 jako ich zrodlo = HIPOTEZA',
                                 'red-eye: wartosci nie uzyskane', 'FrameTable.* pochodzi z zadania przechwycenia (RichCapture/FnF), nie z tuningu']))
    r['auto'] = dict(
        status='WZOR POTWIERDZONY emulacja oryginalnych funkcji; WARTOSC progu dla egzemplarza: nie odczytana',
        decision_chain=['Nokia ELFS Config (0x53a238): gdy flaga cooldown (ELFS+0x358!=0, +0x35c==0) -> tryb lampy wymuszony na OFF (0x443680(...,1)); inaczej tryb z properties (OFF/AUTO/ON)',
                        'AEC (biblioteka Qualcomm, aec_process_preview_and_video 0x645250): przy led_state==0 i nie-snapshot liczy aec+0x8f80 = aec_get_flash_mode (0x63c518)',
                        'aec_get_flash_mode: stroboskop (aec+0x25c==1; tryb 2 lub AUTO i 0x63cef0) -> 2; LED: tryb ON(2) lub AUTO(1) i 0x63ceb4 -> 1; inaczej 0'],
        led_auto=a['led_auto'], flash_mode_dispatch=a['flash_mode_dispatch'], strobe_xenon=a['strobe_xenon'],
        threshold_source=dict(dcc_iFlashUseThreshold=g(6, 'iFlashUseThreshold'), parsed_by='NIPS 0x45e4a0 (pole +0x12), ELFS Set/GetFlashUseThreshold 0x53ec8c/0x53ecf8 (zapis do ustawien +0x2dc)',
                              hypothesis='prog lux_idx AEC (aec+0x7c0 <- parametry +0xd4e4) odpowiada iFlashUseThreshold=250 (skala lux_idx Qualcomm ~0..500); lancucha DCC->+0xd4e4 nie udalo sie odtworzyc offline (przeszukano 0xd4e4: tylko odczyt w 0x468112 [pola AF, przypadek])',
                              if_hypothesis_true='AUTO wlacza LED gdy lux_idx >= 250 (tabela led_auto, prog 250)'))
    r['red_eye'] = dict(status='NIE UZYSKANE', code='RunSnapShotFlashRedEyeReduction 0x41e2dc: wymaga properties SnapshotFlashRedEyeReduction==1 (0x414972, 0x4158b6) oraz tuning AEC +0x65d8 != 0; wtedy (+0x65dc + 1) impulsow: ConfigureLED(LAMP=3), czekaj +0x65e8 ms, ConfigureLED(OFF=0), czekaj +0x65e0 ms; na koncu 300 ms',
                        pulses_formula='liczba impulsow = tuning+0x65dc + 1 (gdy +0x65dc >= 0), ON = +0x65e8 ms, OFF = +0x65e0 ms, potem 300 ms',
                        why_not='DCC wlasciciela (hardware 21 komponentow, image_processing 21) nie zawiera pol red-eye (zadne z 63+ nazw AEC komponentu 6 ani innych); immediate 0x65d8/0x65dc/0x65e0/0x65e8 wystepuja w kodzie TYLKO w odczycie 0x41e2dc (movw 0x41e352..0x41e36c) - struktura tuningu jest wypelniana blokowo/posrednio (dostawca ITuningDataAlg), nie znaleziono zapisu; wartosci domyslne konstruktora nieznane (NIE zakladac 0 ani wlaczenia)',
                        needed='zdekompilowac implementacje ITuningDataAlg::GetAECTuningParameters (slot 0 interfejsu z 0x43c248 wskazanego przez param_1[0x852]) i jej zrodlo danych, albo odtworzyc NIPS (emulate_nips.py abortuje na PsCreateSystemThread)')
    r['preflash_main'] = dict(
        status='logika i stale potwierdzone; stosunek mocy/ekspozycji preflash:main z tuningu - nie odczytany',
        b_currents='preflash i main uzywaja TYCH SAMYCH pradow B (cache 0x44478a po budzecie baterii przy 1. wywolaniu) - dowod: calib/hill-b-default.json setflash_end_to_end',
        preflash_timeout=a['preflash_timeout'],
        preflash_settle='koniec preflashu: >=4 klatek ORAZ >=3 klatki z luma w tolerancji (|luma - cel| <= aec+0x32c wokol aec+0x328) albo timeout z tabeli; potem 0x6459f8 przechodzi do main',
        led_bias_table=dict(function='aec_process_estimate_led_bias_table 0x63d778', formula='na region: luma_on / (luma_off * 1,03^(idx_exp_on - idx_exp_off)); bias = (ratio-1)*(aec+0x7c8/aec+0x7c4)*aec+0x228 + 1; ograniczenie percentylem aec+0x220 i 12*max (aec+0x224); wynik w aec+0x6240[] (tablica wagi per region) i aec+0x1f8 (flash_high_max)',
                            init_defaults={'+0x1fc enable': 1, '+0x200': 30, '+0x204': 190, '+0x208': 0.1, '+0x20c': 0.2, '+0x210': 15, '+0x214': -20, '+0x218 min_luma': 3, '+0x21c sat_frac': 0.03, '+0x220 percentyl': 0.16, '+0x224 k_cap': 12.0, '+0x228 waga': 1.0, '+0x22c': 50, '+0x234': 50, '+0x238': 140, '+0x23c': 2.0, '+0x240': 5.0},
                            note='stale z aec_set (inicjalizacja biblioteki, ten sam kod u wszystkich egzemplarzy); aec+0x7c4/0x7c8 (moc preflash/main) z parametrow (+0xd4e8) - nie odczytane'),
        frame_table=dict(source='Nips3A.Bracketing.RichCapture/FnF: FrameTable.FlashEnabled, FrameTable.FlashEvShift, EvShift, GainRatio, MotionOptimized (0x4c0bdc, 0x4c0718) - wlasciwosci zadania przechwycenia (Flash-and-No-flash), nie tuning DCC', status='wartosci nie istnieja offline (zalezne od aplikacji/zdarzenia)'),
        caecflash='CAECFlash::CollectLEDOffInformationForPreflash (0x54a660) -> LED OFF, potem CollectLEDOnInformationForPreflash (0x54a798/0x54a840) -> LED ON; AEC zbiera klatki OFF/ON i liczy tablice biasu powyzej')
    r['awb_lsc'] = dict(
        status='czesciowo: wartosci DCC wlasciciela odczytane; wartosci wynikowe AWB/LSC (FlashImpact/FlashRG/FlashBG, scoreFlash) sa WYJSCIAMI w czasie dzialania - brak offline',
        dcc=dict(iFlashDesaturationStrength=g(3, 'iFlashDesaturationStrength'), iFlashColorFaultDesaturationStrength=g(3, 'iFlashColorFaultDesaturationStrength'), iNVMSensFlashCorrection=g(5, 'iNVMSensFlashCorrection'),
                 iNofLSCGrids=g(4, 'iNofLSCGrids'), iCieIlluminants_LSC=g(4, 'iCieIlluminants'), iNVMIlluminantMapIndex=g(4, 'iNVMIlluminantMapIndex'), iNVMDataUsedWithLSC=g(4, 'iNVMDataUsedWithLSC'), iCieIlluminants_CCM=g(3, 'iCieIlluminants')),
        interpretation=dict(flash_desaturation='0 = brak dodatkowego odsycenia przy lampie (ani dla bledu koloru lampy)', nvm_sens_flash_correction='[255,0] = pelna korekta czulosci NVM (255) / 0 - interpretacja pol niepotwierdzona',
                            lsc_tables='8 siatek LSC (20x15) dla iluminantow [6,5,3,18,19,0,20,22]; ID 5 i 22 wystepuja tylko w LSC (nie w CCM [0,3,6,11,18,19,20]) - kandydaci na tablice lampy (HIPOTEZA); NumberOfFlashLSCTables siedzi w blobie LSC.Tuning (186 B, 0x469a10/0x46a124) - nie wyodrebniony'),
        runtime_outputs='R.AWB.FlashImpact/FlashRG/FlashBG (AWB.Results +0x6a4/0x6a8/0x6ac, 0x469a10), LSCA.Output.BestScoreLSC: scoreFlash, interpWghtFlash, ...Ambient (0x46a574) - to wyniki; wejscie od lampy = (RG,BG) mieszanki z KMD (B+0xa4/0xa8, tu: calib/hill-b-default.json achieved_rg/bg)')
    (ROOT / 'calib' / 'flash-ae.json').write_text(json.dumps(r, indent=1, ensure_ascii=False) + '\n')
    L = ['# Lampa Hill: AE/AWB z lampa (E6c) - qccamcore8992.sys (Windows 10 Mobile)', '', '**NIE 1:1 z Windows:** wartosci progu AUTO i red-eye nie odczytane; to co oznaczono HIPOTEZA nie ma dowodu. Wzory potwierdzone wykonaniem oryginalnych funkcji w Unicorn.', '',
         '## 2. AUTO', '', *['* ' + s for s in r['auto']['decision_chain']], '',
         f"* LED AUTO (0x63ceb4): **brak lampy gdy lux_idx < prog i led_state != 1; inaczej lampa**. Emulacja vs wzor: {a['led_auto']['samples']} probek, rozbieznosci {a['led_auto']['emulation_vs_formula_mismatches']}.",
         f"* Dyspozytor 0x63c518: {a['flash_mode_dispatch']['combos']} kombinacji, rozbieznosci {a['flash_mode_dispatch']['mismatches']}.",
         f"* Stroboskop xenon 0x63cef0 (NIE Hill): {a['strobe_xenon']['formula']}; {a['strobe_xenon']['samples']} probek, rozbieznosci {a['strobe_xenon']['mismatches']}.",
         f"* iFlashUseThreshold (DCC) = {g(6,'iFlashUseThreshold')}; hipoteza: = prog lux_idx.", '', '| prog | lux_idx | led_state | lampa |', '|---|---|---|---|']
    for row in a['led_auto']['table_threshold_250']: L.append(f"| {row['threshold']} | {row['lux_idx']} | {row['led_state']} | {'TAK' if row['led_needed'] else 'nie'} |")
    L += ['', '## 4. Preflash vs main', '', r['preflash_main']['b_currents'], '', r['preflash_main']['preflash_settle'], '', '| fps podgladu | timeout po klatkach | s |', '|---|---|---|']
    for t in a['preflash_timeout']['table']: L.append(f"| {t['preview_fps']} | {t['timeout_after_frames']} | {t['timeout_s']} |")
    L += ['', f"Formula: {a['preflash_timeout']['formula']} (emulacja 0x64469c vs wzor: rozbieznosci {a['preflash_timeout']['mismatches']} na 600 przypadkach).", '',
          '## 3. Red-eye', '', f"**{r['red_eye']['status']}.** {r['red_eye']['pulses_formula']}. Powod: {r['red_eye']['why_not']}", '', '## 5. AWB/LSC', '', json.dumps(r['awb_lsc']['dcc'], ensure_ascii=False), '', r['awb_lsc']['interpretation']['lsc_tables']]
    (ROOT / 'calib' / 'flash-ae.md').write_text('\n'.join(L) + '\n')
    print('ok')


if __name__ == '__main__': main()
