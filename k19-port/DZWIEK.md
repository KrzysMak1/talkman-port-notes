# Dźwięk w ROM 19.1: stan i kontrola (22.12.2026)

Gałąź lokalna `k19-dzwiek` (`k19-port/dzwiek`), od f28c2422193. Bez push i bez wgrania. Nie zależy od DTB.

## Ustalenia (z kodu, bez telefonu)
- Kontrolki z mixer_paths.xml sprawdzone względem jądra. Brakowało `QUAT_MI2S_RX` w `AUDIO_REF_EC_UL1 MUX`: AEC na głośniku (komunikatory) bez sygnału odniesienia. Dodane. Nieistniejące `MultiMedia* Mixer MI2S_TX` i `RX4/RX6 DSM MUX` to tylko wpisy początkowe z bullheada.
- UNPROCESSED +12 dB to nie usterka: DEC7 = 84 (0 dB) zamiast 104 (+20 dB).
- Kalibracja Microsoftu działa przez `TALKMAN_WINDOWS_ACDB` w HAL-u. Commit 964511710f5 z 950 XL NIE jest potrzebny i mógłby przesunąć numery typów.
- Rozmowy komórkowe (logi 6.12): voice-handset + voice-dmic-ef, ACDB 7/6, kalibracja wysłana. Słyszalność niesprawdzona.
- Głośnik: 11 dB zamiast 15 dB Windows. Ochrona baterii jest w gotowym DTB, więc zmiana to `TAS2552 Volume` 18 -> 22 w mixer_paths.xml. Przy 15 dB bez ochrony telefon się wyłączał.

## Kontrola na telefonie (właściciel obecny)
1. Regresja: głośnik, mikrofony (`audioloop`), nagranie filmu stereo i dyktafon.
2. Komunikator na głośniku: rozmówca nie słyszy siebie. `dmesg` i `logcat` bez błędów kontrolki echa.
3. Rozmowa komórkowa: słuchawka, głośnomówiący, wyciszenie, zestaw słuchawkowy, BT.
4. Gniazdo 3,5 mm: wykrycie, lewy/prawy kanał, mikrofon, przycisk, wyjęcie w trakcie.
5. Głośność: 18 -> 19 -> 20 -> 21 -> 22, muzyka 2 min na krok, bateria >50%. STOP przy restarcie lub trzaskach, powrót do ostatniego dobrego.
6. USB audio: dopiero po sterowniku USB-C.

## Nieustalone
Radio FM (układ nieznany), słuchawki 24 bity/96-192 kHz (wymaga zmian HAL), ANC w słuchawkach, dźwięk wysokiej amplitudy Rich Recording (HAAC).

Build: rc=0, out-dzwiek/arch/arm64/boot/Image.gz-dtb, SHA-256 <SHA>
Ryzyko: fbdbe4483b1 zwraca blad, gdy liczba kanalow SLIMbus nie zgadza sie z routingiem; sprawdzic wszystkie sciezki.
