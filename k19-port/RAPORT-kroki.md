# Licznik kroków Lumii 950 (talkman, LineageOS 19.1)

Stan: 23.12, GOTOWE po recenzji D9 (offline). Na telefonie nic nie wgrane ani nie sprawdzone.
Katalog roboczy: `work/k19-port/D9-kroki/`.

## Postęp
- [x] 1. Analiza plików Windows (pytania z SPRAWDZIC-Z-PLIKAMI-WINDOWS.md)
- [x] 2. Poprawki implementacji z PR 27
- [x] 3. extract / vendor / init / sepolicy / feature XML
- [x] 4. Sonda talkman-steps-probe
- [x] 5. Testy na hoście, build, paczka deploy/rollback
- [x] 6. Poprawki po recenzji D9 (rozdział na końcu); paczka przebudowana na sumach D7 po recenzji
- [ ] Test na telefonie

## Ustalenia z Windows (robocze)
- Łańcuch Windows: LumiaPedometerDriver.dll -> LumiaStepCounterV2.dll -> \\.\NokiaStepCounterDevice (SscAlgorithmBridge8994.dll, ACPI MSHW101D) -> sensor1 QMI usługa 31 (msg 0x02 enable z wartością 25, 0x20 dane) -> algorytm SAM w DSP (uimg qcadsp8992.mbn, VA 0x2db7d108..).
- W algorytmie DSP widać żądanie do SMGR: czujnik 0 (akcelerometr) z 25 Hz (stałe 0x190000 Q16, 0x2db7d4e8..0x2db7d558). Trzy podalgorytmy: 0x10301 aktywność, 0x20302 kroki, 0x30201 gesty.
- Wstępny wniosek (do weryfikacji): Windows NIE używa licznika DMP czujnika, tylko własny algorytm na akcelerometrze w DSP.

## Krok 1a: algorytm kroków Windows (DSP, qcadsp8992.mbn) — ustalone z dekompilacji
- Licznik Windows to WŁASNY algorytm w DSP (podalgorytm 0x20302, obsługa próbki 0x2db80c5c) na akcelerometrze 25 Hz, nie licznik DMP czujnika.
- Detekcja: szczyt/dolina sygnału przyspieszenia (x1000), histereza 170 (bieg 210), próg wzrostu 170.
- Odstęp kroków: minimum 325 ms (bieg: 225 ms), maksimum 900 ms (przerwa dłuższa = reset serii).
- Filtr startowy: kroki serii liczone dopiero po potwierdzeniu regularności, wtedy dodawane wstecz 6; potem po 1.
- Kroki bez rozpoznanej aktywności (marsz=6, bieg=7 z podalgorytmu 0x10301) czekają jako "pending" do 8 s, potem przepadają.
- Raport = {kroki marszu, kroki biegu, czas marszu [s], czas biegu [s]}; suma = marsz + bieg. Powiadomienie co N kroków. Jest ustawienie (przywracanie) liczników z AP.
- Wniosek: 1:1 z Windows wymagałoby tego algorytmu w DSP (pod Androidem AP sam obsługuje I2C, DSP nie ma czujników) albo budzenia AP 25 razy na sekundę. Wymóg "liczy w uśpieniu w czujniku" = tylko DMP => licznik kroków z DMP jest "NIE 1:1 z Windows".

