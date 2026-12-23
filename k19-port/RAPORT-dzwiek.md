# Dźwięk Lumii 950 (talkman) według Windows 10 Mobile

22.12.2026. Nic nie wgrano na telefon i niczego tu nie sprawdzono na sprzęcie. Jądra nie zmieniałem, więc nie ma nowych commitów na `k19-dzwiek`. Zmiany HAL-u i konfiguracji: `k19-port/D2-dzwiek-hal/`. Pliki Microsoftu i dekompilacje: `k19-port/windows-audio/` (tylko lokalnie).

## Poprawki po recenzji (RECENZJA-dzwiek.md) — zakończone 22.12

Stan kodu sprzed poprawek: `D2-dzwiek-hal/orig-review1/`. Nowe testy nie przechodzą na tamtym kodzie.

| Uwaga | Wynik | Dowód / na starym kodzie |
|---|---|---|
| 1 FM Tuner nagrywa handset-mic | **potwierdzona**: wejście usunięte z polityki, plik jak przed pracą | w `msm8974/platform.c` nie ma `CAPTURE_FM` ani `FM_TUNER`; mój wcześniejszy zapis o `capture-fm` był błędny (to grep z HAL-u msm8996). Statycznej polityki nie da się uzależnić od propa. `config_test`: 1 błąd -> 0 |
| 2 rollback odmawia | **potwierdzona**, poprawione | `deploy_test`: „rollback with unknown version refused” |
| 3 FM przechodzi na voice-* | **potwierdzona**: rozmowa zatrzymuje FM i blokuje start | `fm_test` (tryby IN_CALL, IN_COMMUNICATION, CALL_SCREEN, voice, HFP, restart po SSR) |
| 3 i pytanie: reset daje 22 = 15 dB | **odrzucona** | `audio_route.c:1034-1035`: `audio_route_update_mixer` nakłada wartości z góry XML, dopiero potem `save_mixer_state` zapamiętuje je jako cel resetu. `mixer_paths.xml` ma tam `TAS2552 Volume` = 18. `route_test`: jądro 22, po init 18, po resecie 18 (także na starym kodzie) |
| 4 spk_pga na voice-speaker | **potwierdzona**, poprawione; przy okazji gorszy błąd (niżej) | `route_test` na starym kodzie: voice-speaker 22 |
| 5 `fm_routing` zatrzymuje FM przed sprawdzeniem | **potwierdzona**, poprawione | `fm_test`: nieobsługiwane wyjście zostawia FM |
| 6 `.d2new`, `/vendor` ro | **potwierdzona**, poprawione | `deploy_test`: „/vendor left rw” |

**Błąd znaleziony przy uwadze 4:** ścieżka stopnia (`talkman-spk-pga-N`) nigdy nie była resetowana. libaudioroute liczy ścieżki trzymające kontrolkę, więc po wyłączeniu głośnika zostawało 22 (lub 19-21). Teraz stopień jest resetowany razem z urządzeniem (`route_test` na starym kodzie: 26 błędów).

**Pozostałość ze starego kodu, nieruszona:** po połączeniu głośnik + słuchawki ścieżka `speaker-gain-default` zostawia licznik w libaudioroute. Wtedy wyłączony głośnik może dalej trzymać wartość stopnia. Każde nowe włączenie zaczyna od 18 (`route_test`), więc nic nie gra głośniej niż wybrany stopień.

## Stan punktów

| # | Punkt | Wynik |
|---|---|---|
| 1 | Głośnik TAS2553 | **zrobione, domyślnie wyłączone**: stopnie 11 -> 15 dB i ACDB 70 za propami; domyślnie bez zmian |
| 2 | Hi-res na słuchawkach | **nie dotyczy** (Windows: tylko 16 bit, do 48 kHz); rozszerzenie poza Windows wymaga decyzji i pomiaru |
| 3 | ANC | **nie dotyczy** (dane ANC w ACDB to same zera) |
| 4 | Rich Recording / HAAC | stereo i dyktafon stereo **bez zmian, działają z konfiguracji**; nagrywanie z 4 mikrofonów **nie da się bez pomiaru** |
| 5 | Głośnik + słuchawka rozmowy | **nie dotyczy** (Windows nie miał takiego połączenia) |
| 6 | Rozmowy: vocproc, echo, BT | **zrobione** dla BT (błędne ID, brak kalibracji głosowej); rozmowy 4-mikrofonowe **nie da się bez pomiaru** |
| 7 | Gniazdo 3,5 mm | CTIA/OMTP i wyjście liniowe zgodne, **bez zmian**; progi przycisków **nie da się bez pomiaru** |
| 8 | Martwe i błędne wpisy | **zrobione** dla dowiedzionych i osiągalnych; reszta opisana |
| 9 | Radio FM (dźwięk) | **odsłuch zrobiony, domyślnie wyłączony** (`persist.vendor.talkman.fm=1`), układ niepotwierdzony; **nagrywanie z FM nie jest zrobione** |

