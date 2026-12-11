# Uwierzytelnienie DIAG dla zapisu ustawień IMS

ROM telefonu: v23. Baza łatek: bieżące drzewo v22. Ten katalog zawiera wyłącznie prace offline.

## Stan wyjściowy

- **Udowodnione w poprzednich próbach.** Odczyt EFS działa, a `EFS2_DIAG_PUT` pozostaje bez odpowiedzi przez callback i DCI. Modem nie udostępnia usług QMI IMSA ani IMSS w obecnej konfiguracji.
- **Hipoteza.** Modem może wymagać standardowego uwierzytelnienia SPC w sesji DIAG. Związek między SPC i obsługą `PUT` na tym firmware wymaga próby na telefonie po zatwierdzeniu przez właściciela.

## Plan realizacji offline

1. Zweryfikować ramki oraz dostępność odczytu stanu SPC w materiale lokalnym.
2. Rozszerzyć test DIAG o akceptację, odmowę, blokadę i milczenie przed SPC. Zachować testy bramki, odczytu i rollbacku.
3. Wpiąć jedną próbę SPC po odczycie starych wartości i przed pierwszym zapisem, w tym samym otwarciu transportu.
4. Zbudować ARM64, sprawdzić łatkę na v22 i zapisać dokładną procedurę testu dla Claude'a.
