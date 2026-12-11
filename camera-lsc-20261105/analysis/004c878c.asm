004c878c: push.w       {r3, r4, r5, r6, r7, r8, sb, sl, fp, lr}
004c8790: add.w        fp, sp, #0x20
004c8794: mov          r4, r1
004c8796: movw         r3, #0x1af
004c879a: str          r3, [r4]
004c879c: movs         r3, #0xff
004c879e: strb         r3, [r4, #4]
004c87a0: movs         r3, #0x1e
004c87a2: strb         r3, [r4, #5]
004c87a4: movs         r3, #0x46
004c87a6: strb         r3, [r4, #6]
004c87a8: movs         r3, #2
004c87aa: strb         r3, [r4, #8]
004c87ac: movs         r3, #8
004c87ae: strb         r3, [r4, #0xa]
004c87b0: movs         r3, #0x38
004c87b2: strb         r3, [r4, #0xc]
004c87b4: movs         r3, #4
004c87b6: strb         r3, [r4, #0xe]
004c87b8: strb         r3, [r4, #0x10]
004c87ba: movs         r3, #0x10
004c87bc: strb         r3, [r4, #0x11]
004c87be: movs         r3, #0x2d
004c87c0: strb.w       r3, [r1, #0x31]
004c87c4: movs         r3, #0xdc
004c87c6: strb.w       r3, [r1, #0x35]
004c87ca: strb.w       r3, [r1, #0x34]
004c87ce: movs         r3, #0xcc
004c87d0: str          r3, [r4, #0x38]
004c87d2: movs         r3, #0xc0
004c87d4: str          r3, [r4, #0x40]
004c87d6: movs         r3, #0x41
004c87d8: vldr         d1, [pc, #0x240]
004c87dc: vldr         d0, [pc, #0x234]
004c87e0: str          r3, [r4, #0x44]
004c87e2: movs         r3, #0xd9
004c87e4: movs         r2, #0x19
004c87e6: str          r3, [r4, #0x4c]
004c87e8: movs         r3, #0x32
004c87ea: mov.w        r8, #0x78
004c87ee: mov.w        sb, #0xf
004c87f2: strb         r2, [r4, #0xf]
004c87f4: mov.w        sl, #0x40
004c87f8: strb.w       r2, [r1, #0x32]
004c87fc: mov.w        lr, #0x60
004c8800: movs         r6, #0xaa
004c8802: movs         r2, #0x14
004c8804: str          r3, [r4, #0x50]
004c8806: strb.w       r8, [r1, #7]
004c880a: strb.w       sb, [r1, #0xb]
004c880e: vstr         d1, [r1, #0x18]
004c8812: vstr         d1, [r1, #0x20]
004c8816: vstr         d0, [r1, #0x28]
004c881a: strb.w       sl, [r1, #0x30]
004c881e: strb.w       lr, [r1, #0x33]
004c8822: strb.w       r6, [r1, #0x36]
004c8826: strb.w       sl, [r1, #0x37]
004c882a: movs         r3, #0x96
004c882c: movs         r5, #0xa
004c882e: movs         r1, #0x50
004c8830: str          r2, [r4, #0x48]
004c8832: movs         r7, #0x64
004c8834: strb.w       r2, [r4, #0x58]
004c8838: strb.w       r2, [r4, #0x5a]
004c883c: movs         r2, #0
004c883e: strb.w       sb, [r4, #0x59]
004c8842: strb.w       r2, [r4, #0x5b]
004c8846: strb.w       r2, [r4, #0x5c]
004c884a: strb.w       r2, [r4, #0x5d]
004c884e: strb.w       r2, [r4, #0x5e]
004c8852: strb.w       r2, [r4, #0x5f]
004c8856: strb.w       r2, [r4, #0x60]
004c885a: strb         r5, [r4, #9]
004c885c: strb         r5, [r4, #0xd]
004c885e: str          r1, [r4, #0x3c]
004c8860: strb.w       sl, [r4, #0x54]
004c8864: strb.w       r7, [r4, #0x55]
004c8868: strb.w       r3, [r4, #0x56]
004c886c: strb.w       r5, [r4, #0x57]
004c8870: vstr         d1, [r4, #0x68]
004c8874: vstr         d1, [r4, #0x70]
004c8878: vstr         d0, [r4, #0x78]
004c887c: mov.w        sb, #0x80
004c8880: movs         r3, #0xff
004c8882: strb.w       r3, [r4, #0x85]
004c8886: adds         r3, #0x55
004c8888: str.w        r3, [r4, #0x8c]
004c888c: movs         r3, #0x82
004c888e: str.w        r3, [r4, #0x90]
004c8892: movw         r3, #0x127
004c8896: strd         r3, r7, [r4, #0x94]
004c889a: movs         r3, #0xfa
004c889c: strd         r8, r3, [r4, #0x9c]
004c88a0: movs         r3, #2
004c88a2: strb.w       r3, [r4, #0xa7]
004c88a6: strb.w       r3, [r4, #0xa8]
004c88aa: movs         r3, #5
004c88ac: strb.w       r3, [r4, #0xa9]
004c88b0: strb.w       r3, [r4, #0xaa]
004c88b4: strb.w       r1, [r4, #0xa6]
004c88b8: movs         r3, #0x20
004c88ba: movs         r1, #8
004c88bc: strb.w       r3, [r4, #0xac]
004c88c0: strb.w       r3, [r4, #0xae]
004c88c4: strb.w       r2, [r4, #0x86]
004c88c8: strb.w       r2, [r4, #0xa4]
004c88cc: strb.w       r1, [r4, #0xad]
004c88d0: strb.w       r1, [r4, #0xaf]
004c88d4: strb.w       lr, [r4, #0xd3]
004c88d8: strb.w       r6, [r4, #0xd6]
004c88dc: movs         r3, #0x19
004c88de: movs         r5, #0x8c
004c88e0: movs         r2, #0x28
004c88e2: mov.w        r8, #0x2d
004c88e6: mov.w        lr, #0xdc
004c88ea: mov.w        r1, #0x100
004c88ee: movs         r6, #0
004c88f0: strb.w       r3, [r4, #0xb0]
004c88f4: strb.w       r3, [r4, #0xd2]
004c88f8: strb.w       sb, [r4, #0x80]
004c88fc: strb.w       sb, [r4, #0x81]
004c8900: strb.w       sb, [r4, #0x82]
004c8904: strb.w       sb, [r4, #0x83]
004c8908: strb.w       sb, [r4, #0x84]
004c890c: strb.w       sb, [r4, #0x87]
004c8910: str.w        r5, [r4, #0x88]
004c8914: strb.w       r2, [r4, #0xa5]
004c8918: strb.w       sl, [r4, #0xab]
004c891c: vstr         d1, [r4, #0xb8]
004c8920: vstr         d1, [r4, #0xc0]
004c8924: vstr         d0, [r4, #0xc8]
004c8928: strb.w       sl, [r4, #0xd0]
004c892c: strb.w       r8, [r4, #0xd1]
004c8930: strb.w       lr, [r4, #0xd5]
004c8934: strb.w       lr, [r4, #0xd4]
004c8938: strb.w       sl, [r4, #0xd7]
004c893c: strd         r1, r6, [r4, #0xd8]
004c8940: strd         r1, r6, [r4, #0xe0]
004c8944: strd         r6, r1, [r4, #0xe8]
004c8948: str.w        r6, [r4, #0xf0]
004c894c: strb.w       r5, [r4, #0xf4]
004c8950: strb.w       r8, [r4, #0xf5]
004c8954: strb.w       r2, [r4, #0xf6]
004c8958: movs         r3, #1
004c895a: strb.w       r6, [r4, #0xf7]
004c895e: strb.w       r3, [r4, #0xf8]
004c8962: mov.w        r8, #0xff
004c8966: strb.w       r3, [r4, #0xf9]
004c896a: movs         r2, #0xa
004c896c: strb.w       r8, [r4, #0xfa]
004c8970: strd         r2, r7, [r4, #0xfc]
004c8974: str.w        r3, [r4, #0x104]
004c8978: movs         r5, #0x96
004c897a: movs         r3, #4
004c897c: strd         r5, r3, [r4, #0x108]
004c8980: movs         r3, #8
004c8982: str.w        r3, [r4, #0x110]
004c8986: movs         r2, #0x94
004c8988: movs         r3, #0x9a
004c898a: strb.w       r2, [r4, #0x114]
004c898e: strb.w       r3, [r4, #0x115]
004c8992: movs         r3, #0xf
004c8994: strb.w       r2, [r4, #0x116]
004c8998: strb.w       r3, [r4, #0x117]
004c899c: strb.w       lr, [r4, #0x118]
004c89a0: mov.w        r2, #0x180
004c89a4: strb.w       r5, [r4, #0x119]
004c89a8: mov.w        r3, #0x166
004c89ac: strd         r2, r3, [r4, #0x11c]
004c89b0: movs         r3, #0xe6
004c89b2: str.w        r3, [r4, #0x124]
004c89b6: adds         r3, #0x4d
004c89b8: str.w        r3, [r4, #0x128]
004c89bc: movs         r3, #0xcc
004c89be: str.w        r3, [r4, #0x12c]
004c89c2: mov.w        r3, #0x200
004c89c6: str.w        r3, [r4, #0x130]
004c89ca: movs         r3, #0xc0
004c89cc: strd         r3, r2, [r4, #0x134]
004c89d0: strd         sb, r1, [r4, #0x13c]
004c89d4: strd         r1, r1, [r4, #0x144]
004c89d8: mov.w        r3, #0x1a6
004c89dc: strd         r1, r3, [r4, #0x14c]
004c89e0: movs         r3, #0x33
004c89e2: str.w        r3, [r4, #0x154]
004c89e6: movs         r3, #0xbf
004c89e8: strb.w       r3, [r4, #0x158]
004c89ec: strb.w       r3, [r4, #0x159]
004c89f0: movs         r3, #0xc
004c89f2: strb.w       r3, [r4, #0x15a]
004c89f6: movs         r3, #2
004c89f8: strb.w       r8, [r4, #0x15b]
004c89fc: strb.w       r3, [r4, #0x15c]
004c8a00: addw         r2, r0, #0xad8
004c8a04: mov          r1, r4
004c8a06: strb.w       r6, [r4, #0x15d]
004c8a0a: bl           #0x4c8cf4
004c8a0e: pop.w        {r3, r4, r5, r6, r7, r8, sb, sl, fp, pc}
