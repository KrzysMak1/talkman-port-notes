100fb0d8: push.w       {r4, r5, fp, lr}
100fb0dc: add.w        fp, sp, #8
100fb0e0: bl           #0x10036108
100fb0e4: sub          sp, #0x2c
100fb0e6: mov          r4, r0
100fb0e8: strd         r1, r2, [sp, #0x10]
100fb0ec: cmp          r1, #0
100fb0ee: beq.w        #0x100fb2c6
100fb0f2: cmp          r2, #0
100fb0f4: beq.w        #0x100fb2c6
100fb0f8: ldr          r3, [r4, #4]
100fb0fa: cmp          r3, #0
100fb0fc: bne          #0x100fb18a
100fb0fe: movs         r3, #0
100fb100: strb.w       r3, [sp, #0x18]
100fb104: str.w        r3, [sp, #0x19]
100fb108: str.w        r3, [sp, #0x1d]
100fb10c: str.w        r3, [sp, #0x21]
100fb110: str.w        r3, [sp, #0x25]
100fb114: strh.w       r3, [sp, #0x29]
100fb118: strb.w       r3, [sp, #0x2b]
100fb11c: movw         r3, #0x60d4
100fb120: movt         r3, #0x1024
100fb124: movw         r2, #0x7650
100fb128: movt         r2, #0x102d
100fb12c: movs         r1, #0x14
100fb12e: ldr          r3, [r3]
100fb130: add          r0, sp, #0x18
100fb132: blx          r3
100fb134: ldr          r3, [r4, #0x1c]
100fb136: ldr          r5, [pc, #0x220] ; 0xfffffefe
100fb138: cbz          r3, #0x100fb17e
100fb13a: mov          r0, r3
100fb13c: ldr          r3, [r3]
100fb13e: ldr          r3, [r3, #4]
100fb140: blx          r3
100fb142: cbz          r0, #0x100fb17e
100fb144: ldr          r3, [r4, #0x1c]
100fb146: mov          r0, r3
100fb148: ldr          r3, [r3]
100fb14a: ldr          r3, [r3, #4]
100fb14c: blx          r3
100fb14e: ldr          r4, [r0, #4]
100fb150: cbz          r4, #0x100fb17e
100fb152: add          r3, sp, #0x18
100fb154: mov          r0, r4
100fb156: ldr          r4, [r4]
100fb158: str          r3, [sp, #8]
100fb15a: movw         r3, #0xc4bc
100fb15e: movt         r3, #0x102d
100fb162: movw         r2, #0xc3ac
100fb166: movt         r2, #0x102d
100fb16a: movw         r1, #0x76e8
100fb16e: movt         r1, #0x102d
100fb172: ldr          r4, [r4, #0xc]
100fb174: str          r3, [sp]
100fb176: movw         r3, #0x206
100fb17a: str          r5, [sp, #4]
100fb17c: blx          r4
100fb17e: mov          r0, r5
100fb180: add          sp, #0x2c
100fb182: bl           #0x10036120
100fb186: pop.w        {r4, r5, fp, pc}
100fb18a: add.w        r0, r3, #0x14
100fb18e: ldr          r3, [r3, #0x14]
100fb190: add          r1, sp, #0x10
100fb192: ldr          r3, [r3, #8]
100fb194: blx          r3
100fb196: cmp          r0, #0
100fb198: beq          #0x100fb22c
100fb19a: movs         r3, #0
100fb19c: strb.w       r3, [sp, #0x18]
100fb1a0: str.w        r3, [sp, #0x19]
100fb1a4: str.w        r3, [sp, #0x1d]
100fb1a8: str.w        r3, [sp, #0x21]
100fb1ac: str.w        r3, [sp, #0x25]
100fb1b0: strh.w       r3, [sp, #0x29]
100fb1b4: strb.w       r3, [sp, #0x2b]
100fb1b8: movw         r3, #0x60d4
100fb1bc: movt         r3, #0x1024
100fb1c0: movw         r2, #0x7650
100fb1c4: movt         r2, #0x102d
100fb1c8: movs         r1, #0x14
100fb1ca: ldr          r3, [r3]
100fb1cc: add          r0, sp, #0x18
100fb1ce: blx          r3
100fb1d0: ldr          r3, [r4, #0x1c]
100fb1d2: ldr          r5, [pc, #0x184] ; 0xfffffefe
100fb1d4: cmp          r3, #0
100fb1d6: beq          #0x100fb17e
100fb1d8: mov          r0, r3
100fb1da: ldr          r3, [r3]
100fb1dc: ldr          r3, [r3, #4]
100fb1de: blx          r3
100fb1e0: cmp          r0, #0
100fb1e2: beq          #0x100fb17e
100fb1e4: ldr          r3, [r4, #0x1c]
100fb1e6: mov          r0, r3
100fb1e8: ldr          r3, [r3]
100fb1ea: ldr          r3, [r3, #4]
100fb1ec: blx          r3
100fb1ee: ldr          r4, [r0, #4]
100fb1f0: cmp          r4, #0
100fb1f2: beq          #0x100fb17e
100fb1f4: add          r3, sp, #0x18
100fb1f6: mov          r0, r4
100fb1f8: ldr          r4, [r4]
100fb1fa: str          r3, [sp, #8]
100fb1fc: movw         r3, #0xc4bc
100fb200: movt         r3, #0x102d
100fb204: movw         r2, #0xc3ac
100fb208: movt         r2, #0x102d
100fb20c: movw         r1, #0x76e8
100fb210: movt         r1, #0x102d
100fb214: ldr          r4, [r4, #0xc]
100fb216: str          r3, [sp]
100fb218: mov.w        r3, #0x20c
100fb21c: str          r5, [sp, #4]
100fb21e: blx          r4
100fb220: mov          r0, r5
100fb222: add          sp, #0x2c
100fb224: bl           #0x10036120
100fb228: pop.w        {r4, r5, fp, pc}
100fb22c: ldr          r0, [r4, #4]
100fb22e: add          r2, sp, #0x14
100fb230: add          r1, sp, #0x10
100fb232: bl           #0x10070210
100fb236: mov          r5, r0
100fb238: cbz          r5, #0x100fb2ba
100fb23a: movs         r3, #0
100fb23c: add          r1, sp, #0x18
100fb23e: strb.w       r3, [sp, #0x18]
100fb242: str.w        r3, [sp, #0x19]
100fb246: str.w        r3, [sp, #0x1d]
100fb24a: str.w        r3, [sp, #0x21]
100fb24e: str.w        r3, [sp, #0x25]
100fb252: strh.w       r3, [sp, #0x29]
100fb256: strb.w       r3, [sp, #0x2b]
100fb25a: bl           #0x100b7898
100fb25e: ldr          r3, [r4, #0x1c]
100fb260: cmp          r3, #0
100fb262: beq          #0x100fb17e
100fb264: mov          r0, r3
100fb266: ldr          r3, [r3]
100fb268: ldr          r3, [r3, #4]
100fb26a: blx          r3
100fb26c: cmp          r0, #0
100fb26e: beq          #0x100fb17e
100fb270: ldr          r3, [r4, #0x1c]
100fb272: mov          r0, r3
100fb274: ldr          r3, [r3]
100fb276: ldr          r3, [r3, #4]
100fb278: blx          r3
100fb27a: ldr          r4, [r0, #4]
100fb27c: cmp          r4, #0
100fb27e: beq.w        #0x100fb17e
100fb282: add          r3, sp, #0x18
100fb284: mov          r0, r4
100fb286: ldr          r4, [r4]
100fb288: str          r3, [sp, #8]
100fb28a: movw         r3, #0xc4bc
100fb28e: movt         r3, #0x102d
100fb292: movw         r2, #0xc3ac
100fb296: movt         r2, #0x102d
100fb29a: movw         r1, #0x76e8
100fb29e: movt         r1, #0x102d
100fb2a2: ldr          r4, [r4, #0xc]
100fb2a4: str          r3, [sp]
100fb2a6: movw         r3, #0x213
100fb2aa: str          r5, [sp, #4]
100fb2ac: blx          r4
100fb2ae: mov          r0, r5
100fb2b0: add          sp, #0x2c
100fb2b2: bl           #0x10036120
100fb2b6: pop.w        {r4, r5, fp, pc}
100fb2ba: movs         r0, #0
100fb2bc: add          sp, #0x2c
100fb2be: bl           #0x10036120
100fb2c2: pop.w        {r4, r5, fp, pc}
100fb2c6: movs         r3, #0
100fb2c8: strb.w       r3, [sp, #0x18]
100fb2cc: str.w        r3, [sp, #0x19]
100fb2d0: str.w        r3, [sp, #0x1d]
100fb2d4: str.w        r3, [sp, #0x21]
100fb2d8: str.w        r3, [sp, #0x25]
100fb2dc: strh.w       r3, [sp, #0x29]
100fb2e0: strb.w       r3, [sp, #0x2b]
100fb2e4: movw         r3, #0x60d4
100fb2e8: movt         r3, #0x1024
100fb2ec: movw         r2, #0x7684
100fb2f0: movt         r2, #0x102d
100fb2f4: movs         r1, #0x14
100fb2f6: ldr          r3, [r3]
100fb2f8: add          r0, sp, #0x18
100fb2fa: blx          r3
100fb2fc: ldr          r3, [r4, #0x1c]
100fb2fe: ldr          r5, [pc, #0x54] ; 0xfffffefa
100fb300: cbz          r3, #0x100fb346
100fb302: mov          r0, r3
100fb304: ldr          r3, [r3]
100fb306: ldr          r3, [r3, #4]
100fb308: blx          r3
100fb30a: cbz          r0, #0x100fb346
100fb30c: ldr          r3, [r4, #0x1c]
100fb30e: mov          r0, r3
100fb310: ldr          r3, [r3]
100fb312: ldr          r3, [r3, #4]
100fb314: blx          r3
100fb316: ldr          r4, [r0, #4]
100fb318: cbz          r4, #0x100fb346
100fb31a: add          r3, sp, #0x18
100fb31c: mov          r0, r4
100fb31e: ldr          r4, [r4]
100fb320: str          r3, [sp, #8]
100fb322: movw         r3, #0xc4bc
100fb326: movt         r3, #0x102d
100fb32a: movw         r2, #0xc3ac
100fb32e: movt         r2, #0x102d
100fb332: movw         r1, #0x76e8
100fb336: movt         r1, #0x102d
100fb33a: ldr          r4, [r4, #0xc]
100fb33c: str          r3, [sp]
100fb33e: mov.w        r3, #0x200
100fb342: str          r5, [sp, #4]
100fb344: blx          r4
100fb346: mov          r0, r5
100fb348: add          sp, #0x2c
100fb34a: bl           #0x10036120
100fb34e: pop.w        {r4, r5, fp, pc}
