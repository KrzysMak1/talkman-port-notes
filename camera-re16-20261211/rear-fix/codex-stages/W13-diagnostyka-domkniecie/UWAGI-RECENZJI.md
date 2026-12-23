# Uwagi z recenzji W12 (Opus, 21.12.2026) — popraw w W13 przy okazji (paczka W13 bazuje na W12)
1. rawfd na torze HAL: cameraserver nie ma memfd (ENOSYS, talkman_arc_hal.cpp:136) → plik mkstemp bez F_ADD_SEALS → worker wraca do starego odczytu, a przy rawfd=1 rezerwa (talkman_icaros_worker.c:65) jest wyłączona. Na HAL: jeśli FD nie da się zapieczętować, nie wyłączaj arcreserve. Test na pliku z mkstemp.
2. Wyrównanie przy rawfd: talkman_icaros_worker.c:566-567 packet+56 = 24 mod 32 (oryginał 32-wyrównany). Dodaj warunek (pkt+56)%32==0, inaczej kopia do bufora wyrównanego; test.
3. ARC_SCALER_RETRY (LumiaWindowsArc.java:1191) ponawia na zapieczętowanym fd — przygotuj nowy fd przy ponowieniu.
4. arccache: wspólna nazwa pliku tymczasowego (program_cache.h) — unikalna (pid+tid).
5. W12 deploy.sh: dodać kontrolę odcisków platformy (plat_sepolicy_and_mapping itp.) przy podmianie precompiled_sepolicy jak W9.
6. W10 deploy.sh:150-160 nadal nietransakcyjny — ujednolicić jak W11/W12 (jeśli W10 jeszcze niewgrany w momencie budowy W13 — sprawdź KOLEJKA; jeśli wgrany, tylko opisz).
