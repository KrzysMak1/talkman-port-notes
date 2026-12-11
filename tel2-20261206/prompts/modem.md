Task: MODEM IMS/VoLTE — READ TOOLS, CURRENT-STATE DECODE, AND A READY-TO-APPROVE WRITE SET. Output directory: <out>.

1. OFFLINE: decode the EFS2 filesystem in the modemst1/modemst2 backup images (Qualcomm EFS2 / "efs_raw" layout).
   - Extract the CURRENT values of the IMS and domain items:
     - /nv/item_files/ims/* (IMS_enable, ims_operation_mode, qp_ims_*);
     - /nv/item_files/modem/mmode/{voice_domain_pref,sms_domain_pref,ue_usage_setting};
     - the WFC/iWLAN items;
     - the active MCFG/PDC selection if it is stored in EFS.
   - Confirm or refute the 0x07 subscription-mask hypothesis.
   - If the layout cannot be decoded, prove why and fall back to step 2.
   - Mask identifiers in the output.
2. ON-PHONE READ TOOL, strictly read-only, so that Claude can run it over adb as root. Implement:
   - QMI PDC GET_SELECTED_CONFIG and LIST_CONFIGS (active/pending ID);
   - DMS capabilities;
   - and, if feasible on this stack, DIAG EFS2 read-only commands (OPEN read-only/READ/CLOSE/STAT) via /dev/diag for the item paths above.
   Use the existing libqmi_cci approach (see tel1 talkman-qmi-ims-list) or DIAG. Prove in code review and tests that no write/delete/activate/set request can be sent: build-time whitelist of message IDs, unit test.
3. WRITE SET (NOT executed): generate with a tool (not by hand), from na/att/volte plus the 25.11 rules, the exact list of EFS files and bytes for a generic IMS/VoLTE (+WFC) profile.
   - Carrier-specific fields zeroed: domain from SIM/ISIM, P-CSCF from network.
   - No IMEI/TAC/model changes.
   - Deliver:
     - a writer tool that refuses to run without an explicit `--i-have-owner-approval <token>` and a fresh backup hash check;
     - a restore tool that writes back ONLY the touched files from the backup;
     - an offline dry-run that prints old (from the step 1 decode) vs new for every item.
   - If EFS writes through DIAG are not feasible, say which other path (QMI IMS settings SET, PDC activate of an existing IMS-capable MBN) is possible and its risk.
4. Deliver tests, the README (Polish) and the exact phone procedure for Claude:
   - read-only checks first;
   - then the approval point;
   - after a write: reboot, check IMSA/IMSS presence, IMS registration, VoLTE call Lumia↔Infinix, SMS over IMS, CSFB fallback, WFC;
   - rollback.
