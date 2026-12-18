# Hill (qccamflash8992.sys) - tabele z Windows 10 Mobile (E6b)

Wygenerowane przez `scripts/build_tables.py` z emulacji oryginalnego sterownika (Unicorn). Pełny zapis: `hill-windows.json`. Siatka 1176 wejść: `hill-grid.json`.
**Status: wartości z kodu Windows. Żadna nie jest zmierzona na sprzęcie w tym etapie.**

## 1. Kodowanie prądu (rozstrzygnięcie)

Rejestry pradu 02..04 sa POLAMI ROZDZIELONYMI: bity [7:5] = poziom TORCH (0..7), bity [4:0] = prad blysku w jednostkach 50 mA. Windows w torch pisze 0xC0 (poziom 6, licznik 0), w blysku pisze sam licznik (poziom 0). Stad rozbieznosc z pomiarem hraj9258 (wartosci 0..0x18 w trybie torch = poziom 0 = brak swiatla).

| Ścieżka | 02..04 | 05 | 06 | 07 | 08 |
|---|---|---|---|---|---|
| Windows torch (moc>0) 0x409a00 | 0xC0 x3 (poziom 6) | 0x19 | 0 | 0 | 0x06 |
| Windows OFF | - | - | - | - | 0x03 |
| Windows main flash 0x409b10 (przykład 3x16, faza 4) | 0x10 x3 (800 mA/LED) | 0xD9 | 0x06 | wg czasu (np. 40 ms -> 0x0b) | 0xE7 |
| Windows preflash nr 1 (faza 2) | j.w. | 0xD9 | 0x5E (baza 0x58 + stopień 6) | j.w. | 0xE7 |

## 2. Limity i czasy

- prąd na LED: licznik 0..24 (0x18) = 1200 mA; suma 0..48 (0x30) = 2400 mA; krok 50 mA (0x408504).
- impuls: normalny max 80 ms, HighPower max 40 ms, min 4 ms, +4 ms dodawane; kod timera `(ms-4)/4+1`, max 0x1f, `ms<5` -> 0.
- termika (0x406b1c): 420 ms obciążenia na zdarzenie (preflash i main osobno), próg 14,8 s, kara 1,6 s; wyciek 1:1 z czasem. E6 ma ostrzejsze 800/1600 ms.

## 3. Budżet baterii (0x40967c)

- moc wejsciowa = suma*50 mA * 1.1 (klasa platformy 0x14 = MSM8992) lub * 4/3
- limit 4400 (0x1130), 4600 (0x11f8) gdy historia pelna (20 probek)
- maks. obciazenie historii >= 5000 -> blysk ZABLOKOWANY (kod 7)
- brak historii (tuz po starcie) -> twardy fallback 250 mA lacznie (kod 4)
- przekroczenie -> zmniejszenie pradow proporcjonalnie (0x409838); jesli nadwyzka > moc lub wynik < 250 mA -> 250 mA

| Historia obciążenia | liczniki B | zapisy 02..08 |
|---|---|---|
| brak historii | (16, 16, 16) | 02=02, 03=02, 04=02, 05=d9, 06=00, 07=0b, 08=e7 |
| brak historii | (8, 8, 8) | 02=02, 03=02, 04=02, 05=d9, 06=00, 07=0b, 08=e7 |
| 20x500 mA | (16, 16, 16) | 02=10, 03=10, 04=10, 05=d9, 06=06, 07=0b, 08=e7 |
| 20x500 mA | (8, 8, 8) | 02=08, 03=08, 04=08, 05=d9, 06=00, 07=0b, 08=e7 |
| 20x1500 mA | (16, 16, 16) | 02=10, 03=10, 04=10, 05=d9, 06=06, 07=0b, 08=e7 |
| 20x1500 mA | (8, 8, 8) | 02=08, 03=08, 04=08, 05=d9, 06=00, 07=0b, 08=e7 |
| 20x3000 mA | (16, 16, 16) | 02=0a, 03=0a, 04=0a, 05=d9, 06=00, 07=0b, 08=e7 |
| 20x3000 mA | (8, 8, 8) | 02=08, 03=08, 04=08, 05=d9, 06=00, 07=0b, 08=e7 |
| 20x5000 mA | (16, 16, 16) | ODRZUCONE (brak zapisow) |
| 20x5000 mA | (8, 8, 8) | ODRZUCONE (brak zapisow) |

## 4. Przykłady licznik -> zapisy (main flash faza 4 / preflash nr 1 faza 2)

| Liczniki na LED | main flash (faza 4) | preflash nr 1 (faza 2) |
|---|---|---|
| 1/1/1 (150 mA lacznie) | 02=01, 03=01, 04=01, 05=d9, 06=00, 07=0b, 08=e7 | 02=01, 03=01, 04=01, 05=d9, 06=00, 07=0b, 08=e7 |
| 2/2/2 (300 mA) | 02=02, 03=02, 04=02, 05=d9, 06=00, 07=0b, 08=e7 | 02=02, 03=02, 04=02, 05=d9, 06=58, 07=0b, 08=e7 |
| 8/8/8 (1200 mA) | 02=08, 03=08, 04=08, 05=d9, 06=00, 07=0b, 08=e7 | 02=08, 03=08, 04=08, 05=d9, 06=58, 07=0b, 08=e7 |
| 16/16/16 (2400 mA, limit) | 02=10, 03=10, 04=10, 05=d9, 06=06, 07=0b, 08=e7 | 02=10, 03=10, 04=10, 05=d9, 06=5e, 07=0b, 08=e7 |
| 24/24/0 (2400 mA, limit) | 02=18, 03=18, 04=00, 05=d9, 06=06, 07=0b, 08=e7 | 02=18, 03=18, 04=00, 05=d9, 06=5e, 07=0b, 08=e7 |
| 25/0/0 (>0x18: odrzucone) | ODRZUCONE | ODRZUCONE |
| 17/17/17 (2550 mA > 0x30: odrzucone) | ODRZUCONE | ODRZUCONE |

## 5. Parametry sterownika

- Rejestr: tylko `OEM\MMO\Camera\RFF` (Module/PMICType/CustomSetting1), **klucza brak** w obrazie.
- ACPI: `FLSH` (QCOM244B) bez zasobów; brak prądów/limitów. DFC: `06002000.dfc` (widmo LED 400 pkt, limity 80/40 ms).

## 6. DCC (tył 0006/05)

- iFlashUseThreshold=250, iFlashDesaturationStrength=0, iFlashColorFaultDesaturationStrength=0, iNVMSensFlashCorrection=[255,0].

## 7. NVM

- 64 B w układzie Hill (4 x 16 B), protokół odczytu: 08=5, 0a/0b zakres, 0d=0xA7, poll 0e, odczyt od 0x10. Dane właściciela: niedostępne offline.
- domyślny NVM (gdy odczyt zawiedzie): `03040000000000060e0532047e06113666513b2a1f181316202727240f0602050d1513100c090706080e21313d4e420205101f1f1a130e0a0706070b1016254b`

## 8. Nie 1:1 / niepewne

- prądy mieszanki B (mA/LED) dla egzemplarza: nieznane (algorytm B nie odtworzony).
- semantyka sprzętowa pola [4:0] w trybie 0xE7: niezweryfikowana.
- wzór progu AUTO i parametry red-eye z DCC: nie wyciągnięte.