## 1. Głośnik (TAS2553 na Quaternary MI2S)

Sekwencja Windows: DSDT `\_SB.ADSP.SLM1.ADCM.AUDD.HPAM` (`windows-audio/analysis/dsdt.dsl`, od l. 31318), I2C2 adres 0x40. Wywołuje ją `qcauddev8994.sys` (`FUN_00423000`, z `FUN_00443150` i `FUN_0044331c`).

Wyłączanie: `01=12`. Włączanie (po 1 ms): `01=12 03=00 03=4D 05=00 07=C1 08=20 0B=80 0C=81 0F=08 12=16 14=07 00=00 0D=A9 0E=38 02=EE 01=10`.

| Ustawienie | Windows | U nas (zostaje) |
|---|---|---|
| PGA | 0x16 = 15 dB | 11 dB (`TAS2552 Volume` 18) |
| Limiter | włączony | włączony, tak samo |
| Próg obniżania od baterii | 3,33 V | 3,6 V (ostrożniej) |
| Zwalnianie limitera | 890 ms/dB | 575 ms/dB |
| Rejestr 0x14 | 0x07 | 0x0F |
| Kanał (0x03 = 0x4D) | lewy | mono |

- W pięciu sterownikach audio nie znalazłem limitów głośności zależnych od temperatury ani baterii poza rejestrami TAS.
- DSP w Windows: ACDB **70**, 16 bit / 48 kHz, topologia COPP 0x1070d z jednopasmowym MBDRC. Nasze ACDB 14: topologia 0x10317, trzypasmowy MBDRC. W obu IIR jest wyłączony.
- Windows ma dodatkowo efekty APO (kompensacja głośnika, bas, DRC). Nie przenoszę ich.

Opcje (obie domyślnie wyłączone, działają po zatrzymaniu i ponownym uruchomieniu dźwięku; `spk_pga` nie dotyczy urządzeń `voice-*`, ale działa na komunikatory VoIP, które używają zwykłego `speaker`):

- `setprop persist.vendor.audio.talkman.spk_pga 19` (potem 20, 21, 22; 22 = 15 dB jak w Windows). Inna wartość lub pusta = 11 dB.
- `setprop persist.vendor.audio.talkman.spk_windows_cal true`: kalibracja ACDB 70 dla multimediów. Rozmowa zostaje na 14, bo nie ma pary głosowej z 70.

NIE 1:1 z Windows: domyślne 11 dB i ACDB 14, próg 3,6 V, kanał mono.

## 2. Hi-res na słuchawkach

Windows: `TopologySpeakerHeadset` (ACDB 10) i `WaveSpeakerHeadset` mają tylko 16 bit i najwyżej 48 kHz; lista częstotliwości ACDB 10 (0x12eed) to samo 48000 (`windows-audio/analysis/waves.txt`, `formats.txt`).

Nie dodałem, z dwóch powodów:

- Polityka daje dziś HAL-owi tylko 16 bit do 48 kHz, więc zmiana samego zaplecza byłaby martwym kodem.
- Bezpośrednie wyjście PCM w Androidzie 12 omija programową regulację głośności, a `out_set_volume` dla HIFI zwraca 0. Niesprawdzone może zagrać pełną skalą w słuchawki.

Gdyby właściciel chciał to jako dodatek (NIE 1:1): profil `DIRECT` w polityce, usecase HIFI dla słuchawek z `-ENOSYS` z `out_set_volume`, ścieżki `hifi-playback`, przełączanie SLIM_0_RX tylko dla samych słuchawek poza rozmową. Wymaga odsłuchu przy minimalnej głośności.

## 3. ANC

