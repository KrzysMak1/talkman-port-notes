0048f6bc: push.w       {r3, r4, fp, lr}
0048f6c0: add.w        fp, sp, #8
0048f6c4: vldr         s0, [pc, #0x178]
0048f6c8: movs         r3, #7
0048f6ca: strh         r3, [r0]
0048f6cc: movs         r1, #0
0048f6ce: add.w        r3, r0, #0x5a
0048f6d2: vstr         s0, [r0, #4]
0048f6d6: vstr         s0, [r0, #8]
0048f6da: vstr         s0, [r0, #0xc]
0048f6de: vstr         s0, [r0, #0x10]
0048f6e2: vstr         s0, [r0, #0x14]
0048f6e6: vstr         s0, [r0, #0x18]
0048f6ea: vstr         s0, [r0, #0x1c]
0048f6ee: vstr         s0, [r0, #0x20]
0048f6f2: vstr         s0, [r0, #0x24]
0048f6f6: vstr         s0, [r0, #0x28]
0048f6fa: strd         r1, r1, [r0, #0x2c]
0048f6fe: strd         r1, r1, [r0, #0x34]
0048f702: strd         r1, r1, [r0, #0x3c]
0048f706: strd         r1, r1, [r0, #0x44]
0048f70a: strd         r1, r1, [r0, #0x4c]
0048f70e: strb.w       r1, [r0, #0x54]
0048f712: strb.w       r1, [r0, #0x55]
0048f716: strb.w       r1, [r0, #0x56]
0048f71a: strb.w       r1, [r0, #0x57]
0048f71e: strb.w       r1, [r0, #0x58]
0048f722: strb.w       r1, [r0, #0x59]
0048f726: movs         r4, #0
0048f728: add.w        r2, r3, #0xa
0048f72c: strb         r4, [r3], #1
0048f730: cmp          r3, r2
0048f732: bne          #0x48f72c
0048f734: mov          r3, r0
0048f736: movs         r2, #0x1c
0048f738: strb.w       r1, [r3, #0x64]
0048f73c: strb.w       r1, [r3, #0x80]
0048f740: strb.w       r1, [r3, #0x9c]
0048f744: strb.w       r1, [r3, #0xb8]
0048f748: adds         r3, r3, #1
0048f74a: subs         r2, r2, #1
0048f74c: bne          #0x48f738
0048f74e: add.w        r3, r0, #0xd4
0048f752: add.w        r2, r3, #0x6c
0048f756: movs         r1, #0
0048f758: str          r1, [r3], #4
0048f75c: cmp          r3, r2
0048f75e: bne          #0x48f758
0048f760: vldr         s0, [pc, #0xd8]
0048f764: mvn          r3, #0
0048f768: strd         r3, r3, [r0, #0x140]
0048f76c: strd         r3, r3, [r0, #0x14c]
0048f770: vstr         s0, [r0, #0x148]
0048f774: strd         r3, r3, [r0, #0x154]
0048f778: strd         r3, r3, [r0, #0x15c]
0048f77c: strd         r3, r3, [r0, #0x164]
0048f780: strd         r3, r3, [r0, #0x16c]
0048f784: strd         r3, r3, [r0, #0x174]
0048f788: strd         r3, r3, [r0, #0x17c]
0048f78c: strd         r3, r3, [r0, #0x184]
0048f790: strd         r3, r3, [r0, #0x18c]
0048f794: strd         r3, r3, [r0, #0x194]
0048f798: strd         r3, r3, [r0, #0x19c]
0048f79c: strd         r3, r3, [r0, #0x1a4]
0048f7a0: strd         r3, r3, [r0, #0x1ac]
0048f7a4: strd         r3, r3, [r0, #0x1b4]
0048f7a8: strd         r3, r3, [r0, #0x1bc]
0048f7ac: strd         r3, r3, [r0, #0x1c4]
0048f7b0: strd         r3, r3, [r0, #0x1cc]
0048f7b4: strd         r3, r3, [r0, #0x1d4]
0048f7b8: strd         r3, r3, [r0, #0x1dc]
0048f7bc: strd         r3, r3, [r0, #0x1e4]
0048f7c0: strd         r3, r3, [r0, #0x1ec]
0048f7c4: strd         r3, r3, [r0, #0x1f4]
0048f7c8: strd         r3, r3, [r0, #0x1fc]
0048f7cc: strd         r3, r3, [r0, #0x204]
0048f7d0: strd         r3, r3, [r0, #0x20c]
0048f7d4: strd         r3, r3, [r0, #0x214]
0048f7d8: strd         r3, r3, [r0, #0x21c]
0048f7dc: strd         r3, r3, [r0, #0x224]
0048f7e0: strd         r3, r3, [r0, #0x22c]
0048f7e4: strd         r3, r3, [r0, #0x234]
0048f7e8: strd         r3, r3, [r0, #0x23c]
0048f7ec: strd         r3, r3, [r0, #0x244]
0048f7f0: strd         r3, r3, [r0, #0x24c]
0048f7f4: strd         r3, r3, [r0, #0x254]
0048f7f8: strd         r3, r3, [r0, #0x25c]
0048f7fc: strd         r3, r3, [r0, #0x264]
0048f800: strd         r3, r3, [r0, #0x26c]
0048f804: strd         r3, r3, [r0, #0x274]
0048f808: strd         r3, r3, [r0, #0x27c]
0048f80c: strd         r3, r3, [r0, #0x284]
0048f810: strd         r3, r3, [r0, #0x28c]
0048f814: strd         r3, r3, [r0, #0x294]
0048f818: strd         r3, r3, [r0, #0x29c]
0048f81c: strd         r3, r3, [r0, #0x2a4]
0048f820: strd         r3, r3, [r0, #0x2ac]
0048f824: strd         r3, r3, [r0, #0x2b4]
0048f828: strd         r3, r3, [r0, #0x2bc]
0048f82c: strd         r3, r3, [r0, #0x2c4]
0048f830: strd         r3, r3, [r0, #0x2cc]
0048f834: str.w        r3, [r0, #0x2d4]
0048f838: pop.w        {r3, r4, fp, pc}
