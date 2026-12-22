# W3 — `re16.tnrwin=1` (N1 zad. 8) psuje podgląd na telefonie: kolorowe bloki / ghosting

Wykonawca: Neon (gemini-4-neon-high); przy limicie Sonnet w agy („Sonnet-agy (W3)”). Start po „STAN ETAPU W2: zakończony offline”.
Katalog roboczy: $WORK. Zasady: `../../COMMON.md`, `rear-fix/LOCKS.md`, build pod
`flock $WORK/.android-build.lock`, bez adb/telefonu (testuje Opus), bez commitów, nie cofać F1–F11/N1–N6b/W1/W2.
Graf: z $PROJECT `graphify def/callers` przed grep.

## Dowód z telefonu (19.12 ~22:00, W1 wgrane)
- Zestaw: nativemodes=1, arcwin1to1=1, yboost/la40frame/wbcap=1, abfoff/colorconv/demosaic/chromaoff/ltmwin=1, bpc44=2, cppdyn=1 — podgląd OK.
- Dołożenie `persist.vendor.camera.talkman.re16.tnrwin=1` (+ pełny restart usług) → podgląd tyłu z dużymi pomarańczowymi/fioletowymi
  blokami nałożonymi na obraz, ghosting przy ruchu (zrzut: `camera-re16-20261211/phone/tnrwin-artefakty-20261219.png`).
  Po `tnrwin=0` natychmiast czysto. Właściciel: „kolory źle”.
- Wcześniej pojedynczo (`phone/X6h-tnrwin.*`, statyw, bez ruchu) zdjęcie ARC OK, logi `RE16_TNRWIN`, `RE16_TNRWIN_HAL3` — więc błąd dotyczy
  strumienia podglądu/wideo CPP TNR (referencja/scratch, rozmiar bufora, format, stride, kolejność klatek, mapowanie IOMMU, parametry TNR).

## Do zrobienia
1. Ustal przyczynę (N1 RAPORT zad. 8, `postprocess_mask` / `CAM_QCOM_FEATURE_CPP_TNR` w `QCamera3HWI.cpp`, `persist.camera.hal3.prv.feature`,
   bufory scratch TNR w `mm-camera`/CPP, `talkman_cpp_tnr_trace` w jądrze). Porównaj z Windows (jak Windows robi TNR podglądu: `qccamisp`/CPP).
   Sprawdź, czy TNR CPP w ogóle działa z natywnymi trybami (`nativemodes=1`) i rozdzielczością podglądu Clarka; czy referencja jest
   unieważniana po zmianie trybu/AE.
2. Popraw albo, jeśli nie da się offline bez dowodu — dodaj diagnostykę (logi parametrów bufora/ref przy `re16.tnrdiag=1`) i zaproponuj
   minimalny test na telefonie (jakie logi/dmesg zebrać, przy jakim ruchu). Wszystko dalej za `re16.tnrwin` (0).
3. Build, `W3/modules.sha256`, `W3/run-checks.sh`, regresje N1/N6/W2, mini-paczka `W3/deploy/` jak W2 (LUMIA=<PHONE-IP>:5555), test na sucho.
Wyjście: `W3/RAPORT.md`, wiersz W3 w `KOLEJKA-1do1.md`, „NIE 1:1 z Windows” jeśli dotyczy + LUKI.md, na końcu **„STAN ETAPU W3: zakończony offline”**.
