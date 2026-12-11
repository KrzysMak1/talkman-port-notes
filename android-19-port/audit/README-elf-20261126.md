# Kontrole przed pierwszym startem: usługi i biblioteki (26.11.2026)

## 1. Usługi init i domeny SELinux (`service_domains.py`)

Na obrazach z referencji v9, czyli dokładnie tym, co trafi na telefon. Etykiety czytane z obrazów (`debugfs`), przejścia `init → domena` z polityki CIL, kolejność plików rc jak w init (`override`, APEX na końcu). 143 usługi, wynik w `service-domains-v9.md`.

| Ustalenie | Znaczenie | Działanie |
| --- | --- | --- |
| `perfd` i `cnss_diag` bez pliku, a startują przy każdym uruchomieniu | błąd w logu przy starcie, bez skutków | oznaczone `disabled` (v10) |
| `drm@1.2-service.clearkey` z etykietą `vendor_file` | brak domeny: w permissive działa jako `init`, w enforcing nie wystartuje | etykieta `hal_drm_default_exec` (v10) |
| 4 skrypty talkman (CCI, klapka, bramka modemu, karta SIM) bez przejścia | tylko enforcing/`user` | obsłużone w zestawie `user-build/` |
| `/odm/bin/...` z ramdysku | po przełączeniu korzenia ramdysk znika; tak samo było w działającym 18.1; `qcril-recover` ma działający odpowiednik w vendor | bez zmian |
| `vendor_flash_recovery` bez skryptu | celowe (`BOARD_SKIP_RECOVERY_PATCH`), nigdy nie startuje | bez zmian |
| `adbd` | pierwsza analiza dała fałszywy alarm; definicja z APEX ma `override` | w porządku |

## 2. Biblioteki i symbole (`elf_deps.py`, v9 względem v6)

0 nowych problemów względem v6. 10 brakujących bibliotek i 151 symboli jest wspólnych z działającym 18.1 (moduły aparatu ładowane opcjonalnie, klient RCS, stary `bluetooth.default.so`). 5 symboli z poprzedniego audytu rozwiązują już shimy (Surface, SensorManager). Raport: `elf-report-v9-vs-v6.md`.

| Ustalenie | Znaczenie | Działanie |
| --- | --- | --- |
| `libwvdrmengine.so` (Widevine): 12/14 symboli protobuf-lite 3.0 | wtyczka DRM się nie ładuje: Netflix i inne chronione treści nie działają (tak samo w 18.1) | **naprawione w v10:** własna kopia protobuf v29 pod nazwą `libprotobuf-cpp-lv29.so` (`device/msft/talkman/drm/patch_widevine.py`, edycje tej samej długości w `.dynstr`, sprawdzane) |
| `lib-imsvt.so` (rozmowy wideo): 7 symboli API Androida 8 (`BufferQueue::createBufferQueue` z `IGraphicBufferAlloc`, `GraphicBuffer(ANativeWindowBuffer*, bool)`, `GraphicBuffer::lock(u32, void**)`, `MediaBuffer(sp<GraphicBuffer>)`, `MediaBuffer::graphicBuffer/refcount`, `Fence::~Fence`) | biblioteka się nie załaduje, więc **VT nie zadziała**. `libimsmedia_jni` ładuje ją przez `dlopen` z obsługą błędu, więc IMS i VoLTE nie upadną | otwarte: dwa symbole są proste, ale konstruktory `GraphicBuffer`/`MediaBuffer` zmieniły rozmiar i strukturę (jak `Surface`), a semantyki nie da się sprawdzić bez telefonu |
| `libslimclient.so` (32-bit): wersjonowane symbole QMI | nikt jej nie używa | bez zmian |
