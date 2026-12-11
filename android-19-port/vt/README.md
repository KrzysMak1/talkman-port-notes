# Rozmowy wideo (VT) w 12L: brakujące API Oreo dla `lib-imsvt.so` (26.11.2026)

## Problem

`lib-imsvt.so` (Nexus 5X 8.1, obie architektury) importuje 7 symboli, których 12L nie eksportuje. Linker rozwiązuje symbole przy ładowaniu, więc biblioteka się nie ładowała i wideo nie działało. `libimsmedia_jni` ładuje ją przez `dlopen` z obsługą błędu, więc VoLTE nie było zagrożone.

| Symbol Oreo | Gdzie w bibliotece |
| --- | --- |
| `GraphicBuffer(ANativeWindowBuffer*, bool)` | `VideoReceiver::ConfigureDecoder`, `EnablePort` (bufory wyjściowe dekodera z okna) |
| `MediaBuffer(const sp<GraphicBuffer>&)` | tamże, zaraz po `GraphicBuffer` |
| `MediaBuffer::graphicBuffer() const` | `FillNativeBuffer`, `Start`, `ClearScreen`, `cancelBufferToNativeWindow`, demontaż |
| `MediaBuffer::refcount() const` | `ReleaseOutputPort`, `ReleaseMediaBuffersAfterReconfigure`, `MovetoLoadedState`, `TearDown` |
| `GraphicBuffer::lock(uint32_t, void**)` | `ClearScreen` |
| `BufferQueue::createBufferQueue(..., const sp<IGraphicBufferAlloc>&)` | `RecordingBuffer::createqueuebuffer` |
| `Fence::~Fence()` | `VideoTransmitter::StopRecord`, `interrupt` |

## Ustalenia z deasemblacji (arm64 `imsvt64.dis`, arm Thumb `imsvt32t.dis`)

- Obiekty alokuje sama biblioteka (`operator new`) i woła na nich konstruktor:
  - `GraphicBuffer`: 232 B (arm64) / 136 B (arm), a w 12L zajmuje 256 / 160 B;
  - `MediaBuffer`: 104 / 52 B, w 12L 104 / 52 B.
- Na `MediaBuffer` biblioteka woła tylko eksportowane `setObserver`, `refcount`, `graphicBuffer` oraz wirtualny slot 0 vtable, czyli `release()` (ten sam slot w Oreo i w 12L, `MediaBufferBase`).
- `release()` bez obserwatora i z licznikiem 0 robi `delete this`, tak samo w obu wersjach.
- `RefBase` jest pierwszą bazą dynamiczną, więc leży pod offsetem 0 w obu wersjach. `sp<GraphicBuffer>` w bibliotece woła `RefBase::incStrong` bez przesunięcia wskaźnika.
- `MediaBufferObserver::signalBufferReturned` jest w slocie 2 w obu wersjach.

## Rozwiązanie

- **`libshims/imsvt` (`libtalkman_imsvt_shim`)**, ładowany przez `TARGET_LD_SHIM_LIBS` dla obu `lib-imsvt.so`:
  - `LegacyDecls.cpp` deklaruje kształty klas z Oreo, więc kompilator sam tworzy dokładne nazwy symboli i ABI (np. zwrot `sp` przez x8 na arm64);
  - `LegacyImpl.cpp` działa na prawdziwych klasach 12L:
    - `GraphicBuffer` z tym samym uchwytem, `WRAP_HANDLE` (`TAKE_HANDLE`, gdy `keepOwnership`);
    - `MediaBuffer` jako podklasa z `sp<GraphicBuffer>` i referencją do bufora okna (odpowiednik `mWrappedBuffer` z Oreo, przekazywany z `GraphicBuffer` do `MediaBuffer`). Nic nie przecieka, bo destruktor podklasy zwalnia oba pola;
    - `lock(usage, vaddr)` woła wersję 12L z nullami;
    - `createBufferQueue` pomija alokator;
    - `~Fence` zamyka deskryptor tak jak domyślny destruktor 12L.
  - Kontrole: `static_assert` rozmiarów, a w czasie pracy `malloc_usable_size` bloku (przerwanie z czytelnym komunikatem zamiast uszkodzenia sterty).
- **`ims/patch_video_blobs.py`** podnosi alokacje i sprawdza bajty przed zmianą:

  | Obiekt | arm64 | arm |
  | --- | --- | --- |
  | `GraphicBuffer` | 232 → 256 | 136 → 160 |
  | `MediaBuffer` (podklasa: 120 / 60 B) | 104 → 128 | 52 → 64 |

  Instrukcje sprawdzone deasemblerem: `mov x0,#0x100`, `mov x0,#0x80`, `movs r0,#160`, `movs r0,#64`.
- `MediaBuffer::refcount()` w 12L jest inline. Podklasa go nadpisuje, żeby plik implementacji nie emitował ukrytej kopii, przez którą eksportowany symbol stałby się ukryty.

## Test na telefonie

1. VoLTE zarejestrowane (najpierw zapis IMS do modemu, `volte/`).
2. Rozmowa wideo w obie strony; logcat: `ImsVideoCallProvider`, `VideoReceiver`, `talkman imsvt shim` (komunikat przerwania oznaczałby niezałatany blob).
3. `cat /proc/$(pidof com.android.ims ...)/maps | grep imsvt`: biblioteka załadowana razem z `libtalkman_imsvt_shim.so`.
4. Kilka połączeń z rzędu, zmiana orientacji i rozłączenie w trakcie: brak awarii, brak rosnącej pamięci procesu.
