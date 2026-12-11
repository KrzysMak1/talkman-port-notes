004d4f3c: push.w       {r4, r5, r6, r7, r8, sb, sl, fp, lr}
004d4f40: add.w        fp, sp, #0x1c
004d4f44: vpush        {d8}
004d4f48: sub          sp, #0x14
004d4f4a: ldr          r4, [sp, #0x48]
004d4f4c: strd         r3, r2, [sp, #8]
004d4f50: str.w        r1, [r0, #0xd4]
004d4f54: str.w        r4, [r0, #0x114]
004d4f58: ldr          r4, [sp, #0x4c]
004d4f5a: ldr.w        lr, [sp, #0x40]
004d4f5e: ldr          r6, [sp, #0x44]
004d4f60: str.w        r4, [r0, #0x118]
004d4f64: ldr          r4, [sp, #0x50]
004d4f66: strd         lr, r6, [r0, #0x10c]
004d4f6a: mov          r5, r0
004d4f6c: str.w        r4, [r0, #0xf4]
004d4f70: ldrb         r4, [r1]
004d4f72: movs         r7, #0
004d4f74: movs         r0, #0
004d4f76: cmp          r4, #0
004d4f78: mov          r8, r1
004d4f7a: mvn.w        sl, r7
004d4f7e: mvn          sb, #0x102
004d4f82: ble.w        #0x4d50ae
004d4f86: ldr.w        r3, [r5, #0xd4]
004d4f8a: ldr          r1, [r3, #0xc]
004d4f8c: ldr          r2, [r1], #4
004d4f90: ldr          r3, [r2, #0x1c]
004d4f92: cbz          r3, #0x4d4fa8
004d4f94: ldr          r3, [r2, #0x20]
004d4f96: cbz          r3, #0x4d4fa8
004d4f98: ldr          r3, [r2, #0x14]
004d4f9a: cbz          r3, #0x4d4fa8
004d4f9c: ldr          r3, [r2, #0x18]
004d4f9e: cbz          r3, #0x4d4fa8
004d4fa0: ldrh         r3, [r2]
004d4fa2: cbz          r3, #0x4d4fa8
004d4fa4: ldrh         r3, [r2, #2]
004d4fa6: cbnz         r3, #0x4d4fb0
004d4fa8: adds         r0, r0, #1
004d4faa: cmp          r0, r4
004d4fac: blt          #0x4d4f8c
004d4fae: b            #0x4d50ae
004d4fb0: mov          sl, r0
004d4fb2: cmn.w        r0, #1
004d4fb6: beq          #0x4d50ae
004d4fb8: ldr.w        r3, [r8, #0xc]
004d4fbc: ldr.w        r3, [r3, r0, lsl #2]
004d4fc0: ldrh         r3, [r3]
004d4fc2: str.w        r3, [r5, #0x104]
004d4fc6: ldr.w        r3, [r8, #0xc]
004d4fca: ldr.w        r2, [r5, #0x104]
004d4fce: ldr.w        r3, [r3, r0, lsl #2]
004d4fd2: cmp          r2, lr
004d4fd4: it           lo
004d4fd6: movlo        r2, lr
004d4fd8: ldrh         r3, [r3, #2]
004d4fda: cmp          r3, r6
004d4fdc: str.w        r3, [r5, #0x108]
004d4fe0: it           lo
004d4fe2: movlo        r3, r6
004d4fe4: mul          r3, r3, r2
004d4fe8: mov.w        r6, #0
004d4fec: lsls         r4, r3, #2
004d4fee: beq          #0x4d5010
004d4ff0: movw         r3, #0x2030
004d4ff4: movt         r3, #0x5a
004d4ff8: ldr          r2, [pc, #0x310] ; literal 0x7370694e
004d4ffa: mov          r1, r4
004d4ffc: ldr          r3, [r3]
004d4ffe: mov.w        r0, #0x200
004d5002: blx          r3
004d5004: mov          r6, r0
004d5006: cbz          r6, #0x4d5010
004d5008: mov          r2, r4
004d500a: movs         r1, #0
004d500c: bl           #0x401040
004d5010: str.w        r6, [r5, #0xe8]
004d5014: movs         r6, #0
004d5016: cbz          r4, #0x4d5038
004d5018: movw         r3, #0x2030
004d501c: movt         r3, #0x5a
004d5020: ldr          r2, [pc, #0x2e8] ; literal 0x7370694e
004d5022: mov          r1, r4
004d5024: ldr          r3, [r3]
004d5026: mov.w        r0, #0x200
004d502a: blx          r3
004d502c: mov          r6, r0
004d502e: cbz          r6, #0x4d5038
004d5030: mov          r2, r4
004d5032: movs         r1, #0
004d5034: bl           #0x401040
004d5038: str.w        r6, [r5, #0xec]
004d503c: movs         r6, #0
004d503e: cbz          r4, #0x4d5060
004d5040: movw         r3, #0x2030
004d5044: movt         r3, #0x5a
004d5048: ldr          r2, [pc, #0x2c0] ; literal 0x7370694e
004d504a: mov          r1, r4
004d504c: ldr          r3, [r3]
004d504e: mov.w        r0, #0x200
004d5052: blx          r3
004d5054: mov          r6, r0
004d5056: cbz          r6, #0x4d5060
004d5058: mov          r2, r4
004d505a: movs         r1, #0
004d505c: bl           #0x401040
004d5060: ldrd         r3, r2, [r5, #0x10c]
004d5064: str.w        r6, [r5, #0xf0]
004d5068: mov.w        r4, #0
004d506c: mul          r3, r2, r3
004d5070: lsls         r6, r3, #2
004d5072: beq          #0x4d5094
004d5074: movw         r3, #0x2030
004d5078: movt         r3, #0x5a
004d507c: ldr          r2, [pc, #0x28c] ; literal 0x7370694e
004d507e: mov          r1, r6
004d5080: ldr          r3, [r3]
004d5082: mov.w        r0, #0x200
004d5086: blx          r3
004d5088: mov          r4, r0
004d508a: cbz          r4, #0x4d5094
004d508c: mov          r2, r6
004d508e: movs         r1, #0
004d5090: bl           #0x401040
004d5094: ldr.w        r3, [r5, #0xe8]
004d5098: str.w        r4, [r5, #0xf8]
004d509c: cbz          r3, #0x4d50ac
004d509e: ldr.w        r3, [r5, #0xec]
004d50a2: cbz          r3, #0x4d50ac
004d50a4: ldr.w        r3, [r5, #0xf0]
004d50a8: cbz          r3, #0x4d50ac
004d50aa: cbnz         r4, #0x4d50ae
004d50ac: mov          r7, sb
004d50ae: movw         r3, #0x2030
004d50b2: movt         r3, #0x5a
004d50b6: ldr          r2, [pc, #0x254] ; literal 0x7370694e
004d50b8: movs         r1, #0x40
004d50ba: ldr          r3, [r3]
004d50bc: mov.w        r0, #0x200
004d50c0: blx          r3
004d50c2: mov          r4, r0
004d50c4: vldr         s16, [pc, #0x248]
004d50c8: movs         r6, #2
004d50ca: mov.w        r8, #0
004d50ce: cbz          r4, #0x4d511c
004d50d0: movs         r3, #2
004d50d2: movs         r2, #1
004d50d4: movs         r1, #1
004d50d6: strd         r8, r8, [r0]
004d50da: strd         r8, r8, [r0, #8]
004d50de: vstr         s16, [r0, #0x10]
004d50e2: vstr         s16, [r0, #0x14]
004d50e6: vstr         s16, [r0, #0x18]
004d50ea: vstr         s16, [r0, #0x1c]
004d50ee: strd         r8, r8, [r0, #0x20]
004d50f2: strd         r8, r8, [r0, #0x28]
004d50f6: strd         r8, r8, [r0, #0x30]
004d50fa: strd         r8, r8, [r0, #0x38]
004d50fe: str          r6, [sp]
004d5100: bl           #0x4d40e0
004d5104: cbz          r0, #0x4d511e
004d5106: mov          r0, r4
004d5108: bl           #0x4d402c
004d510c: movw         r3, #0x2148
004d5110: movt         r3, #0x5a
004d5114: ldr          r1, [pc, #0x1f4] ; literal 0x7370694e
004d5116: mov          r0, r4
004d5118: ldr          r3, [r3]
004d511a: blx          r3
004d511c: movs         r4, #0
004d511e: movw         r3, #0x2030
004d5122: movt         r3, #0x5a
004d5126: ldr          r2, [pc, #0x1e4] ; literal 0x7370694e
004d5128: movs         r1, #0x40
004d512a: ldr          r3, [r3]
004d512c: mov.w        r0, #0x200
004d5130: str.w        r4, [r5, #0xe0]
004d5134: blx          r3
004d5136: mov          r4, r0
004d5138: cbz          r4, #0x4d5186
004d513a: movs         r3, #2
004d513c: movs         r2, #1
004d513e: movs         r1, #1
004d5140: strd         r8, r8, [r0]
004d5144: strd         r8, r8, [r0, #8]
004d5148: vstr         s16, [r0, #0x10]
004d514c: vstr         s16, [r0, #0x14]
004d5150: vstr         s16, [r0, #0x18]
004d5154: vstr         s16, [r0, #0x1c]
004d5158: strd         r8, r8, [r0, #0x20]
004d515c: strd         r8, r8, [r0, #0x28]
004d5160: strd         r8, r8, [r0, #0x30]
004d5164: strd         r8, r8, [r0, #0x38]
004d5168: str          r6, [sp]
004d516a: bl           #0x4d40e0
004d516e: cbz          r0, #0x4d5188
004d5170: mov          r0, r4
004d5172: bl           #0x4d402c
004d5176: movw         r3, #0x2148
004d517a: movt         r3, #0x5a
004d517e: ldr          r1, [pc, #0x18c] ; literal 0x7370694e
004d5180: mov          r0, r4
004d5182: ldr          r3, [r3]
004d5184: blx          r3
004d5186: movs         r4, #0
004d5188: movw         r3, #0x2030
004d518c: movt         r3, #0x5a
004d5190: ldr          r2, [pc, #0x178] ; literal 0x7370694e
004d5192: movs         r1, #0x10
004d5194: ldr          r3, [r3]
004d5196: mov.w        r0, #0x200
004d519a: str.w        r4, [r5, #0xe4]
004d519e: blx          r3
004d51a0: cbz          r0, #0x4d51ae
004d51a2: movs         r3, #0
004d51a4: strd         r3, r3, [r0]
004d51a8: strd         r3, r3, [r0, #8]
004d51ac: b            #0x4d51b0
004d51ae: movs         r0, #0
004d51b0: movw         r3, #0x2030
004d51b4: movt         r3, #0x5a
004d51b8: ldr          r2, [pc, #0x150] ; literal 0x7370694e
004d51ba: str.w        r0, [r5, #0xd8]
004d51be: ldr          r3, [r3]
004d51c0: movs         r1, #0x10
004d51c2: mov.w        r0, #0x200
004d51c6: blx          r3
004d51c8: cbz          r0, #0x4d51d6
004d51ca: movs         r3, #0
004d51cc: strd         r3, r3, [r0]
004d51d0: strd         r3, r3, [r0, #8]
004d51d4: b            #0x4d51d8
004d51d6: movs         r0, #0
004d51d8: ldr.w        r2, [r5, #0xd8]
004d51dc: str.w        r0, [r5, #0xdc]
004d51e0: cmp          r2, #0
004d51e2: beq.w        #0x4d52fc
004d51e6: cmp          r0, #0
004d51e8: beq.w        #0x4d52fc
004d51ec: ldr.w        r3, [r5, #0xe0]
004d51f0: cmp          r3, #0
004d51f2: beq.w        #0x4d52fc
004d51f6: ldr.w        r3, [r5, #0xe4]
004d51fa: cmp          r3, #0
004d51fc: beq          #0x4d52fc
004d51fe: cmp          r7, #0
004d5200: bne          #0x4d52fe
004d5202: ldr.w        r3, [r5, #0xd4]
004d5206: ldrb         r3, [r3]
004d5208: cmp          r3, #0
004d520a: beq          #0x4d52fe
004d520c: strb         r3, [r2]
004d520e: ldrd         r3, r2, [r5, #0xd4]
004d5212: ldrb         r3, [r3, #1]
004d5214: strb         r3, [r2, #1]
004d5216: ldrd         r3, r0, [r5, #0xd4]
004d521a: ldrb         r1, [r3]
004d521c: bl           #0x4d3694
004d5220: mov          r6, r0
004d5222: cbnz         r6, #0x4d525c
004d5224: ldr.w        r3, [r5, #0xd4]
004d5228: movs         r4, #0
004d522a: ldrb         r3, [r3]
004d522c: cbz          r3, #0x4d525c
004d522e: ldr.w        r3, [r5, #0xd4]
004d5232: ldr          r2, [r3, #0xc]
004d5234: ldr.w        r3, [r5, #0xd8]
004d5238: ldr.w        r1, [r2, sl, lsl #2]
004d523c: ldr          r0, [r3, #0xc]
004d523e: ldrh         r2, [r1, #2]
004d5240: ldrh         r1, [r1]
004d5242: ldr.w        r0, [r0, r4, lsl #2]
004d5246: bl           #0x4d3518
004d524a: mov          r6, r0
004d524c: cmp          r6, #0
004d524e: bne          #0x4d52f0
004d5250: ldr.w        r3, [r5, #0xd4]
004d5254: adds         r4, r4, #1
004d5256: ldrb         r3, [r3]
004d5258: cmp          r4, r3
004d525a: blt          #0x4d522e
004d525c: ldr.w        r3, [r5, #0xd4]
004d5260: ldr.w        r2, [r5, #0xdc]
004d5264: ldrb         r3, [r3]
004d5266: strb         r3, [r2]
004d5268: ldr.w        r3, [r5, #0xd4]
004d526c: ldr.w        r2, [r5, #0xdc]
004d5270: ldrb         r3, [r3, #1]
004d5272: strb         r3, [r2, #1]
004d5274: ldr.w        r3, [r5, #0xd4]
004d5278: ldr.w        r0, [r5, #0xdc]
004d527c: ldrb         r1, [r3]
004d527e: bl           #0x4d3694
004d5282: orrs.w       r7, r0, r6
004d5286: bne          #0x4d52fe
004d5288: ldr.w        r3, [r5, #0x110]
004d528c: adds         r0, r5, #4
004d528e: uxth         r2, r3
004d5290: ldr.w        r3, [r5, #0x10c]
004d5294: uxth         r1, r3
004d5296: bl           #0x4d3518
004d529a: ldr.w        r3, [r5, #0x110]
004d529e: mov          r4, r0
004d52a0: add.w        r0, r5, #0x2c
004d52a4: uxth         r2, r3
004d52a6: ldr.w        r3, [r5, #0x10c]
004d52aa: uxth         r1, r3
004d52ac: bl           #0x4d3518
004d52b0: ldrd         r1, r2, [r5, #0x10c]
004d52b4: orrs         r4, r0
004d52b6: add.w        r0, r5, #0x5c
004d52ba: bl           #0x4d4ba4
004d52be: cbz          r0, #0x4d52ce
004d52c0: ldrd         r1, r2, [r5, #0x10c]
004d52c4: add.w        r0, r5, #0x98
004d52c8: bl           #0x4d4ba4
004d52cc: cbnz         r0, #0x4d52d2
004d52ce: orr.w        r4, r4, sb
004d52d2: ldrd         r2, r1, [sp, #8]
004d52d6: mov          r0, r5
004d52d8: strb.w       r8, [r5, #0xac]
004d52dc: bl           #0x4d5bb0
004d52e0: orr.w        r7, r0, r4
004d52e4: mov          r0, r7
004d52e6: add          sp, #0x14
004d52e8: vpop         {d8}
004d52ec: pop.w        {r4, r5, r6, r7, r8, sb, sl, fp, pc}
004d52f0: mov          r0, r6
004d52f2: add          sp, #0x14
004d52f4: vpop         {d8}
004d52f8: pop.w        {r4, r5, r6, r7, r8, sb, sl, fp, pc}
004d52fc: mov          r7, sb
004d52fe: mov          r0, r7
004d5300: add          sp, #0x14
004d5302: vpop         {d8}
004d5306: pop.w        {r4, r5, r6, r7, r8, sb, sl, fp, pc}
