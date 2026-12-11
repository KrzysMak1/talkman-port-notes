Task: SECOND WRITE PATH FOR THE SAME 4 APPROVED EFS ITEMS — DCI REFUSED THE WRITE. Output directory: <out>.

On-phone result 6.12 (logs: tel3-20261206/efswrite/phone-private-20261206T150749Z, apply-3.jsonl):
- DCI support and register rc=1001 (OK);
- preflight readback OK (00/00/00, type 160000 = EFS item file);
- before_write, then op 38 (EFS2_DIAG_PUT) -> "no_matching_reply";
- readback still 00, rollback_check OK.
NOTHING WAS CHANGED. DCI most likely forwards only read/log traffic and does not route EFS2 write commands.

Build  v2 (keep tel3/efswrite as base; same hard allowlist, old-value check, readback, auto-rollback, approval token, debug.talkman.efs_ims_write gate, and JSON log). Use another ON-DEVICE transport that the stack supports for EFS2 PUT/WRITE of item files. Candidates to check against OUR blobs (libdiag.so, diag kernel driver in android-19/kernel/mmo/msm8994/drivers/char/diag, the qcril/ims/other vendor clients that call diag):
- the non-DCI /dev/diag path: diag_register_callback / diag_send_data / DIAG_IOCTL_* in the callback or memory-device mode, the way on-device QXDM-like tools (diag_mdlog, qmi_diag) talk;
- the QCRIL OEM hook (libril-qcril-hook-oem.so): QCRIL_EVT_HOOK_NV_WRITE or an EFS write hook, through the radio OEM hook interface;
- any QMI service that can set these exact items: QMI NAS system-selection voice domain preference, QMI PDC/MFS, QMI IMS settings (IMSS is absent, so probably not).
  For each candidate, prove from code/disassembly whether it can write EXACTLY these EFS item files.
Pick the safest working one. Explain the risks.
- Do NOT switch USB to DIAG mode and do not require host tools (the owner did not approve that).
- No other files, no NV item IDs other than the exact equivalents of these 4 items (if NV equivalents are used, prove the mapping).
Deliver: offline tests with a fake transport (success, write refused, partial failure with rollback), an ARM64 build, and the README (Polish) with the same staged procedure (3 items, reboot, IMS checks, then optional opmode, rollback).
