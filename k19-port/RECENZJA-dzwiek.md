# Recenzja D2-dzwiek-hal (22.12.2026): bezpieczne domyślnie, warunkowo; poprawić przed wgraniem
Ścieżki: android-19/hardware/qcom/audio/hal, android-19/device/msft/talkman/audio, D2-dzwiek-hal/deploy
1 audio_policy_configuration.xml:41,126,149 + platform.c:3681: wejście FM Tuner nagrywa handset-mic (także bez propa). Dodać SND_DEVICE_IN_CAPTURE_FM -> capture-fm albo usunąć z polityki do czasu potwierdzenia układu.
2 deploy.sh:32-40,66: rollback odmawia przy INNY/brakującym pliku. W trybie rollback przywracać, gdy kopia zgadza się z base.sha256 i numerem; test w deploy_test.sh.
3 (fm=1) audio_hw.c:1677,2894, fm.c: przy rozmowie FM przechodzi na voice-*, reset ścieżki speaker daje PGA 22 z jądra = 15 dB. Zatrzymać/wyciszyć FM przy wejściu w rozmowę, nie przenosić na urządzenia głosowe; reset nie może przekroczyć 18.
4 audio_hw.c:765: spk_pga obejmuje voice-speaker: wykluczyć SND_DEVICE_OUT_VOICE_SPEAKER*.
5 fm.c:362: sprawdzić urządzenie przed fm_stop.
6 deploy.sh: sprzątać .d2new, przywracać /vendor ro.
Do sprawdzenia też BEZ FM: czy reset ścieżki speaker (22 z jądra) może zagrać 15 dB w zwykłym użyciu; HAL powinien mieć wartość początkową 18 w mixer_paths (init).
Telefon: BT NB/WB z NREC i bez (może się pogorszyć), sumy bazy, "battery guard on" w dmesg.
