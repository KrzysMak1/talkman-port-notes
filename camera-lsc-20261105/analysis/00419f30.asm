00419f30: push.w       {r1, r2, r3, r4, r5, r6, fp, lr}
00419f34: add.w        fp, sp, #0x18
00419f38: ldr          r3, [pc, #0xfc] ; literal 0x167d2
00419f3a: mov          r5, r0
00419f3c: movs         r4, #0
00419f3e: ldrb         r3, [r5, r3]
00419f40: cmp          r3, #0
00419f42: beq          #0x41a002
00419f44: ldr          r3, [r5, #0x50]
00419f46: adds         r0, #0x50
00419f48: ldr          r3, [r3, #0x7c]
00419f4a: blx          r3
00419f4c: mov          r4, r0
00419f4e: cbz          r4, #0x419f56
00419f50: ldr          r1, [pc, #0xe0] ; literal 0x56cec4 m_properties.SetFocusMode() failed with result %d
00419f52: ldr          r0, [pc, #0xdc] ; literal 0x5e42f0
00419f54: b            #0x419ffc
00419f56: movs         r3, #0
00419f58: movw         r6, #0x2148
00419f5c: strb.w       r3, [sp, #1]
00419f60: strb.w       r3, [sp]
00419f64: ldr          r3, [r5, r6]
00419f66: add.w        r1, sp, #1
00419f6a: mov          r0, r3
00419f6c: ldr          r3, [r3]
00419f6e: ldr.w        r3, [r3, #0x35c]
00419f72: blx          r3
00419f74: mov          r4, r0
00419f76: cbz          r4, #0x419f7e
00419f78: ldr          r1, [pc, #0xb0] ; literal 0x567ba0 m_pCameraSettings->GetSensorHasInternalAF() failed with result %d
00419f7a: ldr          r0, [pc, #0xac] ; literal 0x5e334c
00419f7c: b            #0x419ffc
00419f7e: ldr          r3, [r5, r6]
00419f80: mov          r1, sp
00419f82: mov          r0, r3
00419f84: ldr          r3, [r3]
00419f86: ldr.w        r3, [r3, #0x348]
00419f8a: blx          r3
00419f8c: mov          r4, r0
00419f8e: cbz          r4, #0x419f96
00419f90: ldr          r1, [pc, #0x90] ; literal 0x567be4 m_pCameraSettings->GetSensorFixedFocus() failed with result %d
00419f92: ldr          r0, [pc, #0x8c] ; literal 0x5e1e68
00419f94: b            #0x419ffc
00419f96: ldrb.w       r3, [sp, #1]
00419f9a: cmp          r3, #0
00419f9c: ldrb.w       r3, [sp]
00419fa0: bne          #0x419fca
00419fa2: cbnz         r3, #0x41a002
00419fa4: movw         r3, #0x20e8
00419fa8: adds         r2, r5, r3
00419faa: ldr          r3, [r2, #0x14]
00419fac: cbz          r3, #0x419fba
00419fae: mov          r0, r3
00419fb0: ldr          r3, [r3]
00419fb2: ldr          r3, [r3, #8]
00419fb4: blx          r3
00419fb6: mov          r4, r0
00419fb8: b            #0x419fc2
00419fba: ldr          r3, [r2, #0x50]
00419fbc: cmp          r3, #0
00419fbe: bne          #0x419fae
00419fc0: movs         r4, #0x14
00419fc2: cbz          r4, #0x41a002
00419fc4: ldr          r1, [pc, #0x54] ; literal 0x56c6e4 m_ELFS.ConfigAF() failed with result %d
00419fc6: ldr          r0, [pc, #0x50] ; literal 0x5e0d68
00419fc8: b            #0x419ffc
00419fca: cbnz         r3, #0x41a002
00419fcc: movs         r3, #0
00419fce: str          r3, [sp, #4]
00419fd0: ldr          r3, [r5, #0x50]
00419fd2: add          r1, sp, #4
00419fd4: add.w        r0, r5, #0x50
00419fd8: ldr          r3, [r3, #0x78]
00419fda: blx          r3
00419fdc: mov          r4, r0
00419fde: cbz          r4, #0x419fe6
00419fe0: ldr          r1, [pc, #0x30] ; literal 0x56ce90 m_properties.GetFocusMode() failed with result %d
00419fe2: ldr          r0, [pc, #0x2c] ; literal 0x5dff04
00419fe4: b            #0x419ffc
00419fe6: ldr          r3, [r5, r6]
00419fe8: add          r1, sp, #4
00419fea: mov          r0, r3
00419fec: ldr          r3, [r3]
00419fee: ldr.w        r3, [r3, #0x324]
00419ff2: blx          r3
00419ff4: mov          r4, r0
00419ff6: cbz          r4, #0x41a002
00419ff8: ldr          r1, [pc, #0x10] ; literal 0x56cef8 m_pCameraSettings->SetFocusMode() failed with result %d
00419ffa: ldr          r0, [pc, #0xc] ; literal 0x5e2b94
00419ffc: mov          r2, r4
00419ffe: bl           #0x426700
0041a002: mov          r0, r4
0041a004: pop.w        {r1, r2, r3, r4, r5, r6, fp, pc}
