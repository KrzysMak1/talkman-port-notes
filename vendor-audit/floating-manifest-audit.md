# Read-only audit pływających revision manifestu LOS 18.1

Data: 2026-10-25. Zakres: `work/android/.repo/manifests/default.xml`, dołączony `snippets/lineage.xml`, lokalny `talkman.xml` oraz rzeczywiste HEAD wszystkich projektów. APN pozostaje poza zakresem, jest audytowany oddzielnie przez parenta. W tym zadaniu nie zmieniono żadnego pliku źródłowego ani niczego na telefonie.

## Wynik manifestu i synchronizacji

- Łącznie 874 deklaracje projektu po zastosowaniu lokalnych `extend-project`; 866 obecnych projektów ma HEAD dokładnie zgodny z lokalnym obiektem wskazywanym przez efektywne revision. Nie wykryto checkoutu innej gałęzi.
- 8 nieobecnych projektów ma jawne `notdefault` i dotyczy IDE/narzędzi: `external/adt-infra`, `tools/adt/idea`, `tools/base`, `tools/build`, `tools/idea`, `tools/motodev`, `tools/studio/cloud`, `tools/swt`. Nie są brakami domyślnego ROM builda.
- Podstawowe źródła: AOSP `android-11.0.0_r46` (563 projekty), LOS `lineage-18.1` (237), rodzina `lineage-18.1-*`, 11 lokalnych/manifestowych pinów SHA oraz jeden uzasadniony wyjątek AOSP `android-11.0.0_r25` (`hardware/qcom/neuralnetworks/hvxservice`, grupa `wahoo`). Nie ma revision `master` ani jawnej gałęzi LOS >18.1 / AOSP >11.
- `build/make/core/version_defaults.mk:91,154` potwierdza Android 11 / API 30. To nie jest dowód kompilowalności całego drzewa.
- Manifest zawiera 15 projektów na `main`: 5 WebView, 9 infrastruktury/narzędzi oraz APN analizowany osobno. Wszystkie te `main` są nadal pływające; przypięcie głównego manifestu do SHA **nie przypina** HEAD poszczególnych branch revisions.
- Firmware `firmware/microsoft/talkman` ma `upstream=main`, ale właściwe revision jest już stałym SHA `e9e9fac86db9dfd0a1992062987cfcbfd92403c7`; samo `upstream` nie powoduje pływania checkoutu.

## Potwierdzony blocker WebView i zgodność API

W chwili sprawdzenia `external/chromium-webview/prebuilt/{arm,arm64,x86,x86_64}/webview.apk` zawierały wskaźniki Git LFS, nie pliki ZIP/APK (133/134 B). Dla arm wymagany obiekt ma 98 126 751 B, dla arm64 260 835 655 B. Root został poinformowany i sam zajmuje się pobraniem LFS; ten audyt nie pobierał całych APK ani nie modyfikował repozytoriów.

Oficjalny `.lfsconfig` kieruje do `https://review.lineageos.org/LineageOS/android_external_chromium-webview_prebuilt_arm64.git/info/lfs`. GitHub LFS zwraca dla tego obiektu 404, podczas gdy oficjalny Gerrit LFS poprawnie wydaje URL. Nie należy uznawać GitHub LFS 404 za brak pliku w projekcie.

Dla aktualnego arm64 (`5de662a4d42b57a2efe4114e499d38fa3ce41f9d`, LFS SHA256 `1d2f61832b2596b0046cb82cf3634609ea866098d097a83fac27c35272ac726a`) wykonano odczyt HTTP Range central directory ZIP i jednego wpisu `AndroidManifest.xml`, łącznie ok. 151 KB. `aapt dump xmltree` z dostarczonego w LOS18.1 narzędzia daje kod 0 i potwierdza:

- package `com.android.webview`, versionName `156.0.8078.47`;
- minSdkVersion **29**, targetSdkVersion / compileSdkVersion **37**;
- minSdk 29 <= API 30, więc **nie ma blokady instalacji z powodu zbyt wysokiego minimum Androida**;
- `WebViewLibrary=libwebviewchromium.so`, `multiArch=true`, `use32bitAbi=true`.

Wynik `aapt dump badging` na diagnostycznym ZIP zawierającym tylko manifest podał te same wersje, ale zwrócił kod 1 z powodu braku `resources.arsc` / ikony. Nie jest to błąd oryginalnego APK; root powinien powtórzyć badging na pełnym pobranym APK. Do czasu weryfikacji ZIP, native libraries i pełnego builda nie ogłaszam pełnej zgodności WebView156 z ROM-em.

