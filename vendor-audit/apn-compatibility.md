# APN build compatibility: LineageOS 18.1 and moving vendor/apn

The official lineage-18.1 base manifest explicitly tracks `LineageOS/android_vendor_apn` on `main`, not an Android-11-specific branch. `main` changed its build implementation on 2026-10-20, after this old platform branch was created. This floating dependency can therefore introduce build API requirements absent from Android 11 even when the manifest itself is pinned.

The failing current APN revision was `c270ee356520f63d98e4479f6475148665f67eba`. Its `Android.bp` defines a Python host binary `make-apns` with `libs: ["pyyaml"]`. No such Python library module is present in the Android 11 base tree. Installing PyYAML through the host package manager or pip would not define a Soong module and would not repair that dependency graph.

The introducing change is [a764d387c25642cc9780d8bf8a336cca66366406](https://github.com/LineageOS/android_vendor_apn/commit/a764d387c25642cc9780d8bf8a336cca66366406), “apn: Merge upstream profiles at build time”, dated 2026-10-20. The last parent before this builder change is [cfcbd9d61d6c22e5b60b2f10274d6cd1ff460f5e](https://github.com/LineageOS/android_vendor_apn/tree/cfcbd9d61d6c22e5b60b2f10274d6cd1ff460f5e). At that exact revision:

- `Android.bp` still defines `make-apns` as `sh_binary_host` using `make-apns.sh` and xmllint.
- Country XML files are combined through XInclude, without Python or YAML.
- The module name and output schema remain `apns-conf.xml`; LineageOS 18.1's vendor/lineage/config/telephony.mk already requests this name.
- The bundled upstream Pixel snapshot was imported by this parent but is not used by the old shell generator, so pinning this whole revision retains the complete country data, rather than trying to reuse the now-pruned current country files with an older script.

The root agent pinned this single project using `extend-project` and synchronized that project alone. This audit did not alter the source checkout.

Independent validation in an isolated research checkout of the exact pinned revision:

- 168 input country XML files.
- Shell builder exit 0.
- 3923 output APN entries; 25 entries for Poland/MCC 260.
- Full output passed xmllint against that revision's apns-conf.xsd.
- Recorded script/output hashes and counts: `apn-compatibility-validation.json`.

This exercises the old generator with the host xmllint; the actual Soong graph still requires its own build validation. It is evidence for the selected pin, not a claim that the complete ROM build passed.

## Why adding PyYAML alone is insufficient

The new `make-apns.py` also calls `ElementTree.indent` at line 74. The actual Android 11 host prebuilt `prebuilts/build-tools/linux-x86/bin/py3-cmd` reports Python 3.8.2, and a direct check reports that `ElementTree.indent` is unavailable. The source interpreter tree is Python 3.8.1. Thus even a correctly declared PyYAML module would leave a second runtime compatibility error in the new generator. Pinning the last shell-builder revision avoids both new requirements while retaining the already-supported build module names.

For a future deliberate backport of the new generator, the appropriate dependency is a source-managed Python library module, not host pip. A primary Android source reference is [platform/external/python/pyyaml, android13-release at 3af1af083112b4e1306b13776b21e96b2e6c96cd](https://android.googlesource.com/platform/external/python/pyyaml/+/3af1af083112b4e1306b13776b21e96b2e6c96cd/), containing PyYAML 6.0. Its [lib/yaml/Android.bp](https://android.googlesource.com/platform/external/python/pyyaml/+/3af1af083112b4e1306b13776b21e96b2e6c96cd/lib/yaml/Android.bp) defines `name: "pyyaml"`, `python_library`, `host_supported: true`, `pkg_path: "yaml"`, Python 3 enabled and Python 2 disabled. That is the module relationship expected by `libs: ["pyyaml"]`.

It would still require deliberately adapting the generator's indentation call for Python 3.8, testing the YAML merge semantics, validating country data changes and pinning the new Python project. No such dependency or source patch was added, because the smaller APN pin fixes this Android-11 build issue without changing the user's system Python.
