Task: FIX VOICE CALL STATE REPORTING BETWEEN qcril AND ANDROID 12 (MO and MT calls). Output directory: <out>.

1. Find the exact root cause, using the logs in android-19-port/telephony-20261206/ (call1-lumia-to-infinix, call2-infinix-to-lumia, call3-noims) and the qcril/rild/libril binaries:
   - why RIL_REQUEST_DIAL never completes (qcril logs `qcril_qmi_voice_request_dial ... qmi send async res 0`, then `call_to_atel: 1`, `imperative report 0` and the IMS command "oversight" that waits for exp c-state 1);
   - why `qcril_qmi_voice_all_call_status_ind_hdlr` never produces UI <--- RIL_UNSOL_RESPONSE_CALL_STATE_CHANGED or RIL_UNSOL_CALL_RING;
   - why HANGUP stays pending.
   Candidates to check:
   - radio HAL version and the libril/rild wrapper;
   - the response and indication path for the voice service;
   - qcril properties such as persist.radio.* / persist.vendor.radio.* that switch call reporting between IMS and ATEL;
   - the talkman-rild-wait / qcril-recover start sequence;
   - SET_UICC and the multisim config.
2. Compare with the LineageOS 18.1 stack, where calls worked: same rild/qcril blobs? Same libril and radio HAL interface? Which properties differ?
3. Fix it with the least invasive change: properties, an init/rc change, a shim, or a wrapper patch. Keep it universal for single and dual SIM.
4. Also make the unanswered newer-HAL requests (SET_LINK_CAPACITY_REPORTING_CRITERIA, SET_DATA_PROFILE and any others) complete with REQUEST_NOT_SUPPORTED or the correct legacy mapping, so RILJ does not keep them pending. Do not break data or SMS.
5. Offline tests plus a phone test plan:
   - MO call: the call becomes ACTIVE, the remote party ends it, the local party ends it;
   - MT call: rings, answer, reject;
   - call waiting;
   - DTMF;
   - SMS and data regression.
