# USB-C: tryb host (OTG) i Display Dock — rozpoznanie (A7, 26.11.2026)

## Sprzęt (DT `kernel/mmo/msm8994/arch/arm64/boot/dts/mmo/common/usbc.dtsi`)

- **Lattice iCE5LP2K** z logiką „UC120 Type-C PHY”: wykrywanie CC (podłączenie, orientacja, rola), bez USB PD i HVDCP.
- **TI HD3SS460**: multiplekser SuperSpeed; piny POL/AMSEL/EN na PMI8994 GPIO 8/9/10 (AMSEL=1 to DisplayPort).
- **VBUS / OTG**: PMI8994 GPIO 5.
- Dziś jądro trzyma POL=0, AMSEL=0, EN=1, VBUS=0, a skrypt `init.talkman.usb.sh` wymusza rolę peripheral/UFP. To tylko tryb urządzenia (ładowanie i ADB/MTP).

## Windows (obraz z telefonu, `windows-display-20261125/36.MainOS.ntfs`)

| Plik | Rola |
| --- | --- |
| `Drivers/ice5lp_2k.sys` (29 KB) | sterownik iCE5LP/UC120 (klient UcmCx). **Bez firmware FPGA**: preambuły iCE `7EAA997E` brak, więc układ ma konfigurację w pamięci NVCM, a sterownik tylko czyta i pisze rejestry UC120. |
| `Drivers/typecmux.sys` (14 KB) | sterowanie HD3SS460 (`\\??\\TypeCMux`) |
| `Drivers/hdmidpi.sys` (101 KB) | „HdmiDpi driver” (Microsoft Mobile 2015), otwiera TypeCMux: obraz do Display Dock przez multiplekser w trybie DP |
| `Drivers/UcmCx.sys`, `UcmTcpciCx.sys`, `UcmUcsi.sys` | systemowy menedżer złącza USB-C |
| `Drivers/UMDF/MiraDisp.dll` | Miracast |
| `Windows/DockingController` | aplikacja Continuum |

## Co trzeba zrobić

1. **Sterownik UC120 w jądrze**: magistrala i adres iCE5LP (z rejestru/ACPI Windows albo z deasemblacji `ice5lp_2k.sys`), mapa rejestrów (stan CC, orientacja, Rd/Rp, przerwanie), zgłaszanie zdarzeń do `dual_role_usb`.
2. **Tryb host (OTG)**: po wykryciu urządzenia (Rd na CC) ustawić POL według orientacji, włączyć VBUS (PMI GPIO 5 + regulator OTG smbcharger), przełączyć dwc3 na host; wyłączyć VBUS po odłączeniu. **Warunek bezpieczeństwa:** nigdy VBUS, gdy wykryto źródło zasilania (ładowarkę). Pomyłka to ryzyko uszkodzenia sprzętu, więc tylko z testem na telefonie, krok po kroku.
3. **Display Dock**: AMSEL=1 i rozpoznanie toru obrazu z `hdmidpi.sys`. MSM8992 ma wyjście HDMI w MDSS (`CONFIG_FB_MSM_MDSS_HDMI_PANEL=y`); trzeba ustalić, czy między SoC a złączem jest konwerter, i jak Windows go programuje. Duża praca odtwórcza.
4. **Miracast**: niezależnie od USB-C. Sprawdzić biblioteki WFD Qualcomma dla 12L. Najmniejsza z tych prac.

Kolejność: 4 (Miracast), potem 1 i 2 (OTG), na końcu 3 (Dock). Wszystko wymaga telefonu z Androidem.
