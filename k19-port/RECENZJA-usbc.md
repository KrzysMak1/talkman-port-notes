# Recenzja USB-C (22.12.2026), do poprawy. mode 0/1: można wgrać; 2: tylko z kalibracją; 3 i 4: NIE przed poprawkami
K1 uc120_pd.c:295,318 rekurencja sink_request<->handle_msg (dr_swap=1): flaga i obsługa w pd_run. Test recenzja/poc.c
K2 uc120_core.c:170 zapis 0xff do INT kasuje zdarzenie z okna odczytu, zgubione odpięcie = VBUS zostaje: zapisywać tylko odczytane bity + ponowny odczyt; w roli źródła okresowo sprawdzać CC.
W1 dwc3-msm.c:2339, dwc3_otg.c:75,318: set_host(false) czyści ext_vbus przed zmianą ID, start_host może włączyć boost. Nie czyścić flagi przy wyłączaniu.
W2 uc120_pd.c:225,283,295,365,421 pętle bez końca pod uc->lock: łączny limit czasu/komunikatów, sprawdzać mode w pd_alive.
W3 uc120_main.c:525 brak kalibracji = wartości nominalne po cichu: bez kalibracji nie ustawiać limitu, ostrzeżenie.
W4 uc120_source.c:204 brak reakcji na spadek napięcia: <4,4 V przez kilka kroków -> VBUS off + blocked.
W5 uc120_source.c:279, uc120_main.c:387 stary limit po odpięciu docka: przy usb present != 1 zapisać 0.
W6 uc120_main.c:425 zawijanie 32-bit jiffies_to_msecs 5 min po starcie: ktime_to_ms(ktime_get()).
Drobne: pd.c:422,326 Request bez kontroli prądu; core.c:561 suspend zeruje blocked; core.c:440 Rd przy niewyłączonym booście; pd.c:476 PHY zostaje źródłem po hard reset; core.c:201 kontrakt 900 mA vs 1500; make-talkman-usbc-dtb.py:95 pinctrl sleep; raport myli się, że boost gaśnie z IRQ; HS PHY qcom,hsphy-init-host już jest w DTB.
