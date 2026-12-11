0001dd84: vldr         s16, [pc, #0x260]
0001dd88: movw         r7, #0x91a0
0001dd8c: movw         sl, #0x9178
0001dd90: add.w        r8, r4, #0x13200
0001dd94: ldr          r1, [r4, r7]
0001dd96: ldr.w        r0, [r4, sl]
0001dd9a: bl           #0x1bc58
0001dd9e: vstr         s0, [r8, #0x1c]
0001dda2: ldr.w        sb, [r4, r7]
0001dda6: ldr.w        r7, [r4, sl]
0001ddaa: vmov.f64     d2, #5.000000e-01
0001ddae: ldrh.w       r2, [r7, #0x154]
0001ddb2: ldrh.w       r3, [r7, #0x16a]
0001ddb6: rsb          ip, r2, sb
0001ddba: subs         r1, r3, r2
0001ddbc: add          r2, sp, #0x170
0001ddbe: vmov         s14, ip
0001ddc2: vmov         s15, r1
0001ddc6: str          r2, [sp, #0x20]
0001ddc8: vcvt.f32.s32 s0, s14
0001ddcc: vcvt.f32.s32 s1, s15
0001ddd0: vdiv.f32     s2, s0, s1
0001ddd4: vmul.f32     s3, s2, s16
0001ddd8: vcvt.f64.f32 d16, s3
0001dddc: vadd.f64     d7, d16, d2
0001dde0: vcvt.u32.f64 s5, d7
0001dde4: vstr         s5, [r8, #0x20]
0001dde8: ldr          r0, [r5, #8]
0001ddea: tst.w        r0, #0x10
0001ddee: beq          #0x1ddf4
0001ddf0: ldr          r3, [r5, #0x4c]
0001ddf2: cbz          r3, #0x1ddfa
0001ddf4: lsls         r3, r0, #0x1c
0001ddf6: bpl.w        #0x1e208
0001ddfa: ldr          r1, [pc, #0x258] ; 0xffffffd8
0001ddfc: add.w        r8, sp, #0x40
0001de00: ldr          r0, [sp, #0x20]
0001de02: add.w        sl, r7, #0x16c
0001de06: ldr          r2, [r6, r1]
0001de08: str          r2, [sp, #0x28]
0001de0a: mov          r1, r2
0001de0c: movs         r2, #0x60
0001de0e: blx          #0x52f8
0001de12: add.w        r3, r7, #0x154
0001de16: ldr          r0, [r3]
0001de18: adds         r3, #8
0001de1a: ldr          r1, [r3, #-0x4]
0001de1e: mov          lr, r8
0001de20: cmp          r3, sl
0001de22: stm.w        lr!, {r0, r1}
0001de26: mov          r8, lr
0001de28: bne          #0x1de16
0001de2a: add.w        r1, r4, #0x11c00
0001de2e: mov          r0, r4
0001de30: str          r1, [sp, #0x28]
0001de32: add.w        sl, sp, #0x40
0001de36: ldr          r1, [r1, #0x14]
0001de38: blx          #0x573c
0001de3c: ldr          r2, [sp, #0x28]
0001de3e: ldr          r3, [r2, #0xc]
0001de40: cmp          r3, #1
0001de42: beq          #0x1de68
0001de44: mov          r0, r4
0001de46: movs         r7, #0xa
0001de48: bl           #0x1b54c
0001de4c: vcvt.s32.f32 s6, s0
0001de50: ldrh.w       r2, [sl, #0x14]
0001de54: ldr          r3, [sp, #0x20]
0001de56: cmp          sb, r2
0001de58: vmov         r0, s6
0001de5c: sdiv         r1, r0, r7
0001de60: str          r1, [r3, #0x50]
0001de62: bgt          #0x1df00
0001de64: movs         r2, #9
0001de66: b            #0x1de9c
0001de68: ldr.w        r1, [r7, #0x474]
0001de6c: cmp          r1, #0
0001de6e: beq          #0x1de44
0001de70: ldrh.w       lr, [r7, #0x154]
0001de74: movs         r3, #0
0001de76: mov          ip, sl
0001de78: ldrh.w       r8, [sl, r3, lsl #1]
0001de7c: add          r8, r0
0001de7e: cmp          r8, lr
0001de80: ble          #0x1de8e
0001de82: ldrh.w       r2, [r7, #0x16a]
0001de86: cmp          r2, r8
0001de88: it           ge
0001de8a: movge        r2, r8
0001de8c: b            #0x1de90
0001de8e: mov          r2, lr
0001de90: strh.w       r2, [ip, r3, lsl #1]
0001de94: adds         r3, #1
0001de96: cmp          r3, #0xc
0001de98: bne          #0x1de78
0001de9a: b            #0x1de44
0001de9c: ldrh.w       r1, [sl, r2, lsl #1]
0001dea0: cmp          sb, r1
0001dea2: blt          #0x1def6
0001dea4: add.w        ip, sp, #0x170
0001dea8: adds         r3, r2, #1
0001deaa: rsb          r8, r1, sb
0001deae: ldr.w        lr, [ip, r2, lsl #3]
0001deb2: ldr.w        r7, [ip, r3, lsl #3]
0001deb6: vmov         s8, r8
0001deba: ldrh.w       r3, [sl, r3, lsl #1]
0001debe: rsb          r0, lr, r7
0001dec2: vmov         s7, lr
0001dec6: vmov         s9, r0
0001deca: vcvt.f64.s32 d5, s8
0001dece: subs         r1, r3, r1
0001ded0: vcvt.f64.u32 d17, s7
0001ded4: vcvt.f64.u32 d18, s9
0001ded8: vmul.f64     d6, d5, d18
0001dedc: vmov         s11, r1
0001dee0: vcvt.f64.s32 d9, s11
0001dee4: vdiv.f64     d10, d6, d9
0001dee8: vadd.f64     d19, d17, d10
0001deec: vcvt.f32.f64 s13, d19
0001def0: vdiv.f32     s17, s13, s16
0001def4: b            #0x1df06
0001def6: subs         r2, #1
0001def8: bne          #0x1de9c
0001defa: vldr         s17, [pc, #0xf0]
0001defe: b            #0x1df06
0001df00: vmov.f32     s17, #1.000000e+01
0001df04: movs         r2, #0
0001df06: ldr          r7, [pc, #0x108] ; 0xffffff84
0001df08: ldr.w        sl, [pc, #0x108] ; 0xffffff88
0001df0c: ldr          r1, [r6, r7]
0001df0e: ldr.w        r7, [r6, sl]
0001df12: ldr          r0, [r1]
0001df14: mov          r8, r1
0001df16: ldr          r3, [r7]
0001df18: ubfx         r3, r3, #4, #2
0001df1c: cmp          r0, r3
0001df1e: itet         ls
0001df20: ldrls        r3, [r7]
0001df22: ldrhi        r3, [r1]
0001df24: ubfxls       r3, r3, #4, #2
0001df28: cmp          r3, #1
0001df2a: ite          ls
0001df2c: movls        r3, #0
0001df2e: movhi        r3, #1
0001df30: cbz          r3, #0x1df64
0001df32: ldr          r3, [pc, #0x124] ; 0x1be3e
0001df34: add.w        ip, sp, #0x40
0001df38: str          r2, [sp, #8]
0001df3a: movw         r1, #0xf6e
0001df3e: add          r3, pc
0001df40: movs         r0, #6
0001df42: stm.w        sp, {r1, r3}
0001df46: vcvt.f64.f32 d20, s17
0001df4a: ldrh.w       r2, [ip, r2, lsl #1]
0001df4e: ldr          r1, [pc, #0x10c] ; 0x10d65
0001df50: str          r2, [sp, #0xc]
0001df52: ldr          r2, [pc, #0x10c] ; 0x17484
0001df54: str.w        sb, [sp, #0x10]
0001df58: vstr         d20, [sp, #0x18]
0001df5c: add          r1, pc
0001df5e: add          r2, pc
0001df60: blx          #0x4f08
0001df64: vcvt.s32.f32 s19, s17
0001df68: add.w        sl, r4, #0x11c00
0001df6c: vstr         s17, [sl, #0x4c]
0001df70: vmov         r1, s19
0001df74: cmp          r1, #0xa
0001df76: bne          #0x1df88
0001df78: movs         r0, #0
0001df7a: str.w        r0, [sl, #0x4c]
0001df7e: str.w        r0, [sl, #0x48]
0001df82: str.w        r0, [sl, #0x50]
0001df86: b            #0x1e208
0001df88: vldr         s21, [sl, #0x1c]
0001df8c: add.w        sb, r4, #0x11c00
0001df90: add.w        sb, sb, #0x48
0001df94: vcmp.f32     s21, #0
0001df98: vmrs         apsr_nzcv, fpscr
0001df9c: beq          #0x1dfba
0001df9e: vldr         s14, [sl, #0x20]
0001dfa2: vcmp.f32     s14, #0
0001dfa6: vmrs         apsr_nzcv, fpscr
0001dfaa: beq          #0x1dfba
0001dfac: vldr         s0, [sl, #0x24]
0001dfb0: vcmp.f32     s0, #0
0001dfb4: vmrs         apsr_nzcv, fpscr
0001dfb8: bne          #0x1e070
0001dfba: ldr          r3, [sp, #0x28]
0001dfbc: movs         r0, #6
0001dfbe: ldr          r7, [pc, #0x30] ; 0x3dcccccd
0001dfc0: ldr          r2, [pc, #0x30] ; 0x3e19999a
0001dfc2: str          r7, [r3, #0x48]
0001dfc4: ldr          r3, [pc, #0x9c] ; 0x1befc
0001dfc6: ldr          r1, [pc, #0x30] ; 0x3e2e147b
0001dfc8: str.w        r2, [sb, #4]
0001dfcc: movw         r2, #0xf85
0001dfd0: add          r3, pc
0001dfd2: str.w        r1, [sb, #8]
0001dfd6: stm.w        sp, {r2, r3}
0001dfda: ldr          r1, [pc, #0x8c] ; 0x10ce3
0001dfdc: ldr          r2, [pc, #0x8c] ; 0x17436
0001dfde: add          r1, pc
0001dfe0: add          r2, pc
0001dfe2: blx          #0x4f08
0001dfe6: b            #0x1e208
0001dfe8: movs         r0, r0
0001dfea: cmn          r0, r1
0001dfec: movs         r0, r0
0001dfee: movs         r0, r0
0001dff0: ldm          r4!, {r0, r2, r3, r6, r7}
0001dff2: subs         r5, #0xcc
0001dff4: ldr          r1, [sp, #0x268]
0001dff6: subs         r6, #0x19
0001dff8: asrs         r3, r7, #0x11
0001dffa: subs         r6, #0x2e
0001dffc: eors         r0, lr, #1
