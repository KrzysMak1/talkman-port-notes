Task: PRZEBAZUJ łatkę 04 (wspólny render HDR) na AKTUALNE drzewo. Output: <out>.

Łatki 01-03 z camera-re13-20261207/known-fixes są JUŻ zastosowane na drzewie android-19 (DNG worker zmienił windows_arc/Android.mk, dodał talkman_icaros_dng.c, device.mk). Dodatkowo talkman_icarosd.c w drzewie ma kod próbnika temperatury (wersja temp2 z integracji v22), więc numery linii różnią się od bazy, na której generowałeś 04 — stąd konflikt.

Oryginalna łatka 04: camera-re13-20261207/known-fixes/04-hdr-shared-render.patch (logika: jeden worker talkman-icaros-hdr-pair renderuje Natural+Artistic w jednym przebiegu, z powrotem do dwóch przy błędzie; gated prop persist.camera.talkman.hdr_pair; dodaje talkman_hdr_pair_worker.inc; wpis w Android.mk).
AKTUALNY stan plików do przebazowania (z drzewa po 01-03):
- camera-re13-20261207/rebase-current-icarosd.c  (= android-19/device/msft/talkman/camera/windows_arc/talkman_icarosd.c)
- camera-re13-20261207/rebase-current-Android.mk (= .../windows_arc/Android.mk, już z wpisem DNG z łatki 01)

Wygeneruj NOWĄ łatkę 04 (z kontekstem -U3, nie zero-context), która:
- stosuje się czysto przez `git apply -p1` na obecnym drzewie (po 01-03),
- zachowuje tę samą logikę HDR-pair i ten sam plik talkman_hdr_pair_worker.inc,
- jej wpis w Android.mk współistnieje z wpisem DNG (nie nadpisuje go),
- trafia w talkman_icarosd.c po właściwych kotwicach treści (char in[3][40]; ; linia execl HDR; copy_out; blok artistic/ftruncate), nie po numerach linii.
Zweryfikuj `git apply --check -p1` na skopiowanych plikach (zbuduj mały sandbox z tych dwóch plików w strukturze android-19/device/msft/talkman/camera/windows_arc/ i sprawdź). Zapisz nową łatkę jako 04-hdr-shared-render-rebased.patch i krótkie README co zmieniłeś. Kompilacja helpera jak wcześniej. Tylko aparat.
