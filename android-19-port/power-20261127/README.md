# Pobór w uśpieniu, v14 (27.11.2026, 16:47–17:13)

Warunki: v14, modem ONLINE bez karty SIM, Wi-Fi włączone (adb po Wi-Fi bezczynne), ekran zgaszony, bez kabla, 25 min 22 s.

| Wielkość | Wynik |
| --- | --- |
| Ładunek | 3 013 240 → 2 971 505 µAh, czyli 41,7 mAh |
| **Średni prąd** | **ok. 99 mA** (ok. 30 h czuwania na pełnej baterii) |
| Czas bez uśpienia | 11 min 5 s z 25 min 22 s (43,7%) |
| Wybudzenia (`/sys/power/wakeup_count`) | 5979 → 21203 |

Główne blokady (batterystats, `start.txt`, `end.txt`, `batterystats.txt`):

- `[timerfd]` 2180 razy, `event0`/`event2`/`event4` po 2186 razy (dotyk, przyciski, gniazdo słuchawek): to samo tempo, czyli reakcja na każde wybudzenie, a nie jego przyczyna;
- przyczyna wybudzeń w statystykach: `unknown` 1060 razy;
- w tym samym rytmie pracuje kanał QMUX modemu (`smdcntl0`, `qmuxd_port_wl_0`, ok. 2000 razy w `wakeup_sources-after.txt`): podejrzenie, że to ruch modem↔RIL, który pojawił się w v14;
- wskaźnik paliwa baterii `qpnp_fg_memaccess`/`update_temp`/`update_sram`: ok. 4,5 min blokad;
- RIL `*telephony-radio*`: 1 min 25 s.

Stany C1/C2 (retention) są wyłączone celowo, jak w referencyjnej konfiguracji msm8992.

## Następny krok

Ten sam pomiar w trybie samolotowym (radio wyłączone, Wi-Fi z powrotem włączone dla adb). Jeśli pobór spadnie wyraźnie, przyczyną jest ruch modemu bez karty SIM: wtedy filtr wskazań RIL przy zgaszonym ekranie albo wyłączenie radia, gdy nie ma karty.
