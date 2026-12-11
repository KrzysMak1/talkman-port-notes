00478ebc: push.w       {r4, r5, r6, r7, r8, sb, sl, fp, lr}
00478ec0: add.w        fp, sp, #0x1c
00478ec4: sub          sp, #0x1c
00478ec6: mov          r5, r1
00478ec8: ldr          r0, [r5, #4]
00478eca: mov          r4, r3
00478ecc: cmp          r2, #3
00478ece: orr          r3, r0, #1
00478ed2: str          r3, [r5, #4]
00478ed4: bne          #0x478eea
00478ed6: ldr          r2, [r4, #4]
00478ed8: cmp          r2, #1
00478eda: bne          #0x478eea
00478edc: bic          r3, r3, #1
00478ee0: str          r3, [r5, #4]
00478ee2: movs         r0, #0
00478ee4: add          sp, #0x1c
00478ee6: pop.w        {r4, r5, r6, r7, r8, sb, sl, fp, pc}
00478eea: ldr          r3, [r4, #0x1c]
00478eec: cbnz         r3, #0x478ef6
00478eee: ldr          r0, [pc, #0x228] ; literal 0xfffffefa
00478ef0: add          sp, #0x1c
00478ef2: pop.w        {r4, r5, r6, r7, r8, sb, sl, fp, pc}
00478ef6: ldr.w        r8, [r3, #4]
00478efa: cmp.w        r8, #0
00478efe: beq          #0x478eee
00478f00: ldrd         r7, r3, [r4, #0x10]
00478f04: ldr          r1, [pc, #0x20c] ; literal 0x1040001c
00478f06: mov          r0, r5
00478f08: str          r3, [sp, #0x18]
00478f0a: mul          r3, r3, r7
00478f0e: adds         r3, #0x80
00478f10: lsrs         r2, r3, #8
00478f12: ldr          r3, [r4, #0x18]
00478f14: mul          r3, r2, r3
00478f18: ldr          r2, [pc, #0x1f4] ; literal 0x10500011
00478f1a: adds         r3, #0x80
00478f1c: lsrs         r6, r3, #8
00478f1e: mov.w        r3, #0x120
00478f22: bl           #0x46bcb4
00478f26: mov          sb, r0
00478f28: cbnz         r0, #0x478f34
00478f2a: mvn          r0, #0x106
00478f2e: add          sp, #0x1c
00478f30: pop.w        {r4, r5, r6, r7, r8, sb, sl, fp, pc}
00478f34: ldrb.w       r3, [r4, #0x20]
00478f38: ldrb.w       sl, [r4, #0x54]
00478f3c: cmp          r3, #0
00478f3e: beq          #0x479038
00478f40: movs         r2, #0
00478f42: strb.w       r2, [sp, #0x10]
00478f46: cbz          r6, #0x478f62
00478f48: add          r3, sp, #0x10
00478f4a: ldr.w        r2, [r8, #0x358]
00478f4e: ldrb.w       r1, [r8, #0x354]
00478f52: str          r3, [sp]
00478f54: ldr.w        r3, [r8, #0x364]
00478f58: mov          r0, r6
00478f5a: bl           #0x44a030
00478f5e: ldrb.w       r2, [sp, #0x10]
00478f62: ldrb.w       r3, [r8, #0x360]
00478f66: ldrb.w       r1, [r8, #0x2b8]
00478f6a: movs         r0, #0
00478f6c: rsb.w        r3, r3, #0xa
00478f70: lsl.w        r3, r2, r3
00478f74: uxth         r7, r3
00478f76: strb.w       r0, [sp, #0x10]
00478f7a: cbz          r1, #0x478f9c
00478f7c: ldr.w        r2, [r8, #0x2bc]
00478f80: cbz          r2, #0x478f9c
00478f82: ldr.w        r3, [r8, #0x2c0]
00478f86: cbz          r3, #0x478f9c
00478f88: cbz          r6, #0x478f98
00478f8a: add          r4, sp, #0x10
00478f8c: mov          r0, r6
00478f8e: str          r4, [sp]
00478f90: bl           #0x44a0d8
00478f94: ldrsb.w      r0, [sp, #0x10]
00478f98: adds         r3, r0, r7
00478f9a: uxth         r7, r3
00478f9c: add.w        r3, sb, #0x48
00478fa0: str          r3, [sp, #8]
00478fa2: add.w        r3, sb, #0x6c
00478fa6: str          r3, [sp, #4]
00478fa8: ldrh.w       r2, [r8, #0x27e]
00478fac: add.w        r3, sb, #0x58
00478fb0: str          r3, [sp]
00478fb2: mov          r3, r7
00478fb4: mov          r1, r8
00478fb6: str.w        sl, [sp, #0xc]
00478fba: bl           #0x44a838
00478fbe: add.w        r3, sb, #0x24
00478fc2: str          r3, [sp, #4]
00478fc4: ldrh.w       r2, [r8, #0x280]
00478fc8: add.w        r3, sb, #0x10
00478fcc: str          r3, [sp]
00478fce: mov          r3, r7
00478fd0: mov          r1, r8
00478fd2: mov          r6, r0
00478fd4: str.w        sl, [sp, #0xc]
00478fd8: str.w        sb, [sp, #8]
00478fdc: bl           #0x44a838
00478fe0: add.w        r2, sb, #0xd8
00478fe4: str          r2, [sp, #8]
00478fe6: add.w        r2, sb, #0xfc
00478fea: str          r2, [sp, #4]
00478fec: add.w        r2, sb, #0xe8
00478ff0: str          r2, [sp]
00478ff2: ldrh.w       r2, [r8, #0x282]
00478ff6: mov          r3, r7
00478ff8: mov          r1, r8
00478ffa: mov          r5, r0
00478ffc: str.w        sl, [sp, #0xc]
00479000: bl           #0x44a838
00479004: add.w        r2, sb, #0x90
00479008: str          r2, [sp, #8]
0047900a: add.w        r2, sb, #0xb4
0047900e: str          r2, [sp, #4]
00479010: add.w        r2, sb, #0xa0
00479014: str          r2, [sp]
00479016: ldrh.w       r2, [r8, #0x284]
0047901a: mov          r3, r7
0047901c: mov          r1, r8
0047901e: mov          r4, r0
00479020: str.w        sl, [sp, #0xc]
00479024: bl           #0x44a838
00479028: orr.w        r3, r0, r6
0047902c: orrs         r3, r4
0047902e: orr.w        r0, r3, r5
00479032: add          sp, #0x1c
00479034: pop.w        {r4, r5, r6, r7, r8, sb, sl, fp, pc}
00479038: movs         r3, #0
0047903a: strh.w       r3, [sp, #0x10]
0047903e: strh.w       r3, [sp, #0x12]
00479042: strh.w       r3, [sp, #0x14]
00479046: strh.w       r3, [sp, #0x16]
0047904a: add          r3, sp, #0x14
0047904c: str          r3, [sp, #0xc]
0047904e: add.w        r3, sp, #0x16
00479052: str          r3, [sp, #8]
00479054: add.w        r3, sp, #0x12
00479058: str          r3, [sp, #4]
0047905a: ldr          r2, [sp, #0x18]
0047905c: add          r3, sp, #0x10
0047905e: str          r3, [sp]
00479060: mov          r3, r8
00479062: mov          r1, r7
00479064: bl           #0x44a4fc
00479068: add.w        r3, sb, #0x48
0047906c: str          r3, [sp, #8]
0047906e: add.w        r3, sb, #0x6c
00479072: str          r3, [sp, #4]
00479074: add.w        r3, sb, #0x58
00479078: ldrh.w       r2, [r8, #0x27e]
0047907c: str          r3, [sp]
0047907e: ldrh.w       r3, [sp, #0x10]
00479082: mov          r1, r8
00479084: mov          r7, r0
00479086: str.w        sl, [sp, #0xc]
0047908a: bl           #0x44a838
0047908e: add.w        r3, sb, #0x24
00479092: str          r3, [sp, #4]
00479094: add.w        r3, sb, #0x10
00479098: ldrh.w       r2, [r8, #0x280]
0047909c: str          r3, [sp]
0047909e: ldrh.w       r3, [sp, #0x12]
004790a2: mov          r1, r8
004790a4: mov          r6, r0
004790a6: str.w        sl, [sp, #0xc]
004790aa: str.w        sb, [sp, #8]
004790ae: bl           #0x44a838
004790b2: add.w        r3, sb, #0xd8
004790b6: str          r3, [sp, #8]
004790b8: add.w        r3, sb, #0xfc
004790bc: str          r3, [sp, #4]
004790be: add.w        r3, sb, #0xe8
004790c2: ldrh.w       r2, [r8, #0x282]
004790c6: str          r3, [sp]
004790c8: ldrh.w       r3, [sp, #0x14]
004790cc: mov          r1, r8
004790ce: mov          r5, r0
004790d0: str.w        sl, [sp, #0xc]
004790d4: bl           #0x44a838
004790d8: add.w        r3, sb, #0x90
004790dc: str          r3, [sp, #8]
004790de: add.w        r3, sb, #0xb4
004790e2: str          r3, [sp, #4]
004790e4: add.w        r3, sb, #0xa0
004790e8: ldrh.w       r2, [r8, #0x284]
004790ec: str          r3, [sp]
004790ee: ldrh.w       r3, [sp, #0x16]
004790f2: mov          r1, r8
004790f4: mov          r4, r0
004790f6: str.w        sl, [sp, #0xc]
004790fa: bl           #0x44a838
004790fe: orr.w        r3, r0, r7
00479102: orrs         r3, r4
00479104: orrs         r3, r5
00479106: orr.w        r0, r3, r6
0047910a: add          sp, #0x1c
0047910c: pop.w        {r4, r5, r6, r7, r8, sb, sl, fp, pc}
