# W1 — MANIFEST paczki wdrożeniowej (jądro + vendor + sepolicy + APK 9664)

Data złożenia: 19.12.2026 (offline, bez podłączania telefonu).

Stan odniesienia na telefonie: jądro **E7** (`boot-hill-full.img`, `072a831e4ecfc7e0…`), vendor **E8** (`E8-hw-jpeg/deploy/`) + **F1–F5** (`phone/deploy-F5/`, 30 plików z 18.12 15:51), APK **9662-e8** (`7dcd1cb681117e2f…`).

## 1. Partycja boot i aplikacja APK

| Artefakt w `W1/deploy/` | Etap źródłowy | Rozmiar (B) | SHA-256 | Stan vs telefon |
|---|---|---:|---|---|
| `new/boot.img` (→ `/dev/block/mmcblk0p37`) | W1 (E7 hill + F9 OIS standby + N6b CCI SOF ACK) | 10375168 | `<SHA>` | **ZMIENIONY** (vs E7 `072a831e4ecf…`) |
| `apk/Aparat-Lumia-9664-w1.apk` (`org.lineageos.lumiacamera`) | W1 (9662-e8 + N3 q95 + N6b `arcwin1to1`) | 8141356 | `b691dc4ad17085e483bf91bd2a6bf3ca8a57d3e644c5f8bf6829d5d723965a47` | **ZMIENIONY** (vs `9662-e8` `7dcd1cb68111…`, cert ten sam `25b90711…03c4`) |

## 2. Pliki partycji `/vendor` (`deploy/files.txt`, suma wszystkich etapów od 12.12)

Łącznie w `files.txt`: **55** plików — w tym **42** różniących się od stanu wgranego (realnie wgrywane przez `deploy.sh`) oraz **13** identycznych z telefonem (pomijane przez `deploy.sh` po porównaniu SHA-256).

Brak plików `/system/` (żaden etap od 12.12 nie zmodyfikował źródeł `system/` ani `frameworks/`). Brak plików `/data/vendor/...` (celowo wykluczone z paczki). `vendor_file_contexts` nie zmienił się od ROM v27 (12-07). Pliki `device/msft/talkman/{vendor,system}.prop` mają od 12.12 wyłącznie jeden wpis nieobecny w `out/.../build.prop` (`persist.camera.talkman.cafrgb=1`), który jest już ustawiony jako trwały prop na telefonie (`phone/deploy-F5/phone-backup/props.txt`) — nie ma potrzeby nadpisywania `/vendor/build.prop` (gdyby po factory reset brakowało propa: `setprop persist.camera.talkman.cafrgb 1`).

> **Uwaga (N6b ABI):** `vendor/bin/talkman-icarosd` (`0e08d903…`) i `vendor/bin/talkman-icaros-worker` (`ee0a14b7…`) muszą zostać wgrane razem (przy `re16.arcwin1to1=0` daemon wysyła 168 B v1, przy `=1` wysyła 184 B v2). Pliki `libflash_hill.so`, `talkman-hill-setup.sh` i `talkman-hill-flash.rc` pochodzą z wariantu E7 (`TALKMAN_HILL_FLASH=true`, celowo usunięte z `out/` w E7) i są już na telefonie; `libmmcamera_mot_imx230_longexp.so` z N2 zawiera zarówno pełny kod Hill (`TALKMAN_HILL_VENDOR`), jak i tryby N2.

