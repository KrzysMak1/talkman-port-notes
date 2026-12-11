# Optional camera engine audit

The selected Clark lineage-17.1 subtree does not contain libchromaflash.so, liboptizoom.so, libseemore.so, libtrueportrait.so or libubifocus.so. These are real unresolved DT_NEEDED edges of optional wrappers, not source-built Android libraries. No runtime-complete declaration is justified.

Inspection used the actual pinned Clark binaries and disassembly, never executed the ARM code or contacted the phone:

- `libmmcamera2_imglib_modules.so`: `module_imglib_init` at 0x273d0 eagerly walks its feature topology list. It invokes a module init pointer at 0x27548. A null result takes the log branch and then 0x27588 -> 0x274d8, advancing to the next topology rather than aborting the imglib instance. Successful completion returns the module at 0x276ca. Therefore wrapper loads may be attempted during initialization independently of the selected capture mode; missing optional engines are not deferred exclusively until a user selects the mode.
- `libmmcamera_imglib.so`: `frameproc_comp_load` at 0x38788 invokes dlopen at 0x38808, tests the returned pointer at 0x38818, and on failure returns -6 through 0x38842/0x38a38. A wrapper with an absent DT_NEEDED engine cannot load, and that component's init can return null to the above skip branch.
- `libmmcamera2_imglib_modules.so`: `module_llvd_init` at 0x20dc8 delegates to module_imgbase_init with the LLVD bit 0x100000 and libmmcamera_llvd.so. This ultimately requires libllvd_smore.so and libseemore.so.
- Selected HAL source defaults SeeMore and StillMore to off in QCameraParameters.cpp:5292-5306; the video/preview LLVD bit is set only when isSeeMoreEnabled() in updatePpFeatureMask at lines 11769-11774. Standard HWI capture paths gate the other advanced feature bits on their enable checks at lines 6107-6150.

The failure handling and default flags support classifying these as unavailable advanced photo/low-light processing features rather than an unconditional static failure of all preview/stills. This is an inference from static control flow and source defaults, not a hardware pass. Source and binary differences, runtime parameter negotiation, missing linker namespaces or other dependencies could still prevent camera operation.

A public Qualcomm camera source snapshot provides corroborating but non-identical code for this design: [module_imglib.c](https://github.com/Android4Lumia950/android_vendor_qcom_proprietary_msm8994/blob/d1a681b6e76bbd1e46ca33fbf218cf8cca207cdd/mm-camera/mm-camera2/media-controller/modules/imglib/modules/module_imglib.c), [module_imgbase.c](https://github.com/Android4Lumia950/android_vendor_qcom_proprietary_msm8994/blob/d1a681b6e76bbd1e46ca33fbf218cf8cca207cdd/mm-camera/mm-camera2/media-controller/modules/imglib/modules/base/module_imgbase.c), [frameproc_comp.c](https://github.com/Android4Lumia950/android_vendor_qcom_proprietary_msm8994/blob/d1a681b6e76bbd1e46ca33fbf218cf8cca207cdd/mm-camera/mm-camera2/media-controller/modules/imglib/components/frameproc/frameproc_comp.c). The static binary findings above carry more weight than assuming this snapshot exactly matches the binary.

The entire 17195-entry TheMuppets proprietary_vendor_motorola lineage-17.1 tree was compared by Git blob SHA-1. None of the six relevant Clark wrappers (`libmmcamera_chromaflash_lib`, `libmmcamera_optizoom_lib`, `libmmcamera_stillmore_lib`, `libmmcamera_trueportrait_lib`, `libmmcamera_ubifocus_lib`, `libllvd_smore`) is byte-identical to any file from another model or common subtree. Engines exist in other products, but no exact shared wrapper pairing was found to justify copying them. No other-model engines were installed.

Evidence:

- `work/research/clark-imglib-init-disassembly.txt`
- `work/research/clark-frameproc-load-disassembly.txt`
- `work/research/clark-wrapper-shared-blob-comparison.json`
- `work/vendor-audit/elf-audit.json`
