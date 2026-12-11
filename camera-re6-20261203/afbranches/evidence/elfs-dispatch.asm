00422f3c: push.w   {r4, r5, r6, r7, fp, lr}
00422f40: add.w    fp, sp, #0x10
00422f44: mov      r5, r0
00422f46: ldr      r3, [r5, #0x24]
00422f48: mov      r7, r2
00422f4a: mov      r6, r1
00422f4c: cbz      r3, #0x422f6a
00422f4e: mov      r0, r3
00422f50: ldr      r3, [r3]
00422f52: ldr      r3, [r3, #0x18]
00422f54: blx      r3
00422f56: mov      r4, r0
00422f58: cbz      r4, #0x422f6a
00422f5a: cmp      r4, #0x14
00422f5c: beq      #0x422f6a
00422f5e: ldr      r1, [pc, #0x210] ; =00572c58 'm_pHDRELFS->RunViewFinderStats() failed with result %d'
00422f60: ldr      r0, [pc, #0x208] ; =005e4b10 .rdata:005e4b10
00422f62: mov      r2, r4
00422f64: bl       #0x426700
00422f68: b        #0x4230fc
00422f6a: ldr      r2, [r5, #4]
00422f6c: cbz      r2, #0x422f8a
00422f6e: ldrb     r3, [r5, #8]
00422f70: cbz      r3, #0x422f8a
00422f72: ldr      r3, [r2]
00422f74: mov      r1, r6
00422f76: mov      r0, r2
00422f78: ldr      r3, [r3, #0x18]
00422f7a: blx      r3
00422f7c: mov      r4, r0
00422f7e: cbz      r4, #0x422f8a
00422f80: cmp      r4, #0x14
00422f82: beq      #0x422f8a
00422f84: ldr      r1, [pc, #0x1e0] ; =00572c90 'm_pAECELFS->RunViewFinderStats() failed with result %d'
00422f86: ldr      r0, [pc, #0x1dc] ; =005e5174 .rdata:005e5174
00422f88: b        #0x422f62
00422f8a: ldr      r2, [r5, #0xc]
00422f8c: cbz      r2, #0x422faa
00422f8e: ldrb     r3, [r5, #0x10]
00422f90: cbz      r3, #0x422faa
00422f92: ldr      r3, [r2]
00422f94: mov      r1, r6
00422f96: mov      r0, r2
00422f98: ldr      r3, [r3, #0x18]
00422f9a: blx      r3
00422f9c: mov      r4, r0
00422f9e: cbz      r4, #0x422faa
00422fa0: cmp      r4, #0x14
00422fa2: beq      #0x422faa
00422fa4: ldr      r1, [pc, #0x1b8] ; =00572cc8 'm_pAWBELFS->RunViewFinderStats() failed with result %d'
00422fa6: ldr      r0, [pc, #0x1b4] ; =005e50b4 .rdata:005e50b4
00422fa8: b        #0x422f62
00422faa: ldr      r2, [r5, #0x14]
00422fac: cbz      r2, #0x422fca
00422fae: ldrb     r3, [r5, #0x18]
00422fb0: cbz      r3, #0x422fca
00422fb2: ldr      r3, [r2]
00422fb4: mov      r1, r6
00422fb6: mov      r0, r2
00422fb8: ldr      r3, [r3, #0x18]
00422fba: blx      r3
00422fbc: mov      r4, r0
00422fbe: cbz      r4, #0x422fca
00422fc0: cmp      r4, #0x14
00422fc2: beq      #0x422fca
00422fc4: ldr      r1, [pc, #0x190] ; =00572d00 'm_pAFELFS->RunViewFinderStats() failed with result %d'
00422fc6: ldr      r0, [pc, #0x18c] ; =005e4a50 .rdata:005e4a50
00422fc8: b        #0x422f62
00422fca: ldr      r3, [r5, #0x28]
00422fcc: cbz      r3, #0x422fe6
00422fce: mov      r0, r3
00422fd0: ldr      r3, [r3]
00422fd2: mov      r1, r6
00422fd4: ldr      r3, [r3, #0x18]
00422fd6: blx      r3
00422fd8: mov      r4, r0
00422fda: cbz      r4, #0x422fe6
00422fdc: cmp      r4, #0x14
00422fde: beq      #0x422fe6
00422fe0: ldr      r1, [pc, #0x16c] ; =00572d38 'm_pHJRELFS->RunViewFinderStats() failed with result %d'
00422fe2: ldr      r0, [pc, #0x168] ; =005e4e40 .rdata:005e4e40
00422fe4: b        #0x422f62
00422fe6: ldr      r3, [r5, #0x2c]
00422fe8: cbz      r3, #0x423002
00422fea: mov      r0, r3
00422fec: ldr      r3, [r3]
00422fee: mov      r1, r6
00422ff0: ldr      r3, [r3, #0x18]
00422ff2: blx      r3
00422ff4: mov      r4, r0
00422ff6: cbz      r4, #0x423002
00422ff8: cmp      r4, #0x14
00422ffa: beq      #0x423002
00422ffc: ldr      r1, [pc, #0x148] ; =00572d70 'm_pLAELFS->RunViewFinderStats() failed with result %d'
00422ffe: ldr      r0, [pc, #0x144] ; =005e4bf0 .rdata:005e4bf0
00423000: b        #0x422f62
00423002: ldr      r3, [r5, #0x1c]
00423004: cbz      r3, #0x42301e
00423006: mov      r0, r3
00423008: ldr      r3, [r3]
0042300a: mov      r1, r6
0042300c: ldr      r3, [r3, #0x18]
0042300e: blx      r3
00423010: mov      r4, r0
00423012: cbz      r4, #0x42301e
00423014: cmp      r4, #0x14
00423016: beq      #0x42301e
00423018: ldr      r1, [pc, #0x124] ; =00572da8 'm_pAFDELFS->RunViewFinderStats() failed with result %d'
0042301a: ldr      r0, [pc, #0x120] ; =005e4b40 .rdata:005e4b40
0042301c: b        #0x422f62
0042301e: ldr      r3, [r5, #0x20]
00423020: cbz      r3, #0x42303a
00423022: mov      r0, r3
00423024: ldr      r3, [r3]
00423026: mov      r1, r6
00423028: ldr      r3, [r3, #0x18]
0042302a: blx      r3
0042302c: mov      r4, r0
0042302e: cbz      r4, #0x42303a
00423030: cmp      r4, #0x14
00423032: beq      #0x42303a
00423034: ldr      r1, [pc, #0x100] ; =00572de0 'm_pASDELFS->RunViewFinderStats() failed with result %d'
00423036: ldr      r0, [pc, #0xfc] ; =005e5024 .rdata:005e5024
00423038: b        #0x422f62
0042303a: ldr      r3, [r5, #0x30]
0042303c: cbz      r3, #0x423056
0042303e: mov      r0, r3
00423040: ldr      r3, [r3]
00423042: mov      r1, r6
00423044: ldr      r3, [r3, #0x18]
00423046: blx      r3
00423048: mov      r4, r0
0042304a: cbz      r4, #0x423056
0042304c: cmp      r4, #0x14
0042304e: beq      #0x423056
00423050: ldr      r1, [pc, #0xdc] ; =00572e18 'm_pDISELFS->RunViewFinderStats() failed with result %d'
00423052: ldr      r0, [pc, #0xd8] ; =005e4a90 .rdata:005e4a90
00423054: b        #0x422f62
00423056: ldr      r3, [r5, #0x34]
00423058: cbz      r3, #0x423072
0042305a: mov      r0, r3
0042305c: ldr      r3, [r3]
0042305e: mov      r1, r6
00423060: ldr      r3, [r3, #0x18]
00423062: blx      r3
00423064: mov      r4, r0
00423066: cbz      r4, #0x423072
00423068: cmp      r4, #0x14
0042306a: beq      #0x423072
0042306c: ldr      r1, [pc, #0xb8] ; =00572e50 'm_pEISELFS->RunViewFinderStats() failed with result %d'
0042306e: ldr      r0, [pc, #0xb4] ; =005e4fa4 .rdata:005e4fa4
00423070: b        #0x422f62
00423072: ldr      r3, [r5, #0x38]
00423074: cbz      r3, #0x42308e
00423076: mov      r0, r3
00423078: ldr      r3, [r3]
0042307a: mov      r1, r6
0042307c: ldr      r3, [r3, #0x18]
0042307e: blx      r3
00423080: mov      r4, r0
00423082: cbz      r4, #0x42308e
00423084: cmp      r4, #0x14
00423086: beq      #0x42308e
00423088: ldr      r1, [pc, #0x94] ; =00572e88 'm_pFaceDetectionELFS->RunViewFinderStats() failed with result %d'
0042308a: ldr      r0, [pc, #0x90] ; =005e4d30 .rdata:005e4d30
0042308c: b        #0x422f62
0042308e: ldr      r3, [r5, #0x3c]
00423090: cbz      r3, #0x4230aa
00423092: mov      r0, r3
00423094: ldr      r3, [r3]
00423096: mov      r1, r6
00423098: ldr      r3, [r3, #0x18]
0042309a: blx      r3
0042309c: mov      r4, r0
0042309e: cbz      r4, #0x4230aa
004230a0: cmp      r4, #0x14
004230a2: beq      #0x4230aa
004230a4: ldr      r1, [pc, #0x70] ; =00572ed0 'm_pTintCorrectionELFS->RunViewFinderStats() failed with result %d'
004230a6: ldr      r0, [pc, #0x6c] ; =005e4b70 .rdata:005e4b70
004230a8: b        #0x422f62
004230aa: ldr      r3, [r5, #0x40]
004230ac: cbz      r3, #0x4230c6
004230ae: mov      r0, r3
004230b0: ldr      r3, [r3]
004230b2: mov      r1, r6
004230b4: ldr      r3, [r3, #0x18]
004230b6: blx      r3
004230b8: mov      r4, r0
004230ba: cbz      r4, #0x4230c6
004230bc: cmp      r4, #0x14
004230be: beq      #0x4230c6
004230c0: ldr      r1, [pc, #0x4c] ; =00572f18 'm_pOemMetadataFillerELFS->RunViewFinderStats() failed with result %d'
004230c2: ldr      r0, [pc, #0x48] ; =005e4fb4 .rdata:005e4fb4
004230c4: b        #0x422f62
004230c6: ldr      r3, [r5, #0x48]
004230c8: cbz      r3, #0x4230e2
004230ca: mov      r0, r3
004230cc: ldr      r3, [r3]
004230ce: mov      r1, r6
004230d0: ldr      r3, [r3, #0x18]
004230d2: blx      r3
004230d4: mov      r4, r0
004230d6: cbz      r4, #0x4230e2
004230d8: cmp      r4, #0x14
004230da: beq      #0x4230e2
004230dc: ldr      r1, [pc, #0x28] ; =00572f60 'm_pAFSWStatsELFS->RunViewFinderStats() failed with result %d'
004230de: ldr      r0, [pc, #0x24] ; =005e4c10 .rdata:005e4c10
004230e0: b        #0x422f62
004230e2: ldr      r3, [r5, #0x50]
004230e4: cbz      r3, #0x4230fa
004230e6: mov      r0, r3
004230e8: ldr      r3, [r3]
004230ea: mov      r2, r7
004230ec: mov      r1, r6
004230ee: ldr      r3, [r3, #0x14]
004230f0: blx      r3
004230f2: mov      r4, r0
004230f4: cbz      r4, #0x4230fa
004230f6: cmp      r4, #0x14
004230f8: bne      #0x4230fc
004230fa: movs     r4, #0
004230fc: mov      r0, r4
004230fe: pop.w    {r4, r5, r6, r7, fp, pc}