Nie dotyczy. Wpisy ANC w `LUT0` (Handset urządzenia 29 i 30, Headset 25-28, parametr 0x12a5c, 336 B) to same zera. W Speaker i General jest pusto, w QCAUD nie ma topologii ANC (są tylko 7, 102, 10, 9, 17), a w Codec_cal nie ma ścieżki ANC kodeka.

## 4. Nagrywanie (Rich Recording / HAAC)

- Windows: macierz 4 mikrofonów (DMIC1-4), ACDB 19 i 119, 24 bit / 48 kHz; domyślnie 2 kanały po przetwarzaniu, RAW 4 kanały. Topologia ACDB 19 dla nagrań i filmu to 0x10003031 (moduły Microsoftu 0x10003008 i 0x1000302f).
- Rejestr `HKLM\SOFTWARE\OEM\Nokia\Audio\EnhancedRecording`: `Surround Supported=0`, `Directionality Supported=0`, `Wnr Supported=0`. Na 950 Windows nagrywał więc stereo; działał tylko filtr niskich częstotliwości.
- Limitu ciśnienia akustycznego nie znalazłem.
- U nas: film stereo DMIC1+3, ACDB 34; dyktafon stereo: ACDB 33 (`dmic-endfire`). Wynika to z konfiguracji, nie z próby na telefonie.

Czego brakuje dla 4 mikrofonów: próby, czy ADSP ładuje topologię 0x10003031 z wejściem 4 i wyjściem 2 kanałów, oraz kolejności kanałów DMIC (nagranie ze stukaniem w każdy mikrofon).

## 5. Głośnik + słuchawka rozmowy

Nie dotyczy. QCAUD ma osobne `TopologySpeaker` i `TopologyHandsetSpeaker`. Połączone ACDB to tylko zestaw + głośnik (67, 92). `AudioResourceConstraints_8994.xml` wpisuje słuchawkę i słuchawki w `ExclusiveEndpoints`.

## 6. Rozmowy

**Błąd naprawiony, domyślnie włączony:** ID Bluetooth.

- Było: TX 21 (to odbiornik BT) i 38 (nie istnieje), RX 22 i 39 (to nie są wyjścia BT), NREC 122/123 (nie ma ich w ACDB). Żadna para nie miała kalibracji głosowej.
- Jest: RX 78, TX 81 (bez EC/NS) i 77 (z EC/NS), jak `BthHfp` w Windows. Kalibracja wysyłana z 8000 lub 16000 Hz. Pary (77,78) i (81,78) istnieją w `VCGDLUT0`.
- Dowód: `tests/config_test.py` na starej konfiguracji daje 24 błędy, na nowej 0.

Bez zmian (poprawne pary Windows): słuchawka (7,6), głośnik (14,13), zestaw (10,8). NIE 1:1: Windows prowadzi rozmowę z 4 mikrofonów (TX 119 i 19, topologia 0x10003204, RX 70). Brakuje próby tej topologii w rozmowie.

Echo na głośniku naprawił wcześniejszy commit jądra `cfc5785eb6b`. W sterownikach Windows nie znalazłem sidetone, więc zostaje tylko HAC.

## 7. Gniazdo 3,5 mm

- Progi w jądrze (`sound/soc/msm/msm8994.c`, `def_codec_mbhc_cal`): play -50..90, asystent 130..220, głośność + 235..335, głośność - 375..655. Pasują do rezystancji akcesoriów CTIA/Android (0/135/240/470 Ω).
- Progów Windows nie ma w danych statycznych (DSDT `AUDD.MBHC` i Codec_cal ich nie zawierają). Potrzebne: `getevent -lt` i naciśnięcie każdego przycisku na zestawie 4-przyciskowym.
- CTIA/OMTP: zamiana GND/MIC działa przez `us-euro-gpio` (`msm8994_swap_gnd_mic`).
- Wyjście liniowe: Windows nie ma osobnego punktu (tylko ACDB 10); u nas LINE idzie tą samą ścieżką.

## 8. Martwe i błędne wpisy

Naprawione: operatorskie ACDB 130-133 (nie istnieją) na 6, 7, 8, 10; ID Bluetooth (punkt 6).

Opisane, bez zmian (nieosiągalne z obecną polityką, poza pierwszym):

