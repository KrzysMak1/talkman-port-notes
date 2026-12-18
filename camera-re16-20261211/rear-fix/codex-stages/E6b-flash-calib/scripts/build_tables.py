#!/usr/bin/env python3
"""build_tables.py - E6b: sklada calib/hill-windows.json i hill-windows.md z (a) emulacji oryginalnego qccamflash8992.sys
(hill_emu.py: torch, SetFlash, budzet baterii, termika), (b) stalych odczytanych z dekompilacji, (c) danych wlasciciela (DFC/DCC/ACPI).
Tylko WARTOSCI i fakty - bez kodu Microsoft."""
import json, sys
from pathlib import Path
sys.path.insert(0, str(Path(__file__).resolve().parent))
from hill_emu import *
import run_grid

ROOT = Path(__file__).resolve().parent.parent
OUT_J, OUT_M = ROOT / 'calib' / 'hill-windows.json', ROOT / 'calib' / 'hill-windows.md'


def flash_regs(counts, mode=2, phase=3, power=100, time_us=40000, nvm_nibble=4):
    mA = tuple(c * 50 for c in counts)
    e = run_grid.fresh(mA)
    e.storage_put(0x0c, nvm_nibble)
    e.w8(D['cached'], 1)
    for k, c in zip(('cur_a', 'cur_b', 'cur_c'), counts): e.w8(D[k], c)
    r = run_grid.setflash(e, mode, phase, power, time_us)
    return {a[2:]: b[2:] for a, b in r['writes']}, r['logs']


