# W8 po W7 · Codex (W8)

Paczka lokalna, wyłącznie trzy biblioteki ARM32 w vendor. Bez boot, APK i zmian ustawień. Wymaga pełnego W7 po W1 → W2 → W3 → W6 → W4 (z W5). Najpierw zakończyć [kontrolę W7](../../W7-latki-pending/PROCEDURA-TESTU.md). Cztery sumy polityki W7 i trzy sumy zależności w prereq.sha256 są kontrolą plików. Nie weryfikują aktywnego boot, domeny aplikacji ani wersji APK.

Dla Opusa na hoście z działającym dostępem root, po zamknięciu aparatu, z tego katalogu.

```bash
export LUMIA=<SERIAL>
(cd new && sha256sum -c ../new.sha256)
bash deploy.sh
```

Skrypt dopuszcza dla każdego pliku bazę z base.sha256 albo wersję W8 z new.sha256. Zachowuje oryginały w phone-backup/ z sumami i zrzutami ustawień. Używać jednej kopii katalogu na egzemplarz telefonu. Nie kasować kopii między próbami. Brak bazy, nieznany SHA lub uszkodzona kopia blokują zapis. Wymagana możliwość zapisu do /vendor. Po remount sprawdzić tryb montowania i wrócić do zwykłego stanu przez restart urządzenia po próbach.

Pliki .w8tmp są sprawdzane przed zatrzymaniem usług. Skrypt sprawdza ich stan, podmienia pliki pojedynczo, przywraca etykiety, uruchamia usługi i sprawdza sumy. EXIT/INT/TERM sprzątają pliki tymczasowe i próbują wznowić usługi po błędzie. Po zerwaniu połączenia mogą zostać mieszane wersje. Zamknąć aparat, odzyskać łączność i ponowić tę samą operację albo wycofać W8. Nie rozpoczynać zdjęć z mieszaną bazą.

Po [próbach 0→1→0](../PROCEDURA-TESTU.md) przywrócić ręcznie zapisane ustawienia. W razie wycofania W8 przed wycofaniem W7 uruchomić z zachowanego katalogu paczki

```bash
(cd phone-backup && sha256sum -c ../base.sha256)
bash rollback.sh
```

Powrót sprawdza bieżące pliki względem obu manifestów i przywraca tylko oryginały z tego urządzenia. Pliki new/ nie są wymagane do powrotu. Przy braku kopii nie wymuszać podmiany. W razie problemu sprawdzić stan qcamerasvr, camera-provider-2-4, cameraserver i AVC. Test skryptu był lokalny na atrapie.
