# Paczka W13b (po W13 i jądrze L2)

Tylko biblioteki zbierania danych. APK 9669, jądro, sepolicy i propy bez zmian. Przy
`re16.diagpack` nieustawionym obraz i sterowanie są jak w W13.

Pliki: files.txt (6). Baza: base.sha256 (HAL, AF, sensor_ack z W13; gamma i warp z W1;
obserwator żyroskopu z builda ROM z 10.12). Jeśli telefon ma inną wersję, deploy.sh kończy
z kodem 2 i niczego nie zmienia.

    ./deploy.sh        wgranie (kopie oryginałów w phone-backup/)
    ./rollback.sh      powrót do bazy

Po wgraniu zalecany restart, potem sesja: ../../../../phone/w13b-sesja.sh