def main():
    j = {'meta': {}, 'encoding': {}, 'torch': {}, 'flash': {}, 'limits': {}, 'timer': {}, 'pulse': {}, 'droop_reg06': {},
         'battery_budget': {}, 'thermal': {}, 'b_algorithm': {}, 'nvm': {}, 'dfc': {}, 'registry_acpi': {}, 'dcc': {}, 'logic': {}, 'e6_comparison': {}}
    j['meta'] = {
        'etap': 'E6b-flash-calib', 'data': '2026-12-17',
        'zrodlo': 'qccamflash8992.sys z MainOS RM-1104 (build 15254.603), SHA-256 ' + SYS_SHA256,
        'metoda': 'dezasemblacja + dekompilacja Ghidra 12.2 + wykonanie oryginalnego kodu ARM Thumb-2 w Unicorn (scripts/hill_emu.py)',
        'uwaga': 'Wartosci to fakty o kodzie Windows. Zadna nie jest zmierzona na sprzecie w tym etapie. Mapa rejestrow ukladu: hraj9258 (E6).'}
    j['encoding'] = {
        'wniosek': 'Rejestry pradu 02..04 sa POLAMI ROZDZIELONYMI: bity [7:5] = poziom TORCH (0..7), bity [4:0] = prad blysku w jednostkach 50 mA. '
                   'Windows w torch pisze 0xC0 (poziom 6, licznik 0), w blysku pisze sam licznik (poziom 0). Stad rozbieznosc z pomiarem hraj9258 (wartosci 0..0x18 w trybie torch = poziom 0 = brak swiatla).',
        'dowod_windows': ['0x409a00: torch -> 02=03=04=0xC0, 05=0x19, 06=07=0, 08=0x06 (wykonane w emulacji dla mocy 1,100)',
                          '0x409b10: blysk -> 02..04 = (mA B)/50 (0x40859c: /0x32), brak przesuniec/masek; 0x405aac/0x405b34 zapisuja bajty bez transformacji (zbuforowane i wyslane jako ciag 02..08)',
                          '0x408504: limit 0x18 na LED i 0x30 lacznie (suma <= 2400 mA)'],
        'status': 'KOD WINDOWS: potwierdzony emulacja. SEMANTYKA SPRZETOWA pola [4:0] w trybie blysku (08=0xE7, 05=0xD9): NIEZWERYFIKOWANA na tym egzemplarzu. '
                  'Niezalezne dojscie do tego samego rozkladu pol: zachowana kopia biblioteki hraj9258 (camera-community-refs-20261204/hraj9258_android_device_msft_talkman/camera/sensors/imx230/flash_lib_hill.c, komentarz "SPLIT FIELDS"), '
                  'ktora tez opisuje, ze blysk z zapelnionym licznikiem konczyl sie przerwaniem do standby po ok. 15 ms (zapad VPH) - zgodne z budzetem baterii Windows.',
        'korekta_hraj': 'Biblioteka hraj9258 zapisuje rowniez rejestry ukladu 0x1e/0x1f/0x20 = licznik*5. W Windows 0x406c9c to MAGAZYN TELEMETRII sterownika (nie I2C): '
                        'zapisy (0,0x1e..0x20) trafiaja do pamieci, a faktyczny zapis I2C obejmuje tylko 02..08. To prawdopodobny blad dekodowania po stronie hraj9258 (nasz wariant E6 tej biblioteki nie uzywa).'}
    # torch
    tor = []
    for p in (0, 1, 50, 100):
        e = run_grid.fresh(); e.writes.clear(); e.call(F['hill_torch'], (p,))
        tor.append({'power': p, 'zapisy': {f'{r:02x}': f'{v:02x}' for r, v in e.writes}})
    j['torch'] = {'funkcja': '0x409a00 (slot DAT_00444970, "assist/torch")', 'tabela': tor,
                  'opis': 'moc > 0 -> zawsze 02..04=0xC0 (poziom 6), 05=0x19, 06=0, 07=0, 08=0x06; moc <= 0 -> 08=0x03. Moc NIE skaluje pradu.',
                  'poziom_wzgledny_hraj': 'hraj9258 zmierzyl wzgledna jasnosc: poziom 0/1/2/4/7 = 3292/197/127/77/20 linii AEC (mniej = jasniej). Poziom 6 nie byl mierzony. '
                                          'Poziom 6 jest jasniejszy od poziomu 4 (torch hraj) i od poziomow E6 (1 i 2).'}
    # flash przyklady
    ex = {}
    for name, counts in (('1/1/1 (150 mA lacznie)', (1, 1, 1)), ('2/2/2 (300 mA)', (2, 2, 2)), ('8/8/8 (1200 mA)', (8, 8, 8)),
                         ('16/16/16 (2400 mA, limit)', (16, 16, 16)), ('24/24/0 (2400 mA, limit)', (24, 24, 0)), ('25/0/0 (>0x18: odrzucone)', (25, 0, 0)),
                         ('17/17/17 (2550 mA > 0x30: odrzucone)', (17, 17, 17))):
        regs, logs = flash_regs(counts, phase=4)
        regs_pre, _ = flash_regs(counts, phase=2)
        ex[name] = {'main_flash(faza4)': regs or None, 'preflash_nr1(faza2)': regs_pre or None, 'komunikat': logs[-2:] if not regs else ''}
    j['flash'] = {
        'funkcja': '0x409b10 (slot DAT_00444974, SetFlash). Wywolanie z dispatchera 0x4053a4: (1, tryb=2|3, faza=2|3|4, moc, czas_us, ...)',
        'argumenty_hill': {'L0': '1 (stala z dispatchera)', 'L1': 'tryb: 2 normalny, 3 HighPower (tylko limit czasu)', 'L2': 'faza: 2 = preflash nr 1 (PreFlashIndex 1: pomiar baterii + rozwiazanie B), 3 = kolejne preflashe (indeks >=2), 4 = MAIN FLASH (stan 3)', 'L3': 'moc % (tylko test >0, inaczej OFF)',
                           'L4': 'czas us (po normalizacji +4000 us)', 'L5,L6': 'p[0xb],p[0xc] = cel (rg,bg) dla algorytmu B w fazie 2'},
        'rejestry': {'02..04': '(prad_B_mA/50) per kanal - z B-struct +0x9c(02), +0xa0(03), +0x98(04); po korekcie budzetu baterii', '05': '0xD9 z dispatchera (0x19/0xD9/0x99 dla L0=0/1/2)',
                     '06': 'kompensacja VPH: baza 0x58/0x60/0x68 (tylko faza 2, modul NVM nibble 4, brak flagi bledu) | stopien 0/2/4/6 wg sumy mA', '07': 'kod timera (ms-4)/4+1, 0 jesli ms<5, max 0x1f',
                     '08': '0xE7 normalnie (0x07 gdy flaga bledu 0x1b)', 'kolejnosc': '02,03,04,05,06,07,08 jednym ciagiem (0x405b34), potem brak odczytu zwrotnego'},
        'przyklady_licznik_na_LED': ex}
    j['limits'] = {'prad_na_LED': {'licznik_max': 24, 'mA': 1200, 'adres': '0x408504'}, 'suma': {'licznik_max': 48, 'mA': 2400, 'adres': '0x408504'},
                   'moc_logiczna_max': 100, 'moc_>100': 'odrzucone (0x40756c, inny walidator ogolny)', 'jednostka_licznika_mA': 50}
    # timer
    t = {}
    for ms in (4, 5, 8, 10, 14, 24, 44, 84, 124, 127, 128, 200):
        code = 0 if ms < 5 else (min(((ms - 4) // 4) + 1, 0x1f) if ms < 0x80 else 0x1f)
        t[str(ms)] = f'0x{code:02x}'
    j['timer'] = {'formula': 'ms<5 -> 0; ms<128 -> (ms-4)/4+1; ms>=128 -> 0x1f (0x408450)', 'ms_do_kod': t, 'uwaga': 'rejestr 07 w tych flow Windows dostaje czesto 0: p[0xb] = 0 (rdzen nie ustawia +0x348), wiec czas z L4 po normalizacji'}
    # pulse normalisation
    pn = []
    for mode in (2, 3):
        for tus in (-1, 0, 999, 4000, 10000, 40000, 80000, 130000):
            e = run_grid.fresh((800, 800, 800)); e.w8(D['cached'], 1)
            for k in ('cur_a', 'cur_b', 'cur_c'): e.w8(D[k], 16)
            r = run_grid.setflash(e, mode, 4, 100, tus)
            w = {a[2:]: b[2:] for a, b in r['writes']}
            pn.append({'tryb': mode, 'wejscie_us': tus, 'reg07': w.get('07'), 'odrzucone': not w})
    j['pulse'] = {'zasady': 'normalny: -1 lub >80000 -> 80000; <4000 -> 4000; HighPower: -1 lub moc 0 -> odrzucone, >40000 -> 40000, <4000 -> 4000; po tym +4000 us (0x408474)',
                  'DFC_sekcja7': 'rekordy (1,10,100,80000) i (2,14,100,40000) w 06002000.dfc: zgodne z limitami 80 ms / 40 ms', 'tabela': pn}
    j['droop_reg06'] = {'stopnie_wg_sumy_mA': {'<=1750': '0x00', '1751..1900': '0x02', '1901..2050': '0x04', '>2050': '0x06', '<=250': '0x00 (bez bazy)'},
                        'baza_0x58_0x60_0x68': 'Tylko w fazie 2 (pierwszy preflash), gdy modul NVM (magazyn 0x0c) ma nibble 4 i brak flagi bledu 0x1b; wartosc z rejestru '
                                               '\\Registry\\Machine\\Software\\OEM\\MMO\\Camera\\RFF "Module": 0x25->0x60, 0x26->0x68, brak/inne->0x58 (klucz RFF NIE istnieje w obrazie)',
                        'przyklad': '3x16 (2400 mA): preflash nr 1 (faza 2) -> 0x5E (= wartosc "droop" hraj9258), main flash (faza 4) -> 0x06'}
    # budzet baterii
    bud = []
    for hn, hist in (('brak historii', None), ('20x500 mA', [500] * 20), ('20x1500 mA', [1500] * 20), ('20x3000 mA', [3000] * 20), ('20x5000 mA', [5000] * 20)):
        for counts in ((16, 16, 16), (8, 8, 8)):
            e = run_grid.fresh(tuple(c * 50 for c in counts), history=hist)
            r = run_grid.setflash(e, 2, 4, 100, 40000)
            bud.append({'historia_obciazenia': hn, 'licznik_B': counts, 'zapisy': {a[2:]: b[2:] for a, b in r['writes']} or 'ODRZUCONE (brak zapisow)'})
    j['battery_budget'] = {'funkcja': '0x40967c (+0x409838), probki z fuel gauge przez 0x4095a8 w fazie 2', 'zasada': [
        'moc wejsciowa = suma*50 mA * 1.1 (klasa platformy 0x14 = MSM8992) lub * 4/3',
        'limit 4400 (0x1130), 4600 (0x11f8) gdy historia pelna (20 probek)', 'maks. obciazenie historii >= 5000 -> blysk ZABLOKOWANY (kod 7)',
        'brak historii (tuz po starcie) -> twardy fallback 250 mA lacznie (kod 4)', 'przekroczenie -> zmniejszenie pradow proporcjonalnie (0x409838); jesli nadwyzka > moc lub wynik < 250 mA -> 250 mA'],
        'tabela_emulacji': bud, 'uwaga': 'Wartosci probek historii sa wejsciem testowym; realne probki daje fuel gauge baterii w telefonie.'}
    thermal = json.load(open(ROOT / 'calib' / 'hill-thermal.json'))
    j['thermal'] = {'funkcja': '0x406b1c wywolywane z (0x1a4=420 ms, 0x36b0=14000 ms)', 'zasada': 'przeciekajace wiadro: kazdy event (preflash faza 2/3 lub main flash faza 4) dodaje 420 ms, wyciek 1:1 z czasem; blokada gdy load > 14000+800 ms, kara +1600 ms. '
                    'Wywolanie informacyjne (0,0,0) uzywa progu 800 ms.', 'serie_zdjec': thermal,
                    'porownanie_E6': 'E6 (msm_flash_hill.c) limituje 800 ms / kara 1600 ms czyli znacznie ostrzej niz Windows w SetFlash. To bezpieczniej: NIE luzowac bez pomiaru temperatury.'}
    d = json.load(open(ROOT / 'calib' / 'hill-nvm-default.json'))
    j['nvm'] = {'zrodlo': 'NVM jest w UKLADZIE HILL (64 B, 4 strony x 16 B), NIE w NVM modulu kamery. Odczyt 0x408878.',
                'protokol_odczytu': ['zapis 08=0x05 (tryb komend)', 'zapis 0a=start, 0b=koniec (0x10..0x1f, 0x20..0x2f, 0x30..0x3f, 0x40..0x4f)', 'zapis 0d=0xA7 (start)', 'poll 0x0e bit3=0 (zajety), bity[2:0]=blad', 'odczyt 16 B od rej. 0x10', 'na koniec 08=0x03 (0x409f44)'],
                'domyslny_NVM_gdy_odczyt_zawiedzie_hex': d['default_nvm_hex'], 'nibble_modulu': 'bajt[1]&0xF == 4 wymagane dla Hill (0x4089f4)',
                'zawartosc': 'widma 3 LED (part_spectrum, 0x1b8/600 probek), u16 [bajty 7-12]/10 -> 155/133/115 na rekord; DFC wybierane z id ukladu: "06002000".',
                'dane_wlasciciela': 'NIEDOSTEPNE offline: NVM ukladu Hill wlasciciela nie zostal nigdy zrzucony (Clark v21: /pds/camera/ledcal/rear ENOENT). NVM sensora (768 B, camera-feature-restore/rear-nvm-readonly) nie zawiera danych lampy - sterownik lampy go nie czyta.'}
    j['b_algorithm'] = {'rola': 'algorytm B = optymalizator widmowy (siatka 21^3 poziomow pradu LED, 401 probek widma 380-780 nm, 25 kanalow) z widm NVM wylicza prady 3 LED (mA) i (RG,BG) mieszanki; adresy 0x42ba28 (konstruktor), 0x42c034, 0x41338c, 0x42dcfc (rozwiazanie na cel (rg,bg), wolane w fazie 2)',
                        'wynik_emulacji': 'Inicjalizacja B wykonuje sie w emulacji (ok. 100 s, domyslny NVM; log "initialized B algorithm"), ale tablice rozwiazania (B+0x5c) pozostaja puste, wiec 0x42dcfc nie daje pradow. NIE odtworzone.',
                        'konsekwencja': 'Prady mieszanki (mA/LED) dla egzemplarza wlasciciela NIE sa znane. Windows liczy je per egzemplarz z NVM; jedyne twarde fakty: limity 1200/2400 mA, krok 50 mA.'}
    j['dfc'] = {'plik': '06002000.dfc (1346 B) - nazwa z ID ukladu (0x16 -> "06"), kopia obok .sys; FE000700.dfc to PMIC', 'sekcje': 'tag3: widmo (400 x u16, szczyt 32768) | tag5: tabela 100 slow 1000..40000 (krok 400) + ogon (40,5) | tag7: rekordy (1,10,100,80000),(2,14,100,40000) | tag8: (275,1600,60,128,128,128,128,256,256) | tag9: (40,67,75,54)',
                'status': 'Uzycie tag5/8/9 przez qccamcore (tablice ekspozycji z lampa, wagi) nie rozstrzygniete w tym etapie.'}
    j['registry_acpi'] = {'rejestr': {'czytane_przez_sterownik': ['\\Registry\\Machine\\Software\\OEM\\MMO\\Camera\\RFF: "Module" (u8), "PMICType", "CustomSetting1"'], 'RFF_w_obrazie': 'BRAK klucza (w SOFTWARE jest tylko Barc, FFC, RFC, tertiary, TFF) -> wartosci domyslne (Module=0 -> baza 0x58)',
                                    'SYSTEM': 'qcFlash/qcFlashTertiary: tylko puste Parameters (brak prądow/limitow/termiki w rejestrze)'},
                          'INF': 'brak: \\Windows\\System32\\DriverStore w MainOS jest pusty; obok .sys leza tylko 06002000.dfc i FE000700.dfc',
                          'ACPI': 'PLAT: DSDT (172 416 B, QCOMM) i SSDT MMO 4736 B. Urzadzenie FLSH: _HID QCOM244B, _UID 0x19, _DEP CAMF/CAMS/PEP0, _CRS puste (tylko znacznik konca) - '
                                  'brak GPIO/I2C/pradow/limitow. FLHT (QCOM244C, _DEP CAMT/PEP0/FLSH) ma 4 GPIO przez PM02 (dioda IR/tertiary). SSDT MMO bez wpisow lampy.'}
    j['dcc'] = {'plik': 'windows-rear.dcc (0006-hardware_configuration.bin, parser-port)', 'NIPS': {'iFlashUseThreshold': 250, 'iFlashDesaturationStrength': 0, 'iFlashColorFaultDesaturationStrength': 0, 'iNVMSensFlashCorrection': [255, 0]},
                'powiazane_AEC_still': {'iExpTimeUpperLimit_Still_ms': 300, 'iExpTimeUpperLimit_StillSports': 66, 'iExpTimeUpperLimit_StillStatic': 500, 'iExpTimeUpperLimitNightMode_Still': 1000, 'iNoiseSafeAG_Lo/Hi_Still': [1024, 2048], 'iMaxFeasibleAG_Still': 2048, 'iBlurSafeHigh/Mid/Low_Still': [50, 50, 40], 'iAutoModeExposure': 90},
                'odczyt_w_rdzeniu': 'qccamcore 0x45e4a0 (NIPS AEC tuning), 0x53ec8c/0x53ecf8 Set/GetFlashUseThreshold (ELFS), 0x54361c (AWB: "Flash, Sensitivity/Thresholds")',
                'status': 'Wzor progu AUTO (jak iFlashUseThreshold=250 wchodzi w decyzje) NIE wyprowadzony; ustalono tylko miejsce odczytu i wartosc.'}
    j['logic'] = {
        'AUTO': 'bFlashRequired z NIPS AEC (iFlashUseThreshold=250); pole ctl "bFlashRequired" 0x40d240; aec_process_strobe_needed 0x63cef0 (porownanie ekspozycji wymaganej z granica); w ELFS 0x53a238: stan cooldown -> wymuszony OFF',
        'przedblysk': 'OnStartPreflash 0x41638c, OnStartOfFrame 0x415500 (stan 2 -> 0x416148 dla LED typu 3/4, 0x416280 dla typu 2); AEC: CAECFlash 0x54a660/0x54a798/0x54a840 (zbieranie LED OFF i ON), timeout "LED pre-flash timeout" 0x64469c (luma nie ustabilizowana: exp_index lub licznik)',
        'synchronizacja': 'Sterownik lampy dostaje tabele "QC flash bracketing" (IOCTL 0xf, 0x230 B) i wstawia komendy LED do kolejki asynchronicznej sensora per klatka (CameraWhiteLEDFlash.c: InsertBrackettingMultiAsyncCmds); callback SOF 0x40502c przelacza ON/OFF co klatke. Rdzen: GetFlashBracketingInfo 0x41fac4 (nTotalDelay, nVFEFramesToSkip, nFlashFramesOn).',
        'czerwone_oczy': 'RunSnapShotFlashRedEyeReduction 0x41e2dc: pobiera z tuningu AEC (offsety +0x65d8 wlacz, +0x65dc liczba, +0x65e8 czas ON, +0x65e0 czas OFF [ms]) i wykonuje (liczba+1) impulsow LED ON/OFF, po nich opoznienie 300 ms. Wartosci tuningu wlasciciela NIE wyciagniete (pola bez nazw w zrzucie parser-port).',
        'wynik_do_AWB': 'KMD zwraca w SetFlashResults (RG,BG) mieszanki jako int (+0xa4,+0xa8 B-struct, przez 0x409dc0 case 5); AWB: R.AWB.FlashImpact/FlashRG/FlashBG 0x447cf8; LSC: NumberOfFlashLSCTables, scoreFlash 0x46a574'}
    j['e6_comparison'] = {'E6_domyslnie': {'LOW': 'poziom 1 (02..04=0x20), 05=0x19, 06=07=0, 08=0x06', 'HIGH': 'poziom 2 (0x40), j.w.', 'tryb': 'torch (nie flash), watchdog 60 s, 800/1600 ms budzet'},
                          'hraj9258_zmierzone_wzgledne_linie_AEC': {'poziom0': 3292, 'poziom1': 197, 'poziom2': 127, 'poziom4': 77, 'poziom7': 20},
                          'Windows_torch': 'poziom 6 (0xC0) - JASNIEJSZY niz domyslne E6 (1,2) i niz torch hraj (4); NIEZMIERZONY',
                          'Windows_flash': 'licznik 50 mA/LED do 1200/2400 mA, 08=0xE7: NIEZWERYFIKOWANY sprzetowo; hraj9258 raportuje przerwanie blysku po ok. 15 ms przy licznikach z mocy (zapad VPH)',
                          'bezpieczenstwo': 'Domyslne poziomy E6 NIE zostaly podniesione. Profile Windows tylko przez TALKMAN_HILL_PROFILE + TALKMAN_HILL_WINDOWS_ACK=1 (lancuch budowy DTB).'}
    OUT_J.write_text(json.dumps(j, indent=1, ensure_ascii=False))
    print('zapisano', OUT_J)
    # markdown
    md = ['# Hill (qccamflash8992.sys) - tabele z Windows 10 Mobile (E6b)', '',
          'Wygenerowane przez `scripts/build_tables.py` z emulacji oryginalnego sterownika (Unicorn). Pełny zapis: `hill-windows.json`. Siatka 1176 wejść: `hill-grid.json`.',
          '**Status: wartości z kodu Windows. Żadna nie jest zmierzona na sprzęcie w tym etapie.**', '',
          '## 1. Kodowanie prądu (rozstrzygnięcie)', '', j['encoding']['wniosek'], '', '| Ścieżka | 02..04 | 05 | 06 | 07 | 08 |', '|---|---|---|---|---|---|',
          '| Windows torch (moc>0) 0x409a00 | 0xC0 x3 (poziom 6) | 0x19 | 0 | 0 | 0x06 |',
          '| Windows OFF | - | - | - | - | 0x03 |',
          '| Windows main flash 0x409b10 (przykład 3x16, faza 4) | 0x10 x3 (800 mA/LED) | 0xD9 | 0x06 | wg czasu (np. 40 ms -> 0x0b) | 0xE7 |',
          '| Windows preflash nr 1 (faza 2) | j.w. | 0xD9 | 0x5E (baza 0x58 + stopień 6) | j.w. | 0xE7 |', '',
          '## 2. Limity i czasy', '', '- prąd na LED: licznik 0..24 (0x18) = 1200 mA; suma 0..48 (0x30) = 2400 mA; krok 50 mA (0x408504).',
          '- impuls: normalny max 80 ms, HighPower max 40 ms, min 4 ms, +4 ms dodawane; kod timera `(ms-4)/4+1`, max 0x1f, `ms<5` -> 0.',
          '- termika (0x406b1c): 420 ms obciążenia na zdarzenie (preflash i main osobno), próg 14,8 s, kara 1,6 s; wyciek 1:1 z czasem. E6 ma ostrzejsze 800/1600 ms.', '',
          '## 3. Budżet baterii (0x40967c)', ''] + ['- ' + x for x in j['battery_budget']['zasada']] + ['',
          '| Historia obciążenia | liczniki B | zapisy 02..08 |', '|---|---|---|']
    for b in bud:
        z = b['zapisy']
        md.append(f"| {b['historia_obciazenia']} | {b['licznik_B']} | " + (', '.join(f'{k}={v}' for k, v in z.items()) if isinstance(z, dict) else z) + ' |')
    md += ['', '## 4. Przykłady licznik -> zapisy (main flash faza 4 / preflash nr 1 faza 2)', '', '| Liczniki na LED | main flash (faza 4) | preflash nr 1 (faza 2) |', '|---|---|---|']
    for k, v in ex.items():
        f3 = ', '.join(f'{a}={b}' for a, b in v['main_flash(faza4)'].items()) if v['main_flash(faza4)'] else 'ODRZUCONE'
        f2 = ', '.join(f'{a}={b}' for a, b in v['preflash_nr1(faza2)'].items()) if v['preflash_nr1(faza2)'] else 'ODRZUCONE'
        md.append(f'| {k} | {f3} | {f2} |')
    md += ['', '## 5. Parametry sterownika', '', '- Rejestr: tylko `OEM\\MMO\\Camera\\RFF` (Module/PMICType/CustomSetting1), **klucza brak** w obrazie.',
           '- ACPI: `FLSH` (QCOM244B) bez zasobów; brak prądów/limitów. DFC: `06002000.dfc` (widmo LED 400 pkt, limity 80/40 ms).', '',
           '## 6. DCC (tył 0006/05)', '', '- iFlashUseThreshold=250, iFlashDesaturationStrength=0, iFlashColorFaultDesaturationStrength=0, iNVMSensFlashCorrection=[255,0].', '',
           '## 7. NVM', '', '- 64 B w układzie Hill (4 x 16 B), protokół odczytu: 08=5, 0a/0b zakres, 0d=0xA7, poll 0e, odczyt od 0x10. Dane właściciela: niedostępne offline.',
           f"- domyślny NVM (gdy odczyt zawiedzie): `{d['default_nvm_hex']}`", '',
           '## 8. Nie 1:1 / niepewne', '', '- prądy mieszanki B (mA/LED) dla egzemplarza: nieznane (algorytm B nie odtworzony).', '- semantyka sprzętowa pola [4:0] w trybie 0xE7: niezweryfikowana.', '- wzór progu AUTO i parametry red-eye z DCC: nie wyciągnięte.']
    OUT_M.write_text('\n'.join(md) + '\n')
    print('zapisano', OUT_M)


if __name__ == '__main__':
    main()
