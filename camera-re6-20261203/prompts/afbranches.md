Task: AUTOFOCUS ANALYSIS (analysis only, no patches to the tree in this task). Output directory: $WORK/camera-re6-20261203/afbranches/
Read first: camera-re2-20261129/driver/AF.md, camera-re3-20261130/README.md.
1. In qccamcore8992.sys the Qualcomm-lineage contrast AF code (af_single_is_needed_fine_scan, branches around VA 0x6520CE/0x6521B0/0x652FCE, CAF video/face decisions): determine whether the Windows camera actually executes this code or only the NIPS path (0x48B500 etc.). Trace callers, vtables and configuration flags; replay in Unicorn where possible.
2. If it is used: document the fine-scan and CAF-in-video decision logic (thresholds, frame counts, FV drop/rise criteria) and compare with what the port's NIPS worker and the Moto AF do. Write an implementation proposal (which file in android-19/device/msft/talkman/camera/windows_af/ would change, pseudo-code, property name) for a later round.
3. Temperature/posture: any evidence of lens DAC compensation by temperature or gravity (orientation) in the Windows AF path; if found, give the formula and inputs.
Deliver README.md (Polish), PROVEN vs INFERRED.
