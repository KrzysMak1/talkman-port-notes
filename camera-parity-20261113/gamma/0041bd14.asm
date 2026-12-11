0041bd14: push.w       {r4, r5, r6, r7, r8, sb, sl, fp, lr}
0041bd18: add.w        fp, sp, #0x1c
0041bd1c: sub          sp, #0x1c
0041bd1e: movw         r8, #0x2148
0041bd22: ldr.w        r3, [r0, r8]
0041bd26: mov          r5, r0
0041bd28: mov          r7, r1
0041bd2a: mov          r0, r3
0041bd2c: ldr          r3, [r3]
0041bd2e: movs         r4, #0
0041bd30: ldr.w        r3, [r3, #0x3b0]
0041bd34: blx          r3
0041bd36: cmp          r0, #0
0041bd38: bne.w        #0x41c026
0041bd3c: ldr.w        r3, [r5, r8]
0041bd40: mov          r0, r3
0041bd42: ldr          r3, [r3]
0041bd44: ldr.w        r3, [r3, #0x3bc]
0041bd48: blx          r3
0041bd4a: cmp          r0, #0
0041bd4c: bne.w        #0x41c026
0041bd50: movs         r3, #0
0041bd52: str          r3, [sp, #4]
0041bd54: ldr          r3, [r5]
0041bd56: add          r1, sp, #4
0041bd58: mov          r0, r5
0041bd5a: ldr          r3, [r3, #0x10]
0041bd5c: blx          r3
0041bd5e: mov          r4, r0
0041bd60: cbz          r4, #0x41bd68
0041bd62: ldr          r1, [pc, #0x330] ; 0x56e198 GetBestShotMode() failed with result %d
0041bd64: ldr          r0, [pc, #0x328] ; 0x5e0ad8
0041bd66: b            #0x41c020
0041bd68: ldr.w        r3, [r5, r8]
0041bd6c: cbz          r3, #0x41bd80
0041bd6e: mov          r0, r3
0041bd70: ldr          r3, [r3]
0041bd72: mov          r2, r7
0041bd74: add          r1, sp, #8
0041bd76: ldr.w        r3, [r3, #0x3f8]
0041bd7a: blx          r3
0041bd7c: mov          r4, r0
0041bd7e: b            #0x41bd82
0041bd80: movs         r4, #0x1d
0041bd82: cmp          r4, #0
0041bd84: bne.w        #0x41c01c
0041bd88: ldr          r3, [sp, #8]
0041bd8a: cmp          r3, #0
0041bd8c: beq.w        #0x41c01c
0041bd90: movs         r3, #1
0041bd92: str          r3, [sp, #0xc]
0041bd94: ldr.w        r3, [r5, r8]
0041bd98: add          r1, sp, #0xc
0041bd9a: mov.w        sb, #0
0041bd9e: mov          r0, r3
0041bda0: ldr          r3, [r3]
0041bda2: ldr.w        r3, [r3, #0x228]
0041bda6: blx          r3
0041bda8: ldr          r3, [sp, #0xc]
0041bdaa: cbnz         r3, #0x41bdca
0041bdac: ldr          r3, [r5]
0041bdae: add          r1, sp, #0x10
0041bdb0: mov          r0, r5
0041bdb2: ldr.w        r3, [r3, #0x118]
0041bdb6: blx          r3
0041bdb8: ldr          r3, [sp, #0x10]
0041bdba: cbz          r3, #0x41bdc6
0041bdbc: cmp          r3, #1
0041bdbe: bne          #0x41bdca
0041bdc0: mov.w        sb, #1
0041bdc4: b            #0x41bdca
0041bdc6: mov.w        sb, #0
0041bdca: ldr          r3, [sp, #8]
0041bdcc: mov          r0, r3
0041bdce: ldr          r3, [r3]
0041bdd0: ldr          r3, [r3, #0x18]
0041bdd2: blx          r3
0041bdd4: movw         sl, #0x20e4
0041bdd8: cbnz         r7, #0x41bdde
0041bdda: mov          r2, sb
0041bddc: b            #0x41bde4
0041bdde: cmp          r7, #1
0041bde0: bne          #0x41bdf8
0041bde2: movs         r2, #2
0041bde4: ldr.w        r4, [r5, sl]
0041bde8: mov          r3, r0
0041bdea: ldr          r1, [sp, #4]
0041bdec: mov          r0, r4
0041bdee: ldr          r4, [r4]
0041bdf0: ldr          r4, [r4, #0x24]
0041bdf2: blx          r4
0041bdf4: mov          r4, r0
0041bdf6: b            #0x41bdfa
0041bdf8: movs         r4, #0xd
0041bdfa: cbz          r4, #0x41be02
0041bdfc: ldr          r1, [pc, #0x28c] ; 0x56e1c0 m_pSensorService->GetChromatixData() failed with result %d
0041bdfe: ldr          r0, [pc, #0x288] ; 0x5e1078
0041be00: b            #0x41c020
0041be02: movs         r3, #0
0041be04: strb.w       r3, [sp, #1]
0041be08: strb.w       r3, [sp]
0041be0c: ldr.w        r3, [r5, r8]
0041be10: add.w        r1, sp, #1
0041be14: mov          r0, r3
0041be16: ldr          r3, [r3]
0041be18: ldr.w        r3, [r3, #0x35c]
0041be1c: blx          r3
0041be1e: mov          r4, r0
0041be20: cmp          r4, #0
0041be22: bne.w        #0x41c016
0041be26: ldr.w        r3, [r5, r8]
0041be2a: mov          r1, sp
0041be2c: mov          r0, r3
0041be2e: ldr          r3, [r3]
0041be30: ldr.w        r3, [r3, #0x348]
0041be34: blx          r3
0041be36: mov          r4, r0
0041be38: cmp          r4, #0
0041be3a: bne.w        #0x41c010
0041be3e: ldrb.w       r3, [sp, #1]
0041be42: ldr          r6, [pc, #0x240] ; 0x167d2
0041be44: cbnz         r3, #0x41be84
0041be46: ldrb.w       r3, [sp]
0041be4a: cbnz         r3, #0x41be84
0041be4c: ldrb         r3, [r5, r6]
0041be4e: cbz          r3, #0x41be84
0041be50: ldr          r3, [sp, #8]
0041be52: mov          r0, r3
0041be54: ldr          r3, [r3]
0041be56: ldr          r3, [r3, #0x1c]
0041be58: blx          r3
0041be5a: cbnz         r7, #0x41be60
0041be5c: mov          r2, sb
0041be5e: b            #0x41be66
0041be60: cmp          r7, #1
0041be62: bne          #0x41be7a
0041be64: movs         r2, #2
0041be66: ldr.w        r4, [r5, sl]
0041be6a: mov          r3, r0
0041be6c: ldr          r1, [sp, #4]
0041be6e: mov          r0, r4
0041be70: ldr          r4, [r4]
0041be72: ldr          r4, [r4, #0x30]
0041be74: blx          r4
0041be76: mov          r4, r0
0041be78: b            #0x41be7c
0041be7a: movs         r4, #0xd
0041be7c: cbz          r4, #0x41be84
0041be7e: ldr          r1, [pc, #0x200] ; 0x56e1fc m_pSensorService->GetChromatixAFData() failed with result %d
0041be80: ldr          r0, [pc, #0x1f8] ; 0x5e21b0
0041be82: b            #0x41c020
0041be84: ldr          r3, [sp, #8]
0041be86: mov          r0, r3
0041be88: ldr          r3, [r3]
0041be8a: ldr          r3, [r3, #0x20]
0041be8c: blx          r3
0041be8e: cbnz         r7, #0x41be94
0041be90: mov          r2, sb
0041be92: b            #0x41be9a
0041be94: cmp          r7, #1
0041be96: bne          #0x41beae
0041be98: movs         r2, #2
0041be9a: ldr.w        r4, [r5, sl]
0041be9e: mov          r3, r0
0041bea0: ldr          r1, [sp, #4]
0041bea2: mov          r0, r4
0041bea4: ldr          r4, [r4]
0041bea6: ldr          r4, [r4, #0x34]
0041bea8: blx          r4
0041beaa: mov          r4, r0
0041beac: b            #0x41beb0
0041beae: movs         r4, #0xd
0041beb0: cbz          r4, #0x41beb8
0041beb2: ldr          r1, [pc, #0x1c4] ; 0x56e240 m_pSensorService->GetChromatixVFECommonData() failed with result %d
0041beb4: ldr          r0, [pc, #0x1bc] ; 0x5e1028
0041beb6: b            #0x41c020
0041beb8: ldrb         r3, [r5, r6]
0041beba: cmp          r3, #0
0041bebc: beq.w        #0x41bfdc
0041bec0: ldr          r1, [sp, #4]
0041bec2: cmp          r1, #0
0041bec4: beq          #0x41bf7c
0041bec6: cmp          r1, #1
0041bec8: beq          #0x41bf7c
0041beca: movw         r3, #0x214c
0041bece: adds         r0, r5, r3
0041bed0: add.w        r2, r5, #0x50
0041bed4: bl           #0x43958c
0041bed8: mov          r4, r0
0041beda: cbz          r4, #0x41bee2
0041bedc: ldr          r1, [pc, #0x190] ; 0x56e284 m_bestShot.ApplyMode() failed with result %d
0041bede: ldr          r0, [pc, #0x18c] ; 0x5e23f4
0041bee0: b            #0x41c020
0041bee2: movw         r3, #0x2134
0041bee6: ldrb         r3, [r5, r3]
0041bee8: cbnz         r3, #0x41bf0c
0041beea: ldr          r3, [r5, #0x50]
0041beec: add          r1, sp, #0x10
0041beee: add.w        r0, r5, #0x50
0041bef2: ldr.w        r3, [r3, #0x1fc]
0041bef6: blx          r3
0041bef8: ldr          r3, [sp, #0x10]
0041befa: cmp          r3, #2
0041befc: bne          #0x41bf0c
0041befe: ldr          r3, [r5, #0x50]
0041bf00: movs         r1, #0
0041bf02: add.w        r0, r5, #0x50
0041bf06: ldr.w        r3, [r3, #0x1f8]
0041bf0a: blx          r3
0041bf0c: movs         r3, #0
0041bf0e: strb.w       r3, [sp]
0041bf12: ldr.w        r3, [r5, r8]
0041bf16: mov          r1, sp
0041bf18: mov          r0, r3
0041bf1a: ldr          r3, [r3]
0041bf1c: ldr.w        r3, [r3, #0x348]
0041bf20: blx          r3
0041bf22: mov          r2, r0
0041bf24: cbz          r2, #0x41bf2c
0041bf26: ldr          r1, [pc, #0x11c] ; 0x567be4 m_pCameraSettings->GetSensorFixedFocus() failed with result %d
0041bf28: ldr          r0, [pc, #0x13c] ; 0x5e39f8
0041bf2a: b            #0x41bfd8
0041bf2c: ldrb.w       r3, [sp]
0041bf30: cmp          r3, #0
0041bf32: bne          #0x41bfdc
0041bf34: movw         r3, #0x2178
0041bf38: ldr          r4, [r5, r3]
0041bf3a: ldr          r3, [r5, #0x50]
0041bf3c: add          r1, sp, #0x10
0041bf3e: add.w        r0, r5, #0x50
0041bf42: ldr.w        r3, [r3, #0x150]
0041bf46: blx          r3
0041bf48: cmp          r4, #1
0041bf4a: bne          #0x41bf66
0041bf4c: ldr          r3, [sp, #0x10]
0041bf4e: cmp          r3, #1
0041bf50: beq          #0x41bfdc
0041bf52: ldr          r3, [r5, #4]
0041bf54: movs         r1, #1
0041bf56: adds         r0, r5, #4
0041bf58: ldr          r3, [r3, #0x68]
0041bf5a: blx          r3
0041bf5c: mov          r2, r0
0041bf5e: cbz          r2, #0x41bfdc
0041bf60: ldr          r1, [pc, #0x100] ; 0x56e2b4 OnStartFocus() failed with result %d
0041bf62: ldr          r0, [pc, #0xfc] ; 0x5dff84
0041bf64: b            #0x41bfd8
0041bf66: cmp          r4, #2
0041bf68: bne          #0x41bfdc
0041bf6a: ldr          r3, [r5, #4]
0041bf6c: adds         r0, r5, #4
0041bf6e: ldr          r3, [r3, #0x6c]
0041bf70: blx          r3
0041bf72: mov          r2, r0
0041bf74: cbz          r2, #0x41bfdc
0041bf76: ldr          r1, [pc, #0xe4] ; 0x56e2dc OnStopFocus() failed with result %d
0041bf78: ldr          r0, [pc, #0xdc] ; 0x5e38a8
0041bf7a: b            #0x41bfd8
0041bf7c: movw         r3, #0x214c
0041bf80: adds         r4, r5, r3
0041bf82: ldrb         r3, [r5, r3]
0041bf84: cbz          r3, #0x41bfdc
0041bf86: ldr          r3, [r4, #0x30]
0041bf88: movs         r6, #0
0041bf8a: str          r6, [r4, #0x2c]
0041bf8c: cbz          r3, #0x41bf9e
0041bf8e: mov          r0, r3
0041bf90: ldr          r3, [r3]
0041bf92: add          r1, sp, #0x10
0041bf94: ldr.w        r3, [r3, #0x3fc]
0041bf98: blx          r3
0041bf9a: mov          r2, r0
0041bf9c: b            #0x41bfa0
0041bf9e: movs         r2, #0x1d
0041bfa0: cbnz         r2, #0x41bfd4
0041bfa2: ldr          r3, [sp, #0x10]
0041bfa4: add          r1, sp, #0x14
0041bfa6: mov          r0, r3
0041bfa8: ldr          r3, [r3]
0041bfaa: ldr          r3, [r3, #8]
0041bfac: blx          r3
0041bfae: mov          r2, r0
0041bfb0: cbnz         r2, #0x41bfd4
0041bfb2: ldr          r3, [sp, #0x14]
0041bfb4: movs         r2, #0
0041bfb6: movs         r1, #0
0041bfb8: mov          r0, r3
0041bfba: ldr          r3, [r3]
0041bfbc: ldr          r3, [r3]
0041bfbe: blx          r3
0041bfc0: mov          r2, r0
0041bfc2: cbnz         r2, #0x41bfd4
0041bfc4: add.w        r1, r5, #0x50
0041bfc8: mov          r0, r4
0041bfca: bl           #0x439a40
0041bfce: mov          r2, r0
0041bfd0: strb         r6, [r4]
0041bfd2: cbz          r2, #0x41bfdc
0041bfd4: ldr          r1, [pc, #0x7c] ; 0x56e300 m_bestShot.DisableBestShot() failed with result %d
0041bfd6: ldr          r0, [pc, #0x78] ; 0x5e3070
0041bfd8: bl           #0x426700
0041bfdc: ldr          r3, [sp, #8]
0041bfde: mov          r0, r3
0041bfe0: ldr          r3, [r3]
0041bfe2: ldr          r3, [r3, #0x28]
0041bfe4: blx          r3
0041bfe6: cbnz         r7, #0x41bfec
0041bfe8: mov          r2, sb
0041bfea: b            #0x41bff2
0041bfec: cmp          r7, #1
0041bfee: bne          #0x41c006
0041bff0: movs         r2, #2
0041bff2: ldr.w        r4, [r5, sl]
0041bff6: mov          r3, r0
0041bff8: ldr          r1, [sp, #4]
0041bffa: mov          r0, r4
0041bffc: ldr          r4, [r4]
0041bffe: ldr          r4, [r4, #0x38]
0041c000: blx          r4
0041c002: mov          r4, r0
0041c004: b            #0x41c008
0041c006: movs         r4, #0xd
0041c008: cbz          r4, #0x41c026
0041c00a: ldr          r1, [pc, #0x40] ; 0x56e334 m_pSensorService->GetChromatixCPPData() failed with result %d
0041c00c: ldr          r0, [pc, #0x38] ; 0x5e4298
0041c00e: b            #0x41c020
0041c010: ldr          r1, [pc, #0x30] ; 0x567be4 m_pCameraSettings->GetSensorFixedFocus() failed with result %d
0041c012: ldr          r0, [pc, #0x2c] ; 0x5e0700
0041c014: b            #0x41c020
0041c016: ldr          r1, [pc, #0x24] ; 0x567ba0 m_pCameraSettings->GetSensorHasInternalAF() failed with result %d
0041c018: ldr          r0, [pc, #0x1c] ; 0x5e10f8
0041c01a: b            #0x41c020
0041c01c: ldr          r1, [pc, #0x14] ; 0x566dfc CTuningDataUtil::GetTuningData() failed with result=%d
0041c01e: ldr          r0, [pc, #0x10] ; 0x5e2fb8
0041c020: mov          r2, r4
0041c022: bl           #0x426700
0041c026: mov          r0, r4
0041c028: add          sp, #0x1c
0041c02a: pop.w        {r4, r5, r6, r7, r8, sb, sl, fp, pc}
