# Natywny HAL1 aparatu w 12L

12L usunął z usługi aparatu obsługę HAL1 (`device1/CameraHardwareInterface`, `api1/CameraClient`). W 18.1 tryb „tylko JPEG” Aparatu otwierał HAL1 przez `Camera.openLegacy(id, 0x100)`. Ta łatka przywraca tę drogę w 12L: dokładnie jedną, dla klientów, którzy o nią poproszą, i tylko gdy urządzenie ją włączy.

Kod napisał Codex (limit wyczerpał się w trakcie). Przegląd, sprawdzenie stałych i budowanie zrobiłem ja. Łatka: `hal1.patch` (frameworks/av i frameworks/base, 15 plików).

## Jak działa

- **Włącznik:** `persist.camera.talkman.nativehal1=1` (już jest w `system.prop` i `vendor.prop` z 18.1). Bez niego zachowanie jest takie jak w czystym 12L.
- **Dostawca:** `CameraProviderManager` przyjmuje urządzenia `device@1.0/legacy/N`, które dostawca 2.4 legacy podaje, gdy HAL ma `open_legacy`.
  - Wpis HAL1 jest **aliasem** wpisu HAL3 o tym samym ID, rejestrowanym po nim. Metadane, liczba kamer, lista API1 i stan dostępności pochodzą z HAL3.
  - `findDeviceInfoLocked` woli HAL3, więc Camera2, ARC i wszystkie dotychczasowe ścieżki się nie zmieniają.
- **Usługa:**
  - nowe AIDL `ICameraService.connectLegacy(client, id, halVersion=0x100, ...)` z UID i PID wywołującego;
  - `connectHelper(requireNativeHal1)` tworzy `CameraClient` (HAL1) tylko wtedy, gdy `canOpenNativeHal1(id)` daje prawdę. W przeciwnym razie zwraca `ERROR_DEPRECATED_HAL`, a nie po cichu HAL3;
  - zwykłe `connect()` dalej używa `Camera2Client` (HAL1 przez HAL3).
- **Klient:** `api1/CameraClient` i `device1/CameraHardwareInterface` przeniesione z 18.1 i dostosowane do 12L:
  - ID jako tekst;
  - logowanie przez `CameraServiceProxyWrapper`;
  - `startCameraStreamingOps` (AppOps);
  - wskaźnik zwrotny jako `wp<CameraClient>` zamiast numeru kamery;
  - stałe Qualcomma (histogram 20/21, longshot 23/24, metadane 26/27, wiadomości 0x1000/0x2000) zgodne z `system/camera.h` z 18.1.
- **Framework:** `Camera.openLegacy(id, 0x100)` wywołuje JNI `native_setup(..., halVersion)` → `Camera::connectLegacy`. Błąd daje `RuntimeException`, a Aparat 9646 wraca wtedy do `Camera.open(id)`.
- **Bitowość:** `cameraserver` jest 32-bitowy (`compile_multilib: "32"`), bo HAL `camera.msm8992` i `camera.device@1.0-impl` w vendor są 32-bitowe, jak w 18.1.

## Sprawdzone bez telefonu

- Stałe Qualcomma porównane z `android/system/core/libsystem/include/system/camera.h`.
- Vendor 12L ma `camera.device@1.0-impl.so` i `android.hardware.camera.provider@2.4-legacy.so`. Dostawca `LegacyCameraProviderImpl_2_4` podaje `device@1.0`, gdy HAL ma `open_legacy`.
- Kompilacja: zbudowanie 5 (`logs/android-19-build5.log`).

## Do sprawdzenia na telefonie

- `dumpsys media.camera`: 2 kamery (bez podwójnych wpisów HAL1).
- Logcat `CameraService: Native HAL1 for API1 camera 0` po wybraniu w Aparacie trybu „tylko JPEG”.
- Zdjęcie JPEG w tym trybie, potem przejście z powrotem na Camera2/ARC bez restartu usługi.
