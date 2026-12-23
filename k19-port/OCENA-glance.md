# Ocena łatek Glance (agent z Dysku), 23.12.2026

Paczka: 4 łatki, raport, plan testów, test na komputerze. **Nic nie jest wgrane na telefon.** Pomysł i kod są dobre, ale w tej postaci Glance by się nie włączył (błąd 1).

## Co sprawdziłem

| Rzecz | Wynik |
|---|---|
| Nakładanie na nasze drzewo (jądro z 23.12, HWC, drzewo telefonu) | wszystkie 4 bez konfliktów |
| Kompilacja prawdziwego jądra z łatkami 0001 i 0002 | przechodzi, bez ostrzeżeń w `mdss` |
| Drzewo urządzeń po zmianie | różni się tylko o polecenia Glance w obu połówkach ekranu |
| Domyślnie wyłączone | tak, w jądrze, w HWC i w Ustawieniach |
| Kompilacja łatki 0003 (HWC) i 0004 (nakładka) | **nie robiona** |
| Telefon | **nie sprawdzany** |

Test dołączony przez agenta sprawdza napisy w plikach i osobny model w C, nie prawdziwy kod jądra. Nie traktuję go jako dowodu działania.

## Do poprawy przed wgraniem

1. **Łatka 0004 nie zadziała.** Dopisuje `overlay-glance` po `overlay`, a w Androidzie wygrywa wcześniejsza nakładka (`build/soong/java/android_resources.go`, „later, lower-priority”). Nasza `overlay` ma już `doze_display_state_supported=false` i `doze_suspend_display_state_supported=false`, więc te wartości zostaną. Poprawka: `overlay-glance` wpisać przed `overlay`.
2. Po błędzie wejścia w tryb oszczędny jądro gasi ekran i zwraca sukces, a system myśli, że Glance świeci. Skutek jest łagodny: czarny ekran do wybudzenia.

## Czym różni się od Windows (NIE 1:1)

- świeci cały ekran w trybie oszczędnym, Windows tylko pas z treścią;
- pominięte ustawienia zasilania ekranu (LAB/IBB, SWIRE) i rejestr `F2`: mniejsza oszczędność, możliwe migotanie;
- stała jasność zamiast zależnej od czujnika światła;
- brak czasu wygaszenia, trybu nocnego i osobnego licznika przy oszczędzaniu baterii.

Ważne ustalenie agenta: `0x42384e` w `oempanel.sys` to ustawienie zasilania (`AppendPmicSet(0x2a)`), nie opóźnienie 42 ms, jak zapisaliśmy wcześniej.

## Próba na telefonie

Kolejność z planu agenta jest rozsądna: start z wszystkim wyłączonym, potem sam tryb LP1, potem LP2, na końcu 20 cykli i pomiar poboru prądu. Każdy etap cofa się jednym poleceniem albo restartem. Największa niewiadoma: czy ekran przyjmie te polecenia i czy po wybudzeniu wrócą pełne kolory i jasność (także z potokiem kolorów Windows).
