Task: OFFLINE EFS2 EDITOR FOR THE 4 APPROVED IMS ITEMS IN THE modemst BACKUP. Output directory: <out>.

Owner authorized (7.12.2026, own phone): enabling IMS by editing the modem EFS OFFLINE in the backup and flashing the partition back, since the live DIAG write path is disabled. Full verified backups exist: flash-12l-20261126/modem-efs-20261207/{modemst1,modemst2,fsg,fsc}.img (SHA256SUMS, 4/4 vs phone) and the 6.12 copy. Live DIAG reads (ground truth) give: /nv/item_files/ims/IMS_enable=00, /nv/item_files/modem/mmode/voice_domain_pref=00, /nv/item_files/modem/mmode/sms_domain_pref=00, /nv/item_files/ims/ims_operation_mode=02 (type 160000, 1 byte each). Reader: tel2-20261206/modem/src.

Qualcomm modemst1/modemst2 hold the EFS2 (QEFS2) log-structured filesystem, a mirrored pair. Build an OFFLINE tool that works ONLY on image files (no phone, no DIAG):

PHASE 1 — PARSE AND PROVE (must pass before any edit is trusted):
1. Fully parse the EFS2 structure in modemst1.img and modemst2.img: superblock(s), the log/journal, the current (newest valid) version of each file, page/block allocation, and any CRC/sequence fields.
2. Locate the 4 item files above and read their CURRENT 1-byte values from the image.
3. CROSS-CHECK: the values read offline MUST equal the live DIAG ground truth (00/00/00/02). Report which image (modemst1 or modemst2, or both) holds the current copy. If the offline values do NOT match the live reads, STOP — the parser is not trustworthy and no edit is safe. Say so plainly.

PHASE 2 — EDIT AND REPACK (only sound if phase 1 matched):
4. Produce modemst1.img.new / modemst2.img.new with ONLY the 4 approved bytes changed (IMS_enable 00->01, voice_domain_pref 00->03, sms_domain_pref 00->01, ims_operation_mode 02->05 only with --with-opmode). Preserve EFS2 validity: update any CRC/length/sequence so the modem accepts the modified file as the newest valid version. Prefer the minimal, structure-preserving method (in-place byte edit if the record has no CRC; otherwise a proper EFS2 write/append that the modem will pick).
5. VERIFY: re-parse the .new images; the ONLY difference from the input must be those bytes (and whatever CRC/seq they require); every other file byte-identical; structure valid. Produce a diff report (offsets changed). Both members of the mirror pair must stay mutually consistent so the modem does not fall back to a stale copy.
6. Output a flash plan: exactly which partitions to write, in which order, and a RESTORE plan from the pristine backup. Also state the risk clearly.

Deliver: the tool (python ok, run with -I), its tests on synthetic EFS2 and on our real backup, the diff report, and a Polish README with the exact TWRP flash + verify + rollback commands for Claude. Do NOT flash anything; everything is offline on the image files. Mask any device identifiers found in the EFS.
