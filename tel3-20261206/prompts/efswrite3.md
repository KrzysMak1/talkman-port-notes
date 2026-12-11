Task: COMPLETE THE IMS EFS WRITER — ADD DIAG SERVICE AUTH + AN ALTERNATIVE WRITE COMMAND. Output directory: <out>.

Owner authorized this on 7.12.2026 (own phone, full modem EFS backup exists, calls work via CSFB, reversible, hard-allowlisted to 4 one-byte items). Previous attempts (tel3-20261206/efswrite, efswrite2) used EFS2 DIAG PUT (op 0x26/38) via DCI and via the local /dev/diag callback; the modem SILENTLY dropped the write (no reply). We now want ONE conclusive attempt that:
  (a) first sends the documented Qualcomm DIAG service authentication DIAG_SPC_F (opcode 0x41) ONCE with the standard factory default "000000" (the only value this tool ever sends; no brute force, no list, abort on reject/lockout and log the reply);
  (b) then writes the 4 pre-approved items, trying BOTH documented EFS2 write methods and logging which (if any) the modem honours:
      - method 1: EFS2 PUT (op 0x26), as before;
      - method 2: EFS2 OPEN (O_WRONLY|O_TRUNC, no O_CREAT, documented wire bits) + WRITE + CLOSE.
  (c) reads back each item; auto-rollback anything that changed if a later step fails; JSONL log.

Base it on tel3-20261206/efswrite2 (local /dev/diag callback transport, which proved it reaches the modem for reads). Keep EVERYTHING safe:
- HARD ALLOWLIST compiled in: exactly /nv/item_files/ims/IMS_enable 00->01, /nv/item_files/modem/mmode/voice_domain_pref 00->03, /nv/item_files/modem/mmode/sms_domain_pref 00->01, and /nv/item_files/ims/ims_operation_mode 02->05 only with --with-opmode.
- old-value preflight (exact match), readback verify, auto-rollback, approval token 20261206-ims-minimal, debug.talkman.efs_ims_write=1 gate.
- NO delete/rename/mkdir, no non-EFS NV writes, no PDC activate, no USB-DIAG-mode switch, no host tools. Enforce with a request-builder allowlist + unit tests.
Binary name: talkman-efs-ims-set-v4. Offline: fake DIAG emulating SPC accepted/rejected/lockout, PUT silent, OPEN+WRITE accepted, and the rollback. ARM64 compile. patch --dry-run on v22. README (Polish) with the exact commands for Claude (adb root, no su), and a clear decision tree: if neither SPC nor any write method is honoured, the conclusion is that modem DIAG writes are disabled and VoLTE is not achievable this way.
