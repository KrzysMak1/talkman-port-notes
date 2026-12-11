00538c50: push.w       {r4, r5, r6, r7, r8, sb, sl, fp, lr}
00538c54: add.w        fp, sp, #0x1c
00538c58: sub          sp, #0x17c
00538c5a: mov          r8, r1
00538c5c: ldr          r1, [pc, #0x3c4] ; literal 0x593968 NokiaElfsPlugIn: ConvertBayerStatsToNokiaStats
00538c5e: mov          r5, r0
00538c60: ldr          r0, [pc, #0x3bc] ; literal 0x5f1ad8
00538c62: mov          r6, r3
00538c64: str          r6, [sp, #0x10]
00538c66: mov          sl, r2
00538c68: str          r2, [sp, #0x28]
00538c6a: bl           #0x426700
00538c6e: ldr          r4, [r5, #0x1c]
00538c70: mov          r0, r4
00538c72: ldr          r4, [r4]
00538c74: ldr          r4, [r4, #0x38]
00538c76: blx          r4
00538c78: ldrb.w       r4, [r5, #0x490]
00538c7c: cbnz         r4, #0x538c88
00538c7e: cmp          r0, #1
00538c80: beq          #0x538c88
00538c82: mov.w        sb, #1
00538c86: b            #0x538c8c
00538c88: mov.w        sb, #0
00538c8c: ldr          r7, [sp, #0x1a0]
00538c8e: cmp.w        r8, #0
00538c92: beq.w        #0x538fb0
00538c96: cmp          r7, #0
00538c98: beq.w        #0x538fb0
00538c9c: cmp.w        sb, #0
00538ca0: beq          #0x538cbc
00538ca2: cmp.w        sl, #0
00538ca6: bne          #0x538cb4
00538ca8: ldr          r1, [pc, #0x370] ; literal 0x5938d0 NokiaElfsPlugIn: ConvertBayerStatsToNokiaStats piBayerFocusStats = 0x%x
00538caa: ldr          r0, [pc, #0x36c] ; literal 0x5f20b8
00538cac: movs         r2, #0
00538cae: bl           #0x426700
00538cb2: b            #0x538fbc
00538cb4: cbnz         r6, #0x538cbc
00538cb6: ldr          r1, [pc, #0x35c] ; literal 0x593a40 NokiaElfsPlugIn: ConvertBayerStatsToNokiaStats piBayerFocusScaleStats = 0x%x
00538cb8: ldr          r0, [pc, #0x354] ; literal 0x5f1868
00538cba: b            #0x538cac
00538cbc: ldr          r3, [r7]
00538cbe: add          r2, sp, #0x48
00538cc0: movs         r1, #2
00538cc2: ldr          r3, [r3, #0x20]
00538cc4: mov          r0, r7
00538cc6: blx          r3
00538cc8: ldr          r3, [r7]
00538cca: mov          r6, r0
00538ccc: add          r2, sp, #0x38
00538cce: ldr          r3, [r3, #0x20]
00538cd0: movs         r1, #0
00538cd2: mov          r0, r7
00538cd4: blx          r3
00538cd6: ldr          r3, [r7]
00538cd8: mov          r5, r0
00538cda: add          r2, sp, #0x50
00538cdc: ldr          r3, [r3, #0x20]
00538cde: movs         r1, #1
00538ce0: mov          r0, r7
00538ce2: blx          r3
00538ce4: ldr          r3, [r7]
00538ce6: mov          r4, r0
00538ce8: add          r2, sp, #0x40
00538cea: ldr          r3, [r3, #0x20]
00538cec: movs         r1, #3
00538cee: mov          r0, r7
00538cf0: blx          r3
00538cf2: orr.w        r3, r0, r6
00538cf6: orrs         r3, r4
00538cf8: ldr          r1, [pc, #0x310] ; literal 0x593a90 NokiaElfsPlugIn: ConvertBayerStatsToNokiaStats result after getting histogram stats %d
00538cfa: ldr          r0, [pc, #0x30c] ; literal 0x5f24d0
00538cfc: orr.w        r4, r3, r5
00538d00: mov          r2, r4
00538d02: bl           #0x426700
00538d06: cbz          r4, #0x538d10
00538d08: ldr          r0, [pc, #0x2f8] ; literal 0x5f1628
00538d0a: ldr          r1, [pc, #0x2cc] ; literal 0x593998 NokiaElfsPlugIn: ConvertBayerStatsToNokiaStats Failed with error code %d
00538d0c: mov          r2, r4
00538d0e: b            #0x538cae
00538d10: ldr          r7, [sp, #0x1a4]
00538d12: movs         r3, #1
00538d14: add          r2, sp, #0x58
00538d16: strb.w       r3, [r7, #0xb4]
00538d1a: str.w        r3, [r7, #0x94]
00538d1e: str.w        r3, [r7, #0xb0]
00538d22: ldr          r3, [sp, #0x3c]
00538d24: movs         r1, #2
00538d26: mov          r0, r8
00538d28: str.w        r3, [r7, #0x98]
00538d2c: ldr          r3, [sp, #0x38]
00538d2e: str.w        r3, [r7, #0x9c]
00538d32: ldr          r3, [sp, #0x48]
00538d34: str.w        r3, [r7, #0xa4]
00538d38: ldr          r3, [sp, #0x40]
00538d3a: str.w        r3, [r7, #0xa8]
00538d3e: ldr          r3, [sp, #0x50]
00538d40: str.w        r3, [r7, #0xac]
00538d44: movs         r3, #0
00538d46: str.w        r3, [r7, #0xa0]
00538d4a: ldr.w        r3, [r8]
00538d4e: ldr          r3, [r3, #0x20]
00538d50: blx          r3
00538d52: ldr.w        r3, [r8]
00538d56: mov          r6, r0
00538d58: add          r2, sp, #0x88
00538d5a: ldr          r3, [r3, #0x20]
00538d5c: movs         r1, #0
00538d5e: mov          r0, r8
00538d60: blx          r3
00538d62: ldr.w        r3, [r8]
00538d66: mov          r5, r0
00538d68: add          r2, sp, #0x70
00538d6a: ldr          r3, [r3, #0x20]
00538d6c: movs         r1, #1
00538d6e: mov          r0, r8
00538d70: blx          r3
00538d72: ldr.w        r3, [r8]
00538d76: mov          r4, r0
00538d78: add          r2, sp, #0xa0
00538d7a: ldr          r3, [r3, #0x20]
00538d7c: movs         r1, #3
00538d7e: mov          r0, r8
00538d80: blx          r3
00538d82: orr.w        r3, r0, r4
00538d86: orrs         r3, r5
00538d88: ldr          r1, [pc, #0x274] ; literal 0x5939e8 NokiaElfsPlugIn: ConvertBayerStatsToNokiaStats result after getting grid stats %d
00538d8a: ldr          r0, [pc, #0x270] ; literal 0x5f10e8
00538d8c: orr.w        r4, r3, r6
00538d90: mov          r2, r4
00538d92: bl           #0x426700
00538d96: cbz          r4, #0x538d9c
00538d98: ldr          r0, [pc, #0x25c] ; literal 0x5f1678
00538d9a: b            #0x538d0a
00538d9c: movs         r4, #1
00538d9e: strb.w       r4, [r7, #0x8c]
00538da2: str          r4, [r7, #8]
00538da4: str          r4, [r7, #0x38]
00538da6: bl           #0x4fb984
00538daa: cmp          r0, #0x15
00538dac: it           eq
00538dae: moveq        r3, #0xe
00538db0: it           ne
00538db2: movne        r3, #8
00538db4: strb.w       r3, [r7, #0x3c]
00538db8: ldr          r3, [sp, #0x5c]
00538dba: movs         r2, #0
00538dbc: strd         r2, r3, [r7, #0x44]
00538dc0: ldr          r3, [sp, #0x8c]
00538dc2: str          r2, [r7, #0x58]
00538dc4: str          r4, [r7, #0x68]
00538dc6: str          r3, [r7, #0x40]
00538dc8: ldr          r3, [sp, #0x74]
00538dca: add          r2, sp, #8
00538dcc: mov          r1, sp
00538dce: str          r3, [r7, #0x50]
00538dd0: ldr          r3, [sp, #0xa4]
00538dd2: mov          r0, r8
00538dd4: str          r3, [r7, #0x4c]
00538dd6: ldr          r3, [sp, #0x58]
00538dd8: str          r3, [r7, #0x5c]
00538dda: ldr          r3, [sp, #0x88]
00538ddc: str          r3, [r7, #0x54]
00538dde: ldr          r3, [sp, #0x70]
00538de0: str          r3, [r7, #0x64]
00538de2: ldr          r3, [sp, #0xa0]
00538de4: str          r3, [r7, #0x60]
00538de6: movs         r3, #2
00538de8: str          r3, [r7, #0x6c]
00538dea: movs         r3, #0
00538dec: strd         r3, r3, [sp]
00538df0: strd         r3, r3, [sp, #8]
00538df4: ldr.w        r3, [r8]
00538df8: ldr          r3, [r3, #0x14]
00538dfa: blx          r3
00538dfc: ldr.w        r3, [r8]
00538e00: mov          r4, r0
00538e02: add          r2, sp, #0xc
00538e04: ldr          r3, [r3, #0x18]
00538e06: add          r1, sp, #4
00538e08: mov          r0, r8
00538e0a: blx          r3
00538e0c: orrs.w       r2, r0, r4
00538e10: beq          #0x538e18
00538e12: ldr          r1, [pc, #0x1c4] ; literal 0x593998 NokiaElfsPlugIn: ConvertBayerStatsToNokiaStats Failed with error code %d
00538e14: ldr          r0, [pc, #0x1dc] ; literal 0x5f19b8
00538e16: b            #0x538cae
00538e18: ldr          r1, [pc, #0x1d4] ; literal 0x593b78 NokiaElfsPlugIn: ConvertBayerStatsToNokiaStats after getting grid sizes %d
00538e1a: ldr          r0, [pc, #0x1d0] ; literal 0x5f1188
00538e1c: movs         r2, #0
00538e1e: bl           #0x426700
00538e22: ldr          r1, [pc, #0x1c4] ; literal 0x593bc8 NokiaElfsPlugIn: ConvertBayerStatsToNokiaStats numOfHRegions = %d, numOfVRegions = %d
00538e24: ldr          r0, [pc, #0x1bc] ; literal 0x5f1958
00538e26: ldr          r3, [sp, #8]
00538e28: ldr          r2, [sp]
00538e2a: bl           #0x426700
00538e2e: ldr          r1, [pc, #0x1b0] ; literal 0x593ae8 NokiaElfsPlugIn: ConvertBayerStatsToNokiaStats regionWidth = %d, regionHeight = %d
00538e30: ldr          r0, [pc, #0x1a8] ; literal 0x5f2550
00538e32: ldr          r3, [sp, #0xc]
00538e34: ldr          r2, [sp, #4]
00538e36: bl           #0x426700
00538e3a: ldr          r3, [sp]
00538e3c: cmp.w        sb, #0
00538e40: strh.w       r3, [r7, #0x70]
00538e44: ldr          r3, [sp, #8]
00538e46: strh.w       r3, [r7, #0x72]
00538e4a: ldr          r3, [sp, #4]
00538e4c: strh.w       r3, [r7, #0x74]
00538e50: ldr          r3, [sp, #0xc]
00538e52: strh.w       r3, [r7, #0x76]
00538e56: beq.w        #0x538fa2
00538e5a: movs         r3, #0
00538e5c: str          r3, [sp, #0x20]
00538e5e: strd         r3, r3, [sp, #0x14]
00538e62: str          r3, [sp, #0x30]
00538e64: ldr.w        r3, [sl]
00538e68: add          r2, sp, #0x100
00538e6a: movs         r1, #2
00538e6c: ldr          r3, [r3, #0x20]
00538e6e: mov          r0, sl
00538e70: blx          r3
00538e72: ldr.w        r3, [sl]
00538e76: str          r0, [sp, #0x34]
00538e78: add          r2, sp, #0xe8
00538e7a: ldr          r3, [r3, #0x20]
00538e7c: movs         r1, #0
00538e7e: mov          r0, sl
00538e80: blx          r3
00538e82: ldr.w        r3, [sl]
00538e86: str          r0, [sp, #0x2c]
00538e88: add          r2, sp, #0xb8
00538e8a: ldr          r3, [r3, #0x20]
00538e8c: movs         r1, #1
00538e8e: mov          r0, sl
00538e90: blx          r3
00538e92: ldr.w        r3, [sl]
00538e96: str          r0, [sp, #0x24]
00538e98: add          r2, sp, #0xd0
00538e9a: ldr          r3, [r3, #0x20]
00538e9c: movs         r1, #3
00538e9e: mov          r0, sl
00538ea0: blx          r3
00538ea2: ldr.w        r3, [sl]
00538ea6: str          r0, [sp, #0x1c]
00538ea8: add          r2, sp, #8
00538eaa: ldr          r3, [r3, #0x14]
00538eac: mov          r1, sp
00538eae: mov          r0, sl
00538eb0: blx          r3
00538eb2: ldr          r3, [sp, #0x28]
00538eb4: mov          sl, r0
00538eb6: add          r2, sp, #0xc
00538eb8: mov          r0, r3
00538eba: ldr          r3, [r3]
00538ebc: add          r1, sp, #4
00538ebe: ldr          r3, [r3, #0x18]
00538ec0: blx          r3
00538ec2: ldr          r4, [sp, #0x10]
00538ec4: mov          sb, r0
00538ec6: add          r2, sp, #0x118
00538ec8: ldr          r3, [r4]
00538eca: movs         r1, #2
00538ecc: mov          r0, r4
00538ece: ldr          r3, [r3, #0x20]
00538ed0: blx          r3
00538ed2: ldr          r3, [r4]
00538ed4: mov          r8, r0
00538ed6: add          r2, sp, #0x148
00538ed8: ldr          r3, [r3, #0x20]
00538eda: movs         r1, #0
00538edc: mov          r0, r4
00538ede: blx          r3
00538ee0: ldr          r3, [r4]
00538ee2: mov          r7, r0
00538ee4: add          r2, sp, #0x130
00538ee6: ldr          r3, [r3, #0x20]
00538ee8: movs         r1, #1
00538eea: mov          r0, r4
00538eec: blx          r3
00538eee: ldr          r3, [r4]
00538ef0: mov          r6, r0
00538ef2: add          r2, sp, #0x160
00538ef4: ldr          r3, [r3, #0x20]
00538ef6: movs         r1, #3
00538ef8: mov          r0, r4
00538efa: blx          r3
00538efc: ldr          r3, [r4]
00538efe: mov          r5, r0
00538f00: add          r2, sp, #0x14
00538f02: mov          r0, r4
00538f04: add          r1, sp, #0x20
00538f06: ldr          r3, [r3, #0x14]
00538f08: blx          r3
00538f0a: ldr          r3, [sp, #0x10]
00538f0c: mov          r4, r0
00538f0e: add          r2, sp, #0x30
00538f10: mov          r0, r3
00538f12: ldr          r3, [r3]
00538f14: add          r1, sp, #0x18
00538f16: ldr          r3, [r3, #0x18]
00538f18: blx          r3
00538f1a: orr.w        r3, r0, r4
00538f1e: orrs         r3, r5
00538f20: orrs         r3, r6
00538f22: orrs         r3, r7
00538f24: orr.w        r3, r3, r8
00538f28: ldr          r2, [sp, #0x1c]
00538f2a: orr.w        r3, r3, sb
00538f2e: orr.w        r3, r3, sl
00538f32: orrs         r3, r2
00538f34: ldr          r2, [sp, #0x24]
00538f36: orrs         r3, r2
00538f38: ldr          r2, [sp, #0x2c]
00538f3a: orrs         r3, r2
00538f3c: ldr          r2, [sp, #0x34]
00538f3e: orrs         r2, r3
00538f40: beq          #0x538f48
00538f42: ldr          r1, [pc, #0x94] ; literal 0x593998 NokiaElfsPlugIn: ConvertBayerStatsToNokiaStats Failed with error code %d
00538f44: ldr          r0, [pc, #0x8c] ; literal 0x5f22ac
00538f46: b            #0x538cae
00538f48: ldr          r1, [sp, #0x1a4]
00538f4a: movs         r3, #1
00538f4c: ldr          r2, [sp, #4]
00538f4e: strb.w       r3, [r1, #0xf0]
00538f52: str.w        r3, [r1, #0xc4]
00538f56: ldr          r3, [sp, #0xc]
00538f58: mul          r3, r3, r2
00538f5c: ldr          r2, [sp]
00538f5e: str.w        r3, [r1, #0xbc]
00538f62: ldr          r3, [sp, #8]
00538f64: mul          r3, r3, r2
00538f68: strb.w       r3, [r1, #0xc0]
00538f6c: ldr          r3, [sp, #0xbc]
00538f6e: str.w        r3, [r1, #0xec]
00538f72: ldr          r3, [sp, #0xec]
00538f74: str.w        r3, [r1, #0xcc]
00538f78: ldr          r3, [sp, #0xd4]
00538f7a: str.w        r3, [r1, #0xe4]
00538f7e: ldr          r3, [sp, #0x104]
00538f80: str.w        r3, [r1, #0xdc]
00538f84: ldr          r3, [sp, #0xc0]
00538f86: str.w        r3, [r1, #0xe8]
00538f8a: ldr          r3, [sp, #0xf0]
00538f8c: str.w        r3, [r1, #0xc8]
00538f90: ldr          r3, [sp, #0xd8]
00538f92: str.w        r3, [r1, #0xe0]
00538f96: ldr          r3, [sp, #0x108]
00538f98: str.w        r3, [r1, #0xd8]
00538f9c: movs         r3, #0
00538f9e: strd         r3, r3, [r1, #0xd0]
00538fa2: ldr          r1, [pc, #0x2c] ; literal 0x593b3c NokiaElfsPlugIn: ConvertBayerStatsToNokiaStats return %d
00538fa4: ldr          r0, [pc, #0x24] ; literal 0x5f2420
00538fa6: movs         r2, #0
00538fa8: bl           #0x426700
00538fac: movs         r0, #0
00538fae: b            #0x538fbe
00538fb0: ldr          r1, [pc, #0x14] ; literal 0x593868 NokiaElfsPlugIn: ConvertBayerStatsToNokiaStats piBayerGridStats = 0x%x , piBayerHistogramStats = 0x%x
00538fb2: ldr          r0, [pc, #0x10] ; literal 0x5f19c8
00538fb4: mov          r3, r7
00538fb6: mov          r2, r8
00538fb8: bl           #0x426700
00538fbc: movs         r0, #1
00538fbe: add          sp, #0x17c
00538fc0: pop.w        {r4, r5, r6, r7, r8, sb, sl, fp, pc}
