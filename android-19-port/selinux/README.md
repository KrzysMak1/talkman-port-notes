# SELinux: z trybu permissive do enforcing

Dziś ROM działa w trybie permissive: `androidboot.selinux=permissive` w `BOARD_KERNEL_CMDLINE`. Nic nie jest blokowane, a odmowy tylko trafiają do logu. Przejście na enforcing ma pięć kroków.

1. **Zbieranie.** Kilka zwykłych dni na 12L w trybie permissive: rozmowy, aparat, GPS, Wi-Fi, hotspot, ładowanie, VoLTE.
   - Czarna skrzynka zapisuje logi z każdego startu: `tools/fetch_bootlog.py`.
   - Do tego zrzut z działającego systemu:

   ```bash
   adb -s <SERIAL> shell "logcat -d -b all; dmesg" > live.txt
   ```

2. **Reguły.**

   ```bash
   python3 -I avc_to_rules.py bootlog-*/ --out avc-rules.te --report avc-report.md
   ```

   - Narzędzie łączy odmowy (domena źródłowa, typ docelowy, klasa) i grupuje uprawnienia.
   - Oznacza też przypadki, których nie wolno „załatać” regułą:
     - domeny platformy (init, system_server…), bo tam trzeba poprawić etykietę;
     - typy domyślne i zakazane (`unlabeled`, `default_prop`, `system_file`…), bo tam trzeba poprawić contexts;
     - groźne uprawnienia (`sys_admin`, `dac_override`…).
3. **Przegląd** (Codex i ja): reguły do odpowiednich plików `device/msft/talkman/sepolicy/*.te`, poprawki etykiet do `file_contexts`, `property_contexts` i `hwservice_contexts`. Budowanie samo sprawdza reguły `neverallow`.
4. **Próba enforcing:** obraz boot z `androidboot.selinux=enforcing`, wgrany na partycję boot tak jak każde jądro (`fastboot flash boot`, nigdy `fastboot boot`). Obraz boot z trybem permissive zostaje jako wycofanie.
5. **Wynik:** po jednym dniu bez nowych odmów zmiana w `BoardConfig.mk` na stałe.
