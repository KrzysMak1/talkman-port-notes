Task: VoLTE / IMS FOR ORANGE PL (and a universal approach for other carriers). Output directory: <out>.

Current state: IMS is not registered (getImsRegistrationTechnology=-1). persist.dbg.ims_volte_enable=0 and the volte/vt/wfc overrides are 0. Carrier config for Orange has carrier_volte_available_bool=true. Packages present: org.codeaurora.ims and org.lineageos.talkman.ims (TalkmanImsBridge). An earlier plan exists: android-19/device/msft/talkman/telephony/modem-ims-plan.md, android-19-port/volte/, android-19-port/vt/, and the Nexus 5X IMS approach recorded in memory.

1. Establish from code, blobs and the v22 logs what blocks IMS registration. Check each step: modem IMS capability and MBN selection (read-only), the IMS APN, the ims service and qcril IMS (QMI IMSA/IMSS), the ImsService binding in the framework, carrier config and provisioning, and the bridge.
2. Deliver offline, property-gated patches for everything Android-side: overlays, carrier config, APN, IMS package and permissions, bridge fixes.
3. Any modem-side change (EFS/NV/MBN) goes into a PLAN only, never a patch: exact items, read-only verification commands, backup, rollback. It needs separate owner approval.
4. The voice call reporting bug is handled in a parallel task (tel1/rilcalls). Note the dependencies and keep your patches compatible: different files, or clearly separated hunks.
5. Phone test plan: IMS registration markers, a VoLTE call Lumia↔Infinix, SMS over IMS, and fallback to CSFB.
