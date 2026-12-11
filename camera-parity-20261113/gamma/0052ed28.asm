0052ed28: push.w       {r4, r5, r6, r7, r8, fp, lr}
0052ed2c: add.w        fp, sp, #0x14
0052ed30: sub          sp, #0x24
0052ed32: mov          r6, r1
0052ed34: movs         r5, #0
0052ed36: mov          r7, r0
0052ed38: cbnz         r6, #0x52ed3e
0052ed3a: movs         r5, #0x14
0052ed3c: b            #0x52ee92
0052ed3e: ldr.w        r8, [pc, #0x1a0] ; 0x610770
0052ed42: ldrb.w       r3, [r8]
0052ed46: cbz          r3, #0x52ed96
0052ed48: ldr          r4, [r6]
0052ed4a: add.w        r3, r8, #0x5700
0052ed4e: ldr          r3, [r3]
0052ed50: ldr          r4, [r4, #4]
0052ed52: ldr          r1, [pc, #0x150] ; 0x8150000e
0052ed54: uxtb         r3, r3
0052ed56: movs         r2, #1
0052ed58: mov          r0, r6
0052ed5a: blx          r4
0052ed5c: movw         r3, #0x5704
0052ed60: add.w        r2, r8, r3
0052ed64: ldr          r3, [r6]
0052ed66: ldr          r1, [pc, #0x138] ; 0x83000019
0052ed68: mov          r0, r6
0052ed6a: ldr          r3, [r3, #0x54]
0052ed6c: blx          r3
0052ed6e: movw         r3, #0x577c
0052ed72: add.w        r2, r8, r3
0052ed76: ldr          r3, [r6]
0052ed78: ldr          r1, [pc, #0x120] ; 0x8300001a
0052ed7a: mov          r0, r6
0052ed7c: ldr          r3, [r3, #0x54]
0052ed7e: blx          r3
0052ed80: ldr          r3, [r6]
0052ed82: ldr          r1, [pc, #0x120] ; 0x8150000e
0052ed84: movs         r2, #1
0052ed86: ldr          r3, [r3, #0xc]
0052ed88: mov          r0, r6
0052ed8a: blx          r3
0052ed8c: movw         r3, #0x57f4
0052ed90: add.w        r1, r8, r3
0052ed94: b            #0x52ee88
0052ed96: ldr          r4, [r7]
0052ed98: movs         r3, #0
0052ed9a: strd         r3, r3, [sp, #0x18]
0052ed9e: str          r3, [sp, #0x20]
0052eda0: ldr          r4, [r4]
0052eda2: mov          r3, r2
0052eda4: ldr          r2, [pc, #0x134] ; 0x10300017
0052eda6: add          r1, sp, #0x18
0052eda8: mov          r0, r7
0052edaa: blx          r4
0052edac: cmp          r0, #0
0052edae: bne          #0x52ee92
0052edb0: ldr          r3, [r7]
0052edb2: add          r1, sp, #0x18
0052edb4: mov          r0, r7
0052edb6: ldr          r3, [r3, #4]
0052edb8: blx          r3
0052edba: ldr          r4, [r6]
0052edbc: ldr          r1, [pc, #0xe4] ; 0x8150000e
0052edbe: mov          r8, r0
0052edc0: ldr          r4, [r4, #4]
0052edc2: mov          r3, r0
0052edc4: movs         r2, #1
0052edc6: mov          r0, r6
0052edc8: blx          r4
0052edca: mov          r5, r0
0052edcc: cmp          r5, #0
0052edce: bne          #0x52ee92
0052edd0: cmp.w        r8, #0
0052edd4: beq          #0x52ee92
0052edd6: ldr          r3, [r7]
0052edd8: add          r1, sp, #0x18
0052edda: mov          r0, r7
0052eddc: ldr          r3, [r3, #8]
0052edde: blx          r3
0052ede0: ldr          r1, [pc, #0xf4] ; 0x590304 SCE updateNeeded = %d
0052ede2: mov          r4, r0
0052ede4: ldr          r0, [pc, #0xec] ; 0x5ef7e4
0052ede6: mov          r2, r4
0052ede8: bl           #0x426700
0052edec: cmp          r4, #0
0052edee: beq          #0x52ee92
0052edf0: movs         r3, #0
0052edf2: ldr          r4, [r7]
0052edf4: str          r3, [sp, #8]
0052edf6: add          r3, sp, #8
0052edf8: ldr          r2, [pc, #0xd4] ; 0x10400023
0052edfa: ldr          r4, [r4, #0xc]
0052edfc: str          r3, [sp, #4]
0052edfe: ldr          r3, [pc, #0xc4] ; 0x1050002b
0052ee00: movs         r5, #0x78
0052ee02: add          r1, sp, #0x18
0052ee04: mov          r0, r7
0052ee06: str          r5, [sp]
0052ee08: blx          r4
0052ee0a: cbz          r0, #0x52ee18
0052ee0c: ldr          r1, [pc, #0xbc] ; 0x590418 Autotuner: ESkinColorEnhancement GetBlockConfig(EConfig_SkinColorEnhancement_OriginTriangles) FAILED!!!
0052ee0e: ldr          r0, [pc, #0xb8] ; 0x5ef8e4
0052ee10: bl           #0x426700
0052ee14: movs         r5, #1
0052ee16: b            #0x52ee92
0052ee18: ldr          r4, [r7]
0052ee1a: movs         r3, #0
0052ee1c: add          r2, sp, #0xc
0052ee1e: ldr          r4, [r4, #0xc]
0052ee20: str          r3, [sp, #0xc]
0052ee22: ldr          r3, [pc, #0xa0] ; 0x1050002b
0052ee24: str          r2, [sp, #4]
0052ee26: ldr          r2, [pc, #0x98] ; 0x10400024
0052ee28: add          r1, sp, #0x18
0052ee2a: mov          r0, r7
0052ee2c: str          r5, [sp]
0052ee2e: blx          r4
0052ee30: cbz          r0, #0x52ee38
0052ee32: ldr          r1, [pc, #0x88] ; 0x590480 Autotuner: ESkinColorEnhancement GetBlockConfig(EConfig_SkinColorEnhancement_DestinationTriangles) FAILED!!!
0052ee34: ldr          r0, [pc, #0x80] ; 0x5ef574
0052ee36: b            #0x52ee10
0052ee38: movs         r3, #0
0052ee3a: str          r3, [sp, #0x10]
0052ee3c: add          r3, sp, #0x10
0052ee3e: ldr          r4, [r7]
0052ee40: str          r3, [sp, #4]
0052ee42: movs         r3, #0x18
0052ee44: ldr          r2, [pc, #0x6c] ; 0x10400025
0052ee46: ldr          r4, [r4, #0xc]
0052ee48: str          r3, [sp]
0052ee4a: ldr          r3, [pc, #0x64] ; 0x1050002a
0052ee4c: add          r1, sp, #0x18
0052ee4e: mov          r0, r7
0052ee50: blx          r4
0052ee52: cbz          r0, #0x52ee5a
0052ee54: ldr          r1, [pc, #0x54] ; 0x590388 Autotuner: ESkinColorEnhancement GetBlockConfig(EConfig_SkinColorEnhancement_AffineTransform2d) FAILED!!!
0052ee56: ldr          r0, [pc, #0x50] ; 0x5ef378
0052ee58: b            #0x52ee10
0052ee5a: ldr          r3, [r6]
0052ee5c: ldr          r1, [pc, #0x44] ; 0x8150000e
0052ee5e: movs         r2, #1
0052ee60: ldr          r3, [r3, #0xc]
0052ee62: mov          r0, r6
0052ee64: blx          r3
0052ee66: ldr          r3, [r6]
0052ee68: ldr          r2, [sp, #8]
0052ee6a: ldr          r1, [pc, #0x34] ; 0x83000019
0052ee6c: ldr          r3, [r3, #0x54]
0052ee6e: mov          r0, r6
0052ee70: blx          r3
0052ee72: mov          r5, r0
0052ee74: cbnz         r5, #0x52ee92
0052ee76: ldr          r3, [r6]
0052ee78: ldr          r2, [sp, #0xc]
0052ee7a: ldr          r1, [pc, #0x20] ; 0x8300001a
0052ee7c: ldr          r3, [r3, #0x54]
0052ee7e: mov          r0, r6
0052ee80: blx          r3
0052ee82: mov          r5, r0
0052ee84: cbnz         r5, #0x52ee92
0052ee86: ldr          r1, [sp, #0x10]
0052ee88: ldr          r3, [r6]
0052ee8a: mov          r0, r6
0052ee8c: ldr          r3, [r3, #0x58]
0052ee8e: blx          r3
0052ee90: mov          r5, r0
0052ee92: mov          r0, r5
0052ee94: add          sp, #0x24
0052ee96: pop.w        {r4, r5, r6, r7, r8, fp, pc}
