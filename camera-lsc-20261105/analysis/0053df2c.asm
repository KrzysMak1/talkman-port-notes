0053df2c: push.w       {r3, r4, r5, r6, fp, lr}
0053df30: add.w        fp, sp, #0x10
0053df34: ldr          r1, [pc, #0xe8] ; literal 0x597558 NokiaElfsPlugIn: OnStartHalfShutter 
0053df36: mov          r4, r0
0053df38: ldr          r0, [pc, #0xe0] ; literal 0x5f25f0
0053df3a: bl           #0x426700
0053df3e: ldr          r3, [r4]
0053df40: mov          r0, r4
0053df42: movs         r5, #0
0053df44: ldr          r3, [r3, #8]
0053df46: blx          r3
0053df48: ldr          r0, [r4, #0x20]
0053df4a: bl           #0x44349c
0053df4e: cmp          r0, #1
0053df50: bne          #0x53df6a
0053df52: ldr          r1, [pc, #0xc4] ; literal 0x5976ac NokiaElfsPlugIn: OnStartHalfShutter: TriggerCAF
0053df54: ldr          r0, [pc, #0xbc] ; literal 0x5f1c28
0053df56: bl           #0x426700
0053df5a: ldr          r0, [r4, #0x20]
0053df5c: bl           #0x442fa8
0053df60: mov          r2, r0
0053df62: cbz          r2, #0x53dfde
0053df64: ldr          r1, [pc, #0xa8] ; literal 0x5976e0 NokiaElfsPlugIn: OnStartHalfShutter: TriggerCAF() failed with error code = %d
0053df66: ldr          r0, [pc, #0xa4] ; literal 0x5f14c8
0053df68: b            #0x53dfd8
0053df6a: movs         r3, #0
0053df6c: str          r3, [sp]
0053df6e: ldr          r3, [r4, #0x10]
0053df70: mov          r1, sp
0053df72: mov          r0, r3
0053df74: ldr          r3, [r3]
0053df76: ldr.w        r3, [r3, #0x58c]
0053df7a: blx          r3
0053df7c: ldr          r3, [sp]
0053df7e: cmp          r3, #2
0053df80: beq          #0x53dfb4
0053df82: ldr          r1, [pc, #0x84] ; literal 0x597600 NokiaElfsPlugIn: OnStartHalfShutter: SetNIPS3AMode(CNips3AAPI::ENIPS3AModeHalfPress)
0053df84: ldr          r0, [pc, #0x7c] ; literal 0x5f24f0
0053df86: bl           #0x426700
0053df8a: ldr          r0, [r4, #0x20]
0053df8c: movs         r1, #1
0053df8e: bl           #0x442ee0
0053df92: ldr          r3, [r4, #0x1c]
0053df94: mov          r6, r0
0053df96: movs         r1, #1
0053df98: mov          r0, r3
0053df9a: ldr          r3, [r3]
0053df9c: ldr.w        r3, [r3, #0xa0]
0053dfa0: blx          r3
0053dfa2: cbz          r6, #0x53dfac
0053dfa4: ldr          r1, [pc, #0x58] ; literal 0x597658 NokiaElfsPlugIn: OnStartHalfShutter: SetNIPS3AMode() failed with error code = %d
0053dfa6: ldr          r0, [pc, #0x54] ; literal 0x5f17d8
0053dfa8: mov          r2, r6
0053dfaa: b            #0x53dfd8
0053dfac: movs         r3, #1
0053dfae: strb.w       r3, [r4, #0x491]
0053dfb2: b            #0x53dfde
0053dfb4: ldr          r1, [pc, #0x40] ; literal 0x5977b8 NokiaElfsPlugIn: OnStartHalfShutter: SetNIPS3AMode(CNips3AAPI::ENIPS3AModeVideoCapture)
0053dfb6: ldr          r0, [pc, #0x3c] ; literal 0x5f22fc
0053dfb8: bl           #0x426700
0053dfbc: ldr          r1, [pc, #0x30] ; literal 0x597810 NokiaElfsPlugIn: OnStartHalfShutter: TriggerSAFInVideoCaptureMode
0053dfbe: ldr          r0, [pc, #0x2c] ; literal 0x5f0f78
0053dfc0: movs         r3, #1
0053dfc2: strb.w       r3, [r4, #0x491]
0053dfc6: bl           #0x426700
0053dfca: ldr          r0, [r4, #0x20]
0053dfcc: bl           #0x443044
0053dfd0: mov          r2, r0
0053dfd2: cbz          r2, #0x53dfde
0053dfd4: ldr          r1, [pc, #0x10] ; literal 0x597730 NokiaElfsPlugIn: OnStartHalfShutter: TriggerSAFInVideoCaptureMode() failed with error code = %d
0053dfd6: ldr          r0, [pc, #0xc] ; literal 0x5f1a78
0053dfd8: bl           #0x426700
0053dfdc: movs         r5, #1
0053dfde: mov          r0, r5
0053dfe0: pop.w        {r3, r4, r5, r6, fp, pc}
