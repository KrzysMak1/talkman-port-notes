0043f66c: push.w       {r3, r4, r5, r6, fp, lr}
0043f670: add.w        fp, sp, #0x10
0043f674: movw         r3, #0x87a4
0043f678: movt         r3, #0x5e
0043f67c: vldr         s0, [pc, #0x110]
0043f680: mov          r4, r0
0043f682: movs         r6, #0
0043f684: str          r3, [r4]
0043f686: movw         r3, #0x8740
0043f68a: movt         r3, #0x5e
0043f68e: mvns         r5, r6
0043f690: strb.w       r6, [r0, #0x22]
0043f694: strb.w       r6, [r0, #0x23]
0043f698: vstr         s0, [r0, #0x24]
0043f69c: strb.w       r6, [r0, #0x28]
0043f6a0: strb.w       r6, [r0, #0x29]
0043f6a4: strb.w       r5, [r0, #0x30]
0043f6a8: strb.w       r6, [r0, #0x38]
0043f6ac: strb.w       r6, [r0, #0x39]
0043f6b0: strb.w       r6, [r0, #0x3a]
0043f6b4: strh.w       r5, [r0, #0x40]
0043f6b8: vstr         s0, [r0, #0x48]
0043f6bc: strh.w       r6, [r0, #0x50]
0043f6c0: adds         r0, #0x60
0043f6c2: strd         r3, r6, [r4, #8]
0043f6c6: strh         r6, [r4, #0x14]
0043f6c8: strh         r6, [r4, #0x18]
0043f6ca: strh         r6, [r4, #0x1c]
0043f6cc: strh         r5, [r4, #0x20]
0043f6ce: str          r6, [r4, #0x2c]
0043f6d0: str          r5, [r4, #0x34]
0043f6d2: str          r5, [r4, #0x3c]
0043f6d4: str          r5, [r4, #0x44]
0043f6d6: str          r6, [r4, #0x4c]
0043f6d8: strd         r5, r5, [r4, #0x54]
0043f6dc: str          r5, [r4, #0x5c]
0043f6de: bl           #0x43e978
0043f6e2: add.w        r0, r4, #0xb40
0043f6e6: bl           #0x43e6fc
0043f6ea: movw         r3, #0x881c
0043f6ee: movt         r3, #0x5e
0043f6f2: mov          r0, r4
0043f6f4: str.w        r3, [r4, #0xbb0]
0043f6f8: movw         r3, #0x872c
0043f6fc: movt         r3, #0x5e
0043f700: str.w        r3, [r4, #0xbb4]
0043f704: movw         r3, #0x87cc
0043f708: movt         r3, #0x5e
0043f70c: strh.w       r6, [r4, #0xbbc]
0043f710: strh.w       r6, [r4, #0xbbe]
0043f714: str.w        r3, [r4, #0xbb8]
0043f718: movw         r3, #0x877c
0043f71c: movt         r3, #0x5e
0043f720: strh.w       r6, [r4, #0xbc0]
0043f724: strh.w       r6, [r4, #0xbc2]
0043f728: strh.w       r6, [r4, #0xbc4]
0043f72c: strh.w       r6, [r4, #0xbc6]
0043f730: strh.w       r6, [r4, #0xbc8]
0043f734: strh.w       r6, [r4, #0xbca]
0043f738: strh.w       r6, [r4, #0xbcc]
0043f73c: strb.w       r6, [r4, #0xbce]
0043f740: str.w        r3, [r4, #0xbd0]
0043f744: movw         r3, #0x87e0
0043f748: movt         r3, #0x5e
0043f74c: strh.w       r6, [r4, #0xbd4]
0043f750: strh.w       r6, [r4, #0xbd6]
0043f754: strh.w       r6, [r4, #0xbd8]
0043f758: strh.w       r6, [r4, #0xbda]
0043f75c: strb.w       r6, [r4, #0xbdc]
0043f760: str.w        r6, [r4, #0xbe0]
0043f764: str.w        r3, [r4, #0xbe4]
0043f768: str.w        r6, [r4, #0xbe8]
0043f76c: str.w        r6, [r4, #0xbec]
0043f770: str.w        r6, [r4, #0xbf0]
0043f774: str.w        r6, [r4, #0xbf4]
0043f778: str.w        r6, [r4, #0xbf8]
0043f77c: str.w        r6, [r4, #0xbfc]
0043f780: str.w        r6, [r4, #0xc00]
0043f784: str.w        r5, [r4, #0xc08]
0043f788: str.w        r5, [r4, #0xc0c]
0043f78c: pop.w        {r3, r4, r5, r6, fp, pc}
