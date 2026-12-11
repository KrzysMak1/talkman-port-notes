0001db08: push.w       {r4, r5, r6, r7, r8, sb, sl, fp, lr}
0001db0c: mov          r5, r0
0001db0e: ldr.w        r6, [pc, #0x4ec] ; 0x1f09e
0001db12: vpush        {d8, d9, d10}
0001db16: add          r6, pc
0001db18: subw         sp, sp, #0xe14
0001db1c: ldr.w        r3, [pc, #0x4e0] ; 0xffffff80
0001db20: str          r1, [sp, #0x24]
0001db22: ldr          r0, [r6, r3]
0001db24: ldr          r4, [r1, #0x3c]
0001db26: ldr          r2, [r0]
0001db28: str          r0, [sp, #0x30]
0001db2a: str.w        r2, [sp, #0xe0c]
0001db2e: cbnz         r4, #0x1db54
0001db30: ldr.w        r3, [pc, #0x4d0] ; 0x1c40e
0001db34: movw         r2, #0x62a
0001db38: ldr.w        r1, [pc, #0x4cc] ; 0x11179
0001db3c: movs         r0, #6
0001db3e: add          r3, pc
0001db40: stm.w        sp, {r2, r3}
0001db44: ldr.w        r2, [pc, #0x4c4] ; 0x17769
0001db48: add          r1, pc
0001db4a: add          r2, pc
0001db4c: blx          #0x4f08
0001db50: mov          r0, r4
0001db52: b            #0x1e2e4
0001db54: add.w        fp, sp, #0x7c
0001db58: movs         r1, #0
0001db5a: mov          r0, fp
0001db5c: movs         r2, #0xf4
0001db5e: blx          #0x5040
0001db62: ldr          r3, [r5, #8]
0001db64: ldr          r7, [r5]
0001db66: lsls         r1, r3, #0x1c
0001db68: str.w        r7, [fp]
0001db6c: bpl          #0x1dbcc
0001db6e: ldr.w        r7, [pc, #0x4a0] ; 0xffffff84
0001db72: ldr.w        r2, [pc, #0x4a0] ; 0xffffff88
0001db76: ldr          r1, [r6, r7]
0001db78: ldr          r7, [r6, r2]
0001db7a: ldr          r0, [r1]
0001db7c: ldr          r3, [r7]
0001db7e: ubfx         r2, r3, #4, #2
0001db82: cmp          r0, r2
0001db84: itet         ls
0001db86: ldrls        r2, [r7]
0001db88: ldrhi        r2, [r1]
0001db8a: ubfxls       r2, r2, #4, #2
0001db8e: cmp          r2, #1
0001db90: ite          ls
0001db92: movls        r2, #0
0001db94: movhi        r2, #1
0001db96: cbz          r2, #0x1dbb8
0001db98: ldr.w        r3, [pc, #0x47c] ; 0x1c3a6
0001db9c: movw         r2, #0x633
0001dba0: ldr.w        r1, [pc, #0x478] ; 0x11111
0001dba4: movs         r0, #6
0001dba6: add          r3, pc
0001dba8: stm.w        sp, {r2, r3}
0001dbac: ldr.w        r2, [pc, #0x470] ; 0x17735
0001dbb0: add          r1, pc
0001dbb2: add          r2, pc
0001dbb4: blx          #0x4f08
0001dbb8: ldr          r1, [r5, #0x30]
0001dbba: movw         r7, #0x91a0
0001dbbe: ldr          r0, [r5, #0x34]
0001dbc0: str.w        r1, [fp, #0xd4]
0001dbc4: str.w        r0, [fp, #0xd8]
0001dbc8: str          r0, [r4, r7]
0001dbca: b            #0x1dd84
0001dbcc: lsls         r2, r3, #0x1b
0001dbce: bpl.w        #0x1dd84
0001dbd2: ldr.w        r8, [pc, #0x43c] ; 0xffffff84
0001dbd6: ldr.w        sb, [pc, #0x43c] ; 0xffffff88
0001dbda: ldr          r0, [r5, #0x4c]
0001dbdc: ldr.w        r7, [r6, r8]
0001dbe0: ldr.w        r8, [r6, sb]
0001dbe4: cmp          r0, #0
0001dbe6: bne          #0x1dca2
0001dbe8: ldr          r1, [r7]
0001dbea: ldr.w        r3, [r8]
0001dbee: ldr          r2, [r5, #0x3c]
0001dbf0: ubfx         r0, r3, #4, #2
0001dbf4: cmp          r1, r0
0001dbf6: ldr.w        sl, [r5, #0x40]
0001dbfa: itet         ls
0001dbfc: ldrls.w      r0, [r8]
0001dc00: ldrhi        r0, [r7]
0001dc02: ubfxls       r0, r0, #4, #2
0001dc06: ldr.w        sb, [r5, #0x44]
0001dc0a: cmp          r0, #1
0001dc0c: str.w        r2, [fp, #4]
0001dc10: it           ls
0001dc12: movls        r0, #0
0001dc14: str.w        sl, [fp, #8]
0001dc18: it           hi
0001dc1a: movhi        r0, #1
0001dc1c: str.w        sb, [fp, #0xc]
0001dc20: cbz          r0, #0x1dc4c
0001dc22: ldr.w        r3, [pc, #0x400] ; 0x1c31e
0001dc26: movw         r1, #0x643
0001dc2a: str          r2, [sp, #8]
0001dc2c: movs         r0, #6
0001dc2e: add          r3, pc
0001dc30: stm.w        sp, {r1, r3}
0001dc34: str.w        sb, [sp, #0xc]
0001dc38: str.w        sl, [sp, #0x10]
0001dc3c: ldr          r2, [r5, #0x48]
0001dc3e: ldr          r1, [pc, #0x3e8] ; 0x1107d
0001dc40: str          r2, [sp, #0x14]
0001dc42: ldr          r2, [pc, #0x3e8] ; 0x176d0
0001dc44: add          r1, pc
0001dc46: add          r2, pc
0001dc48: blx          #0x4f08
0001dc4c: ldr          r0, [r5, #0x48]
0001dc4e: cmp.w        sl, #1
0001dc52: ldr          r2, [r7]
0001dc54: movw         r1, #0x91a0
0001dc58: ldr.w        r3, [r8]
0001dc5c: ite          ne
0001dc5e: rsbne        r0, sb, r0
0001dc62: addeq        r0, sb
0001dc64: str          r0, [r4, r1]
0001dc66: ubfx         r1, r3, #4, #2
0001dc6a: cmp          r2, r1
0001dc6c: itet         ls
0001dc6e: ldrls.w      r1, [r8]
0001dc72: ldrhi        r1, [r7]
0001dc74: ubfxls       r1, r1, #4, #2
0001dc78: cmp          r1, #1
0001dc7a: ite          ls
0001dc7c: movls        r1, #0
0001dc7e: movhi        r1, #1
0001dc80: cmp          r1, #0
0001dc82: beq          #0x1dd84
0001dc84: ldr          r3, [pc, #0x3a8] ; 0x1c2c0
0001dc86: movw         r1, #0x64c
0001dc8a: ldr          r2, [pc, #0x3a8] ; 0x176d2
0001dc8c: add          r3, pc
0001dc8e: stm.w        sp, {r1, r3}
0001dc92: ldr          r1, [pc, #0x3a4] ; 0x11029
0001dc94: str          r0, [sp, #8]
0001dc96: movs         r0, #6
0001dc98: add          r1, pc
0001dc9a: add          r2, pc
0001dc9c: blx          #0x4f08
0001dca0: b            #0x1dd84
0001dca2: ldr          r2, [r7]
0001dca4: ldr.w        r1, [r8]
0001dca8: ubfx         r3, r1, #4, #2
0001dcac: cmp          r2, r3
0001dcae: itet         ls
0001dcb0: ldrls.w      r3, [r8]
0001dcb4: ldrhi        r3, [r7]
0001dcb6: ubfxls       r3, r3, #4, #2
0001dcba: cmp          r3, #1
0001dcbc: ite          ls
0001dcbe: movls        r3, #0
0001dcc0: movhi        r3, #1
0001dcc2: cbz          r3, #0x1dce4
0001dcc4: ldr          r3, [pc, #0x374] ; 0x1c280
0001dcc6: mov.w        r2, #0x650
0001dcca: ldr          r1, [pc, #0x374] ; 0x10fe9
0001dccc: add          r3, pc
0001dcce: stm.w        sp, {r2, r3}
0001dcd2: ldr          r2, [pc, #0x370] ; 0x176b6
0001dcd4: ldrh.w       r0, [r5, #0x10c]
0001dcd8: add          r1, pc
0001dcda: str          r0, [sp, #8]
0001dcdc: movs         r0, #6
0001dcde: add          r2, pc
0001dce0: blx          #0x4f08
0001dce4: ldrh.w       r1, [r5, #0x10c]
0001dce8: movs         r2, #1
0001dcea: str.w        r2, [fp, #0x10]
0001dcee: mov          sl, r5
0001dcf0: str          r1, [sp, #0x20]
0001dcf2: add.w        ip, sp, #0xf0
0001dcf6: str.w        r1, [fp, #0x14]
0001dcfa: mov.w        sb, #0
0001dcfe: ldr          r0, [pc, #0x348] ; 0x10fb9
0001dd00: add.w        r3, sp, #0x92
0001dd04: ldr          r2, [pc, #0x344] ; 0x176b0
0001dd06: ldr          r1, [pc, #0x348] ; 0x1c240
0001dd08: add          r0, pc
0001dd0a: add          r2, pc
0001dd0c: add          r1, pc
0001dd0e: str          r3, [sp, #0x28]
0001dd10: str          r0, [sp, #0x34]
0001dd12: str          r2, [sp, #0x38]
0001dd14: str          r1, [sp, #0x2c]
0001dd16: ldr          r3, [sp, #0x20]
0001dd18: cmp          sb, r3
0001dd1a: bhs          #0x1dd84
0001dd1c: ldr          r0, [sp, #0x28]
0001dd1e: ldrh.w       r1, [sl, #0x50]
0001dd22: ldrh.w       r2, [sl, #0xae]
0001dd26: strh         r1, [r0, #2]!
0001dd2a: str          r0, [sp, #0x28]
0001dd2c: ldr          r0, [r7]
0001dd2e: ldr.w        r3, [r8]
0001dd32: strh         r2, [ip, #2]!
0001dd36: ubfx         r3, r3, #4, #2
0001dd3a: cmp          r0, r3
0001dd3c: itet         ls
0001dd3e: ldrls.w      r3, [r8]
0001dd42: ldrhi        r3, [r7]
0001dd44: ubfxls       r3, r3, #4, #2
0001dd48: cmp          r3, #1
0001dd4a: ite          ls
0001dd4c: movls        r3, #0
0001dd4e: movhi        r3, #1
0001dd50: cbz          r3, #0x1dd7a
0001dd52: ldr          r3, [sp, #0x2c]
0001dd54: movw         r0, #0x657
0001dd58: str          r0, [sp]
0001dd5a: movs         r0, #6
0001dd5c: str          r1, [sp, #0xc]
0001dd5e: str          r2, [sp, #0x14]
0001dd60: str          r3, [sp, #4]
0001dd62: str.w        sb, [sp, #8]
0001dd66: str.w        sb, [sp, #0x10]
0001dd6a: ldr          r1, [sp, #0x34]
0001dd6c: ldr          r2, [sp, #0x38]
0001dd6e: str.w        ip, [sp, #0x3c]
0001dd72: blx          #0x4f08
0001dd76: ldr.w        ip, [sp, #0x3c]
0001dd7a: add.w        sb, sb, #1
0001dd7e: add.w        sl, sl, #2
0001dd82: b            #0x1dd16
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