- THREE/QUAD_MIC domyślnie ACDB 46 (urządzenie wyjściowe), UNPROCESSED_THREE/QUAD 145, 146, 125 (nie istnieją). Osiągalne tylko przez `INDEX_MASK_3`, które polityka oferuje.
- SPEAKER_SAFE_AND_BT_SCO ma interfejs z 950 XL-owym TDM.
- OUT_BT_A2DP z ACDB 20 (urządzenie wejściowe).
- `AUDIO_PLAYBACK_VOIP_PCM_DEVICE` 5 to w naszym jądrze hostless SLIMBUS; potrzebny byłby mixport `VOIP_RX`, którego nie ma.

## 9. Radio FM

Tuner Si47xx, I2S na PRI MI2S, pętla w ADSP. Na tym modelu Windows miał radio wyłączone (`FMRadio\OEM\NotPresent=1`), więc całość jest **NIE 1:1**. Jądro FM i init robi osobny tor (`RAPORT-fm.md`, `D3-fm`).

Zrobione:

- `hal/audio_extn/fm.c`: port z msm8996 (`handle_fm`, `fm_routing`, `fm_volume`, `fm_mute`, `fm_status`), budowany tylko dla talkmana. Bez propa HAL ignoruje te klucze.
- Słuchawki: hostless SLIMBUS (PCM 5) i PRI TX (PCM 6), ścieżka `play-fm`.
- Głośnik: jądro nie ma hostless dla QUAT_MI2S, więc HAL tylko przygotowuje (`pcm_prepare`) strumień MultiMedia2, żeby zasilić zaplecze i wzmacniacz. Ścieżka `play-fm speaker`. **To rozwiązanie nigdy nie działało na sprzęcie.** Jeśli głośnik milczy, następny krok to dai link hostless w jądrze.
- Inne wyjścia (BT, słuchawka rozmowy) są odrzucane.
- Rozmowa (także komunikator i HFP) zatrzymuje FM i blokuje start. FM nie przechodzi na urządzenia głosowe i HAL go sam nie wznawia; robi to FM2 po odzyskaniu fokusu (do sprawdzenia).
- Polityka bez zmian. Nagrywanie w FM2 nagra mikrofon, nie radio: potrzebne byłoby `SND_DEVICE_IN_CAPTURE_FM` -> `capture-fm` w HAL-u i wejście `FM Tuner`, dopiero po potwierdzeniu układu.
- Zmiana poprawek upstream: trasa FM w mikserze zależy od wyjścia FM, a nie od chwilowego urządzenia kodeka (dzwonek na głośnik + słuchawki nie gubi trasy).

Uwagi:

- Pętla omija przetwarzanie DSP (bez MBDRC na głośniku); zostaje limiter TAS2553.
- Głośność ustawia FM2 przez `fm_volume`; `spk_pga` działa też na FM.
- Układ może przyjąć częstotliwość I2S dopiero przy biegnącym zegarze (sterownik radia: ponowne strojenie po pierwszym starcie).

## Budowanie, testy, sumy

- `D2-dzwiek-hal/build.sh` (soong `m`, pod `.android-build.lock`): rc=0, `build.log`. Ostrzeżenia tylko z dawnych plików make.
- `D2-dzwiek-hal/tests/run.sh` (ASan/UBSan):
  - `hal_test` OK,
  - `fm_test` OK (prawdziwy `fm.c`),
  - `route_test` 0 błędów (kod wzmocnienia z `audio_hw.c` na prawdziwym libaudioroute i `mixer_paths.xml`),
  - `config_test` 0 błędów,
  - sprawdzenie, że `adev_set_mode` powiadamia FM.
- `tests/deploy_test.sh` (udawane adb): OK.
- Łatka: `D2-dzwiek-hal/dzwiek-hal.patch` (względem `android-19/`). Oryginały: `D2-dzwiek-hal/orig/`.

| Plik (w `/vendor`) | Baza (sha256) | Nowy (sha256) |
|---|---|---|
| lib/hw/audio.primary.msm8992.so | `ff0545f04b6156435fa2e3d28982e7691469629686ffed0d5e738785ec67697b` | `3b5fe5f29ae019582f5f9a6cb4014ed0a4c6cecdbfaf9e43ca2c14c611a6eca4` |
| lib64/hw/audio.primary.msm8992.so | `48a4e88602396ad0436806181d6d93f2678ed0e07b3a61fc0bd7021a93c0fd9e` | `f75499165bde8e31da41464db30a688f98a54b68b5a16b01adb7367f80512671` |
| etc/mixer_paths.xml | `ae394bd5406ba64e491ed912801977e01d4e474fc6f5dfaba5d0d50f45a78498` | `52d1a9b756e103f1bcd18d76a788ad8f3ecc90be09aa693525db4ec67e781eaf` |
| etc/audio_platform_info.xml | `9bce6e6198009df06e3b34f755cd1d5b37931306a8242b4efdc9e2adaefed1f1` | `07aee4f92e0554e4f2323d12acc1a6290ba25d0df4fda4c92dd702c4d80e37f3` |