## Krok 1b: odpowiedzi na SPRAWDZIC-Z-PLIKAMI-WINDOWS.md (dowody = adresy w plikach z D9-kroki/win)
1. Źródło kroków: LumiaPedometerDriver.dll importuje tylko StepCounterStart/Query/Stop (LumiaStepCounterV2.dll); Query -> IOCTL 0x8002600c w SscAlgorithmBridge8994.dll -> sensor1 usługa 31. Sterownik nie filtruje kroków: suma = zapisane + (bieżące - baza) (FUN_10006688).
2. Progi/filtr startowy/marsz-bieg: w DSP (krok 1a). Sterownik Windows nie ma własnych progów.
3. Zapis stanu: LumiaPedometerDriver trzyma WalkingSteps/WalkingTimeMs/RunningSteps/RunningTimeMs w rejestrze urządzenia (FUN_100079d0 zapis przy każdym odczycie, FUN_100068e8 odczyt przy starcie), czyli przeżywa restart. Android: TYPE_STEP_COUNTER liczy od restartu, więc NIE przenosimy przez restart (różnica zamierzona, kontrakt Androida).
4. Reset: baza zerowana przy czyszczeniu historii (FUN_10005fc8); liczniki DSP giną z restartem DSP.
5. Częstotliwość: algorytm kroków 25 Hz (0x190000 Q16, 0x2db7d4e8). Sterownik czujnika w DSP dla licznika sprzętowego: tabela 0x2dbaec30 (112 Hz: 0x3a4=1, 0x5b0=0x3a492492, 0x5c0=0x05b6db6e, 0x10c=0x01d1745d; 225 Hz: 0x3d27d27d/0x02d82d83/0x00e8ba2e) — zgodne z etapem 0 i PR27.
6. Konfiguracja DMP w DSP (0x2db68700-0x2db68a64): 0x4c, 0x8a, 0x40, 0x42, 0x4e (bit 0x4000 = pedometr, 0x2000 = step detector), 0x1e0/0x4f4 zależne od zakresu akcelerometru (±2 g). DSP NIE zapisuje progów pedometru (0x328, 0x398), więc DMP działa na wartościach z obrazu: 0x328=7 (bufor startowy), 0x32a=16, 0x32c=150, 0x32e=60, 0x398=0x00203188. Nazwy tych adresów wg publicznego eMD InvenSense (z pamięci, niezweryfikowane offline).
7. Zakres żyroskopu: DSP ustawia ±2000 dps (GYRO_CONFIG_1=0x07, 0x2db6f468, flagi|=3). Pedometr DMP dostaje tylko akcelerometr (0x8a=2), więc zakres żyroskopu nie wpływa na liczenie.
8. Orientacja: DSP zapisuje macierz 0x170-0x190 (wg eMD: magnetometru) i biasy 0x6e4 (akcelerometr), 0x8b4 (żyroskop). Nie przenosimy (dane rejestru czujników; NIE 1:1).
9. FIFO/przerwanie czy odczyt: Windows czyta próbki w DSP (AP śpi); licznik sprzętowy sterownika DSP czytany z pamięci DMP 0x360. U nas: odczyt 0x360 na żądanie, bez przerwań.
10. Uśpienie: Windows liczy w wyspie niskiego poboru DSP; u nas liczy sam DMP w czujniku (do potwierdzenia na telefonie).
11. qcSensors8994.dll: ma też ogólny czujnik typu Pedometer (GUID B19F89AF-..) z wyłącznikiem DisablePedometer (FUN_100043ac); w hive brak tej wartości. Nie jest to ścieżka sterownika Lumii (MSHW1021). Czy Windows go wystawia — nieustalone.

## Krok 2: poprawki względem PR 27 (kopia D9-kroki/src, drzewo jeszcze nietknięte)
- Baza: sensors_hal.c po D5 i D7 (D7 już dał żyroskop ±2000 dps; z PR 27 doszła tylko asercja zgodności zakresu).
- cold_load zachowuje INT_PIN_CFG (0x0F) przez reset układu.
- Zapis "NIE 1:1 z Windows" w talkman_steps.c/.h. Konfiguracja DMP PR 27 zgodna ze sterownikiem DSP; progi pedometru zostają domyślne z obrazu (heurystyka InvenSense). Bez step detectora.
- Sonda: nowe polecenie "test [s]" (zapis rejestrów banków 0-3, ładowanie, kontrola akcelerometru/żyroskopu w trybie wspólnym, chodzenie, przywrócenie i odczyt kontrolny; także po błędzie i Ctrl-C). Kody: 2 I2C, 3 zły układ, 4 działa Android, 5 zły plik, 6 licznik, 7 STOP (nie przywrócono), 8 brak kroków, 9 akcelerometr/żyroskop.
- Testy na hoście: tests/run.sh (biblioteka, też z prawdziwym obrazem DMP, i sonda z błędem w każdym transferze) OK; tests/run_hal.sh z BASELINE_HAL=orig OK (licznik wyłączony = identyczny ruch I2C jak dotąd).

