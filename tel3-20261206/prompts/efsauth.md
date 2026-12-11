Task: ADD STANDARD QUALCOMM DIAG SERVICE AUTHENTICATION TO THE EXISTING APPROVED IMS WRITER. Output directory: <out>.

Context (owner-authorized, personal phone, with full backup):
- The Lumia 950 is the owner's own phone; the modem EFS is fully backed up (flash-12l-20261126/modem-efs-20261206, verified 4/4).
- Owner approved on 6.12.2026 (in chat): "sprobuj odblokowac ten zapis" — attempt the standard service authentication to let the pre-approved IMS writes go through.
- Existing writer tel3-20261206/efswrite2/talkman-efs-ims-set-v2 has a HARD ALLOWLIST of exactly 4 one-byte EFS items (IMS_enable, voice_domain_pref, sms_domain_pref, ims_operation_mode). The transport (local /dev/diag callback) works for reads but DIAG PUT (op 0x26, op 38) gets no reply, same with DCI. This matches Qualcomm's documented DIAG service-authentication requirement: write commands need DIAG_SPC_F (opcode 0x41) accepted in the same session before the modem honours them.

Task: build a v3 writer — `talkman-efs-ims-set-v3` — that adds ONE documented Qualcomm service-authentication step, keeping every other safety control.

Requirements:
1. Reuse everything from v2: SAME hard allowlist, same old-value preflight, readback, auto-rollback, approval token `20261206-ims-minimal`, `debug.talkman.efs_ims_write=1` gate, JSONL log, /dev/diag callback transport.
2. Add a new step `--auth` that sends DIAG_SPC_F (opcode 0x41, documented Qualcomm diagnostic command) ONCE with the standard factory-default SPC `000000`.
   - Status check first: if the modem already reports the session as authenticated (or if the write succeeds on a probe), skip sending SPC.
   - On accepted: proceed to the write phase.
   - On rejected: abort cleanly, LOG the exact modem reply code, do NOT send any further SPC, do NOT attempt any other password. No brute force. Do not read from a password list. The code `000000` is the only value this tool will ever send.
   - If the modem replies that it is locked out from previous attempts: abort and report. Do not try to reset the counter.
3. `--apply` requires `--auth` to have succeeded in the same invocation (or an equivalent documented alternative — if there is a different documented DIAG command that enables writes for these item files on Microsoft-restricted modems, use it, but only if documented in Qualcomm/CodeAurora sources, not reverse-engineered).
4. Offline tests with a fake DIAG that emulates: SPC accepted, SPC rejected, SPC locked out, and the current behaviour (PUT silent without SPC → accepted after SPC).
5. ARM64 compile like v2.
6. README (Polish): what SPC is (documented service authentication), exact command sequence for Claude, what each possible modem reply means, when to give up and go to the PDC profile alternative.

IMPORTANT: this task implements ONE attempt with the ONE documented default. If the default is not accepted, the task ends — no cracking, no brute-force, no dictionary.
