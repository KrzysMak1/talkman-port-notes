00020e90: movw         sl, #0x911c
00020e94: ldr.w        r3, [r4, sl]
00020e98: cmp          r3, #0
00020e9a: beq.w        #0x22098
00020e9e: ldr          r2, [r5]
00020ea0: ldr          r1, [r6]
00020ea2: ubfx         r0, r1, #4, #2
00020ea6: cmp          r2, r0
00020ea8: itet         ls
00020eaa: ldrls        r0, [r6]
00020eac: ldrhi        r0, [r5]
00020eae: ubfxls       r0, r0, #4, #2
00020eb2: cmp          r0, #1
00020eb4: ite          ls
00020eb6: movls        r0, #0
00020eb8: movhi        r0, #1
00020eba: cbz          r0, #0x20edc
00020ebc: ldr.w        r3, [pc, #0x468]
00020ec0: movw         r2, #0xc3a
00020ec4: ldr.w        r1, [pc, #0x464]
00020ec8: movs         r0, #6
00020eca: add          r3, pc
00020ecc: stm.w        sp, {r2, r3}
00020ed0: ldr.w        r2, [pc, #0x45c]
00020ed4: add          r1, pc
00020ed6: add          r2, pc
00020ed8: blx          #0x4f08
00020edc: ldr.w        sb, [r8, #8]
00020ee0: movw         r0, #0x1d30
00020ee4: blx          #0x4f68
00020ee8: mov          r8, r0
00020eea: cmp          r0, #0
00020eec: beq.w        #0x22098
00020ef0: movs         r1, #0
00020ef2: movw         r2, #0x1d30
00020ef6: blx          #0x5040
00020efa: movs         r3, #2
00020efc: movs         r2, #0x11
00020efe: str.w        r3, [r8]
00020f02: str.w        r2, [r8, #0x10]
00020f06: ldr.w        r1, [sb, #0x44]
00020f0a: str.w        r1, [r8, #0x18]
00020f0e: vldr         s3, [sb, #0x30]
00020f12: vcvt.f32.u32 s5, s3
00020f16: vstr         s5, [r8, #0x28]
00020f1a: vldr         s6, [sb, #0x2c]
00020f1e: vcvt.f32.u32 s7, s6
00020f22: vstr         s7, [r8, #0x44]
00020f26: ldr.w        r0, [sb, #0x70]
00020f2a: str.w        r0, [r8, #0x50]
00020f2e: ldr.w        ip, [sb, #4]
00020f32: str.w        ip, [r8, #0x2c]
00020f36: ldr.w        r3, [sb, #0x34]
00020f3a: str.w        r3, [r8, #0x1c]
00020f3e: ldr.w        r2, [sb, #0x40]
00020f42: str.w        r2, [r8, #0x30]
00020f46: ldr.w        r1, [sb, #0x1c]
00020f4a: str.w        r1, [r8, #0x4c]
00020f4e: vldr         s8, [sb, #0x18]
00020f52: vcvt.f32.s32 s9, s8
00020f56: vstr         s9, [r8, #0x24]
00020f5a: ldr.w        r0, [sb, #0x14]
00020f5e: str.w        r0, [r8, #0x20]
00020f62: ldr.w        r3, [sb, #0x10]
00020f66: str.w        r3, [r8, #0x48]
00020f6a: vldr         s16, [sb, #0x7c]
00020f6e: vstr         s16, [r8, #0x34]
00020f72: ldr.w        fp, [sb, #0x98]
00020f76: str.w        fp, [r8, #0x38]
00020f7a: ldrb.w       r2, [sb, #0xec]
00020f7e: strb.w       r2, [r8, #0x468]
00020f82: ldr.w        r1, [sb, #0xf0]
00020f86: str.w        r1, [r8, #0x46c]
00020f8a: ldr.w        r0, [sb, #0xf4]
00020f8e: str.w        r0, [r8, #0x470]
00020f92: addw         r0, r8, #0x477
00020f96: ldrb.w       sl, [sb, #0xf8]
00020f9a: strb.w       sl, [r8, #0x474]
00020f9e: ldrb.w       ip, [sb, #0xf9]
00020fa2: strb.w       ip, [r8, #0x475]
00020fa6: ldr.w        r3, [sb, #0x68]
00020faa: strb.w       r3, [r8, #0x476]
00020fae: ldr.w        r2, [sb, #0x508]
00020fb2: str.w        r2, [r8, #0x57c]
00020fb6: mov.w        r2, #0x100
00020fba: ldr.w        r1, [sb, #0xfc]
00020fbe: blx          #0x52f8
00020fc2: ldr.w        r1, [sb, #0x9c]
00020fc6: str.w        r1, [r8, #0x3c]
00020fca: ldr.w        r0, [sb, #8]
00020fce: str.w        r0, [r8, #0x40]
00020fd2: vldr         s10, [sb, #0x2c]
00020fd6: vcvt.f32.u32 s11, s10
00020fda: vstr         s11, [r8, #0x44]
00020fde: ldr.w        r1, [sb, #0x74]
00020fe2: cmp          r1, #0
00020fe4: beq          #0x210e4
00020fe6: mov.w        r2, #0x400
00020fea: add.w        r0, r8, #0x54
00020fee: blx          #0x52f8
00020ff2: ldr.w        sl, [sb, #0xcc]
00020ff6: addw         ip, r8, #0x454
00020ffa: add.w        r3, r8, #0x458
00020ffe: str.w        sl, [ip]
00021002: add.w        sl, r8, #0x460
00021006: ldr.w        r2, [sb, #0xc4]
0002100a: addw         ip, r8, #0x45c
0002100e: str          r2, [r3]
00021010: addw         r3, r8, #0x464
00021014: ldr.w        r1, [sb, #0xd0]
00021018: str.w        r1, [sl]
0002101c: ldr.w        r0, [sb, #0xc8]
00021020: ldr          r1, [r5]
00021022: str.w        r0, [ip]
00021026: ldr          r0, [r6]
00021028: ldr.w        r2, [sb, #0xd4]
0002102c: str          r2, [r3]
0002102e: ubfx         r2, r0, #4, #2
00021032: cmp          r1, r2
00021034: itet         ls
00021036: ldrls        r2, [r6]
00021038: ldrhi        r2, [r5]
0002103a: ubfxls       r2, r2, #4, #2
0002103e: cmp          r2, #1
00021040: ite          ls
00021042: movls        r2, #0
00021044: movhi        r2, #1
00021046: cbz          r2, #0x21082
00021048: vmov         s12, fp
0002104c: vldr         d17, [pc, #0x2d0]
00021050: ldr          r3, [pc, #0x2e0]
00021052: movw         r2, #0x7f5
00021056: vcvt.f64.f32 d19, s16
0002105a: movs         r0, #6
0002105c: vcvt.f32.s32 s13, s12
00021060: add          r3, pc
00021062: stm.w        sp, {r2, r3}
00021066: ldr          r1, [pc, #0x2d0]
00021068: vcvt.f64.f32 d7, s13
0002106c: ldr          r2, [pc, #0x2cc]
0002106e: vstr         d19, [sp, #0x10]
00021072: add          r1, pc
00021074: vmul.f64     d18, d7, d17
00021078: add          r2, pc
0002107a: vstr         d18, [sp, #8]
0002107e: blx          #0x4f08
00021082: ldr          r1, [r5]
00021084: ldr          r3, [r6]
00021086: ubfx         r0, r3, #4, #2
0002108a: cmp          r1, r0
0002108c: itet         ls
0002108e: ldrls        r0, [r6]
00021090: ldrhi        r0, [r5]
00021092: ubfxls       r0, r0, #4, #2
00021096: cmp          r0, #1
00021098: ite          ls
0002109a: movls        r0, #0
0002109c: movhi        r0, #1
0002109e: cbz          r0, #0x210c6
000210a0: ldr          r3, [pc, #0x29c]
000210a2: movw         r2, #0x7f6
000210a6: ldr          r1, [pc, #0x29c]
000210a8: movs         r0, #6
000210aa: add          r3, pc
000210ac: stm.w        sp, {r2, r3}
000210b0: vldr         s17, [sl]
000210b4: ldr          r2, [pc, #0x290]
000210b6: vcvt.f64.f32 d20, s17
000210ba: add          r1, pc
000210bc: add          r2, pc
000210be: vstr         d20, [sp, #8]
000210c2: blx          #0x4f08
000210c6: add.w        r0, r4, #0x9100
000210ca: movw         r5, #0x9118
000210ce: add.w        r1, r8, #0x18
000210d2: adds         r0, #0xec
000210d4: mov.w        r2, #0x568
000210d8: blx          #0x52f8
000210dc: ldr          r0, [r4, r5]
000210de: mov          r1, r8
000210e0: blx          #0x56ac
000210e4: ldr.w        r6, [sb, #0x40]
000210e8: add.w        r4, r4, #0x11e00
000210ec: str.w        r6, [r4, #0xfc]
000210f0: ldr.w        r2, [sb, #4]
000210f4: str.w        r2, [r4, #0x100]
000210f8: ldr.w        r1, [sb, #8]
000210fc: str.w        r1, [r4, #0x104]
00021100: b.w          #0x22098