## Krok 3: drzewo, extract, sepolicy (23.12, po D7)
- Źródła w drzewie: sensors/ (HAL, talkman_steps, sonda, testy, README). Testy: tests/run.sh (biblioteka + sonda, błąd w każdym z 1666 transferów: przywrócone albo STOP), tests/run_hal.sh (32 ok, licznik wyłączony = ten sam ruch I2C), ALS z D5 0 błędów, żyroskop D7 0 błędów.
- extract: typ win:slice w extract_all.py, wiersz w sha256-manifest.txt (lumia 78->79), sources.md, proprietary-files/blobs; talkman-dsp.mk kopiuje plik tylko gdy istnieje. Plik wycięty prawdziwym kodem extract, SHA-256 0e9e807b...35ac, leży tylko lokalnie w vendor/.
- sepolicy: D9-kroki/pending/sepolicy.patch NAŁOŻONA na drzewo po zakończeniu D7. CIL różni się od D7 tylko dwoma typami licznika i ich regułami; property_contexts +2 wpisy. neverallow: łatka nie dodaje naruszeń; w drzewie są 2 starsze (isolated_app sysfs_cpu_scaling_min_freq, camera vendor_file entrypoint), projekt ma SELINUX_IGNORE_NEVERALLOWS.
- Deklaracja funkcji: nie w device.mk (D7 ją usunął); tylko stepcounter, dodaje ją deploy/enable.sh po udanej sondzie. Stepdetectora nie ma (uwaga z RAPORT-pr o przywróceniu obu XML: świadomie tylko licznik).

## Krok 4: sonda (D9-kroki/probe), niezależna od paczki
- `LUMIA=<serial> ./probe.sh test [s]`, po powrocie kabla `./probe.sh result`, potem `./probe.sh clean`. Pliki tylko w /data/local/tmp. phone-run.sh trzyma blokadę i wakelock, zatrzymuje framework, uruchamia `info` i `test`, wznawia framework (nie po kodzie 7 i nie po zabiciu sondy, 128+).
- STOP z pełnym wyłączeniem i wyjęciem baterii: kod 7, 128 i więcej, brak linii exit=. STOP: 9, 2/3/5/6, dwukrotnie 8. Powtórz: 10 (przerwany), 11 (działa inna sonda).

## Krok 5: paczka (D9-kroki/deploy), baza = stan po D7 z sumami z RAPORT-pr.md
- mod: precompiled_sepolicy, vendor_sepolicy.cil, vendor_property_contexts, sensors.talkman.so 32 i 64 (D7 ma HAL bez D9); add: vendor/etc/sensors/talkman-icm-dmp3.bin. Pełne sumy w base.sha256 i new.sha256.
- Nowe (po recenzji): sensors lib 30e30277..., lib64 b1b692e6..., precompiled_sepolicy 303c9d7a..., cil 8780bbcf..., property_contexts 6689cee8..., sonda 2a7c5167..., DMP 0e9e807b...
- Kolejność na telefonie: D5, D7, potem sonda, a po PASS: deploy.sh check, deploy.sh, restart, enable.sh, restart. Wycofanie: rollback.sh (z systemu albo z recovery), potem pełne wyłączenie i wyjęcie baterii.
- Paczka zbudowana przed recenzją (na starych sumach D7) przeniesiona do deploy/superseded-before-review/. Nie używać.

## Runda po recenzji D9 (23.12, po południu)
Migawka kodu sprzed poprawek: D9-kroki/before-review/.

Poprawione (wszystkie uwagi potwierdzone w kodzie, poza 5c):
1. Wycofanie działa z recovery: deploy.sh dla check i rollback sam montuje vendor w /mnt/d9vendor i odmontowuje, rollback.sh pomija disable.sh i o tym mówi. Etykiety SELinux nadaje chcon (wartości zgodne z file_contexts z builda). deploy tylko z systemu.
2. Wyłączenie akcelerometru przy włączonym żyroskopie nie budzi już układu (był przestój ok. 150 ms). Budzenie tylko, gdy układ śpi, gdy właśnie zatrzymano DMP albo po błędzie odczytu.
3. Koniec niekończących się prób: po 5 błędach stop do ponownego włączenia licznika. Program DMP ładowany przy starcie HAL-a (nic jeszcze nie używa układu), później start bez resetu. Reset układu nigdy przy włączonym akcelerometrze lub żyroskopie; gdy program zginął, licznik czeka na ich wyłączenie. Adres startowy DMP zapisywany dopiero po weryfikacji programu (znaczy "program sprawdzony").
4. HAL z wyłączonym licznikiem wykrywa i zatrzymuje pozostawiony DMP (jedyny dodatek w ruchu I2C: jeden odczyt USER_CTRL). Skrypty i sonda wymagają pełnego wyłączenia z wyjęciem baterii.
5. INT_PIN_CFG pamiętany z pierwszego odczytu; po restarcie DMP w trakcie odczytu HAL czeka na rozruch czujników; przerwany test to kod 10, nie PASS; enable.sh sprawdza numer telefonu i sumę sondy w probe.log; dwie sondy naraz niemożliwe (blokada w sondzie, w phone-run.sh i w probe.sh). mksh z Androida oznacza deskryptory z `exec` jako prywatne, dlatego blokada ma postać `flock -n 9 9>&9` (sprawdzone na mksh z drzewa zbudowanym na hoście).

