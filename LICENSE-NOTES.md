# Licence notes (proposal, owner to confirm)

No licence text has been applied yet. Proposal:

| Content | Proposed licence |
|---|---|
| Reports, notes, README files (`*.md`) | CC BY 4.0 (https://creativecommons.org/licenses/by/4.0/) |
| Patches against the Linux kernel (`*.patch` for `android_kernel_mmo_msm8994`) | GPL-2.0 (same as the kernel) |
| Other patches (frameworks, device, vendor interfaces) | Apache-2.0 (same as AOSP/LineageOS) |
| Offline tools, test programs and flashing scripts (`*.py`, `*.sh`, `*.c`, `*.cpp`) | GPL-2.0-or-later or Apache-2.0 (owner to choose one; Apache-2.0 is the more permissive default) |
| Short disassembly excerpts (`*.asm`) | Quoted for interoperability research; the code belongs to its original rights holders and is only reproduced in small snippets |

Open points:

1. Owner to confirm the proposal and add the final `LICENSE` file(s) with the
   full legal texts.
2. Some scripts and notes derive from community projects (see
   `CREDITS.md` in the device repository). Several of those projects have no
   licence file; check them before relicensing any derived file.
3. Files copied from AOSP/LineageOS keep Apache-2.0; kernel code stays GPL-2.0.
