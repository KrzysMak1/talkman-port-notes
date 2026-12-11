Task: MINIMAL, REVERSIBLE EFS WRITER FOR THE APPROVED IMS ITEMS. Output directory: <out>.

Extend the proven read-only DIAG/DCI EFS client (tel2-20261206/modem/src/efs_protocol.c, talkman-efs-read.c) into a separate binary `talkman-efs-ims-set`. Requirements:
1. HARD ALLOWLIST, compiled in: exactly these 4 paths and 1-byte payloads:
   - /nv/item_files/ims/IMS_enable: 00 -> 01;
   - /nv/item_files/modem/mmode/voice_domain_pref: 00 -> 03;
   - /nv/item_files/modem/mmode/sms_domain_pref: 00 -> 01;
   - /nv/item_files/ims/ims_operation_mode: 02 -> 05 (only with a separate `--with-opmode` flag).
   Any other path, size, or value is rejected before any DIAG traffic.
2. Modes:
   - `--status`: read-only, same as the reader for these paths.
   - `--apply`:
     1. read each file and refuse unless the CURRENT bytes equal the expected OLD values (exact match);
     2. write the NEW value with the EFS2 command set used by Qualcomm tools (OPEN with O_WRONLY|O_TRUNC, or the EFS2 PUT command, whichever is documented and safest for the file type);
     3. CLOSE;
     4. read back and verify;
     5. stop at the first failure and auto-restore the items already written.
   - `--restore`: write back the OLD values (00/00/00/02), but only for files whose current value is the NEW value or the OLD value; verify by readback.
   - Requires `--i-have-owner-approval 20261206-ims-minimal` for apply and restore. Prints a JSON log of old/new/readback and sha256.
3. No delete, rename, mkdir, NV item (non-EFS) writes, PDC activate, or any other command; enforce this with a request-builder allowlist and unit tests, as in tel2.
4. Offline tests:
   - a fake DIAG that emulates EFS2 OPEN/WRITE/READ/CLOSE incl. errors, a partial failure with rollback, and a mismatch of the expected old value;
   - an ARM64 compile like tel2/modem/tests/compile-offline.sh.
5. README (Polish) with the exact commands for Claude, which are run as root via adb root on the Lumia (no su):
   1. `--status`;
   2. `--apply` (first without opmode);
   3. readback;
   4. modem restart (reboot of the phone);
   5. IMS checks: the talkman-qmi-ims-list probe for IMSA/IMSS presence, `dumpsys telephony_ims`, getImsRegistrationTechnology;
   6. the second step with `--with-opmode` only if IMSA/IMSS do not appear;
   7. rollback.