Odrzucone, 5c (LP_CONFIG 0x50 kontra ACCEL_CYCLE 0x20): bez zmiany. PR 27 pisze 0x50. DSP Windows przy inicjalizacji pisze 0x70 (0x2db71484), a potem konfiguracja (0x2db68b80-0x2db68bb4) pisze 0x50 albo 0x40 zależnie od flagi i tylko ona ustawia zapamiętany bajt (0x2dbe97e1). W trakcie pracy nie ma więc wartości 0x20. Nazwy bitów (6 I2C_MST_CYCLE, 5 ACCEL_CYCLE, 4 GYRO_CYCLE) z pamięci datasheetu, na dysku go nie ma. W trybie samych kroków żyroskop jest wyłączony, więc bit 4 nic nie robi; akcelerometr nie jest przez to cyklowany i może brać więcej prądu (do zmierzenia).

Testy (wszystkie na hoście):
- tests/run.sh (z prawdziwym obrazem DMP): wszystko OK; błąd w każdym z 1672 transferów sondy: przywrócone albo STOP (170 razy).
- tests/run_hal.sh z BASELINE_HAL=orig: 39 ok, 0 FAIL.
- D9-kroki/tests/test_deploy.sh: 73 ok, 0 błędów (atrapa adb ma teraz stan recovery).
- ALS z D5: rc 0; żyroskop D7: 0 błędów (oba z kopii bez `trap rm`, ze stubem właściwości i talkman_steps.c).
- Nowe testy puszczone na kodzie sprzed poprawek nie przechodzą: 4 scenariusze HAL z atrapą modułu, 5 z prawdziwym modułem, pin_cfg i warm_start, Ctrl-C i blokada sondy, 23 sprawdzenia skryptów. Asercje o rozruchu po restarcie i o kolejności zapisu adresu startowego sprawdzone dodatkowo mutacjami.
- Build: sensors.talkman, sonda, selinux_policy OK. Polityka różni się od D7 tylko wpisami licznika (nic nie usunięte). Prawdziwa paczka na atrapie: check, deploy, enable, rollback z recovery, pliki vendor identyczne ze stanem D7.

## Niesprawdzone
- Nic nie było na telefonie. Liczenie w uśpieniu, dokładność na domyślnych progach, zasilanie czujnika w suspend, jednoczesna praca DMP z akcelerometrem i żyroskopem: tylko sonda i test na telefonie to pokażą.
- Recovery na telefonie: nie sprawdzone, czy adb ma tam roota i czy partycja vendor montuje się pod /mnt/d9vendor (to samo zakłada D7). Sprawdzić `deploy.sh check` z recovery PRZED pierwszym wgraniem.
- Czy wyjęcie baterii jest naprawdę potrzebne (czy zwykły restart odcina zasilanie czujnika), nie wiadomo; przyjęto ostrożniej.
- Po przełączeniu akcelerometru lub żyroskopu przy włączonym liczniku HAL odczytuje program z układu (ok. 5 kB po I2C); przy włączaniu licznika przy pracującym żyroskopie da to krótką przerwę w próbkach. Czas nie zmierzony.
- Gdy licznik jest włączony, ponowne włączenie czujnika nie przepisuje już konfiguracji działającego układu (D7 robił to zawsze). Przy wyłączonym liczniku zachowanie jak w D7.
