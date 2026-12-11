0048bf84: push.w       {r3, r4, r5, r6, r7, r8, sb, sl, fp, lr}
0048bf88: add.w        fp, sp, #0x20
0048bf8c: vpush        {d8}
0048bf90: movw         r4, #0x2030
0048bf94: movt         r4, #0x5a
0048bf98: mov          r7, r2
0048bf9a: ldr          r2, [pc, #0x30]
0048bf9c: ldr          r4, [r4]
0048bf9e: mov          r8, r1
0048bfa0: mov          r5, r0
0048bfa2: mov.w        r1, #0x118
0048bfa6: mov.w        r0, #0x200
0048bfaa: mov          r6, r3
0048bfac: blx          r4
0048bfae: str.w        r0, [r5, #0x1d4]
0048bfb2: cbnz         r0, #0x48bfc0
0048bfb4: mvn          r0, #0x102
0048bfb8: vpop         {d8}
0048bfbc: pop.w        {r3, r4, r5, r6, r7, r8, sb, sl, fp, pc}
0048bfc0: vldr         s16, [pc, #4]
0048bfc4: b            #0x48bfd0
0048bfc6: trap         
0048bfc8: movs         r0, r0
0048bfca: movs         r0, r0
0048bfcc: ldr          r6, [r1, #0x14]
0048bfce: strb         r0, [r6, #0xd]
0048bfd0: mov.w        sl, #0
0048bfd4: vstr         s16, [r0, #0xc]
0048bfd8: ldr.w        r3, [r5, #0x1d4]
0048bfdc: vstr         s16, [r3, #0x10]
0048bfe0: ldr.w        r3, [r5, #0x1d4]
0048bfe4: vstr         s16, [r3, #8]
0048bfe8: ldr.w        r3, [r5, #0x1d4]
0048bfec: vstr         s16, [r3, #4]
0048bff0: ldr.w        r3, [r5, #0x1d4]
0048bff4: str.w        sl, [r3, #0x14]
0048bff8: ldr.w        r3, [r5, #0x1d4]
0048bffc: vstr         s16, [r3, #0x28]
0048c000: ldr.w        r3, [r5, #0x1d4]
0048c004: vstr         s16, [r3, #0x2c]
0048c008: ldr.w        r3, [r5, #0x1d4]
0048c00c: vstr         s16, [r3, #0x24]
0048c010: ldr.w        r3, [r5, #0x1d4]
0048c014: vstr         s16, [r3, #0x20]
0048c018: ldr.w        r3, [r5, #0x1d4]
0048c01c: str.w        sl, [r3, #0x30]
0048c020: ldr.w        r3, [r5, #0x1d4]
0048c024: vstr         s16, [r3, #0x44]
0048c028: ldr.w        r3, [r5, #0x1d4]
0048c02c: vstr         s16, [r3, #0x48]
0048c030: ldr.w        r3, [r5, #0x1d4]
0048c034: vstr         s16, [r3, #0x40]
0048c038: ldr.w        r3, [r5, #0x1d4]
0048c03c: vstr         s16, [r3, #0x3c]
0048c040: ldr.w        r3, [r5, #0x1d4]
0048c044: str.w        sl, [r3, #0x4c]
0048c048: ldr.w        r3, [r5, #0x1d4]
0048c04c: vstr         s16, [r3, #0x60]
0048c050: ldr.w        r3, [r5, #0x1d4]
0048c054: vstr         s16, [r3, #0x64]
0048c058: ldr.w        r3, [r5, #0x1d4]
0048c05c: vstr         s16, [r3, #0x5c]
0048c060: ldr.w        r3, [r5, #0x1d4]
0048c064: vstr         s16, [r3, #0x58]
0048c068: ldr.w        r3, [r5, #0x1d4]
0048c06c: str.w        sl, [r3, #0x68]
0048c070: ldr.w        r3, [r5, #0x1d4]
0048c074: vstr         s16, [r3, #0x7c]
0048c078: ldr.w        r3, [r5, #0x1d4]
0048c07c: vstr         s16, [r3, #0x80]
0048c080: ldr.w        r3, [r5, #0x1d4]
0048c084: vstr         s16, [r3, #0x78]
0048c088: ldr.w        r3, [r5, #0x1d4]
0048c08c: vstr         s16, [r3, #0x74]
0048c090: ldr.w        r3, [r5, #0x1d4]
0048c094: str.w        sl, [r3, #0x84]
0048c098: ldr.w        r3, [r5, #0x1d4]
0048c09c: vstr         s16, [r3, #0x98]
0048c0a0: ldr.w        r3, [r5, #0x1d4]
0048c0a4: vstr         s16, [r3, #0x9c]
0048c0a8: ldr.w        r3, [r5, #0x1d4]
0048c0ac: vstr         s16, [r3, #0x94]
0048c0b0: ldr.w        r3, [r5, #0x1d4]
0048c0b4: vstr         s16, [r3, #0x90]
0048c0b8: ldr.w        r3, [r5, #0x1d4]
0048c0bc: str.w        sl, [r3, #0xa0]
0048c0c0: ldr.w        r3, [r5, #0x1d4]
0048c0c4: vstr         s16, [r3, #0xb4]
0048c0c8: ldr.w        r3, [r5, #0x1d4]
0048c0cc: vstr         s16, [r3, #0xb8]
0048c0d0: ldr.w        r3, [r5, #0x1d4]
0048c0d4: vstr         s16, [r3, #0xb0]
0048c0d8: ldr.w        r3, [r5, #0x1d4]
0048c0dc: vstr         s16, [r3, #0xac]
0048c0e0: ldr.w        r3, [r5, #0x1d4]
0048c0e4: str.w        sl, [r3, #0xbc]
0048c0e8: ldr.w        r3, [r5, #0x1d4]
0048c0ec: vstr         s16, [r3, #0xd0]
0048c0f0: ldr.w        r3, [r5, #0x1d4]
0048c0f4: vstr         s16, [r3, #0xd4]
0048c0f8: ldr.w        r3, [r5, #0x1d4]
0048c0fc: vstr         s16, [r3, #0xcc]
0048c100: ldr.w        r3, [r5, #0x1d4]
0048c104: vstr         s16, [r3, #0xc8]
0048c108: ldr.w        r3, [r5, #0x1d4]
0048c10c: str.w        sl, [r3, #0xd8]
0048c110: ldr.w        r3, [r5, #0x1d4]
0048c114: ldr.w        sb, [sp, #0x34]
0048c118: ldr.w        r2, [pc, #0x5fc]
0048c11c: mov.w        r1, #0x118
0048c120: vstr         s16, [r3, #0xec]
0048c124: ldr.w        r3, [r5, #0x1d4]
0048c128: mov.w        r0, #0x200
0048c12c: vstr         s16, [r3, #0xf0]
0048c130: ldr.w        r3, [r5, #0x1d4]
0048c134: vstr         s16, [r3, #0xe8]
0048c138: ldr.w        r3, [r5, #0x1d4]
0048c13c: vstr         s16, [r3, #0xe4]
0048c140: ldr.w        r3, [r5, #0x1d4]
0048c144: str.w        sl, [r3, #0xf4]
0048c148: ldr.w        r3, [r5, #0x1d4]
0048c14c: vstr         s16, [r3, #0x108]
0048c150: ldr.w        r3, [r5, #0x1d4]
0048c154: vstr         s16, [r3, #0x10c]
0048c158: ldr.w        r3, [r5, #0x1d4]
0048c15c: vstr         s16, [r3, #0x104]
0048c160: ldr.w        r3, [r5, #0x1d4]
0048c164: vstr         s16, [r3, #0x100]
0048c168: ldr.w        r3, [r5, #0x1d4]
0048c16c: str.w        sl, [r3, #0x110]
0048c170: ldr.w        r3, [r5, #0x1d4]
0048c174: str.w        sl, [r5, #0xac]
0048c178: strd         r3, sl, [r5, #0xb4]
0048c17c: movw         r3, #0x1194
0048c180: str.w        r3, [r5, #0xb0]
0048c184: ldrb.w       r3, [sb, #9]
0048c188: strb.w       r3, [r5, #0x195]
0048c18c: movw         r3, #0x2030
0048c190: movt         r3, #0x5a
0048c194: ldr          r3, [r3]
0048c196: blx          r3
0048c198: str.w        r0, [r5, #0x1dc]
0048c19c: cmp          r0, #0
0048c19e: beq.w        #0x48bfb4
0048c1a2: vstr         s16, [r0, #0xc]
0048c1a6: ldr.w        r3, [r5, #0x1dc]
0048c1aa: vstr         s16, [r3, #0x10]
0048c1ae: ldr.w        r3, [r5, #0x1dc]
0048c1b2: vstr         s16, [r3, #8]
0048c1b6: ldr.w        r3, [r5, #0x1dc]
0048c1ba: vstr         s16, [r3, #4]
0048c1be: ldr.w        r3, [r5, #0x1dc]
0048c1c2: str.w        sl, [r3, #0x14]
0048c1c6: ldr.w        r3, [r5, #0x1dc]
0048c1ca: vstr         s16, [r3, #0x28]
0048c1ce: ldr.w        r3, [r5, #0x1dc]
0048c1d2: vstr         s16, [r3, #0x2c]
0048c1d6: ldr.w        r3, [r5, #0x1dc]
0048c1da: vstr         s16, [r3, #0x24]
0048c1de: ldr.w        r3, [r5, #0x1dc]
0048c1e2: vstr         s16, [r3, #0x20]
0048c1e6: ldr.w        r3, [r5, #0x1dc]
0048c1ea: str.w        sl, [r3, #0x30]
0048c1ee: ldr.w        r3, [r5, #0x1dc]
0048c1f2: vstr         s16, [r3, #0x44]
0048c1f6: ldr.w        r3, [r5, #0x1dc]
0048c1fa: vstr         s16, [r3, #0x48]
0048c1fe: ldr.w        r3, [r5, #0x1dc]
0048c202: vstr         s16, [r3, #0x40]
0048c206: ldr.w        r3, [r5, #0x1dc]
0048c20a: vstr         s16, [r3, #0x3c]
0048c20e: ldr.w        r3, [r5, #0x1dc]
0048c212: str.w        sl, [r3, #0x4c]
0048c216: ldr.w        r3, [r5, #0x1dc]
0048c21a: vstr         s16, [r3, #0x60]
0048c21e: ldr.w        r3, [r5, #0x1dc]
0048c222: vstr         s16, [r3, #0x64]
0048c226: ldr.w        r3, [r5, #0x1dc]
0048c22a: vstr         s16, [r3, #0x5c]
0048c22e: ldr.w        r3, [r5, #0x1dc]
0048c232: vstr         s16, [r3, #0x58]
0048c236: ldr.w        r3, [r5, #0x1dc]
0048c23a: str.w        sl, [r3, #0x68]
0048c23e: ldr.w        r3, [r5, #0x1dc]
0048c242: vstr         s16, [r3, #0x7c]
0048c246: ldr.w        r3, [r5, #0x1dc]
0048c24a: vstr         s16, [r3, #0x80]
0048c24e: ldr.w        r3, [r5, #0x1dc]
0048c252: vstr         s16, [r3, #0x78]
0048c256: ldr.w        r3, [r5, #0x1dc]
0048c25a: vstr         s16, [r3, #0x74]
0048c25e: ldr.w        r3, [r5, #0x1dc]
0048c262: str.w        sl, [r3, #0x84]
0048c266: ldr.w        r3, [r5, #0x1dc]
0048c26a: vstr         s16, [r3, #0x98]
0048c26e: ldr.w        r3, [r5, #0x1dc]
0048c272: vstr         s16, [r3, #0x9c]
0048c276: ldr.w        r3, [r5, #0x1dc]
0048c27a: vstr         s16, [r3, #0x94]
0048c27e: ldr.w        r3, [r5, #0x1dc]
0048c282: vstr         s16, [r3, #0x90]
0048c286: ldr.w        r3, [r5, #0x1dc]
0048c28a: str.w        sl, [r3, #0xa0]
0048c28e: ldr.w        r3, [r5, #0x1dc]
0048c292: vstr         s16, [r3, #0xb4]
0048c296: ldr.w        r3, [r5, #0x1dc]
0048c29a: vstr         s16, [r3, #0xb8]
0048c29e: ldr.w        r3, [r5, #0x1dc]
0048c2a2: vstr         s16, [r3, #0xb0]
0048c2a6: ldr.w        r3, [r5, #0x1dc]
0048c2aa: vstr         s16, [r3, #0xac]
0048c2ae: ldr.w        r3, [r5, #0x1dc]
0048c2b2: str.w        sl, [r3, #0xbc]
0048c2b6: ldr.w        r3, [r5, #0x1dc]
0048c2ba: vstr         s16, [r3, #0xd0]
0048c2be: ldr.w        r3, [r5, #0x1dc]
0048c2c2: vstr         s16, [r3, #0xd4]
0048c2c6: ldr.w        r3, [r5, #0x1dc]
0048c2ca: vstr         s16, [r3, #0xcc]
0048c2ce: ldr.w        r3, [r5, #0x1dc]
0048c2d2: vstr         s16, [r3, #0xc8]
0048c2d6: ldr.w        r3, [r5, #0x1dc]
0048c2da: str.w        sl, [r3, #0xd8]
0048c2de: ldr.w        r3, [r5, #0x1dc]
0048c2e2: vstr         s16, [r3, #0xec]
0048c2e6: ldr.w        r3, [r5, #0x1dc]
0048c2ea: vstr         s16, [r3, #0xf0]
0048c2ee: ldr.w        r3, [r5, #0x1dc]
0048c2f2: vstr         s16, [r3, #0xe8]
0048c2f6: ldr.w        r3, [r5, #0x1dc]
0048c2fa: vstr         s16, [r3, #0xe4]
0048c2fe: ldr.w        r3, [r5, #0x1dc]
0048c302: str.w        sl, [r3, #0xf4]
0048c306: ldr.w        r3, [r5, #0x1dc]
0048c30a: vstr         s16, [r3, #0x108]
0048c30e: ldr.w        r3, [r5, #0x1dc]
0048c312: vstr         s16, [r3, #0x10c]
0048c316: ldr.w        r3, [r5, #0x1dc]
0048c31a: vstr         s16, [r3, #0x104]
0048c31e: ldr.w        r3, [r5, #0x1dc]
0048c322: vstr         s16, [r3, #0x100]
0048c326: ldr.w        r3, [r5, #0x1dc]
0048c32a: str.w        sl, [r3, #0x110]
0048c32e: ldr          r3, [sp, #0x30]
0048c330: str.w        sl, [r5, #4]
0048c334: str.w        sl, [r5, #0xa4]
0048c338: str          r3, [r5, #0x58]
0048c33a: ldr.w        r3, [r5, #0x1dc]
0048c33e: vstr         s16, [r5, #0x1f0]
0048c342: vstr         s16, [r5, #0x1f4]
0048c346: str          r3, [r5, #0x6c]
0048c348: vstr         s16, [r5, #0x1ec]
0048c34c: vstr         s16, [r5, #0x1e8]
0048c350: str.w        sl, [r5, #0x1f8]
0048c354: ldr.w        r3, [r8, #4]
0048c358: str.w        r3, [r5, #0x208]
0048c35c: ldr.w        r3, [r8, #8]
0048c360: str.w        r3, [r5, #0x20c]
0048c364: ldrh.w       r3, [r8, #0xc]
0048c368: strh.w       r3, [r5, #0x210]
0048c36c: ldrh.w       r3, [r8, #0xe]
0048c370: strh.w       r3, [r5, #0x212]
0048c374: ldrh.w       r3, [r8, #0x10]
0048c378: strh.w       r3, [r5, #0x214]
0048c37c: ldrh.w       r3, [r8, #0x12]
0048c380: strh.w       r3, [r5, #0x216]
0048c384: ldr.w        r3, [r8, #0x14]
0048c388: str.w        r3, [r5, #0x218]
0048c38c: ldr.w        r3, [r8, #0x18]
0048c390: str.w        r3, [r5, #0x21c]
0048c394: ldr.w        r3, [r8, #0x1c]
0048c398: str.w        r3, [r5, #0x220]
0048c39c: ldr          r3, [r7, #4]
0048c39e: str.w        r3, [r5, #0x228]
0048c3a2: ldr          r3, [r7, #8]
0048c3a4: str.w        r3, [r5, #0x22c]
0048c3a8: ldrh         r3, [r7, #0xc]
0048c3aa: strh.w       r3, [r5, #0x230]
0048c3ae: ldrh         r3, [r7, #0xe]
0048c3b0: strh.w       r3, [r5, #0x232]
0048c3b4: ldrh         r3, [r7, #0x10]
0048c3b6: strh.w       r3, [r5, #0x234]
0048c3ba: ldrh         r3, [r7, #0x12]
0048c3bc: strh.w       r3, [r5, #0x236]
0048c3c0: ldr          r3, [r7, #0x14]
0048c3c2: str.w        r3, [r5, #0x238]
0048c3c6: ldr          r3, [r7, #0x18]
0048c3c8: str.w        r3, [r5, #0x23c]
0048c3cc: ldr          r3, [r7, #0x1c]
0048c3ce: str.w        r3, [r5, #0x240]
0048c3d2: ldr          r3, [r6, #4]
0048c3d4: str.w        r3, [r5, #0x248]
0048c3d8: ldr          r3, [r6, #8]
0048c3da: str.w        r3, [r5, #0x24c]
0048c3de: ldrh         r3, [r6, #0xc]
0048c3e0: strh.w       r3, [r5, #0x250]
0048c3e4: ldrh         r3, [r6, #0xe]
0048c3e6: strh.w       r3, [r5, #0x252]
0048c3ea: ldrh         r3, [r6, #0x10]
0048c3ec: strh.w       r3, [r5, #0x254]
0048c3f0: ldrh         r3, [r6, #0x12]
0048c3f2: strh.w       r3, [r5, #0x256]
0048c3f6: ldr          r3, [r6, #0x14]
0048c3f8: str.w        r3, [r5, #0x258]
0048c3fc: ldr          r3, [r6, #0x18]
0048c3fe: str.w        r3, [r5, #0x25c]
0048c402: ldr          r3, [r6, #0x1c]
0048c404: mov.w        r2, #0x100
0048c408: str.w        r3, [r5, #0x260]
0048c40c: ldrh.w       r3, [r5, #0x210]
0048c410: cmp          r3, r2
0048c412: bhs          #0x48c418
0048c414: strh.w       r2, [r5, #0x210]
0048c418: ldrh.w       r1, [r5, #0x210]
0048c41c: ldrh.w       r3, [r5, #0x212]
0048c420: cmp          r3, r1
0048c422: bhs          #0x48c428
0048c424: strh.w       r1, [r5, #0x212]
0048c428: ldrh.w       r3, [r5, #0x214]
0048c42c: cmp          r3, r2
0048c42e: bhs          #0x48c434
0048c430: strh.w       r2, [r5, #0x214]
0048c434: ldrh.w       r1, [r5, #0x214]
0048c438: ldrh.w       r3, [r5, #0x216]
0048c43c: cmp          r3, r1
0048c43e: bhs          #0x48c444
0048c440: strh.w       r1, [r5, #0x216]
0048c444: ldr.w        r3, [r5, #0x208]
0048c448: mov.w        r8, #1
0048c44c: cmp          r3, #1
0048c44e: bhs          #0x48c454
0048c450: str.w        r8, [r5, #0x208]
0048c454: ldrd         r1, r3, [r5, #0x208]
0048c458: cmp          r3, r1
0048c45a: bhs          #0x48c460
0048c45c: str.w        r1, [r5, #0x20c]
0048c460: ldrh.w       r3, [r5, #0x230]
0048c464: cmp          r3, r2
0048c466: bhs          #0x48c46c
0048c468: strh.w       r2, [r5, #0x230]
0048c46c: ldrh.w       r1, [r5, #0x230]
0048c470: ldrh.w       r3, [r5, #0x232]
0048c474: cmp          r3, r1
0048c476: bhs          #0x48c47c
0048c478: strh.w       r1, [r5, #0x232]
0048c47c: ldrh.w       r3, [r5, #0x234]
0048c480: cmp          r3, r2
0048c482: bhs          #0x48c488
0048c484: strh.w       r2, [r5, #0x234]
0048c488: ldrh.w       r1, [r5, #0x234]
0048c48c: ldrh.w       r3, [r5, #0x236]
0048c490: cmp          r3, r1
0048c492: bhs          #0x48c498
0048c494: strh.w       r1, [r5, #0x236]
0048c498: ldr.w        r3, [r5, #0x228]
0048c49c: cmp          r3, #1
0048c49e: bhs          #0x48c4a4
0048c4a0: str.w        r8, [r5, #0x228]
0048c4a4: ldrd         r1, r3, [r5, #0x228]
0048c4a8: cmp          r3, r1
0048c4aa: bhs          #0x48c4b0
0048c4ac: str.w        r1, [r5, #0x22c]
0048c4b0: ldrh.w       r3, [r5, #0x250]
0048c4b4: cmp          r3, r2
0048c4b6: bhs          #0x48c4bc
0048c4b8: strh.w       r2, [r5, #0x250]
0048c4bc: ldrh.w       r1, [r5, #0x250]
0048c4c0: ldrh.w       r3, [r5, #0x252]
0048c4c4: cmp          r3, r1
0048c4c6: bhs          #0x48c4cc
0048c4c8: strh.w       r1, [r5, #0x252]
0048c4cc: ldrh.w       r3, [r5, #0x254]
0048c4d0: cmp          r3, r2
0048c4d2: bhs          #0x48c4d8
0048c4d4: strh.w       r2, [r5, #0x254]
0048c4d8: ldrh.w       r2, [r5, #0x254]
0048c4dc: ldrh.w       r3, [r5, #0x256]
0048c4e0: cmp          r3, r2
0048c4e2: bhs          #0x48c4e8
0048c4e4: strh.w       r2, [r5, #0x256]
0048c4e8: ldr.w        r3, [r5, #0x248]
0048c4ec: cmp          r3, #1
0048c4ee: bhs          #0x48c4f4
0048c4f0: str.w        r8, [r5, #0x248]
0048c4f4: ldrd         r2, r3, [r5, #0x248]
0048c4f8: cmp          r3, r2
0048c4fa: bhs          #0x48c500
0048c4fc: str.w        r2, [r5, #0x24c]
0048c500: ldr          r3, [r6, #0x1c]
0048c502: ldr          r0, [sp, #0x38]
0048c504: str.w        r3, [r5, #0x34c]
0048c508: ldrh.w       r1, [r0, #0x4fc]
0048c50c: ldrh.w       r3, [r0, #0x500]
0048c510: ldrh.w       r2, [r0, #0x4fe]
0048c514: ldrh         r6, [r0, #2]
0048c516: subs         r3, r3, r1
0048c518: adds         r4, r3, #1
0048c51a: ldrh.w       r3, [r0, #0x502]
0048c51e: ldrh         r7, [r0, #4]
0048c520: subs         r1, r1, #1
0048c522: subs         r3, r3, r2
0048c524: adds         r3, r3, #1
0048c526: subs         r2, r2, #1
0048c528: cmp          r4, #0
0048c52a: ble          #0x48c5e4
0048c52c: cmp          r3, #0
0048c52e: ble          #0x48c5e4
0048c530: vmov         s0, r6
0048c534: vmov         s4, r7
0048c538: vmov         s5, r3
0048c53c: vmov         s1, r4
0048c540: vmov         s6, r1
0048c544: str.w        sl, [r5, #0x304]
0048c548: vmov         s2, r2
0048c54c: strb.w       r8, [r5, #0x30c]
0048c550: vcvt.f32.s32 s7, s0
0048c554: vcvt.f32.s32 s0, s5
0048c558: vcvt.f32.s32 s4, s4
0048c55c: vcvt.f32.s32 s3, s1
0048c560: vcvt.f32.s32 s1, s6
0048c564: vcvt.f32.s32 s2, s2
0048c568: vdiv.f32     s5, s0, s4
0048c56c: vdiv.f32     s0, s1, s7
0048c570: vdiv.f32     s3, s3, s7
0048c574: vdiv.f32     s1, s2, s4
0048c578: vcmpe.f32    s5, #0
0048c57c: vstr         s5, [r5, #0x300]
0048c580: vstr         s0, [r5, #0x2f4]
0048c584: vstr         s3, [r5, #0x2fc]
0048c588: vmrs         apsr_nzcv, fpscr
0048c58c: vstr         s1, [r5, #0x2f8]
0048c590: bls          #0x48c5b0
0048c592: vcmpe.f32    s3, #0
0048c596: vmrs         apsr_nzcv, fpscr
0048c59a: bls          #0x48c5b0
0048c59c: vcmpe.f32    s1, #0
0048c5a0: vmrs         apsr_nzcv, fpscr
0048c5a4: blo          #0x48c5b0
0048c5a6: vcmpe.f32    s0, #0
0048c5aa: vmrs         apsr_nzcv, fpscr
0048c5ae: bhs          #0x48c5b4
0048c5b0: strb.w       sl, [r5, #0x30c]
0048c5b4: vldr         s2, [pc, #0x15c]
0048c5b8: vcmp.f32     s3, s2
0048c5bc: vmrs         apsr_nzcv, fpscr
0048c5c0: bne          #0x48c5e4
0048c5c2: vcmp.f32     s5, s2
0048c5c6: vmrs         apsr_nzcv, fpscr
0048c5ca: bne          #0x48c5e4
0048c5cc: vcmp.f32     s1, #0
0048c5d0: vmrs         apsr_nzcv, fpscr
0048c5d4: bne          #0x48c5e4
0048c5d6: vcmp.f32     s0, #0
0048c5da: vmrs         apsr_nzcv, fpscr
0048c5de: bne          #0x48c5e4
0048c5e0: strb.w       sl, [r5, #0x30c]
0048c5e4: ldrb.w       r3, [r5, #0x30c]
0048c5e8: cbz          r3, #0x48c64a
0048c5ea: ldr.w        r3, [r5, #0x2f4]
0048c5ee: str.w        r3, [r5, #0x8c]
0048c5f2: ldr.w        r3, [r5, #0x2f8]
0048c5f6: str.w        r3, [r5, #0x90]
0048c5fa: ldr.w        r3, [r5, #0x2fc]
0048c5fe: str.w        r3, [r5, #0x94]
0048c602: ldr.w        r3, [r5, #0x300]
0048c606: str.w        r3, [r5, #0x98]
0048c60a: ldr.w        r3, [r5, #0x304]
0048c60e: str.w        r3, [r5, #0x9c]
0048c612: ldr.w        r3, [r5, #0x308]
0048c616: str.w        r3, [r5, #0xa0]
0048c61a: ldr.w        r3, [r5, #0x2f4]
0048c61e: str.w        r3, [r5, #0x17c]
0048c622: ldr.w        r3, [r5, #0x2f8]
0048c626: str.w        r3, [r5, #0x180]
0048c62a: ldr.w        r3, [r5, #0x2fc]
0048c62e: str.w        r3, [r5, #0x184]
0048c632: ldr.w        r3, [r5, #0x300]
0048c636: str.w        r3, [r5, #0x188]
0048c63a: ldr.w        r3, [r5, #0x304]
0048c63e: str.w        r3, [r5, #0x18c]
0048c642: ldr.w        r3, [r5, #0x308]
0048c646: str.w        r3, [r5, #0x190]
0048c64a: ldr.w        r2, [r5, #0x1dc]
0048c64e: cbz          r2, #0x48c698
0048c650: ldrb.w       r3, [r5, #0x30c]
0048c654: cbz          r3, #0x48c698
0048c656: ldr.w        r3, [r5, #0x2fc]
0048c65a: str          r3, [r2, #0xc]
0048c65c: ldr.w        r2, [r5, #0x1dc]
0048c660: ldr.w        r3, [r5, #0x300]
0048c664: str          r3, [r2, #0x10]
0048c666: ldr.w        r2, [r5, #0x1dc]
0048c66a: ldr.w        r3, [r5, #0x2f4]
0048c66e: str          r3, [r2, #4]
0048c670: ldr.w        r2, [r5, #0x1dc]
0048c674: ldr.w        r3, [r5, #0x2f8]
0048c678: str          r3, [r2, #8]
0048c67a: ldr.w        r3, [r5, #0x1dc]
0048c67e: movs         r2, #2
0048c680: str          r2, [r3, #0x14]
0048c682: ldr.w        r1, [r5, #0x1dc]
0048c686: add.w        r2, r5, #0x334
0048c68a: bl           #0x48de00
0048c68e: ldr.w        r3, [r5, #0x1dc]
0048c692: str.w        r8, [r5, #0xa4]
0048c696: str          r3, [r5, #0x6c]
0048c698: mov          r1, r0
0048c69a: mov          r0, r5
0048c69c: bl           #0x48c998
0048c6a0: vldr         s1, [sb, #0x14]
0048c6a4: vldr         s0, [pc, #0x68]
0048c6a8: movs         r0, #0
0048c6aa: vmul.f32     s0, s1, s0
0048c6ae: vcvt.u32.f32 s0, s0
0048c6b2: vmov         r3, s0
0048c6b6: str.w        r3, [r5, #0x388]
0048c6ba: ldr.w        r3, [r5, #0xb4]
0048c6be: str.w        r3, [r5, #0x1a8]
0048c6c2: ldr.w        r3, [r5, #0xb8]
0048c6c6: str.w        r3, [r5, #0x1ac]
0048c6ca: ldr          r3, [r5, #0x6c]
0048c6cc: str.w        r3, [r5, #0x1b0]
0048c6d0: ldr.w        r3, [r5, #0xa4]
0048c6d4: str.w        r3, [r5, #0x1b4]
0048c6d8: ldr.w        r3, [r5, #0x1e8]
0048c6dc: str.w        r3, [r5, #0x1bc]
0048c6e0: ldr.w        r3, [r5, #0x1ec]
0048c6e4: str.w        r3, [r5, #0x1c0]
0048c6e8: ldr.w        r3, [r5, #0x1f0]
0048c6ec: str.w        r3, [r5, #0x1c4]
0048c6f0: ldr.w        r3, [r5, #0x1f4]
0048c6f4: str.w        r3, [r5, #0x1c8]
0048c6f8: ldr.w        r3, [r5, #0x1f8]
0048c6fc: str.w        r3, [r5, #0x1cc]
0048c700: ldr.w        r3, [r5, #0x1fc]
0048c704: str.w        r3, [r5, #0x1d0]
0048c708: vpop         {d8}
0048c70c: pop.w        {r3, r4, r5, r6, r7, r8, sb, sl, fp, pc}
