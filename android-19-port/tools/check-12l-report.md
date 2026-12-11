# Kontrola Androida 12L na Lumii 950

PASS 34 · WARN 5 · FAIL 5

| Wynik | Obszar | Sprawdzenie | Dowód |
|---|---|---|---|
| PASS | system | boot completed | `1` |
| PASS | system | Android 12L | `12 19.1-20261207-UNOFFICIAL-talkman` |
| PASS | system | device | `talkman` |
| PASS | system | SELinux mode (permissive as 18.1) | `Permissive` |
| PASS | system | not in charger mode | `ro.bootmode=unknown` |
| WARN | system | tombstones after boot | `count=100` |
| PASS | kernel | kernel 3.10 talkman | `Linux version 3.10.108-perf (nobody@android-build) (gcc version 4.9.x 20150123 (prerelease) (GCC) ) #1 SMP PREEMPT Mon Dec 7 14:00:12 UTC 2026` |
| PASS | kernel | /dev/vndbinder | `crw-rw-rw- 1 root root 10,  61 1970-01-01 02:17 /dev/vndbinder` |
| PASS | kernel | cpuset cgroup mounted | `cpuset` |
| PASS | kernel | cpuacct /acct | `['none /acct cgroup rw,nosuid,nodev,noexec,relatime,freezer,cpuacct 0 0']` |
| PASS | kernel | PON reasons logged | `[    2.098637] qcom,qpnp-power-on qpnp-power-on-2: PMIC@SID0 Power-on reason: Triggered from Hard Reset and 'cold' boot / [    2.100174] qcom,qpnp-power-on qpnp-power-on-12: PMIC@SID2 Power-on reason: Triggered from Hard Reset and 'cold' boot` |
| PASS | kernel | no off-mode charger trigger on normal boot | `none` |
| PASS | service | vendor.ril-daemon | `running` |
| PASS | service | cameraserver | `running` |
| PASS | service | audioserver | `running` |
| PASS | service | netd | `running` |
| PASS | service | surfaceflinger | `running` |
| WARN | service | vendor.qseecomd | `<not defined>` |
| PASS | service | talkman-icarosd | `running` |
| PASS | service | talkman-stock-awb-rear | `running` |
| PASS | service | vndservicemanager | `running` |
| PASS | service | keystore2 | `running` |
| PASS | service | QSEE wait finished | `stopped` |
| PASS | network | bpfloader done | `1` |
| FAIL | network | netd legacy (qtaguid) mode | `no log line` |
| PASS | network | iptables fw_restricted | `Chain fw_restricted (2 references)` |
| PASS | network | iptables fw_dozable | `Chain fw_dozable (2 references)` |
| PASS | network | iptables fw_standby | `Chain fw_standby (2 references)` |
| PASS | network | iptables fw_powersave | `Chain fw_powersave (2 references)` |
| PASS | network | iptables bw_costly_shared | `Chain bw_costly_shared (0 references)` |
| PASS | network | qtaguid present | `ctrl / iface_stat / iface_stat_all` |
| PASS | network | internet reachable (any transport) | `2 packets transmitted, 2 received, 0% packet loss, time 1000ms / rtt min/avg/max/mdev = 10.119/48.267/86.415/38.148 ms` |
| PASS | radio | SIM state | `LOADED` |
| PASS | radio | in service | `mServiceState={mVoiceRegState=0(IN_SERVICE), mDataRegState=0(IN_SERVICE), mChannelNumber=2147483647, duplexMode()=0, mCellBandwidths=[], mOperatorAlphaLong=Orange, mOperatorAlphaShort=Orange, isManualNetworkSelection=false(automatic), getRilVoiceRadioTechnology=14(LTE), getRilDataRadioTechnology=14(` |
| PASS | radio | signal level reported | `mSignalStrength=SignalStrength:{mCdma=CellSignalStrengthCdma: cdmaDbm=2147483647 cdmaEcio=2147483647 evdoDbm=2147483647 evdoEcio=2147483647 evdoSnr=2147483647 level=0,mGsm=CellSignalStrengthGsm: rssi=2147483647 ber=2147483647 mTa=2147483647 mLevel=0,mWcdma` |
| FAIL | radio | LTE+ carrier config | `` |
| WARN | camera | camera devices | `` |
| WARN | camera | cameraserver 32-bit | `ea0ca000-ea192000 r--p 00000000 00:00 0                                  [anon:linker_alloc]` |
| FAIL | camera | Aparat 9646 installed | `versionCode=9658 minSdk=24 targetSdk=36 / Failed to write while dumping service package: Broken pipe` |
| PASS | camera | ARC props | `windowsarc=1` |
| FAIL | audio | audio HAL loaded | `` |
| WARN | gps | GNSS provider | `` |
| PASS | sensors | sensors listed | `Total 9 h/w sensors, 9 running 0 disabled clients:` |
| FAIL | battery | battery service | `` |
