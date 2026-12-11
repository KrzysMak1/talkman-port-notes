0041b854: push.w   {r4, r5, r6, r7, r8, sb, sl, fp, lr}
0041b858: add.w    fp, sp, #0x1c
0041b85c: sub      sp, #0x14
0041b85e: ldr.w    r4, [pc, #0x4b0] ; =000167d2 
0041b862: mov      r5, r0
0041b864: mov      r7, r2
0041b866: ldrb     r4, [r5, r4]
0041b868: mov      sl, r3
0041b86a: strd     r7, r1, [sp, #0xc]
0041b86e: cmp      r4, #0
0041b870: movw     sb, #0x20e8
0041b874: movw     r8, #0x2148
0041b878: beq.w    #0x41baae
0041b87c: ldr.w    r4, [r0, r8]
0041b880: movs     r3, #0
0041b882: strb.w   r3, [sp, #8]
0041b886: mov      r0, r4
0041b888: ldr      r4, [r4]
0041b88a: add      r1, sp, #8
0041b88c: ldr.w    r4, [r4, #0x358]
0041b890: blx      r4
0041b892: mov      r2, r0
0041b894: cbz      r2, #0x41b8a0
0041b896: ldr.w    r1, [pc, #0x474] ; =0056a7e8 'm_pCameraSettings->GetSensorHasInternalAEC() failed with result %d'
0041b89a: ldr.w    r0, [pc, #0x46c] ; =005e0610 .rdata:005e0610
0041b89e: b        #0x41ba5a
0041b8a0: ldrb.w   r3, [sp, #8]
0041b8a4: cbnz     r3, #0x41b8e2
0041b8a6: ldr.w    r0, [r5, r8]
0041b8aa: add.w    r6, r5, sb
0041b8ae: adds     r1, r6, #4
0041b8b0: bl       #0x5440e0
0041b8b4: mov      r4, r0
0041b8b6: cbnz     r4, #0x41b8d2
0041b8b8: ldr      r3, [r6, #4]
0041b8ba: cbz      r3, #0x41b908
0041b8bc: mov      r0, r3
0041b8be: ldr      r3, [r3]
0041b8c0: ldr      r3, [r3, #4]
0041b8c2: blx      r3
0041b8c4: mov      r4, r0
0041b8c6: cbz      r4, #0x41b8e2
0041b8c8: ldr.w    r1, [pc, #0x438] ; =00571ef4 'AEC ELFS component Init Failed with error %d'
0041b8cc: ldr.w    r0, [pc, #0x430] ; =005e4d40 .rdata:005e4d40
0041b8d0: b        #0x41b90c
0041b8d2: cmp      r4, #0x14
0041b8d4: bne      #0x41b908
0041b8d6: ldr.w    r1, [pc, #0x424] ; =00571f24 'AEC ELFS component is not supported'
0041b8da: ldr.w    r0, [pc, #0x41c] ; =005e4fc4 .rdata:005e4fc4
0041b8de: bl       #0x426700
0041b8e2: movs     r3, #0
0041b8e4: strb.w   r3, [sp, #9]
0041b8e8: strb.w   r3, [sp, #0xa]
0041b8ec: ldr.w    r3, [r5, r8]
0041b8f0: add.w    r1, sp, #9
0041b8f4: mov      r0, r3
0041b8f6: ldr      r3, [r3]
0041b8f8: ldr.w    r3, [r3, #0x348]
0041b8fc: blx      r3
0041b8fe: mov      r4, r0
0041b900: cbz      r4, #0x41b91e
0041b902: ldr      r1, [pc, #0x3f0] ; =00567be4 'm_pCameraSettings->GetSensorFixedFocus() failed with result %d'
0041b904: ldr      r0, [pc, #0x3e8] ; =005e22d0 .rdata:005e22d0
0041b906: b        #0x41b938
0041b908: ldr      r1, [pc, #0x3e0] ; =00571f48 'AEC ELFS component create failed with error %d'
0041b90a: ldr      r0, [pc, #0x3dc] ; =005e4f54 .rdata:005e4f54
0041b90c: mov      r2, r4
0041b90e: bl       #0x426700
0041b912: cmp      r4, #0
0041b914: beq      #0x41b8e2
0041b916: ldr      r1, [pc, #0x3cc] ; =0056df64 'm_ELFS.CreateAEC() failed with result %d'
0041b918: ldr      r0, [pc, #0x3c4] ; =005e28a4 .rdata:005e28a4
0041b91a: mov      r2, r4
0041b91c: b        #0x41ba5a
0041b91e: ldr.w    r3, [r5, r8]
0041b922: add.w    r1, sp, #0xa
0041b926: mov      r0, r3
0041b928: ldr      r3, [r3]
0041b92a: ldr.w    r3, [r3, #0x35c]
0041b92e: blx      r3
0041b930: mov      r4, r0
0041b932: cbz      r4, #0x41b940
0041b934: ldr      r1, [pc, #0x3a4] ; =00567ba0 'm_pCameraSettings->GetSensorHasInternalAF() failed with result %d'
0041b936: ldr      r0, [pc, #0x3a0] ; =005e323c .rdata:005e323c
0041b938: mov      r2, r4
0041b93a: bl       #0x426700
0041b93e: b        #0x41b958
0041b940: ldrb.w   r3, [sp, #9]
0041b944: cbnz     r3, #0x41b95e
0041b946: ldrb.w   r3, [sp, #0xa]
0041b94a: cbnz     r3, #0x41b95e
0041b94c: ldr.w    r1, [r5, r8]
0041b950: add.w    r0, r5, sb
0041b954: bl       #0x42229c
0041b958: cmp      r4, #0
0041b95a: bne.w    #0x41bb8a
0041b95e: movs     r3, #0
0041b960: strb.w   r3, [sp, #0xa]
0041b964: ldr.w    r3, [r5, r8]
0041b968: add.w    r1, sp, #0xa
0041b96c: mov      r0, r3
0041b96e: ldr      r3, [r3]
0041b970: ldr.w    r3, [r3, #0x364]
0041b974: blx      r3
0041b976: mov      r4, r0
0041b978: cbz      r4, #0x41b986
0041b97a: ldr      r1, [pc, #0x358] ; =0056cb68 'm_pCameraSettings->GetSensorHasInternalAWB() failed with result %d'
0041b97c: ldr      r0, [pc, #0x350] ; =005e1c54 .rdata:005e1c54
0041b97e: mov      r2, r4
0041b980: bl       #0x426700
0041b984: b        #0x41b998
0041b986: ldrb.w   r3, [sp, #0xa]
0041b98a: cbnz     r3, #0x41b99e
0041b98c: ldr.w    r1, [r5, r8]
0041b990: add.w    r0, r5, sb
0041b994: bl       #0x422200
0041b998: cmp      r4, #0
0041b99a: bne.w    #0x41bb8a
0041b99e: movs     r3, #0
0041b9a0: strb.w   r3, [sp, #0xa]
0041b9a4: ldr.w    r3, [r5, r8]
0041b9a8: add.w    r1, sp, #0xa
0041b9ac: mov      r0, r3
0041b9ae: ldr      r3, [r3]
0041b9b0: ldr.w    r3, [r3, #0x360]
0041b9b4: blx      r3
0041b9b6: mov      r4, r0
0041b9b8: cbz      r4, #0x41b9c6
0041b9ba: ldr      r1, [pc, #0x310] ; =0056b688 'm_pCameraSettings->GetSensorHasInternalAntiBanding() failed with result %d'
0041b9bc: ldr      r0, [pc, #0x308] ; =005e33dc .rdata:005e33dc
0041b9be: mov      r2, r4
0041b9c0: bl       #0x426700
0041b9c4: b        #0x41b9d8
0041b9c6: ldrb.w   r3, [sp, #0xa]
0041b9ca: cbnz     r3, #0x41b9de
0041b9cc: ldr.w    r1, [r5, r8]
0041b9d0: add.w    r0, r5, sb
0041b9d4: bl       #0x4224b8
0041b9d8: cmp      r4, #0
0041b9da: bne.w    #0x41bb8a
0041b9de: ldr      r1, [pc, #0x2e4] ; =00572160 'HJR ELFS component is not supported'
0041b9e0: ldr      r0, [pc, #0x2dc] ; =005e4aa0 .rdata:005e4aa0
0041b9e2: bl       #0x426700
0041b9e6: ldr.w    r1, [r5, r8]
0041b9ea: add.w    r6, r5, sb
0041b9ee: mov      r0, r6
0041b9f0: bl       #0x4223f8
0041b9f4: mov      r2, r0
0041b9f6: cbz      r2, #0x41b9fe
0041b9f8: ldr      r1, [pc, #0x2c0] ; =0056df90 'm_ELFS.CreateLA() failed with result %d'
0041b9fa: ldr      r0, [pc, #0x2bc] ; =005e2ba4 .rdata:005e2ba4
0041b9fc: b        #0x41ba5a
0041b9fe: ldr.w    r1, [r5, r8]
0041ba02: mov      r0, r6
0041ba04: bl       #0x42235c
0041ba08: mov      r2, r0
0041ba0a: cbz      r2, #0x41ba12
0041ba0c: ldr      r1, [pc, #0x2a4] ; =0056dfb8 'm_ELFS.CreateASD() failed with result %d'
0041ba0e: ldr      r0, [pc, #0x2a0] ; =005e2c64 .rdata:005e2c64
0041ba10: b        #0x41ba5a
0041ba12: ldr.w    r1, [r5, r8]
0041ba16: mov      r0, r6
0041ba18: bl       #0x422554
0041ba1c: mov      r2, r0
0041ba1e: cbz      r2, #0x41ba26
0041ba20: ldr      r1, [pc, #0x288] ; =0056dfe4 'm_ELFS.CreateDIS() failed with result %d'
0041ba22: ldr      r0, [pc, #0x284] ; =005e0eb8 .rdata:005e0eb8
0041ba24: b        #0x41ba5a
0041ba26: ldr.w    r1, [r5, r8]
0041ba2a: mov      r0, r6
0041ba2c: bl       #0x42262c
0041ba30: mov      r2, r0
0041ba32: cbz      r2, #0x41ba3a
0041ba34: ldr      r1, [pc, #0x26c] ; =0056e010 'm_ELFS.CreateEIS() failed with result %d'
0041ba36: ldr      r0, [pc, #0x268] ; =005e1f48 .rdata:005e1f48
0041ba38: b        #0x41ba5a
0041ba3a: ldr      r1, [pc, #0x260] ; =00572340 'FD ELFS component is not supported'
0041ba3c: ldr      r0, [pc, #0x258] ; =005e5014 .rdata:005e5014
0041ba3e: bl       #0x426700
0041ba42: movs     r3, #0
0041ba44: strb.w   r3, [r6, #0x4c]
0041ba48: ldr.w    r1, [r5, r8]
0041ba4c: mov      r0, r6
0041ba4e: bl       #0x4226fc
0041ba52: mov      r2, r0
0041ba54: cbz      r2, #0x41ba60
0041ba56: ldr      r1, [pc, #0x23c] ; =0056e03c 'm_ELFS.CreateTintCorrection() failed with result %d'
0041ba58: ldr      r0, [pc, #0x234] ; =005e4404 .rdata:005e4404
0041ba5a: bl       #0x426700
0041ba5e: b        #0x41bb8a
0041ba60: ldr.w    r7, [r5, r8]
0041ba64: movs     r1, #8
0041ba66: movs     r0, #0x41
0041ba68: movs     r4, #1
0041ba6a: bl       #0x426a24
0041ba6e: mov      r2, r0
0041ba70: cbz      r2, #0x41ba7c
0041ba72: ldr      r3, [pc, #0x218] ; =005f0c68 .rdata:005f0c68
0041ba74: strd     r3, r7, [r2]
0041ba78: movs     r4, #0
0041ba7a: b        #0x41ba7e
0041ba7c: movs     r2, #0
0041ba7e: str      r2, [r6, #0x40]
0041ba80: cbnz     r2, #0x41ba86
0041ba82: movs     r4, #2
0041ba84: b        #0x41ba9a
0041ba86: cbz      r4, #0x41ba96
0041ba88: ldr      r3, [r2]
0041ba8a: mov      r0, r2
0041ba8c: ldr      r3, [r3, #0x58]
0041ba8e: blx      r3
0041ba90: movs     r3, #0
0041ba92: str      r3, [r6, #0x40]
0041ba94: cbnz     r4, #0x41ba9a
0041ba96: ldr      r3, [r6, #0x40]
0041ba98: cbnz     r3, #0x41baa4
0041ba9a: ldr      r1, [pc, #0x1ec] ; =00572408 'OemMetadataFiller ELFS component create failed with error %d'
0041ba9c: ldr      r0, [pc, #0x1e4] ; =005e4ca0 .rdata:005e4ca0
0041ba9e: mov      r2, r4
0041baa0: bl       #0x426700
0041baa4: cbz      r4, #0x41baae
0041baa6: ldr      r1, [pc, #0x1d8] ; =0056e070 'm_ELFS.CreateOemMetadataFiller() failed with result %d'
0041baa8: ldr      r0, [pc, #0x1d0] ; =005e2230 .rdata:005e2230
0041baaa: mov      r2, r4
0041baac: b        #0x41bb84
0041baae: ldr.w    r6, [r5, r8]
0041bab2: movs     r1, #0xc
0041bab4: movs     r0, #0x7f
0041bab6: add.w    r7, r5, sb
0041baba: movs     r4, #1
0041babc: bl       #0x426a24
0041bac0: mov      r2, r0
0041bac2: cbz      r2, #0x41bad4
0041bac4: ldr      r3, [pc, #0x1b0] ; =005f0b78 .rdata:005f0b78
0041bac6: str      r6, [r2, #8]
0041bac8: movs     r4, #0
0041baca: str      r3, [r2]
0041bacc: mov.w    r3, #0x200
0041bad0: str      r3, [r2, #4]
0041bad2: b        #0x41bad6
0041bad4: movs     r2, #0
0041bad6: str      r2, [r7, #0x24]
0041bad8: cbnz     r2, #0x41baf2
0041bada: movs     r4, #2
0041badc: mov      r6, r4
0041bade: ldr      r1, [pc, #0x194] ; =00572130 'HDR ELFS component create failed with error %d'
0041bae0: ldr      r0, [pc, #0x18c] ; =005e4b50 .rdata:005e4b50
0041bae2: mov      r2, r4
0041bae4: bl       #0x426700
0041bae8: cbz      r6, #0x41bb1c
0041baea: ldr      r1, [pc, #0x180] ; =0056e0a8 'm_ELFS.CreateHDR() failed with result %d'
0041baec: ldr      r0, [pc, #0x178] ; =005e1ddc .rdata:005e1ddc
0041baee: mov      r2, r6
0041baf0: b        #0x41bb84
0041baf2: cbz      r4, #0x41bb00
0041baf4: ldr      r3, [r2]
0041baf6: mov      r0, r2
0041baf8: ldr      r3, [r3, #0x58]
0041bafa: blx      r3
0041bafc: movs     r3, #0
0041bafe: str      r3, [r7, #0x24]
0041bb00: mov      r6, r4
0041bb02: cmp      r4, #0
0041bb04: bne      #0x41bade
0041bb06: ldr      r3, [r7, #0x24]
0041bb08: mov      r0, r3
0041bb0a: ldr      r3, [r3]
0041bb0c: ldr      r3, [r3, #4]
0041bb0e: blx      r3
0041bb10: mov      r6, r0
0041bb12: cbz      r6, #0x41bb1c
0041bb14: ldr      r1, [pc, #0x14c] ; =00572100 'HDR ELFS component Init Failed with error %d'
0041bb16: ldr      r0, [pc, #0x148] ; =005e4e30 .rdata:005e4e30
0041bb18: mov      r2, r6
0041bb1a: b        #0x41bae4
0041bb1c: ldr.w    r6, [r5, r8]
0041bb20: movs     r1, #0x18
0041bb22: movs     r0, #0x42
0041bb24: movs     r4, #1
0041bb26: bl       #0x426a24
0041bb2a: mov      r2, r0
0041bb2c: cbz      r2, #0x41bb42
0041bb2e: ldr      r3, [pc, #0x12c] ; =005f0d58 .rdata:005f0d58
0041bb30: strd     r3, r6, [r2]
0041bb34: movs     r6, #0
0041bb36: strd     r6, r6, [r2, #8]
0041bb3a: str      r6, [r2, #0x10]
0041bb3c: strb     r6, [r2, #0x14]
0041bb3e: movs     r4, #0
0041bb40: b        #0x41bb46
0041bb42: movs     r2, #0
0041bb44: movs     r6, #0
0041bb46: str      r2, [r7, #0x44]
0041bb48: cbnz     r2, #0x41bb4e
0041bb4a: movs     r4, #2
0041bb4c: b        #0x41bb60
0041bb4e: cbz      r4, #0x41bb5c
0041bb50: ldr      r3, [r2]
0041bb52: mov      r0, r2