| # | Ścieżka na urządzeniu | Etap źródłowy | Źródło kopii | Rozmiar (B) | SHA-256 | Stan vs telefon |
|---:|---|---|---|---:|---|---|
| 1 | `/vendor/bin/talkman-hill-setup.sh` | E7-full-flash | `E7/deploy/new/` | 2596 | `dc563a0b160b70e0d8945aeb781cc9dba44ca585276b8b588b71edc2c1387fda` | BEZ ZMIAN (= E7) |
| 2 | `/vendor/bin/talkman-hwjpeg` | E8-hw-jpeg | `out/` | 12280 | `cd81a229bccb00359c63eb3046900b2b3b245007f8579dc9fdeca8720d865668` | BEZ ZMIAN (= E8) |
| 3 | `/vendor/bin/talkman-icaros-direct-analyzer` | F8-arc-wejscia | `out/` | 380444 | `100803b4a73a07926df066ae58af6f52e5512af7a3d5675215c3b19b91a76274` | BEZ ZMIAN (= F5) |
| 4 | `/vendor/bin/talkman-icaros-dng` | deploy-F5 | `out/` | 12064 | `a19df8b20a59b0f9a308b9276cc881d38339bb35d9fb7c80c31f917786c098ff` | BEZ ZMIAN (= F5) |
| 5 | `/vendor/bin/talkman-icaros-worker` | N6-wejscia-arc (N6b) | `out/` | 379768 | `ee0a14b75deff70d872410489768826390f09d955438e82ddabd014ec8591d34` | **NOWY / NIEWGRANY** (vs ROM/F5) |
| 6 | `/vendor/bin/talkman-icarosd` | N6-wejscia-arc (N6b) | `out/` | 72992 | `ee1ef21236d947b837d749ddff6c40001740c5e8abbc0edbc391555209895bb3` | **ZMIENIONY** (vs F5 `1d7d81949d81`) |
| 7 | `/vendor/bin/talkman-stock-afd` | deploy-1214 | `out/` | 46100 | `86a2fd5cd410101467f2cf922c86a1e23012acbb626b1f6c9d6fcab45a9bd12e` | BEZ ZMIAN (= deploy-1214) |
| 8 | `/vendor/bin/talkman-stock-awbd` | F7-kolor-heurystyki | `out/` | 40472 | `2032eb740cab1f5bb3d26666b1126db3b4010b231a2ba40d939d67904487646a` | **ZMIENIONY** (vs F5 `aacb9e750c5e`) |
| 9 | `/vendor/bin/talkman-stock-lscd` | deploy-1214 | `out/` | 21452 | `79693397466aefd57f8619b94963827a3d1b5ab0023e2084678b72a98869c968` | BEZ ZMIAN (= deploy-1214) |
| 10 | `/vendor/etc/init/hw/init.talkman.camera.rc` | N5-worker-zsl | `out/` | 4366 | `51ac17f19700c0de4dfb756d780812a217c06ce636bc64ca022ddc681465b760` | **ZMIENIONY** (vs F5 `2caa4dd5e77c`) |
| 11 | `/vendor/etc/init/talkman-hill-flash.rc` | E7-full-flash | `E7/deploy/new/` | 356 | `dd2bdec5166d54fafdf73502fc962c1b85ddb60a093dbb7cf831d6d9226f7dfa` | BEZ ZMIAN (= E7) |
| 12 | `/vendor/etc/init/talkman-icarosd.rc` | N5-worker-zsl | `out/` | 316 | `30a697ea1969648b451cdf2fd6d2bd48049f843c66e7e43c408cdec90a026dfd` | **NOWY / NIEWGRANY** (vs ROM/F5) |
| 13 | `/vendor/etc/init/talkman-ois.rc` | F9-ois-redeye | `out/` | 1360 | `64d3f8f3382be392b0ebfc720b725e8a57f435350265ba13a8683b6e772487be` | **NOWY / NIEWGRANY** (vs ROM/F5) |
| 14 | `/vendor/etc/init/talkman-stock-af.rc` | deploy-1212b | `out/` | 672 | `f5b07a1fa7af755ec73fd1d1c0c043e457035ed34298d0636e353144e17532ee` | BEZ ZMIAN (= deploy-1212b) |
| 15 | `/vendor/etc/selinux/precompiled_sepolicy` | N5-worker-zsl | `out/` | 696093 | `ac99e067b45fb5ec188f5fb5696cf86f3a01a0e677527969f43f050a90bc1300` | **ZMIENIONY** (vs F5 `cc0108bc595a`) |
| 16 | `/vendor/etc/selinux/vendor_property_contexts` | N5-worker-zsl | `out/` | 5678 | `95a0eb4d294ad231708471e982f87cf095401303a32d3a788c8c35a4f3759a39` | **ZMIENIONY** (vs F5 `bde9987450fe`) |
| 17 | `/vendor/etc/selinux/vendor_sepolicy.cil` | N5-worker-zsl | `out/` | 311515 | `27f0a00b68f3153e9111a11f4bfefd31292535e832abe99810f22fae3b65d630` | **ZMIENIONY** (vs F5 `8e341fa2dc18`) |
| 18 | `/vendor/lib/hw/camera.msm8992.so` | N6-wejscia-arc (N6b) | `out/` | 626836 | `74a4e498ca130aed6728ec5a6598b0fbae801af53a5ad4073ee98eb0e2b00852` | **ZMIENIONY** (vs F5 `8a0294f67803`) |
| 19 | `/vendor/lib/libchromatix_mot_imx230_cpp_fullres_vf.so` | N1-neon | `out/` | 76116 | `cadacab333038b5996f17bb478e4bc1520a41e12f0ce8d55d9071e62a379b427` | **ZMIENIONY** (vs F5 `7e120c52fddb`) |
| 20 | `/vendor/lib/libchromatix_mot_imx230_cpp_hfr_120.so` | N1-neon | `out/` | 76116 | `c5578540506e3c07dd4c7e8c5a6a226569a91159483e5b2d5523944602220201` | **ZMIENIONY** (vs F5 `22b4eeff9a14`) |
| 21 | `/vendor/lib/libchromatix_mot_imx230_cpp_liveshot.so` | N1-neon | `out/` | 74688 | `4d295101f7ef15adcb889b2d36ec28d5f58cf3a6bf7f2f790c1d10db2ec893b9` | **ZMIENIONY** (vs F5 `010dd4c22a7e`) |
| 22 | `/vendor/lib/libchromatix_mot_imx230_cpp_liveshot_video_4k.so` | N1-neon | `out/` | 74708 | `252c2a6702dad5bd542bf78b36dd6e48103eb1f016327fa855f65381547efc1c` | **ZMIENIONY** (vs F5 `40f9d8a827b4`) |
| 23 | `/vendor/lib/libchromatix_mot_imx230_cpp_liveshot_video_ihdr.so` | N1-neon | `out/` | 74708 | `b7c0e236c42a50147414167f3290b2d973e29b7cd1be2b69270071b625cc300a` | **ZMIENIONY** (vs F5 `182e80f899f6`) |
| 24 | `/vendor/lib/libchromatix_mot_imx230_cpp_liveshot_video_ihdr_4k.so` | N1-neon | `out/` | 74708 | `ecf3eaa43c62685dc092642d39c780860cde802007f69e7b8c763f37297c4764` | **ZMIENIONY** (vs F5 `b6695a76472c`) |
| 25 | `/vendor/lib/libchromatix_mot_imx230_cpp_snapshot.so` | N1-neon | `out/` | 74688 | `26a87952e83e20ce11e64e13a3d7100e13eb1d5a14565d5760f08a3e735c8382` | **ZMIENIONY** (vs F5 `5f1030572861`) |
| 26 | `/vendor/lib/libchromatix_mot_imx230_cpp_snapshot_night.so` | N1-neon | `out/` | 74708 | `3f66d3aba7420349b2e3d9f74709a4665ad04cf364c549f906e77d6b118707cd` | **ZMIENIONY** (vs F5 `e51524faf1d9`) |
| 27 | `/vendor/lib/libchromatix_mot_imx230_cpp_video.so` | N1-neon | `out/` | 75980 | `ca1139f71366159f8976b2527f6fc499ea7a14cd46aa5e1410a38c744eaf46c7` | **ZMIENIONY** (vs F5 `01a1dc92ce90`) |
| 28 | `/vendor/lib/libchromatix_mot_imx230_cpp_video_4k.so` | N1-neon | `out/` | 76116 | `6c78db853f7b2bc384bd7e43b69c9cdaf7f6bfa0bdac5f3d0f1b661ff0d491c8` | **ZMIENIONY** (vs F5 `63c9b46934c2`) |
| 29 | `/vendor/lib/libchromatix_mot_imx230_cpp_video_ihdr.so` | N1-neon | `out/` | 76152 | `60598472d9dcfda5c9d2b5b693ef4f4141a7bcaf76be248984cb3c9e255d523a` | **ZMIENIONY** (vs F5 `aec8364ae3f4`) |
| 30 | `/vendor/lib/libchromatix_mot_imx230_cpp_video_ihdr_4k.so` | N1-neon | `out/` | 75968 | `b3684f286c69739353ff08baf858b09b41985bd3ce39c419b1ee89a29692cfb3` | **ZMIENIONY** (vs F5 `1adec794e640`) |
| 31 | `/vendor/lib/libchromatix_mot_imx230_default_video.so` | N1-neon | `out/` | 65296 | `1e01d6c82a58bbc8e8a8e791e95ba0b33cf08747c4268525d6c17dda62274138` | **ZMIENIONY** (vs deploy-1212b `04dc1c8d337a`) |
| 32 | `/vendor/lib/libchromatix_mot_imx230_hfr_120.so` | N1-neon | `out/` | 64820 | `a31356602df9437c314c34a7606546405a977300711543b7ac40989878974019` | **NOWY / NIEWGRANY** (vs ROM/F5) |
| 33 | `/vendor/lib/libchromatix_mot_imx230_snapshot.so` | N1-neon | `out/` | 65280 | `e83949e5105bd7b4631f9838479321146dc4341917a6a8cccaac920d885b56d2` | **ZMIENIONY** (vs deploy-1212b `c137826e215e`) |
| 34 | `/vendor/lib/libchromatix_mot_imx230_snapshot_night.so` | N1-neon | `out/` | 64836 | `61c300e7c9106c9536aff5b7540a1dea115437a08c21ab2961f45eb3ca23be93` | **NOWY / NIEWGRANY** (vs ROM/F5) |
| 35 | `/vendor/lib/libchromatix_mot_imx230_video_4k.so` | N1-neon | `out/` | 64836 | `35571c7f5baf1519b11caccd6c0c44a57d60b0be8120ca2187d5b3a7d3f7be59` | **NOWY / NIEWGRANY** (vs ROM/F5) |
| 36 | `/vendor/lib/libchromatix_mot_imx230_video_ihdr.so` | N1-neon | `out/` | 64836 | `a22c10ce2fa12facc755c37d060baeafd7070c7244f76ab39575c8e2fbab9163` | **NOWY / NIEWGRANY** (vs ROM/F5) |
| 37 | `/vendor/lib/libchromatix_mot_imx230_video_ihdr_4k.so` | N1-neon | `out/` | 64836 | `e46a1128a763ead5dba8c4720526739e65b9f1a9f537bb9f176d30b522bcb3e9` | **NOWY / NIEWGRANY** (vs ROM/F5) |
| 38 | `/vendor/lib/libchromatix_ov5693_cpp_liveshot.so` | N1-neon | `out/` | 71408 | `65189510822ae69ef6a15405b18870410acfb0c4377ca07c1ec6c7efa836a636` | **ZMIENIONY** (vs F5 `dc6cfa77f9cb`) |
| 39 | `/vendor/lib/libchromatix_ov5693_cpp_preview.so` | N1-neon | `out/` | 72944 | `5835dd582cb8a26702cb4476998dfdf5d643f20bcd69b10dcddeea8c80f82199` | **ZMIENIONY** (vs F5 `6df89a56427d`) |
| 40 | `/vendor/lib/libchromatix_ov5693_cpp_snapshot.so` | N1-neon | `out/` | 71408 | `7c1aa48b5aec2b4d84c02721c91f67181707f68b2f5a6900ba1323c93be018af` | **ZMIENIONY** (vs F5 `f2fa170eb5e4`) |
| 41 | `/vendor/lib/libchromatix_ov5693_cpp_video.so` | N1-neon | `out/` | 72944 | `aebe6d30e3cf9e9bc0e18bf59e9faa923f0ca30febd2e4e20375651915d24c96` | **ZMIENIONY** (vs F5 `708906785970`) |
| 42 | `/vendor/lib/libchromatix_ov5693_snapshot.so` | N1-neon | `out/` | 64448 | `d5102d8e44e0591b9e3332c453280edad1839d3f3a1f3c9c237e9348571162fd` | **NOWY / NIEWGRANY** (vs ROM/F5) |
| 43 | `/vendor/lib/libchromatix_ov5693_video.so` | N1-neon | `out/` | 64448 | `9783f78378a9e10fcc83588c33cdd32a587849c5bf301f7924747e4a24ac3490` | **NOWY / NIEWGRANY** (vs ROM/F5) |
| 44 | `/vendor/lib/libflash_hill.so` | E7-full-flash | `E7/deploy/new/` | 4384 | `7a7e20e2016bc682013728c2f56ce1f8752ab83dac02d1e317ae2c8b458e19a3` | BEZ ZMIAN (= E7) |
| 45 | `/vendor/lib/libmmcamera_ducati.so` | deploy-1214 | `out/` | 18016 | `b8e4fcfe789152c783c7e9e6eca91a7eaf5b7a34401ffed00654f3f2b4b8e1d2` | BEZ ZMIAN (= deploy-1214) |
| 46 | `/vendor/lib/libmmcamera_isp_ltm44.so` | deploy-1212b | `out/` | 55312 | `0309bc0bf2c4b769f393f392e4feeb0a83f04281c18fc1463b7bc7447b766e08` | BEZ ZMIAN (= deploy-1212b) |
| 47 | `/vendor/lib/libmmcamera_mot_imx230_longexp.so` | N2-neon | `out/` | 33408 | `66fcde20b60f4be7ea6eb023d46683e903497738010322a453299d3d759eb6bb` | **ZMIENIONY** (vs E7 `0952fa034c57`) |
| 48 | `/vendor/lib/libmmjpeg_interface.so` | E8-hw-jpeg | `out/` | 55032 | `1b469702e9d612d61fe4dd3e5d1e5f1518d08d7998abf8984c7f20687b77c951` | BEZ ZMIAN (= E8) |
| 49 | `/vendor/lib/libtalkman_sensor_ack.so` | N6-wejscia-arc (N6b) | `out/` | 30028 | `816d272b35d85440990875376b8889c55bec75a63d0f74907aeeb10eaf0f8c41` | **ZMIENIONY** (vs F5 `5af1e2e57681`) |
| 50 | `/vendor/lib/libtalkman_windows_af.so` | N2-neon | `out/` | 77692 | `8e1f2e0318ffc601e1c2d5c5391fbe32964477618c7cd9fd5ec43998e553400b` | **ZMIENIONY** (vs F5 `6689e84f6f6f`) |
| 51 | `/vendor/lib/libtalkman_windows_awb.so` | F7-kolor-heurystyki | `out/` | 37488 | `18077386e11796fdff62cc0b8a5332b3f1ea052c9e66845bb065e7a7fe558dcf` | **ZMIENIONY** (vs F5 `6ddb9140054f`) |
| 52 | `/vendor/lib/libtalkman_windows_color.so` | F7-kolor-heurystyki | `out/` | 20116 | `423aba06458754d8816445669f7f041c4de04ab4df8c04a552b4faa2d93875f5` | **ZMIENIONY** (vs deploy-1214 `aba973591087`) |
| 53 | `/vendor/lib/libtalkman_windows_gamma.so` | N6-wejscia-arc (N6b) | `out/` | 55936 | `887473a0b3580cfb0132978de39788f4cb98b2c43d8147b6243e2aad91d38375` | **ZMIENIONY** (vs F5 `ffc317653192`) |
| 54 | `/vendor/lib/libtalkman_windows_lsc.so` | N6-wejscia-arc (N6b) | `out/` | 19124 | `043bbf78828060c508ad411eb588cc8a4983fcb0be67b31f9e84fdf7aa3a4464` | **ZMIENIONY** (vs F5 `d8ca2514fc24`) |
| 55 | `/vendor/lib/libtalkman_wineis_warp.so` | deploy-1212b | `out/` | 17932 | `d00bddb7bf1d8bb3bc863106e519953f112b0fa644d65ce011b0f945ea2fbcb1` | BEZ ZMIAN (= deploy-1212b) |

## 3. Pliki pominięte (celowo poza paczką)

- `/data/vendor/camera/hill_btable.txt` (dane kalibracyjne egzemplarza — lokalne, wgrane w E7, nigdy w paczce ogólnej).
- `/vendor/build.prop` i `/system/build.prop` (jedyną różnicą względem `out/` jest `persist.camera.talkman.cafrgb=1`, już aktywne na telefonie; unika ruszania fingerprintu ROM).
- `/vendor/lib/modules/*.ko` (17 modułów z ROM 12.12; `UTS_RELEASE="3.10.108-perf"` i cały `Module.symvers` jądra W1 są w 100% identyczne z E7 — pełna zgodność ABI bez ruszania modułów).
- `/vendor/etc/selinux/vendor_file_contexts` (źródło `file_contexts` niezmienione od 29.11 / ROM v27).
- `/vendor/ueventd.rc` (jak w E7: nie było wgrywane; `ueventd.talkman.rc` z E6 ma wpis `flash-torch 0660 system camera` dla przyszłego pełnego buildu ROM, natomiast w E7/W1 uprawnienia lampy Hill obsługuje `talkman-hill-setup.sh` / root lub `chmod`).