`patches/os_pickup.mk` używa klasycznego `BUILD_PREBUILT` / `LOCAL_PRODUCT_MODULE`, a zmienną `LOCAL_ENFORCE_USES_LIBRARIES=false` ustawia tylko dla API >=31. Android11 `app_prebuilt_internal.mk` domyślnie wymusza uses-libraries tylko wtedy, gdy moduł je deklaruje; ten moduł ich nie deklaruje. Nie zidentyfikowano tu jawnego nowego wymagania Soong/Make blokującego 18.1. Wysoki targetSdk37 sam w sobie nie oznacza minSdk37.

## Pozostałe pływające projekty

9 projektów `lineage/*` na main to infrastruktura i narzędzia. W ich drzewach nie ma `Android.mk` ani `Android.bp`. Przeszukanie standardowych punktów wejścia builda znalazło wyłącznie pomocnicze wywołanie `lineage/scripts/repopick/repopick.py` w `vendor/lineage/build/envsetup.sh:923`; nie jest to samoczynny etap kompilacji. Nowsze treści (np. crowdin lineage-24.0, wiki Android17) nie zmieniają wersji platformy ROM.

Dla powtarzalności należy przypiąć 5 projektów WebView do jednego spójnego wydania (poniżej aktualne SHA). Przypięcie narzędzi/infra można również wykonać, ale nie ma dowodu, że blokują ten ROM. Brak podstaw do cofania WebView tylko z powodu nazwy `main`.

| Projekt | HEAD podczas audytu | Data / temat |
|---|---|---|
| `external/chromium-webview/patches` | `ef69054c74f7d8306446969136c806738169f1e1` | 2026-10-20 Update Chromium Webview to 156.0.8078.47 |
| `external/chromium-webview/prebuilt/arm` | `472d0ac3cf8e78982807bedd20279a537d6cdf68` | 2026-10-21 Update Chromium Webview arm to 156.0.8078.47 |
| `external/chromium-webview/prebuilt/arm64` | `5de662a4d42b57a2efe4114e499d38fa3ce41f9d` | 2026-10-21 Update Chromium Webview arm64 to 156.0.8078.47 |
| `external/chromium-webview/prebuilt/x86` | `63a11af88b3c3ef7daa95f5d059740b354df9f2b` | 2026-10-21 Update Chromium Webview x86 to 156.0.8078.47 |
| `external/chromium-webview/prebuilt/x86_64` | `a71893ba05acc77405e46262d458b47ab2b11e54` | 2026-10-21 Update Chromium Webview x86_64 to 156.0.8078.47 |
| `lineage/charter` | `29a6394fe5d27a8b65f8409a47d74d865c5c9049` | 2026-10-01 charter: Allow emulating DT2W with single tap |
| `lineage/crowdin` | `ab74e67614e8e9381ea275b20d2b1c81b1c8c094` | 2026-10-07 config: Initial lineage-24.0 changes |
| `lineage/hudson` | `86a29b431ee62a65c0c4eec0814677f470793b7a` | 2026-10-24 Regenerate device dependency mappings |
| `lineage/mirror` | `ccc3ccc0c9d93752d97e18e196ed4b4375710f1f` | 2026-10-23 Updated to 23-Oct-2026 21:54 UTC |
| `lineage/slackbot` | `ec8ea4d5505905da2151c2dd4608c41b510dbc07` | 2018-01-09 Limit potential spam |
| `lineage/website` | `ca73ca067d4277d1b2cf36f4af387bb7d795b70c` | 2026-10-11 hotfix: 2026-10-11-Changelog-32: Add additional gts7xl maintainer |
| `lineage/wiki` | `7ddd0afd7c4d0a599cda6a4ddb693aa394c78145` | 2026-10-25 wiki: pdx257: Allow A17 FW |
| `lineage/contributors-cloud-generator` | `68b3aa8a899337047ef18b22baa91dea54d9bb18` | 2026-09-27 Bump DEFAULT_CLOUD_SIZE to 2104 |
| `lineage/scripts` | `40ed70fa618f69d7ddc3af50cf337346824389b9` | 2026-10-24 dev: rro: Support `resourcesMap` overlay attr |

## Materiał dowodowy

- `floating-manifest-projects.json`: 874 projektów z efektywnym revision, HEAD i porównaniem do lokalnego refu.
- `webview-arm64-AndroidManifest.xml`: oryginalny binarny manifest pobrany zakresowo z oficjalnego LFS.
- `webview-arm64-manifest-only.apk`: diagnostyczny ZIP, **nie APK do instalacji**.
- `webview-arm64-manifest-aapt.txt`: pełny poprawny dump xmltree, exit 0.
- [Oficjalny wskaźnik WebView arm64](https://github.com/LineageOS/android_external_chromium-webview_prebuilt_arm64/blob/5de662a4d42b57a2efe4114e499d38fa3ce41f9d/webview.apk), [reguły Make WebView](https://github.com/LineageOS/android_external_chromium-webview_patches/blob/ef69054c74f7d8306446969136c806738169f1e1/os_pickup.mk).
