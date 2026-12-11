00458f10: push.w       {r4, r5, r6, r7, r8, sb, sl, fp, lr}
00458f14: add.w        fp, sp, #0x1c
00458f18: sub          sp, #0x5c
00458f1a: mov          r6, r0
00458f1c: ldr          r3, [r6, #4]
00458f1e: movw         r0, #0xb8
00458f22: movt         r0, #0x58
00458f26: mov          r7, r1
00458f28: adds         r1, r3, #4
00458f2a: str          r2, [sp, #0x44]
00458f2c: bl           #0x442b80
00458f30: movs         r3, #0
00458f32: strd         r3, r3, [sp, #0x3c]
00458f36: ldrb.w       r3, [r7, #0x146]
00458f3a: mov.w        sl, #1
00458f3e: movs         r5, #1
00458f40: movs         r4, #0
00458f42: cmp          r3, #1
00458f44: mov          sb, sl
00458f46: strd         r5, sl, [sp, #0x34]
00458f4a: bne          #0x458f56
00458f4c: movs         r5, #0
00458f4e: strd         r5, r4, [sp, #0x34]
00458f52: mov          sl, r4
00458f54: mov          sb, r4
00458f56: ldr.w        r3, [r7, #0x138]
00458f5a: cmp          r3, #2
00458f5c: beq          #0x458f62
00458f5e: cmp          r3, #3
00458f60: bne          #0x458f6e
00458f62: mov.w        sl, #0
00458f66: movs         r5, #0
00458f68: mov          sb, sl
00458f6a: strd         r5, sl, [sp, #0x34]
00458f6e: ldr.w        r3, [r2, #0xb44]
00458f72: cmp          r3, #2
00458f74: beq          #0x458f7a
00458f76: cmp          r3, #3
00458f78: bne          #0x458f7c
00458f7a: movs         r4, #1
00458f7c: add.w        r2, r6, #0x124
00458f80: add.w        r1, r7, #0x11c
00458f84: bl           #0x4592bc
00458f88: movs         r3, #0
00458f8a: cbz          r0, #0x458f90
00458f8c: str.w        r3, [r6, #0x11c]
00458f90: ldr.w        r3, [r6, #0x120]
00458f94: ldr.w        r8, [sp, #0x80]
00458f98: cmp          r3, #5
00458f9a: bls          #0x458fea
00458f9c: ldr.w        r0, [r6, #0x118]
00458fa0: movs         r2, #0
00458fa2: movs         r1, #0
00458fa4: cmp.w        r8, #0
00458fa8: beq          #0x458fb0
00458faa: cmp.w        r8, #5
00458fae: bne          #0x458fb8
00458fb0: movs         r1, #0x14
00458fb2: cmp          r0, #1
00458fb4: it           lo
00458fb6: movlo        r2, #0
00458fb8: ldr.w        r3, [r6, #0x11c]
00458fbc: ldr.w        lr, [sp, #0x44]
00458fc0: cmp          r3, #7
00458fc2: ldr.w        r3, [lr, #0xbf0]
00458fc6: it           lo
00458fc8: movlo        r2, #1
00458fca: cmp          r3, #0
00458fcc: it           eq
00458fce: moveq        r2, #0
00458fd0: cmp          r0, r1
00458fd2: it           hs
00458fd4: movhs        r2, #1
00458fd6: cmp.w        r8, #2
00458fda: beq          #0x458fe4
00458fdc: cbz          r2, #0x458fe4
00458fde: movs         r3, #0
00458fe0: orrs         r4, r3
00458fe2: b            #0x458fee
00458fe4: movs         r3, #1
00458fe6: orrs         r4, r3
00458fe8: b            #0x458fee
00458fea: ldr.w        lr, [sp, #0x44]
00458fee: cmp.w        r8, #4
00458ff2: bne          #0x458ffe
00458ff4: movs         r3, #0
00458ff6: strd         r3, r3, [sp, #0x34]
00458ffa: mov.w        sl, #0
00458ffe: cmp          r4, #0
00459000: bne.w        #0x4591ec
00459004: ldr.w        sb, [r6, #0xcc]
00459008: cmp.w        sb, #0
0045900c: beq          #0x45909a
0045900e: ldr.w        r3, [r7, #0x138]
00459012: cmp.w        r8, #4
00459016: it           eq
00459018: moveq        r5, #1
0045901a: it           ne
0045901c: movne        r5, #0
0045901e: cmp          r3, #3
00459020: ldr.w        r3, [r6, #0xc8]
00459024: it           eq
00459026: moveq        r4, #1
00459028: it           ne
0045902a: movne        r4, #0
0045902c: ldr          r3, [r3, #4]
0045902e: ldr.w        r2, [r3, #0xd8]
00459032: adds         r3, #0x5c
00459034: strd         r2, r3, [sp, #0x50]
00459038: ldr.w        r3, [lr, #0x6d8]
0045903c: movs         r2, #0
0045903e: str          r2, [sp, #0x40]
00459040: str          r3, [sp, #0x48]
00459042: ldr.w        r3, [lr, #0x6d4]
00459046: str          r3, [sp, #0x4c]
00459048: movs         r3, #0
0045904a: strb.w       r3, [sp, #0x30]
0045904e: ldrb.w       r3, [r7, #0x8c]
00459052: cbz          r3, #0x45909a
00459054: ldr.w        r0, [sb, #4]
00459058: add          r2, sp, #0x30
0045905a: mov          r1, r7
0045905c: bl           #0x4da6c0
00459060: ldr          r3, [sp, #0x48]
00459062: str          r5, [sp, #0x20]
00459064: ldr.w        r5, [sb, #4]
00459068: str          r3, [sp, #0x28]
0045906a: ldr          r3, [sp, #0x4c]
0045906c: add.w        r0, r5, #0x10
00459070: str          r4, [sp, #0x1c]
00459072: str          r3, [sp, #0x24]
00459074: ldr          r3, [sp, #0x34]
00459076: str.w        sl, [sp, #0x14]
0045907a: mov          r4, sp
0045907c: str          r3, [sp, #0x18]
0045907e: ldr          r3, [sp, #0x50]
00459080: str          r3, [sp, #0x10]
00459082: ldr          r3, [sp, #0x54]
00459084: str          r3, [sp, #0xc]
00459086: ldm          r0!, {r1, r2, r3}
00459088: stm          r4!, {r1, r2, r3}
0045908a: ldrd         r1, r2, [r5, #4]
0045908e: ldr          r3, [r5, #0xc]
00459090: ldr.w        r0, [sb, #8]
00459094: bl           #0x4d8228
00459098: str          r0, [sp, #0x40]
0045909a: ldr.w        r4, [r6, #0xd0]
0045909e: cbz          r4, #0x4590f6
004590a0: ldrb.w       r3, [r7, #0x146]
004590a4: cbnz         r3, #0x4590f6
004590a6: ldr.w        r3, [r7, #0x138]
004590aa: cmp          r3, #2
004590ac: beq          #0x4590f6
004590ae: cmp          r3, #3
004590b0: beq          #0x4590f6
004590b2: ldrb.w       r3, [r7, #0x160]
004590b6: movs         r2, #0
004590b8: str          r2, [sp, #0x3c]
004590ba: cmp          r3, #1
004590bc: bne          #0x4590f6
004590be: ldrh.w       r3, [r7, #0x168]
004590c2: ldrh.w       r2, [r7, #0x166]
004590c6: ldrh.w       r1, [r7, #0x164]
004590ca: ldrh.w       r0, [r7, #0x162]
004590ce: vmov         s0, r3
004590d2: vmov         s1, r2
004590d6: vmov         s2, r1
004590da: vmov         s8, r0
004590de: vcvt.f64.u32 d3, s0
004590e2: ldr          r0, [r4, #4]
004590e4: vcvt.f64.u32 d2, s1
004590e8: vcvt.f64.u32 d0, s8
004590ec: vcvt.f64.u32 d1, s2
004590f0: bl           #0x4d7068
004590f4: str          r0, [sp, #0x3c]
004590f6: ldrd         sl, r4, [sp, #0x40]
004590fa: ldr.w        sb, [sp, #0x3c]
004590fe: ldr          r0, [r6, #8]
00459100: mov          r3, sl
00459102: mov          r2, r4
00459104: mov          r1, r7
00459106: str.w        sb, [sp]
0045910a: bl           #0x49f978
0045910e: ldr.w        r3, [r4, #0x704]
00459112: ldr.w        r4, [r6, #0xc8]
00459116: vldr         s0, [r0]
0045911a: str          r3, [sp, #0x14]
0045911c: ldr          r3, [sp, #0x38]
0045911e: mov          r5, r0
00459120: ldrd         r1, r2, [r5, #4]
00459124: str          r3, [sp, #0xc]
00459126: add.w        r3, r0, #0xe0
0045912a: str          r3, [sp, #4]
0045912c: ldr.w        r3, [r0, #0x1b0]
00459130: ldr          r0, [r4, #4]
00459132: str.w        r8, [sp, #0x10]
00459136: str          r3, [sp]
00459138: ldr          r3, [r5, #0xc]
0045913a: bl           #0x4d5420
0045913e: cbnz         r0, #0x4591a0
00459140: ldr.w        r3, [r6, #0xc8]
00459144: add.w        r0, r6, #0xd4
00459148: ldr          r3, [r3, #4]
0045914a: add.w        r1, r3, #0x5c
0045914e: bl           #0x45b718
00459152: cbnz         r0, #0x4591a0
00459154: ldr          r1, [r5, #0xc]
00459156: mov          r3, sb
00459158: mov          r2, sl
0045915a: add.w        r0, r6, #0xe8
0045915e: bl           #0x45b82c
00459162: cbnz         r0, #0x4591a0
00459164: movs         r3, #0xf
00459166: str.w        r3, [r6, #0x100]
0045916a: ldr.w        r3, [r6, #0x104]
0045916e: movs         r4, #0
00459170: cmp          r3, #0xba
00459172: beq          #0x459182
00459174: movs         r1, #0xba
00459176: add.w        r0, r6, #0xfc
0045917a: bl           #0x46bb50
0045917e: mov          r4, r0
00459180: cbnz         r4, #0x45919e
00459182: ldrd         r3, r0, [r6, #0x108]
00459186: add.w        r1, r6, #0xc
0045918a: movs         r2, #0xba
0045918c: adds         r3, r3, #1
0045918e: str.w        r3, [r6, #0x108]
00459192: movs         r3, #0xba
00459194: str.w        r3, [r6, #0x104]
00459198: bl           #0x4010e0
0045919c: cbz          r4, #0x4591a6
0045919e: mov          r0, r4
004591a0: add          sp, #0x5c
004591a2: pop.w        {r4, r5, r6, r7, r8, sb, sl, fp, pc}
004591a6: ldr          r0, [r6, #8]
004591a8: add.w        r1, r6, #0xd4
004591ac: bl           #0x49fa78
004591b0: cmp          r0, #0
004591b2: bne          #0x4591a0
004591b4: ldr          r0, [r6, #8]
004591b6: add.w        r1, r6, #0xe8
004591ba: bl           #0x49fa78
004591be: cmp          r0, #0
004591c0: bne          #0x4591a0
004591c2: ldr          r0, [r6, #8]
004591c4: add.w        r1, r6, #0xfc
004591c8: bl           #0x49fa78
004591cc: cmp          r0, #0
004591ce: bne          #0x4591a0
004591d0: movs         r3, #0
004591d2: str.w        r3, [r6, #0x118]
004591d6: ldr.w        r3, [r6, #0x11c]
004591da: adds         r3, r3, #1
004591dc: str.w        r3, [r6, #0x11c]
004591e0: ldr.w        r3, [r6, #0x120]
004591e4: adds         r3, r3, #1
004591e6: str.w        r3, [r6, #0x120]
004591ea: b            #0x4591f6
004591ec: ldr.w        r3, [r6, #0x118]
004591f0: adds         r3, r3, #1
004591f2: str.w        r3, [r6, #0x118]
004591f6: ldr.w        r3, [r7, #0x120]
004591fa: movs         r0, #0
004591fc: str.w        r3, [r6, #0x128]
00459200: ldr.w        r3, [r7, #0x124]
00459204: str.w        r3, [r6, #0x12c]
00459208: ldr.w        r3, [r7, #0x128]
0045920c: str.w        r3, [r6, #0x130]
00459210: ldr.w        r3, [r7, #0x12c]
00459214: str.w        r3, [r6, #0x134]
00459218: ldr.w        r3, [r7, #0x130]
0045921c: str.w        r3, [r6, #0x138]
00459220: ldrh.w       r3, [r7, #0x134]
00459224: strh.w       r3, [r6, #0x13c]
00459228: ldrb.w       r3, [r7, #0x136]
0045922c: strb.w       r3, [r6, #0x13e]
00459230: ldrb.w       r3, [r7, #0x137]
00459234: strb.w       r3, [r6, #0x13f]
00459238: ldr.w        r3, [r7, #0x138]
0045923c: str.w        r3, [r6, #0x140]
00459240: ldrb.w       r3, [r7, #0x13c]
00459244: strb.w       r3, [r6, #0x144]
00459248: ldr.w        r3, [r7, #0x140]
0045924c: str.w        r3, [r6, #0x148]
00459250: ldrb.w       r3, [r7, #0x144]
00459254: strb.w       r3, [r6, #0x14c]
00459258: ldrb.w       r3, [r7, #0x145]
0045925c: strb.w       r3, [r6, #0x14d]
00459260: ldrb.w       r3, [r7, #0x146]
00459264: strb.w       r3, [r6, #0x14e]
00459268: ldrh.w       r3, [r7, #0x150]
0045926c: strh.w       r3, [r6, #0x158]
00459270: ldrh.w       r3, [r7, #0x152]
00459274: strh.w       r3, [r6, #0x15a]
00459278: ldrh.w       r3, [r7, #0x154]
0045927c: strh.w       r3, [r6, #0x15c]
00459280: ldr.w        r3, [r7, #0x158]
00459284: str.w        r3, [r6, #0x160]
00459288: ldrb.w       r3, [r7, #0x160]
0045928c: strb.w       r3, [r6, #0x168]
00459290: ldrh.w       r3, [r7, #0x162]
00459294: strh.w       r3, [r6, #0x16a]
00459298: ldrh.w       r3, [r7, #0x164]
0045929c: strh.w       r3, [r6, #0x16c]
004592a0: ldrh.w       r3, [r7, #0x166]
004592a4: strh.w       r3, [r6, #0x16e]
004592a8: ldrh.w       r3, [r7, #0x168]
004592ac: strh.w       r3, [r6, #0x170]
004592b0: str.w        r8, [r6, #0x114]
004592b4: add          sp, #0x5c
004592b6: pop.w        {r4, r5, r6, r7, r8, sb, sl, fp, pc}
