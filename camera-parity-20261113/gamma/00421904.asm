00421904: push.w       {r3, r4, r5, r6, r7, r8, sb, sl, fp, lr}
00421908: add.w        fp, sp, #0x20
0042190c: mov          r7, r2
0042190e: ldr          r4, [r7]
00421910: mov          r8, r1
00421912: mov          r6, r3
00421914: add.w        r4, r4, r4, lsl #2
00421918: add.w        r1, r1, r4, lsl #2
0042191c: ldr          r4, [r0]
0042191e: add.w        r3, r1, #0xc
00421922: adds         r2, r1, #4
00421924: ldr          r4, [r4, #4]
00421926: str          r6, [sp]
00421928: mov          sb, r0
0042192a: blx          r4
0042192c: mov          r4, r0
0042192e: cmp          r4, #0
00421930: mvn          sl, #0x106
00421934: bne.w        #0x421a66
00421938: ldr          r6, [r7]
0042193a: add.w        r4, r6, r6, lsl #2
0042193e: add.w        r5, r8, r4, lsl #2
00421942: ldr.w        r4, [pc, #0x4b8] ; 0x570db4 LumiaCdcc
00421946: adds         r3, r6, #1
00421948: ldr          r6, [sp]
0042194a: str          r4, [r5, #8]
0042194c: str          r3, [r7]
0042194e: ldr          r3, [r7]
00421950: ldr.w        r4, [sb]
00421954: mov          r0, sb
00421956: add.w        r3, r3, r3, lsl #2
0042195a: ldr          r4, [r4, #8]
0042195c: add.w        r1, r8, r3, lsl #2
00421960: add.w        r3, r1, #0xc
00421964: adds         r2, r1, #4
00421966: blx          r4
00421968: mov          r4, r0
0042196a: cmp          r4, #0
0042196c: bne.w        #0x421a72
00421970: ldr          r1, [r7]
00421972: add.w        r3, r1, r1, lsl #2
00421976: add.w        r2, r8, r3, lsl #2
0042197a: ldr.w        r3, [pc, #0x47c] ; 0x570df8 LumiaSensorNvm
0042197e: str          r3, [r2, #8]
00421980: adds         r3, r1, #1
00421982: str          r3, [r7]
00421984: ldr          r3, [r7]
00421986: ldr.w        r4, [sb]
0042198a: mov          r0, sb
0042198c: add.w        r3, r3, r3, lsl #2
00421990: ldr          r4, [r4, #0xc]
00421992: add.w        r1, r8, r3, lsl #2
00421996: add.w        r3, r1, #0xc
0042199a: adds         r2, r1, #4
0042199c: blx          r4
0042199e: mov          r4, r0
004219a0: cmp          r4, #0
004219a2: bne          #0x421a7c
004219a4: ldr          r1, [r7]
004219a6: add.w        r3, r1, r1, lsl #2
004219aa: add.w        r2, r8, r3, lsl #2
004219ae: ldr.w        r3, [pc, #0x444] ; 0x570e48 LumiaSensorNvmRaw
004219b2: str          r3, [r2, #8]
004219b4: adds         r3, r1, #1
004219b6: str          r3, [r7]
004219b8: ldr          r3, [r7]
004219ba: ldr.w        r4, [sb]
004219be: mov          r0, sb
004219c0: add.w        r3, r3, r3, lsl #2
004219c4: ldr          r4, [r4, #0x10]
004219c6: add.w        r1, r8, r3, lsl #2
004219ca: add.w        r3, r1, #0xc
004219ce: adds         r2, r1, #4
004219d0: blx          r4
004219d2: mov          r4, r0
004219d4: cmp          r4, #0
004219d6: bne          #0x421a86
004219d8: ldr          r1, [r7]
004219da: add.w        r3, r1, r1, lsl #2
004219de: add.w        r2, r8, r3, lsl #2
004219e2: ldr.w        r3, [pc, #0x40c] ; 0x570ea0 LumiaDfc
004219e6: str          r3, [r2, #8]
004219e8: adds         r3, r1, #1
004219ea: str          r3, [r7]
004219ec: ldr          r3, [r7]
004219ee: ldr.w        r4, [sb]
004219f2: mov          r0, sb
004219f4: add.w        r3, r3, r3, lsl #2
004219f8: ldr          r4, [r4, #0x14]
004219fa: add.w        r1, r8, r3, lsl #2
004219fe: add.w        r3, r1, #0xc
00421a02: adds         r2, r1, #4
00421a04: blx          r4
00421a06: mov          r4, r0
00421a08: cmp          r4, #0
00421a0a: bne          #0x421a90
00421a0c: ldr          r1, [r7]
00421a0e: add.w        r3, r1, r1, lsl #2
00421a12: add.w        r2, r8, r3, lsl #2
00421a16: ldr          r3, [pc, #0x3d4] ; 0x570ee4 LumiaFlashNvm
00421a18: str          r3, [r2, #8]
00421a1a: adds         r3, r1, #1
00421a1c: str          r3, [r7]
00421a1e: ldr          r3, [r7]
00421a20: movs         r5, #1
00421a22: mov.w        sl, #0
00421a26: add.w        r3, r3, r3, lsl #2
00421a2a: add.w        r4, r8, r3, lsl #2
00421a2e: movs         r3, #0x30
00421a30: str          r3, [r4, #4]
00421a32: cbnz         r6, #0x421ab2
00421a34: ldrb         r3, [r4, #0x10]
00421a36: cmp          r3, #1
00421a38: bne          #0x421a42
00421a3a: ldr          r1, [r4]
00421a3c: movs         r0, #0
00421a3e: bl           #0x426a8c
00421a42: movs         r1, #0x30
00421a44: movs         r0, #0
00421a46: str.w        sl, [r4]
00421a4a: bl           #0x426a24
00421a4e: str          r0, [r4]
00421a50: strb         r5, [r4, #0x10]
00421a52: cbnz         r0, #0x421a9a
00421a54: ldr          r2, [pc, #0x390] ; 0x570f30 ERROR: GET_DATA_STRUCT: LumiaCamera::TExposureParameters mem alloc failed, size = %d
00421a56: movs         r3, #0x30
00421a58: movs         r1, #0xf2
00421a5a: ldr          r0, [pc, #0x324] ; 0x570c20 ..\..\..\..\Lumia\src\CIcarosDmftDriver.cpp
00421a5c: bl           #0x41ffa8
00421a60: mvn          r4, #0x102
00421a64: b            #0x421d7a
00421a66: cmp          r4, sl
00421a68: beq.w        #0x42194e
00421a6c: ldr          r2, [pc, #0x374] ; 0x570dc0 ERROR: GET_DATA_BLOB: GetCdccData call failed, err = %d
00421a6e: movs         r1, #0xeb
00421a70: b            #0x421d72
00421a72: cmp          r4, sl
00421a74: beq          #0x421984
00421a76: ldr          r2, [pc, #0x368] ; 0x570e08 ERROR: GET_DATA_BLOB: GetSensorNvmData call failed, err = %d
00421a78: movs         r1, #0xec
00421a7a: b            #0x421d72
00421a7c: cmp          r4, sl
00421a7e: beq          #0x4219b8
00421a80: ldr          r2, [pc, #0x358] ; 0x570e60 ERROR: GET_DATA_BLOB: GetSensorNvmRawData call failed, err = %d
00421a82: movs         r1, #0xed
00421a84: b            #0x421d72
00421a86: cmp          r4, sl
00421a88: beq          #0x4219ec
00421a8a: ldr          r2, [pc, #0x34c] ; 0x570eac ERROR: GET_DATA_BLOB: GetDfcData call failed, err = %d
00421a8c: movs         r1, #0xee
00421a8e: b            #0x421d72
00421a90: cmp          r4, sl
00421a92: beq          #0x421a1e
00421a94: ldr          r2, [pc, #0x33c] ; 0x570ef4 ERROR: GET_DATA_BLOB: GetFlashNvmData call failed, err = %d
00421a96: movs         r1, #0xef
00421a98: b            #0x421d72
00421a9a: ldr          r3, [r7]
00421a9c: mov          r0, sb
00421a9e: add.w        r3, r3, r3, lsl #2
00421aa2: ldr.w        r1, [r8, r3, lsl #2]
00421aa6: ldr.w        r3, [sb]
00421aaa: ldr          r3, [r3, #0x1c]
00421aac: blx          r3
00421aae: mov          r4, r0
00421ab0: b            #0x421ab4
00421ab2: movs         r4, #0
00421ab4: cmp          r4, #0
00421ab6: bne.w        #0x421d6e
00421aba: ldr          r1, [r7]
00421abc: add.w        r3, r1, r1, lsl #2
00421ac0: add.w        r2, r8, r3, lsl #2
00421ac4: ldr          r3, [pc, #0x308] ; 0x570f88 LumiaExposureParameters
00421ac6: strd         r3, sl, [r2, #8]
00421aca: adds         r3, r1, #1
00421acc: str          r3, [r7]
00421ace: add.w        r3, r3, r3, lsl #2
00421ad2: add.w        r4, r8, r3, lsl #2
00421ad6: movs         r3, #0x1c
00421ad8: str          r3, [r4, #4]
00421ada: cbnz         r6, #0x421b1c
00421adc: ldrb         r3, [r4, #0x10]
00421ade: cmp          r3, #1
00421ae0: bne          #0x421aea
00421ae2: ldr          r1, [r4]
00421ae4: movs         r0, #0
00421ae6: bl           #0x426a8c
00421aea: movs         r1, #0x1c
00421aec: movs         r0, #0
00421aee: str.w        sl, [r4]
00421af2: bl           #0x426a24
00421af6: str          r0, [r4]
00421af8: strb         r5, [r4, #0x10]
00421afa: cbnz         r0, #0x421b04
00421afc: ldr          r2, [pc, #0x2cc] ; 0x570fe8 ERROR: GET_DATA_STRUCT: LumiaCamera::TAFParameters mem alloc failed, size = %d
00421afe: movs         r3, #0x1c
00421b00: movs         r1, #0xf3
00421b02: b            #0x421a5a
00421b04: ldr          r3, [r7]
00421b06: mov          r0, sb
00421b08: add.w        r3, r3, r3, lsl #2
00421b0c: ldr.w        r1, [r8, r3, lsl #2]
00421b10: ldr.w        r3, [sb]
00421b14: ldr          r3, [r3, #0x20]
00421b16: blx          r3
00421b18: mov          r4, r0
00421b1a: b            #0x421b1e
00421b1c: movs         r4, #0
00421b1e: cmp          r4, #0
00421b20: bne.w        #0x421d68
00421b24: ldr          r1, [r7]
00421b26: add.w        r3, r1, r1, lsl #2
00421b2a: add.w        r2, r8, r3, lsl #2
00421b2e: ldr          r3, [pc, #0x298] ; 0x571038 LumiaAfParameters
00421b30: strd         r3, sl, [r2, #8]
00421b34: adds         r3, r1, #1
00421b36: str          r3, [r7]
00421b38: add.w        r3, r3, r3, lsl #2
00421b3c: add.w        r4, r8, r3, lsl #2
00421b40: movs         r3, #0x2c
00421b42: str          r3, [r4, #4]
00421b44: cbnz         r6, #0x421b86
00421b46: ldrb         r3, [r4, #0x10]
00421b48: cmp          r3, #1
00421b4a: bne          #0x421b54
00421b4c: ldr          r1, [r4]
00421b4e: movs         r0, #0
00421b50: bl           #0x426a8c
00421b54: movs         r1, #0x2c
00421b56: movs         r0, #0
00421b58: str.w        sl, [r4]
00421b5c: bl           #0x426a24
00421b60: str          r0, [r4]
00421b62: strb         r5, [r4, #0x10]
00421b64: cbnz         r0, #0x421b6e
00421b66: ldr          r2, [pc, #0x25c] ; 0x571090 ERROR: GET_DATA_STRUCT: LumiaCamera::TISPFeatures mem alloc failed, size = %d
00421b68: movs         r3, #0x2c
00421b6a: movs         r1, #0xf4
00421b6c: b            #0x421a5a
00421b6e: ldr          r3, [r7]
00421b70: mov          r0, sb
00421b72: add.w        r3, r3, r3, lsl #2
00421b76: ldr.w        r1, [r8, r3, lsl #2]
00421b7a: ldr.w        r3, [sb]
00421b7e: ldr          r3, [r3, #0x24]
00421b80: blx          r3
00421b82: mov          r4, r0
00421b84: b            #0x421b88
00421b86: movs         r4, #0
00421b88: cmp          r4, #0
00421b8a: bne.w        #0x421d62
00421b8e: ldr          r1, [r7]
00421b90: movs         r0, #0x28
00421b92: add.w        r3, r1, r1, lsl #2
00421b96: add.w        r2, r8, r3, lsl #2
00421b9a: ldr          r3, [pc, #0x224] ; 0x5710e0 LumiaISPFeatures
00421b9c: strd         r3, sl, [r2, #8]
00421ba0: adds         r3, r1, #1
00421ba2: str          r3, [r7]
00421ba4: add.w        r3, r3, r3, lsl #2
00421ba8: add.w        r4, r8, r3, lsl #2
00421bac: str          r0, [r4, #4]
00421bae: cbnz         r6, #0x421bf2
00421bb0: ldrb         r3, [r4, #0x10]
00421bb2: cmp          r3, #1
00421bb4: bne          #0x421bbe
00421bb6: ldr          r1, [r4]
00421bb8: movs         r0, #0
00421bba: bl           #0x426a8c
00421bbe: movs         r1, #0x28
00421bc0: movs         r0, #0
00421bc2: str.w        sl, [r4]
00421bc6: bl           #0x426a24
00421bca: str          r0, [r4]
00421bcc: strb         r5, [r4, #0x10]
00421bce: cbnz         r0, #0x421bd8
00421bd0: ldr          r2, [pc, #0x1e8] ; 0x571138 ERROR: GET_DATA_STRUCT: LumiaCamera::TStatisticsParameters mem alloc failed, size = %d
00421bd2: movs         r3, #0x28
00421bd4: movs         r1, #0xf5
00421bd6: b            #0x421a5a
00421bd8: ldr          r3, [r7]
00421bda: mov          r0, sb
00421bdc: add.w        r3, r3, r3, lsl #2
00421be0: ldr.w        r1, [r8, r3, lsl #2]
00421be4: ldr.w        r3, [sb]
00421be8: ldr          r3, [r3, #0x28]
00421bea: blx          r3
00421bec: mov          r4, r0
00421bee: movs         r0, #0x28
00421bf0: b            #0x421bf4
00421bf2: movs         r4, #0
00421bf4: cmp          r4, #0
00421bf6: bne.w        #0x421d5c
00421bfa: ldr          r1, [r7]
00421bfc: add.w        r3, r1, r1, lsl #2
00421c00: add.w        r2, r8, r3, lsl #2
00421c04: ldr          r3, [pc, #0x1b0] ; 0x571190 LumiaStatisticsParameters
00421c06: strd         r3, sl, [r2, #8]
00421c0a: adds         r3, r1, #1
00421c0c: str          r3, [r7]
00421c0e: add.w        r3, r3, r3, lsl #2
00421c12: add.w        r4, r8, r3, lsl #2
00421c16: str          r0, [r4, #4]
00421c18: cbnz         r6, #0x421c5a
00421c1a: ldrb         r3, [r4, #0x10]
00421c1c: cmp          r3, #1
00421c1e: bne          #0x421c28
00421c20: ldr          r1, [r4]
00421c22: movs         r0, #0
00421c24: bl           #0x426a8c
00421c28: movs         r1, #0x28
00421c2a: movs         r0, #0
00421c2c: str.w        sl, [r4]
00421c30: bl           #0x426a24
00421c34: str          r0, [r4]
00421c36: strb         r5, [r4, #0x10]
00421c38: cbnz         r0, #0x421c42
00421c3a: ldr          r2, [pc, #0x178] ; 0x5711f8 ERROR: GET_DATA_STRUCT: LumiaCamera::TSensorVersion mem alloc failed, size = %d
00421c3c: movs         r3, #0x28
00421c3e: movs         r1, #0xf6
00421c40: b            #0x421a5a
00421c42: ldr          r3, [r7]
00421c44: mov          r0, sb
00421c46: add.w        r3, r3, r3, lsl #2
00421c4a: ldr.w        r1, [r8, r3, lsl #2]
00421c4e: ldr.w        r3, [sb]
00421c52: ldr          r3, [r3, #0x2c]
00421c54: blx          r3
00421c56: mov          r4, r0
00421c58: b            #0x421c5c
00421c5a: movs         r4, #0
00421c5c: cmp          r4, #0
00421c5e: bne          #0x421d56
00421c60: ldr          r1, [r7]
00421c62: add.w        r3, r1, r1, lsl #2
00421c66: add.w        r2, r8, r3, lsl #2
00421c6a: ldr          r3, [pc, #0x144] ; 0x571248 LumiaSensorVersion
00421c6c: strd         r3, sl, [r2, #8]
00421c70: adds         r3, r1, #1
00421c72: str          r3, [r7]
00421c74: add.w        r3, r3, r3, lsl #2
00421c78: add.w        r4, r8, r3, lsl #2
00421c7c: movs         r3, #0x20
00421c7e: str          r3, [r4, #4]
00421c80: cbnz         r6, #0x421cc2
00421c82: ldrb         r3, [r4, #0x10]
00421c84: cmp          r3, #1
00421c86: bne          #0x421c90
00421c88: ldr          r1, [r4]
00421c8a: movs         r0, #0
00421c8c: bl           #0x426a8c
00421c90: movs         r1, #0x20
00421c92: movs         r0, #0
00421c94: str.w        sl, [r4]
00421c98: bl           #0x426a24
00421c9c: str          r0, [r4]
00421c9e: strb         r5, [r4, #0x10]
00421ca0: cbnz         r0, #0x421caa
00421ca2: ldr          r2, [pc, #0x108] ; 0x5712a0 ERROR: GET_DATA_STRUCT: LumiaCamera::TSensorCaps mem alloc failed, size = %d
00421ca4: movs         r3, #0x20
00421ca6: movs         r1, #0xf8
00421ca8: b            #0x421a5a
00421caa: ldr          r3, [r7]
00421cac: mov          r0, sb
00421cae: add.w        r3, r3, r3, lsl #2
00421cb2: ldr.w        r1, [r8, r3, lsl #2]
00421cb6: ldr.w        r3, [sb]
00421cba: ldr          r3, [r3, #0x34]
00421cbc: blx          r3
00421cbe: mov          r4, r0
00421cc0: b            #0x421cc4
00421cc2: movs         r4, #0
00421cc4: cmp          r4, #0
00421cc6: bne          #0x421d50
00421cc8: ldr          r1, [r7]
00421cca: mov.w        r5, #0x508
00421cce: add.w        r3, r1, r1, lsl #2
00421cd2: add.w        r2, r8, r3, lsl #2
00421cd6: ldr          r3, [pc, #0xd0] ; 0x5712f0 LumiaSensorCaps
00421cd8: strd         r3, sl, [r2, #8]
00421cdc: adds         r3, r1, #1
00421cde: str          r3, [r7]
00421ce0: add.w        r3, r3, r3, lsl #2
00421ce4: add.w        r4, r8, r3, lsl #2
00421ce8: str          r5, [r4, #4]
00421cea: cbnz         r6, #0x421d2e
00421cec: ldrb         r2, [r4, #0x10]
00421cee: cmp          r2, #1
00421cf0: bne          #0x421cfa
00421cf2: ldr          r1, [r4]
00421cf4: movs         r0, #0
00421cf6: bl           #0x426a8c
00421cfa: mov          r1, r5
00421cfc: movs         r0, #0
00421cfe: str.w        sl, [r4]
00421d02: bl           #0x426a24
00421d06: movs         r3, #1
00421d08: strb         r3, [r4, #0x10]
00421d0a: str          r0, [r4]
00421d0c: cbnz         r0, #0x421d16
00421d0e: ldr          r2, [pc, #0x94] ; 0x571340 ERROR: GET_DATA_STRUCT: LumiaCamera::THardwareInfo mem alloc failed, size = %d
00421d10: mov          r3, r5
00421d12: movs         r1, #0xf9
00421d14: b            #0x421a5a
00421d16: ldr          r3, [r7]
00421d18: mov          r0, sb
00421d1a: add.w        r3, r3, r3, lsl #2
00421d1e: ldr.w        r1, [r8, r3, lsl #2]
00421d22: ldr.w        r3, [sb]
00421d26: ldr          r3, [r3, #0x38]
00421d28: blx          r3
00421d2a: mov          r4, r0
00421d2c: b            #0x421d30
00421d2e: movs         r4, #0
00421d30: cbnz         r4, #0x421d4a
00421d32: ldr          r1, [r7]
00421d34: add.w        r3, r1, r1, lsl #2
00421d38: add.w        r2, r8, r3, lsl #2
00421d3c: ldr          r3, [pc, #0x60] ; 0x571390 LumiaHardwareInfo
00421d3e: strd         r3, sl, [r2, #8]
00421d42: adds         r3, r1, #1
00421d44: str          r3, [r7]
00421d46: movs         r4, #0
00421d48: b            #0x421d7a
00421d4a: ldr          r2, [pc, #0x50] ; 0x5713a4 ERROR: GET_DATA_STRUCT: GetHardwareInfo call failed, err = %d
00421d4c: movs         r1, #0xf9
00421d4e: b            #0x421d72
00421d50: ldr          r2, [pc, #0x44] ; 0x571300 ERROR: GET_DATA_STRUCT: GetSensorCaps call failed, err = %d
00421d52: movs         r1, #0xf8
00421d54: b            #0x421d72
00421d56: ldr          r2, [pc, #0x3c] ; 0x57125c ERROR: GET_DATA_STRUCT: GetSensorVersion call failed, err = %d
00421d58: movs         r1, #0xf6
00421d5a: b            #0x421d72
00421d5c: ldr          r2, [pc, #0x30] ; 0x5711b0 ERROR: GET_DATA_STRUCT: GetStatisticsParameters call failed, err = %d
00421d5e: movs         r1, #0xf5
00421d60: b            #0x421d72
00421d62: ldr          r2, [pc, #0x28] ; 0x5710f4 ERROR: GET_DATA_STRUCT: GetISPFeatures call failed, err = %d
00421d64: movs         r1, #0xf4
00421d66: b            #0x421d72
00421d68: ldr          r2, [pc, #0x1c] ; 0x57104c ERROR: GET_DATA_STRUCT: GetAFParameters call failed, err = %d
00421d6a: movs         r1, #0xf3
00421d6c: b            #0x421d72
00421d6e: ldr          r2, [pc, #0x14] ; 0x570fa0 ERROR: GET_DATA_STRUCT: GetExposureParameters call failed, err = %d
00421d70: movs         r1, #0xf2
00421d72: ldr          r0, [pc, #0xc] ; 0x570c20 ..\..\..\..\Lumia\src\CIcarosDmftDriver.cpp
00421d74: mov          r3, r4
00421d76: bl           #0x41ffa8
00421d7a: mov          r0, r4
00421d7c: pop.w        {r3, r4, r5, r6, r7, r8, sb, sl, fp, pc}
