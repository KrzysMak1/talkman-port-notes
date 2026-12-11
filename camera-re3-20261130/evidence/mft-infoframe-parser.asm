10030cc0: movw     r2, #0xf410
10030cc4: movt     r2, #0x100d ; =100df410 'CStatsParser_QC::ParseLumiaInfo'
10030cc8: str      r2, [sp, #4]
10030cca: movw     r2, #0x1c9
10030cce: b        #0x10030c6c
10030cd0: ldm      r4!, {r0, r1, r2, r3}
10030cd2: stm      r5!, {r0, r1, r2, r3}
10030cd4: ldm      r4!, {r0, r1, r2, r3}
10030cd6: stm      r5!, {r0, r1, r2, r3}
10030cd8: ldm      r4!, {r0, r1, r2, r3}
10030cda: stm      r5!, {r0, r1, r2, r3}
10030cdc: ldm      r4!, {r0, r1, r2, r3}
10030cde: stm      r5!, {r0, r1, r2, r3}
10030ce0: movs     r0, #0
10030ce2: ldm      r4!, {r1, r2, r3}
10030ce4: stm      r5!, {r1, r2, r3}
10030ce6: add      sp, #0x10
10030ce8: pop.w    {r4, r5, fp, pc}
10030cec: lsls     r7, r2, #1
10030cee: strh     r7, [r0]
10030cf0: push.w   {r0, r1, r2, r3, r4, r5, fp, lr}
10030cf4: add.w    fp, sp, #0x18
10030cf8: ldr      r5, [r1, #0x4c]
10030cfa: mov      r4, r2
10030cfc: adds.w   r3, r1, #0x50
10030d00: bne      #0x10030d58
10030d02: mov.w    r3, #0x1dc
10030d06: movw     r2, #0xf45c
10030d0a: movt     r2, #0x100d ; =100df45c .rdata:100df45c
10030d0e: str      r3, [sp]
10030d10: movw     r3, #0xf288
10030d14: movt     r3, #0x100d ; =100df288 '..\\src\\CStatsParser_QC.cpp'
10030d18: movw     r1, #0xffff
10030d1c: movs     r0, #2
10030d1e: bl       #0x10005d0c
10030d22: movw     r2, #0xf430
10030d26: movt     r2, #0x100d ; =100df430 'CStatsParser_QC::ParseLumiaInfoFrameStats'
10030d2a: ldr      r4, [pc, #0x44] ; =80070057 
10030d2c: movw     r3, #0xf288
10030d30: movt     r3, #0x100d ; =100df288 '..\\src\\CStatsParser_QC.cpp'
10030d34: str      r2, [sp, #4]
10030d36: movw     r2, #0x1dd
10030d3a: str      r2, [sp]
10030d3c: movw     r2, #0x4278
10030d40: movt     r2, #0x100d ; =100d4278 .rdata:100d4278
10030d44: movw     r1, #0xffff
10030d48: movs     r0, #2
10030d4a: str      r4, [sp, #8]
10030d4c: bl       #0x10005d0c
10030d50: mov      r0, r4
10030d52: add      sp, #0x10
10030d54: pop.w    {r4, r5, fp, pc}
10030d58: add.w    r0, r4, #0x50
10030d5c: mov      r2, r5
10030d5e: mov      r1, r3
10030d60: bl       #0x1007e144
10030d64: str      r5, [r4, #0x4c]
10030d66: movs     r0, #0
10030d68: add      sp, #0x10
10030d6a: pop.w    {r4, r5, fp, pc}
10030d6e: trap     
10030d70: lsls     r7, r2, #1
10030d72: strh     r7, [r0]
10030d74: movs     r0, r0
10030d76: movs     r0, r0
10030d78: push.w   {r4, r5, r6, r7, r8, sb, sl, fp, lr}
10030d7c: add.w    fp, sp, #0x1c
10030d80: vpush    {d8}
10030d84: sub      sp, #0x1c
10030d86: mov      r7, sp
10030d88: sub      sp, #0x10
10030d8a: mvn      r3, #1
10030d8e: strd     r3, r3, [r7, #0x10]
10030d92: movw     r3, #0x9400
10030d96: movt     r3, #0x100f ; =100f9400 .data:100f9400
10030d9a: movw     sb, #0xf4e4
10030d9e: movt     sb, #0x100d ; =100df4e4 'CProperty_RoiIspControl::SetProperty'
10030da2: mov      r6, r0
10030da4: ldr      r3, [r3]
10030da6: movw     r0, #0x9598
10030daa: movt     r0, #0x100f ; =100f9598 .data:100f9598
10030dae: mov      r5, r1
10030db0: tst.w    r3, #8
10030db4: str.w    sb, [r7, #8]
10030db8: beq      #0x10030dcc
10030dba: ldrd     r0, r1, [r0]
10030dbe: movw     r2, #0x2df0
10030dc2: movt     r2, #0x100d ; =100d2df0 .rdata:100d2df0
10030dc6: mov      r3, sb
10030dc8: bl       #0x10005c90
10030dcc: ldr      r4, [r5, #8]
10030dce: ldr      r3, [r4, #4]
10030dd0: cmp.w    r3, #-1
10030dd4: bne.w    #0x10031034
10030dd8: ldr      r3, [r4]
10030dda: cmp      r3, #1
10030ddc: bne.w    #0x10031034
10030de0: ldrd     r0, lr, [r4, #0x10]
10030de4: ldrd     r2, r1, [r6, #0x58]
10030de8: orr.w    r3, r2, r0
10030dec: cmp      r3, r2
10030dee: orr.w    r8, r1, lr
10030df2: bne.w    #0x1003100c
10030df6: cmp      r8, r1
10030df8: bne.w    #0x1003100c
10030dfc: mov      r3, r0
10030dfe: str      r3, [r6, #0x50]
10030e00: ldr      r3, [r4, #0x14]
10030e02: mov      r1, r5
10030e04: mov      r0, r6
10030e06: str      r3, [r6, #0x54]
10030e08: ldr      r3, [r6]
10030e0a: mov.w    sl, #0
10030e0e: ldr      r3, [r3, #0x40]
10030e10: blx      r3
10030e12: ldr      r3, [r0, #4]
10030e14: mov      sb, r0
10030e16: str      r0, [r7, #8]
10030e18: cmp      r3, #0
10030e1a: beq.w    #0x10030ff8
10030e1e: movs     r4, #0
10030e20: movs     r3, #0
10030e22: strd     r4, r3, [r7]
10030e26: add.w    r2, r0, #0x10
10030e2a: mov      lr, r4
10030e2c: add.w    r1, r6, #0x70
10030e30: mov.w    r5, #0x380
10030e34: strb     r3, [r1], #1
10030e38: subs     r5, r5, #1
10030e3a: bne      #0x10030e34
10030e3c: ldr.w    r3, [sb, #4]
10030e40: mov.w    r8, #0
10030e44: cmp      r3, #0
10030e46: beq.w    #0x10030ff0
10030e4a: vldr     s16, [pc, #0x274]
10030e4e: movw     r1, #0xf3e8
10030e52: movt     r1, #0x1007 ; =1007f3e8 .rdata:1007f3e8
10030e56: ldr      r3, [r2]
10030e58: cmp      r3, #0xd
10030e5a: bne      #0x10030f10
10030e5c: ldr      r3, [r2, #4]
10030e5e: movs     r0, #0
10030e60: add.w    r5, r2, #0x10
10030e64: cmp      r3, #0
10030e66: beq      #0x10030efc
10030e68: adds     r3, r4, #4
10030e6a: movs     r1, #0x1c
10030e6c: mla      r1, r3, r1, r6
10030e70: mov.w    sl, #2
10030e74: cmp      r4, #0x20
10030e76: bhs      #0x10030ee8
10030e78: ldr      r3, [r5]
10030e7a: adds     r0, r0, #1
10030e7c: adds     r4, r4, #1
10030e7e: add.w    lr, lr, #1
10030e82: vmov     s0, r3
10030e86: vcvt.f32.s32 s1, s0
10030e8a: vmul.f32 s2, s1, s16
10030e8e: vstr     s2, [r1]
10030e92: ldr      r3, [r5, #4]
10030e94: vmov.f32 s3, s2
10030e98: vmov     s0, r3
10030e9c: vcvt.f32.s32 s1, s0
10030ea0: vmul.f32 s2, s1, s16
10030ea4: vstr     s2, [r1, #4]
10030ea8: ldr      r3, [r5, #8]
10030eaa: vmov.f32 s4, s2
10030eae: vmov     s0, r3
10030eb2: vcvt.f32.s32 s1, s0
10030eb6: vmul.f32 s2, s1, s16
10030eba: vsub.f32 s3, s2, s3
10030ebe: vstr     s3, [r1, #8]
10030ec2: ldr      r3, [r5, #0xc]
10030ec4: vmov     s0, r3
10030ec8: vcvt.f32.s32 s1, s0
10030ecc: vmul.f32 s2, s1, s16
10030ed0: vsub.f32 s3, s2, s4
10030ed4: vstr     s3, [r1, #0xc]
10030ed8: ldr      r3, [r5, #0x18]
10030eda: strd     r3, sl, [r1, #0x14]
10030ede: ldr      r3, [r2, #4]
10030ee0: adds     r5, #0x28
10030ee2: adds     r1, #0x1c
10030ee4: cmp      r0, r3
10030ee6: blo      #0x10030e74
10030ee8: ldr.w    sb, [r7, #8]
10030eec: movw     r1, #0xf3e8
10030ef0: movt     r1, #0x1007 ; =1007f3e8 .rdata:1007f3e8
10030ef4: str.w    lr, [r7]
10030ef8: mov.w    sl, #0
10030efc: ldr      r3, [r2, #4]
10030efe: add.w    r3, r3, r3, lsl #2
10030f02: lsls     r3, r3, #3
10030f04: adds     r3, #0x10
10030f06: add      r3, r2
10030f08: cmp      r3, r5
10030f0a: beq      #0x10030fd0
10030f0c: ldr      r3, [r1]
10030f0e: b        #0x10030fca
10030f10: cmp      r3, #0xc
10030f12: bne      #0x10030fea
10030f14: ldr      r3, [r2, #4]
10030f16: movs     r0, #0
10030f18: add.w    r5, r2, #0x10
10030f1c: cmp      r3, #0
10030f1e: beq      #0x10030fb0
10030f20: adds     r3, r4, #4
10030f22: movs     r1, #0x1c
10030f24: ldr.w    sl, [r7, #4]
10030f28: mla      r1, r3, r1, r6
10030f2c: mov.w    lr, #1
10030f30: cmp      r4, #0x20
10030f32: bhs      #0x10030fa4
10030f34: ldr      r3, [r5]
10030f36: adds     r0, r0, #1
10030f38: adds     r4, r4, #1
10030f3a: add.w    sl, sl, #1
10030f3e: vmov     s0, r3
10030f42: vcvt.f32.s32 s1, s0
10030f46: vmul.f32 s2, s1, s16
10030f4a: vstr     s2, [r1]
10030f4e: ldr      r3, [r5, #4]
10030f50: vmov.f32 s3, s2
10030f54: vmov     s0, r3
10030f58: vcvt.f32.s32 s1, s0
10030f5c: vmul.f32 s2, s1, s16
10030f60: vstr     s2, [r1, #4]
10030f64: ldr      r3, [r5, #8]
10030f66: vmov.f32 s4, s2
10030f6a: vmov     s0, r3
10030f6e: vcvt.f32.s32 s1, s0
10030f72: vmul.f32 s2, s1, s16
10030f76: vsub.f32 s3, s2, s3
10030f7a: vstr     s3, [r1, #8]
10030f7e: ldr      r3, [r5, #0xc]
10030f80: vmov     s0, r3
10030f84: vcvt.f32.s32 s1, s0
10030f88: vmul.f32 s2, s1, s16
10030f8c: vsub.f32 s3, s2, s4
10030f90: vstr     s3, [r1, #0xc]
10030f94: ldr      r3, [r5, #0x18]
10030f96: strd     r3, lr, [r1, #0x14]
10030f9a: ldr      r3, [r2, #4]
10030f9c: adds     r5, #0x28
10030f9e: adds     r1, #0x1c
10030fa0: cmp      r0, r3
10030fa2: blo      #0x10030f30
10030fa4: ldr.w    lr, [r7]
10030fa8: str.w    sl, [r7, #4]
10030fac: mov.w    sl, #0
10030fb0: ldr      r3, [r2, #4]
10030fb2: add.w    r3, r3, r3, lsl #2
10030fb6: lsls     r3, r3, #3
10030fb8: adds     r3, #0x10
10030fba: add      r3, r2
10030fbc: cmp      r5, r3
10030fbe: beq      #0x10030fd0
10030fc0: movw     r3, #0xf3e8
10030fc4: movt     r3, #0x1007 ; =1007f3e8 .rdata:1007f3e8
10030fc8: ldr      r3, [r3]
10030fca: blx      r3
10030fcc: ldr.w    lr, [r7]
10030fd0: ldr.w    r3, [sb, #4]
10030fd4: add.w    r8, r8, #1
10030fd8: movw     r1, #0xf3e8
10030fdc: movt     r1, #0x1007 ; =1007f3e8 .rdata:1007f3e8
10030fe0: cmp      r8, r3
10030fe2: mov      r2, r5
10030fe4: blo.w    #0x10030e56
10030fe8: b        #0x10030ff0
10030fea: mov.w    sl, #1
10030fee: b        #0x10031002
10030ff0: ldr      r3, [r7, #4]
10030ff2: strd     r4, lr, [r6, #0x3f0]
10030ff6: b        #0x10030ffe
10030ff8: movs     r3, #0
10030ffa: strd     r3, r3, [r6, #0x3f0]
10030ffe: str.w    r3, [r6, #0x3f8]
10031002: movw     sb, #0xf4e4
10031006: movt     sb, #0x100d ; =100df4e4 'CProperty_RoiIspControl::SetProperty'
1003100a: b        #0x1003107c
1003100c: movs     r3, #0x38
1003100e: movw     r2, #0xf5b8
10031012: movt     r2, #0x100d ; =100df5b8 .rdata:100df5b8
10031016: str      r3, [sp]
10031018: movw     r3, #0xf558
1003101c: movt     r3, #0x100d ; =100df558 '..\\src\\Properties\\Property.ExtendedRoiIspControl.cpp'
10031020: str      r0, [sp, #8]
10031022: movw     r1, #0xffff
10031026: movs     r0, #4
10031028: str.w    lr, [sp, #0xc]
1003102c: bl       #0x10005d0c
10031030: movs     r3, #0x39
10031032: b        #0x10031054
10031034: movs     r3, #0x32
10031036: movw     r2, #0xf510
1003103a: movt     r2, #0x100d ; =100df510 .rdata:100df510
1003103e: str      r3, [sp]
10031040: movw     r3, #0xf558
10031044: movt     r3, #0x100d ; =100df558 '..\\src\\Properties\\Property.ExtendedRoiIspControl.cpp'
10031048: movw     r1, #0xffff
1003104c: movs     r0, #4
1003104e: bl       #0x10005d0c
10031052: movs     r3, #0x33
10031054: ldr.w    sl, [pc, #0x64] ; =80070057 
10031058: movw     r2, #0x4278
1003105c: movt     r2, #0x100d ; =100d4278 .rdata:100d4278
10031060: str      r3, [sp]
10031062: movw     r3, #0xf558
10031066: movt     r3, #0x100d ; =100df558 '..\\src\\Properties\\Property.ExtendedRoiIspControl.cpp'
1003106a: movw     r1, #0xffff
1003106e: movs     r0, #2
10031070: str.w    sl, [sp, #8]
10031074: str.w    sb, [sp, #4]
10031078: bl       #0x10005d0c
1003107c: movw     r3, #0x9400
10031080: movt     r3, #0x100f ; =100f9400 .data:100f9400
10031084: ldr      r2, [r3]
10031086: tst.w    r2, #8
1003108a: beq      #0x100310a6
1003108c: movw     r0, #0x9598
10031090: movt     r0, #0x100f ; =100f9598 .data:100f9598
10031094: movw     r2, #0x31a8
10031098: movt     r2, #0x100d ; =100d31a8 .rdata:100d31a8
1003109c: mov      r3, sb
1003109e: ldrd     r0, r1, [r0]
100310a2: bl       #0x10005c90
100310a6: mov      r0, sl
100310a8: mov      sp, r7
100310aa: add      sp, #0x1c
100310ac: vpop     {d8}
100310b0: pop.w    {r4, r5, r6, r7, r8, sb, sl, fp, pc}
100310b4: adds.w   r0, r7, #8
100310b8: b.w      #0x10005e7c
100310bc: lsls     r7, r2, #1
100310be: strh     r7, [r0]
