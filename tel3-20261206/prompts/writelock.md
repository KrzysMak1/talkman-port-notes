Task: WHY DOES THE LUMIA MODEM IGNORE EFS2 WRITES? READ-ONLY INVESTIGATION. Output directory: <out>.

Facts (6.12, on phone, v23, adb root; logs in tel3-20261206/efswrite/phone-private-* and tel3-20261206/efswrite2/phone-private-*):
- EFS2 reads (subsystem 19) work through DCI (v1) and through the local /dev/diag callback (v2): OPEN read-only/READ/STAT/CLOSE replies are correct.
- EFS2 PUT (op 38, 0x26) for /nv/item_files/ims/IMS_enable (an item file, type 160000) gets NO reply in both paths (v2: timeout, code 110). The value stays 00.

Owner decision: investigate the write lock first (read-only), then come back to him before any unlock or write.

1. Find from OUR blobs and firmware what gates EFS/NV writes on this modem:
   - the DIAG security / SPC lock (DIAG_SPC_F 0x41, DIAG_PASSWORD_F, security mask), Microsoft/Nokia-specific diag restrictions, EFS2 permission checks, "diag write disabled" flags;
   - whether PUT is unsupported for item files on this EFS version and another command is needed (e.g. OPEN O_WRONLY|O_TRUNC + WRITE, or NV_WRITE_F for an NV item equivalent).
   Sources:
   - modem firmware images: local-resources/extracted/modem-firmware, MBN/mcfg;
   - libdiag.so, libqmi*, the qcril hook OEM library and Windows-side tools in our archive (qcnvitem drivers or the W10M servicing tools that wrote EFS on Lumia, if present locally under ~/Lumia950/archiwum or local-resources);
   - the diag kernel driver in android-19/kernel/mmo/msm8994/drivers/char/diag.
2. Prepare a READ-ONLY probe that queries the security/lock state (e.g. EFS2 version/query commands, the diag status or security-state query if one exists that does not change state), with an allowlist and tests. Do NOT send SPC/password or any unlock in this task.
3. Deliver the README (Polish):
   - root cause, PROVEN vs INFERRED;
   - the possible unlock or alternative write methods, each with exact risks, reversibility, and whether it touches anything beyond the 4 approved items;
   - the phone commands for the read-only probe.
   Also cover the alternative of PDC selection of an existing IMS-capable factory MBN as a comparison only.
