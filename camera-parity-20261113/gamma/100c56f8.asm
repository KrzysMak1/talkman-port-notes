100c56f8: push.w       {r4, r5, r6, r7, r8, fp, lr}
100c56fc: add.w        fp, sp, #0x14
100c5700: bl           #0x10036108
100c5704: sub          sp, #0x30
100c5706: mov          r5, r0
100c5708: ldr          r3, [r5, #0x10]
100c570a: mov          r4, r2
100c570c: mov          r7, r1
100c570e: cmp          r3, #0
100c5710: bne          #0x100c57a0
100c5712: movs         r3, #0
100c5714: strb.w       r3, [sp, #0x18]
100c5718: str.w        r3, [sp, #0x19]
100c571c: str.w        r3, [sp, #0x1d]
100c5720: str.w        r3, [sp, #0x21]
100c5724: str.w        r3, [sp, #0x25]
100c5728: strh.w       r3, [sp, #0x29]
100c572c: strb.w       r3, [sp, #0x2b]
100c5730: movw         r3, #0x60d4
100c5734: movt         r3, #0x1024
100c5738: movw         r2, #0x7650
100c573c: movt         r2, #0x102d
100c5740: movs         r1, #0x14
100c5742: ldr          r3, [r3]
100c5744: add          r0, sp, #0x18
100c5746: blx          r3
100c5748: ldr          r3, [r5, #0x14]
100c574a: ldr.w        r6, [pc, #0x444] ; 0xfffffefe
100c574e: cbz          r3, #0x100c5794
100c5750: mov          r0, r3
100c5752: ldr          r3, [r3]
100c5754: ldr          r3, [r3, #4]
100c5756: blx          r3
100c5758: cbz          r0, #0x100c5794
100c575a: ldr          r3, [r5, #0x14]
100c575c: mov          r0, r3
100c575e: ldr          r3, [r3]
100c5760: ldr          r3, [r3, #4]
100c5762: blx          r3
100c5764: ldr          r4, [r0, #4]
100c5766: cbz          r4, #0x100c5794
100c5768: add          r3, sp, #0x18
100c576a: mov          r0, r4
100c576c: ldr          r4, [r4]
100c576e: str          r3, [sp, #8]
100c5770: movw         r3, #0x87cc
100c5774: movt         r3, #0x102d
100c5778: movw         r2, #0x8744
100c577c: movt         r2, #0x102d
100c5780: movw         r1, #0x76e8
100c5784: movt         r1, #0x102d
100c5788: ldr          r4, [r4, #0xc]
100c578a: str          r3, [sp]
100c578c: movw         r3, #0x153
100c5790: str          r6, [sp, #4]
100c5792: blx          r4
100c5794: mov          r0, r6
100c5796: add          sp, #0x30
100c5798: bl           #0x10036120
100c579c: pop.w        {r4, r5, r6, r7, r8, fp, pc}
100c57a0: str          r4, [sp, #0x10]
100c57a2: cbz          r4, #0x100c57aa
100c57a4: ldrsb.w      r3, [r4]
100c57a8: cbnz         r3, #0x100c57d6
100c57aa: ldr          r3, [r7]
100c57ac: movw         r1, #0x87ec
100c57b0: movt         r1, #0x102d
100c57b4: add          r2, sp, #0x10
100c57b6: ldr.w        r3, [r3, #0xe0]
100c57ba: mov          r0, r7
100c57bc: blx          r3
100c57be: cmp          r0, #0
100c57c0: beq.w        #0x100c5afc
100c57c4: ldr          r4, [sp, #0x10]
100c57c6: cmp          r4, #0
100c57c8: beq.w        #0x100c5afc
100c57cc: ldrsb.w      r3, [r4]
100c57d0: cmp          r3, #0
100c57d2: beq.w        #0x100c5afc
100c57d6: movs         r3, #0
100c57d8: str          r3, [sp, #0x14]
100c57da: ldr          r3, [r5, #0x10]
100c57dc: add          r2, sp, #0x14
100c57de: mov          r1, r4
100c57e0: mov          r0, r3
100c57e2: ldr          r3, [r3]
100c57e4: ldr          r3, [r3, #0xc]
100c57e6: blx          r3
100c57e8: mov          r6, r0
100c57ea: cbnz         r6, #0x100c57f8
100c57ec: ldr          r0, [pc, #0x39c] ; 0xfffffef8
100c57ee: add          sp, #0x30
100c57f0: bl           #0x10036120
100c57f4: pop.w        {r4, r5, r6, r7, r8, fp, pc}
100c57f8: mvn          r3, #0x106
100c57fc: cmp          r6, r3
100c57fe: beq          #0x100c5880
100c5800: movs         r3, #0
100c5802: add          r1, sp, #0x18
100c5804: mov          r0, r6
100c5806: strb.w       r3, [sp, #0x18]
100c580a: str.w        r3, [sp, #0x19]
100c580e: str.w        r3, [sp, #0x1d]
100c5812: str.w        r3, [sp, #0x21]
100c5816: str.w        r3, [sp, #0x25]
100c581a: strh.w       r3, [sp, #0x29]
100c581e: strb.w       r3, [sp, #0x2b]
100c5822: bl           #0x100b7898
100c5826: ldr          r3, [r5, #0x14]
100c5828: cmp          r3, #0
100c582a: beq          #0x100c5794
100c582c: mov          r0, r3
100c582e: ldr          r3, [r3]
100c5830: ldr          r3, [r3, #4]
100c5832: blx          r3
100c5834: cmp          r0, #0
100c5836: beq          #0x100c5794
100c5838: ldr          r3, [r5, #0x14]
100c583a: mov          r0, r3
100c583c: ldr          r3, [r3]
100c583e: ldr          r3, [r3, #4]
100c5840: blx          r3
100c5842: ldr          r4, [r0, #4]
100c5844: cmp          r4, #0
100c5846: beq          #0x100c5794
100c5848: add          r3, sp, #0x18
100c584a: mov          r0, r4
100c584c: ldr          r4, [r4]
100c584e: str          r3, [sp, #8]
100c5850: movw         r3, #0x87cc
100c5854: movt         r3, #0x102d
100c5858: movw         r2, #0x8744
100c585c: movt         r2, #0x102d
100c5860: movw         r1, #0x76e8
100c5864: movt         r1, #0x102d
100c5868: ldr          r4, [r4, #0xc]
100c586a: str          r3, [sp]
100c586c: mov.w        r3, #0x164
100c5870: str          r6, [sp, #4]
100c5872: blx          r4
100c5874: mov          r0, r6
100c5876: add          sp, #0x30
100c5878: bl           #0x10036120
100c587c: pop.w        {r4, r5, r6, r7, r8, fp, pc}
100c5880: movw         r3, #0x60e0
100c5884: movt         r3, #0x1024
100c5888: movs         r0, #0x6c
100c588a: ldr          r3, [r3]
100c588c: blx          r3
100c588e: mov          r4, r0
100c5890: cmp          r4, #0
100c5892: beq.w        #0x100c5a62
100c5896: mvn          r3, #0x7f
100c589a: str          r3, [r4, #0x4c]
100c589c: movw         r3, #0x9744
100c58a0: movt         r3, #0x102d
100c58a4: mov.w        r8, #0
100c58a8: str.w        r8, [r0, #4]
100c58ac: strd         r8, r8, [r0, #0x28]
100c58b0: strd         r8, r8, [r0, #0x30]
100c58b4: strd         r8, r8, [r0, #0x38]
100c58b8: strd         r8, r8, [r0, #0x40]
100c58bc: str.w        r8, [r0, #0x48]
100c58c0: strb.w       r8, [r0, #8]
100c58c4: str          r3, [r4]
100c58c6: mvn.w        r3, r8
100c58ca: str          r3, [r4, #0x60]
100c58cc: strd         r8, r8, [r0, #0x50]
100c58d0: strd         r8, r8, [r0, #0x58]
100c58d4: strd         r8, r8, [r0, #0x64]
100c58d8: ldr          r3, [r5, #0x14]
100c58da: mov          r1, r7
100c58dc: str          r3, [r4, #4]
100c58de: bl           #0x100ce1a0
100c58e2: mov          r6, r0
100c58e4: cmp          r6, #0
100c58e6: beq          #0x100c5986
100c58e8: ldr          r3, [r4]
100c58ea: movs         r1, #0
100c58ec: mov          r0, r4
100c58ee: ldr          r3, [r3]
100c58f0: blx          r3
100c58f2: movw         r3, #0x6010
100c58f6: movt         r3, #0x1024
100c58fa: mov          r0, r4
100c58fc: ldr          r3, [r3]
100c58fe: blx          r3
100c5900: movs         r3, #0
100c5902: add          r1, sp, #0x18
100c5904: mov          r0, r6
100c5906: strb.w       r3, [sp, #0x18]
100c590a: str.w        r3, [sp, #0x19]
100c590e: str.w        r3, [sp, #0x1d]
100c5912: str.w        r3, [sp, #0x21]
100c5916: str.w        r3, [sp, #0x25]
100c591a: strh.w       r3, [sp, #0x29]
100c591e: strb.w       r3, [sp, #0x2b]
100c5922: bl           #0x100b7898
100c5926: ldr          r3, [r5, #0x14]
100c5928: cmp          r3, #0
100c592a: beq.w        #0x100c5794
100c592e: mov          r0, r3
100c5930: ldr          r3, [r3]
100c5932: ldr          r3, [r3, #4]
100c5934: blx          r3
100c5936: cmp          r0, #0
100c5938: beq.w        #0x100c5794
100c593c: ldr          r3, [r5, #0x14]
100c593e: mov          r0, r3
100c5940: ldr          r3, [r3]
100c5942: ldr          r3, [r3, #4]
100c5944: blx          r3
100c5946: ldr          r4, [r0, #4]
100c5948: cmp          r4, #0
100c594a: beq.w        #0x100c5794
100c594e: add          r3, sp, #0x18
100c5950: mov          r0, r4
100c5952: ldr          r4, [r4]
100c5954: str          r3, [sp, #8]
100c5956: movw         r3, #0x87cc
100c595a: movt         r3, #0x102d
100c595e: movw         r2, #0x8744
100c5962: movt         r2, #0x102d
100c5966: movw         r1, #0x76e8
100c596a: movt         r1, #0x102d
100c596e: ldr          r4, [r4, #0xc]
100c5970: str          r3, [sp]
100c5972: mov.w        r3, #0x172
100c5976: str          r6, [sp, #4]
100c5978: blx          r4
100c597a: mov          r0, r6
100c597c: add          sp, #0x30
100c597e: bl           #0x10036120
100c5982: pop.w        {r4, r5, r6, r7, r8, fp, pc}
100c5986: ldr          r2, [sp, #0x10]
100c5988: strb.w       r8, [r4, #8]
100c598c: cbz          r2, #0x100c59a6
100c598e: ldrsb.w      r3, [r2]
100c5992: cbz          r3, #0x100c59a6
100c5994: movw         r3, #0x60d8
100c5998: movt         r3, #0x1024
100c599c: movs         r1, #0x1e
100c599e: add.w        r0, r4, #8
100c59a2: ldr          r3, [r3]
100c59a4: blx          r3
100c59a6: ldr          r3, [r5, #0x10]
100c59a8: mov          r1, r4
100c59aa: mov          r0, r3
100c59ac: ldr          r3, [r3]
100c59ae: ldr          r3, [r3, #8]
100c59b0: blx          r3
100c59b2: mov          r6, r0
100c59b4: cmp          r6, #0
100c59b6: beq          #0x100c5a56
100c59b8: ldr          r3, [r4]
100c59ba: movs         r1, #0
100c59bc: mov          r0, r4
100c59be: ldr          r3, [r3]
100c59c0: blx          r3
100c59c2: movw         r3, #0x6010
100c59c6: movt         r3, #0x1024
100c59ca: mov          r0, r4
100c59cc: ldr          r3, [r3]
100c59ce: blx          r3
100c59d0: movs         r3, #0
100c59d2: add          r1, sp, #0x18
100c59d4: mov          r0, r6
100c59d6: strb.w       r3, [sp, #0x18]
100c59da: str.w        r3, [sp, #0x19]
100c59de: str.w        r3, [sp, #0x1d]
100c59e2: str.w        r3, [sp, #0x21]
100c59e6: str.w        r3, [sp, #0x25]
100c59ea: strh.w       r3, [sp, #0x29]
100c59ee: strb.w       r3, [sp, #0x2b]
100c59f2: bl           #0x100b7898
100c59f6: ldr          r3, [r5, #0x14]
100c59f8: cmp          r3, #0
100c59fa: beq.w        #0x100c5794
100c59fe: mov          r0, r3
100c5a00: ldr          r3, [r3]
100c5a02: ldr          r3, [r3, #4]
100c5a04: blx          r3
100c5a06: cmp          r0, #0
100c5a08: beq.w        #0x100c5794
100c5a0c: ldr          r3, [r5, #0x14]
100c5a0e: mov          r0, r3
100c5a10: ldr          r3, [r3]
100c5a12: ldr          r3, [r3, #4]
100c5a14: blx          r3
100c5a16: ldr          r4, [r0, #4]
100c5a18: cmp          r4, #0
100c5a1a: beq.w        #0x100c5794
100c5a1e: add          r3, sp, #0x18
100c5a20: mov          r0, r4
100c5a22: ldr          r4, [r4]
100c5a24: str          r3, [sp, #8]
100c5a26: movw         r3, #0x87cc
100c5a2a: movt         r3, #0x102d
100c5a2e: movw         r2, #0x8744
100c5a32: movt         r2, #0x102d
100c5a36: movw         r1, #0x76e8
100c5a3a: movt         r1, #0x102d
100c5a3e: ldr          r4, [r4, #0xc]
100c5a40: str          r3, [sp]
100c5a42: movw         r3, #0x17d
100c5a46: str          r6, [sp, #4]
100c5a48: blx          r4
100c5a4a: mov          r0, r6
100c5a4c: add          sp, #0x30
100c5a4e: bl           #0x10036120
100c5a52: pop.w        {r4, r5, r6, r7, r8, fp, pc}
100c5a56: movs         r0, #0
100c5a58: add          sp, #0x30
100c5a5a: bl           #0x10036120
100c5a5e: pop.w        {r4, r5, r6, r7, r8, fp, pc}
100c5a62: movs         r3, #0
100c5a64: strb.w       r3, [sp, #0x18]
100c5a68: str.w        r3, [sp, #0x19]
100c5a6c: str.w        r3, [sp, #0x1d]
100c5a70: str.w        r3, [sp, #0x21]
100c5a74: str.w        r3, [sp, #0x25]
100c5a78: strh.w       r3, [sp, #0x29]
100c5a7c: strb.w       r3, [sp, #0x2b]
100c5a80: movw         r3, #0x60d4
100c5a84: movt         r3, #0x1024
100c5a88: movw         r2, #0x765c
100c5a8c: movt         r2, #0x102d
100c5a90: movs         r1, #0x14
100c5a92: ldr          r3, [r3]
100c5a94: add          r0, sp, #0x18
100c5a96: blx          r3
100c5a98: ldr          r3, [r5, #0x14]
100c5a9a: mvn          r6, #0x102
100c5a9e: cmp          r3, #0
100c5aa0: beq.w        #0x100c5794
100c5aa4: mov          r0, r3
100c5aa6: ldr          r3, [r3]
100c5aa8: ldr          r3, [r3, #4]
100c5aaa: blx          r3
100c5aac: cmp          r0, #0
100c5aae: beq.w        #0x100c5794
100c5ab2: ldr          r3, [r5, #0x14]
100c5ab4: mov          r0, r3
100c5ab6: ldr          r3, [r3]
100c5ab8: ldr          r3, [r3, #4]
100c5aba: blx          r3
100c5abc: ldr          r4, [r0, #4]
100c5abe: cmp          r4, #0
100c5ac0: beq.w        #0x100c5794
100c5ac4: add          r3, sp, #0x18
100c5ac6: mov          r0, r4
100c5ac8: ldr          r4, [r4]
100c5aca: str          r3, [sp, #8]
100c5acc: movw         r3, #0x87cc
100c5ad0: movt         r3, #0x102d
100c5ad4: movw         r2, #0x8744
100c5ad8: movt         r2, #0x102d
100c5adc: movw         r1, #0x76e8
100c5ae0: movt         r1, #0x102d
100c5ae4: ldr          r4, [r4, #0xc]
100c5ae6: str          r3, [sp]
100c5ae8: mov.w        r3, #0x16a
100c5aec: str          r6, [sp, #4]
100c5aee: blx          r4
100c5af0: mov          r0, r6
100c5af2: add          sp, #0x30
100c5af4: bl           #0x10036120
100c5af8: pop.w        {r4, r5, r6, r7, r8, fp, pc}
100c5afc: movs         r3, #0
100c5afe: strb.w       r3, [sp, #0x18]
100c5b02: str.w        r3, [sp, #0x19]
100c5b06: str.w        r3, [sp, #0x1d]
100c5b0a: str.w        r3, [sp, #0x21]
100c5b0e: str.w        r3, [sp, #0x25]
100c5b12: strh.w       r3, [sp, #0x29]
100c5b16: strb.w       r3, [sp, #0x2b]
100c5b1a: movw         r3, #0x60d4
100c5b1e: movt         r3, #0x1024
100c5b22: movw         r2, #0x7684
100c5b26: movt         r2, #0x102d
100c5b2a: movs         r1, #0x14
100c5b2c: ldr          r3, [r3]
100c5b2e: add          r0, sp, #0x18
100c5b30: blx          r3
100c5b32: ldr          r3, [r5, #0x14]
100c5b34: ldr          r6, [pc, #0x50] ; 0xfffffefa
100c5b36: cbz          r3, #0x100c5b7c
100c5b38: mov          r0, r3
100c5b3a: ldr          r3, [r3]
100c5b3c: ldr          r3, [r3, #4]
100c5b3e: blx          r3
100c5b40: cbz          r0, #0x100c5b7c
100c5b42: ldr          r3, [r5, #0x14]
100c5b44: mov          r0, r3
100c5b46: ldr          r3, [r3]
100c5b48: ldr          r3, [r3, #4]
100c5b4a: blx          r3
100c5b4c: ldr          r4, [r0, #4]
100c5b4e: cbz          r4, #0x100c5b7c
100c5b50: add          r3, sp, #0x18
100c5b52: mov          r0, r4
100c5b54: ldr          r4, [r4]
100c5b56: str          r3, [sp, #8]
100c5b58: movw         r3, #0x87cc
100c5b5c: movt         r3, #0x102d
100c5b60: movw         r2, #0x8744
100c5b64: movt         r2, #0x102d
100c5b68: movw         r1, #0x76e8
100c5b6c: movt         r1, #0x102d
100c5b70: ldr          r4, [r4, #0xc]
100c5b72: str          r3, [sp]
100c5b74: movw         r3, #0x15b
100c5b78: str          r6, [sp, #4]
100c5b7a: blx          r4
100c5b7c: mov          r0, r6
100c5b7e: add          sp, #0x30
100c5b80: bl           #0x10036120
100c5b84: pop.w        {r4, r5, r6, r7, r8, fp, pc}
