# Licences

| Content | Licence |
|---|---|
| Reports, notes, README files (`*.md`) | [CC BY 4.0](LICENSES/CC-BY-4.0.txt) |
| Offline tools, test programs and flashing scripts (`*.py`, `*.sh`, `*.c`, `*.cpp`, `*.h`) | [Apache-2.0](LICENSES/Apache-2.0.txt) |
| Patches against the Linux kernel (`android_kernel_mmo_msm8994`) | [GPL-2.0](LICENSES/GPL-2.0-only.txt), same as the kernel |
| Other patches (AOSP, LineageOS, device tree) | [Apache-2.0](LICENSES/Apache-2.0.txt), same as the projects they change |
| Short disassembly excerpts (`*.asm`) | Not licensed by this project. Quoted in small snippets for interoperability research; the code belongs to its original rights holders. |

Files copied from the Linux kernel (for example
`android-19-port/livedisplay/orig/mdss_mdp_overlay.c` and `mdss_mdp.h`, which carry GPL-2.0
headers) stay under GPL-2.0-only; the Apache-2.0 row above does not apply to them.

Files copied or derived from other projects keep their original licence. Some community
sources have no licence file; see `CREDITS.md` in the device repository
(github.com/KrzysMak1/android_device_msft_talkman, branch `lineage-19.1`).
