# microG w ROM-ie 12L

- **Wersja:** microG v0.3.18.252432 (12.11.2026), pobrana z wydania projektu microG na GitHubie (`github.com/microg/GmsCore/releases`):
  - `com.google.android.gms-252432036.apk` (108,5 MB, SHA-256 `1094fa60ace2367ac52bd08d1bd4f33fa8144ba930e355121b28234b8ebbf382`), microG Services;
  - `com.android.vending-84022636.apk` (4,2 MB, SHA-256 `3f1bde2f72bca746fbb53b61a32c2a85fcb026f886ee96d6fe9a05de9a6c6d5b`), microG Companion.
- **Sprawdzone:**
  - certyfikat podpisu APK `O=NOGAPPS Project, C=DE`, SHA-256 `9bd06727e62796c0130eb6dab39b73157451582cbd138e86c468acc395d14165`;
  - podpisy PGP „Good signature” od `microG Project Team <pgp@microg.org>`, klucz `22F7 96D6 E62E 6625 A0BC EFEA 7F97 9A66 F3E0 8422`.

## Podszywanie się pod podpis (signature spoofing)

**LineageOS 19.1 ma je już wbudowane, w wersji ograniczonej.** Zobacz `frameworks/base/services/core/java/com/android/server/pm/PackageManagerService.java`, `isMicrogSigned()` i `generateFakeSignature()`:

- działa tylko na buildzie debuggable, a nasz ROM to `userdebug`; **po przejściu na build `user` microG przestanie działać** i wtedy trzeba będzie dodać łatkę;
- tylko dla `com.android.vending` i `com.google.android.gms`, i tylko gdy są podpisane prawdziwym certyfikatem microG (`MICROG_REAL_SIGNATURE`);
- jedyny podpis, jaki wolno im przedstawić, to podpis Google (`MICROG_FAKE_SIGNATURE`), zadeklarowany przez microG w meta-danych `fake-signature`.

Żadna inna aplikacja nie może podszyć się pod podpis. Łatka z osobnym uprawnieniem `FAKE_PACKAGE_SIGNATURE`, przygotowana przez Codex, **nie została zastosowana**: byłaby drugim, luźniejszym mechanizmem.

Integracja w ROM-ie (aplikacje uprzywilejowane, uprawnienia, lokalizacja sieciowa) jest w `device/msft/talkman/microg/`.
