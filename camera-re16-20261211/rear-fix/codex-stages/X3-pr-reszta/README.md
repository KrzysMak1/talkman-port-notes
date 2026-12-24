# X3: pozostałe zmiany aparatu z PR-ów 19.1 (24.12.2026)

23 pliki w /vendor: HAL, usługa zdjęć (icarosd), filtry CPP, gamma, LSC, AWB, EIS. WGRANE 24.12.2026.

- `deploy/deploy.sh check|deploy`, `deploy/rollback.sh` (kopia z telefonu w `phone-backup`). Test z atrapą adb: `tests/test_deploy.sh`, OK.
- Przed wgraniem stare źródła zbudowano ponownie i porównano z telefonem: HAL, gamma, LSC, AWB, EIS i interfejs identyczne; filtry CPP różnią się 16 bajtami (niezbadane, prawdopodobnie identyfikator budowy); icarosd na telefonie był z W13, nowszy ma dodatkowo mapę twarzy.
- Porównanie filmów na starych i nowych plikach: 18,0 kl./s w obu, więc nowy kod na każdej klatce niczego nie spowolnił.