**Stan plików na telefonie do potwierdzenia.** Baza to `out/` sprzed tej pracy. `deploy.sh` przy innej sumie nic nie zapisuje.

## Wgranie (tylko główna sesja, przy właścicielu)

```
cd $WORK/k19-port/D2-dzwiek-hal/deploy
LUMIA=<numer z adb devices> ./deploy.sh check
LUMIA=<numer> ./deploy.sh          # kopia do phone-backup/, potem restart ręcznie
LUMIA=<numer> ./rollback.sh        # wycofanie
```

- `rollback.sh` przywraca kopię także wtedy, gdy plik na telefonie jest inny lub go nie ma; wymaga kopii zgodnej z `base.sha256` i tego samego numeru. Plik nieznanej wersji zapisuje przedtem do `phone-backup/replaced/`.
- Przy każdym wyjściu skrypt usuwa `.d2new` i przywraca `/vendor` ro. Jeśli ro się nie uda (podmieniona biblioteka jest jeszcze w użyciu), wypisze uwagę; po restarcie jest ro.

## Lista odsłuchów dla właściciela

Przed wgraniem: `deploy.sh check` (same „baza”) i `dmesg | grep "TAS2552 registered"` ma kończyć się `battery guard enabled`. Bez tego nie ruszać `spk_pga`.

Regresja po wgraniu (bez propów):

1. Muzyka: głośnik, słuchawki (lewy/prawy), przełączenie w trakcie, dzwonek przy słuchawkach.
2. Dyktafon i film: oba kanały słychać.
3. Rozmowa: słuchawka, głośnomówiący, zestaw 3,5 mm; rozmówca nie ma echa.
4. **Bluetooth (zmienione, może być gorzej niż dotąd):** cztery próby: słuchawka zwykła (NB) i HD Voice (WB), każda z tłumieniem szumu w słuchawce (NREC) i bez. Obie strony słyszą, bez zmiany tempa i wysokości, bez echa. Jeśli gorzej niż przed wgraniem, `rollback.sh`.
5. Przyciski zestawu: play, głośność +, głośność -, przytrzymanie play (asystent).

Opcje, po jednej, bateria powyżej 50%:

6. `spk_pga` 19, 20, 21, 22: po 2 minuty głośnej muzyki na krok. **STOP przy trzasku, przerwie lub restarcie**; skasuj prop (`setprop persist.vendor.audio.talkman.spk_pga ""`) i zostań przy ostatnim dobrym kroku. Przy 15 dB bez ochrony telefon się wyłączał.
7. `spk_windows_cal true`: porównaj brzmienie z domyślnym, przy 11 dB.

FM, dopiero po potwierdzeniu układu i wgraniu jądra z toru FM:

8. `setprop persist.vendor.talkman.fm 1`, restart, FM2 ze słuchawkami (antena): głos, suwak głośności, wyciszenie, zatrzymanie (cisza).
9. FM na głośniku (przełącznik w FM2), zacznij od małej głośności; potem z powrotem na słuchawki.
10. Przy włączonym FM: dzwonek, potem odebranie (FM cichnie i nie słychać go w słuchawce rozmowy), po rozłączeniu sprawdzić, czy FM2 sam wraca.

## Ryzyka

- Nic z powyższego nie było na telefonie. Najbardziej niepewne: FM na głośniku, ACDB 70, wyższe PGA.
- Testy hosta używają udawanych tinyalsa i adb. Zachowanie sterownika i prawdziwego `adb remount` nie jest sprawdzone.
- BT działa inaczej już bez żadnego propa. Cofa to `rollback.sh`.
- Biblioteki HAL zawierają też wcześniejsze, niecommitowane zmiany innych prac w `hardware/qcom/audio` (były w bazie).
