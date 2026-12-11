Task: OTHER TELEPHONY / MODEM GAPS ON 12L (besides VoLTE). Output directory: <out>.

Gap list from android-19-port/RAPORT-SPRZETU-12L-20261125.md section 2 and the v23 report: DTMF, call waiting, voice audibility support (audio routing during call, speakerphone, BT HFP), USSD, SIM contacts (ADN read/import), 3G registration and network-mode selection, roaming/bands, hotspot/tethering on 12L without eBPF, per-app firewall, emergency numbers (no real emergency calls!), MMS, long/Unicode SMS, signal/CA details (mCellBandwidths/PhysicalChannelConfig are empty with legacy RIL).

1. For each item: decide the state on v23 from code and logs (android-19-port/telephony-20261206/**), what can be fixed Android-side, and the fix (patch, behind a property if risky, universal for RM-1104/1105/1118).
   - Examples to consider: PhysicalChannelConfig/LTE CA bandwidth via a legacy RIL shim, DTMF and call-waiting paths in the legacy RIL, USSD response path through the same qcril event thread (the audio-flinger block may have affected it), SIM phonebook.
2. Provide an AUTOMATED adb test script that Claude can run with two phones: Lumia <SERIAL> and the owner's Infinix <SERIAL> (Android 13; read its own settings first and restore them; answer calls with KEYCODE_HEADSETHOOK after KEYCODE_CALL; use `service call isms 5` for SMS).
   - DTMF: drive it through the telecom/in-call path; key events do not reach InCallActivity over adb, so find a robust method.
   - Call waiting: the Lumia calls the Orange voicemail and the Infinix then calls the Lumia.
   - USSD: use a harmless balance or info code for Orange PL, and document which code.
   - SIM contacts: count only, never print entries.
   - Mode switching LTE/3G/2G: restore the original preferred mode.
   - Hotspot: only report what needs the owner.
   - Mask phone numbers in all outputs.
3. Deliver the README (Polish) with a table: item, state, evidence, fix, test.
