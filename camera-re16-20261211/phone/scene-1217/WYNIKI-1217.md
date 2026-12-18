# Test w scenie 17.12.2026 wieczór (ciepłe światło sztuczne, lampa aparatu OFF)

Telefon: jądro E7 (Hill uśpiony), moduły E1–E5 + E8b, APK 9662. Sterowanie przez adb Wi-Fi.

| Seria | Co | Wynik |
|---|---|---|
| A-wszystko | tył, wszystkie propy E1–E5 | biała kartka 187/172/158 (B/G 0,92), ostre; ARC 4,8–5,2 s |
| C-bez-awbmode5 | tył, `awbmode5=0` | zdjęcie = A; **podgląd bez turkusu** (AWB 2883 K zamiast 2003 K) |
| B-bez-nowych | tył, 12 nowych propów = 0 (awbmode5 też 0) | kartka 121/122/113: ciemniej, płasko, nieostro (1 zdjęcie) |
| FA / FB | przód z poprawkami / bez | identyczne; **silny zielono-turkusowy odcień w obu** (luka 30 niezależna od E1–E5); tekst w JPEG czytelny (nie lustrzany) |
| FH | przód, `hwjpeg=1` (E8b) | HW 93–117 ms (SW 167–185), silnik 21 ms, blokada bez czekania |
| RH | tył, `hwjpeg=1` | HW 188–204 ms (SW 601–829), silnik 67 ms |

Wnioski:
- E1–E5 na tylnym zdjęciu działają (jasność, ostrość, biel). Potwierdza B1 i część B2/B4.
- `awbmode5=1` psuje podgląd w ciepłym świetle → ustawione 0 (błąd E3 do analizy).
- `RE16_SRGB_IOCTL ... off=000/000/000` we wszystkich seriach → poprawka czerni E5 nie działa (do analizy).
- Luka 30: zebrany komplet FA-przod-wszystko/ (arc-dump-front.packet RAW, Kurre, DNG, JPEG, logcat).
- E8b: sprzętowy JPEG działa, zostaje włączony (`re16.hwjpeg=1`).
- Uwaga: restart stosu aparatu tuż po użyciu potrafi zawiesić cameraserver w D (msm_create_command_ack_q); raz wymagał restartu telefonu.

Po teście: screen_off_timeout przywrócony (30000), stayon wyłączone, arcdump/arcdiag 0, RAW w aplikacji wyłączony, lampa tyłu w aplikacji pozostawiona OFF (było ON).
Niezrobione: twarz, wideo + zoom AF, scena dzienna, zoom/mniejszy rozmiar dla hwjpeg, lampa.
