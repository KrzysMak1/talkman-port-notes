101e28f8: push.w       {r3, r4, r5, r6, fp, lr}
101e28fc: add.w        fp, sp, #0x10
101e2900: vpush        {d8}
101e2904: movw         r3, #0xcc00
101e2908: movt         r3, #0x1024
101e290c: mov          r4, r0
101e290e: movs         r6, #0
101e2910: strd         r3, r6, [r4]
101e2914: strd         r3, r6, [r4, #0x20]
101e2918: strd         r3, r6, [r4, #0x40]
101e291c: movw         r3, #0xcb20
101e2920: movt         r3, #0x1024
101e2924: mvns         r5, r6
101e2926: movs         r2, #0x64
101e2928: str          r6, [r4, #8]
101e292a: strh         r6, [r4, #0xc]
101e292c: strh         r6, [r4, #0xe]
101e292e: strh         r6, [r4, #0x10]
101e2930: strh         r6, [r4, #0x12]
101e2932: strd         r5, r5, [r4, #0x14]
101e2936: str          r2, [r4, #0x1c]
101e2938: str          r6, [r4, #0x28]
101e293a: strh         r6, [r4, #0x2c]
101e293c: strh         r6, [r4, #0x2e]
101e293e: strh         r6, [r4, #0x30]
101e2940: strh         r6, [r4, #0x32]
101e2942: strd         r5, r5, [r4, #0x34]
101e2946: str          r2, [r4, #0x3c]
101e2948: str          r6, [r4, #0x48]
101e294a: strh.w       r6, [r0, #0x4c]
101e294e: strh.w       r6, [r0, #0x4e]
101e2952: strh.w       r6, [r0, #0x50]
101e2956: strh.w       r6, [r0, #0x52]
101e295a: strd         r5, r5, [r4, #0x54]
101e295e: strd         r2, r3, [r4, #0x5c]
101e2962: movw         r3, #0xca24
101e2966: movt         r3, #0x1024
101e296a: vldr         s17, [pc, #0x118]
101e296e: vldr         s16, [pc, #0x110]
101e2972: strh.w       r5, [r0, #0x64]
101e2976: strh.w       r5, [r0, #0x66]
101e297a: strh.w       r5, [r0, #0x68]
101e297e: strh.w       r5, [r0, #0x6a]
101e2982: strd         r6, r3, [r4, #0x6c]
101e2986: movw         r3, #0xce08
101e298a: movt         r3, #0x1024
101e298e: vstr         s17, [r0, #0x74]
101e2992: vstr         s17, [r0, #0x78]
101e2996: vstr         s16, [r0, #0x7c]
101e299a: vstr         s16, [r0, #0x80]
101e299e: vstr         s16, [r0, #0x84]
101e29a2: strd         r3, r6, [r0, #0x88]
101e29a6: movw         r3, #0xcf40
101e29aa: movt         r3, #0x1024
101e29ae: strb.w       r6, [r0, #0x90]
101e29b2: strb.w       r6, [r0, #0x91]
101e29b6: vstr         s17, [r0, #0x94]
101e29ba: vstr         s17, [r0, #0x98]
101e29be: vstr         s17, [r0, #0x9c]
101e29c2: vstr         s17, [r0, #0xa0]
101e29c6: strd         r6, r6, [r0, #0xa4]
101e29ca: vstr         s17, [r0, #0xac]
101e29ce: str.w        r3, [r0, #0xb0]
101e29d2: movw         r3, #0x10c
101e29d6: movt         r3, #0x102d
101e29da: strb.w       r6, [r0, #0xb4]
101e29de: strb.w       r6, [r0, #0xb5]
101e29e2: strb.w       r6, [r0, #0xb6]
101e29e6: strb.w       r6, [r0, #0xb7]
101e29ea: strh.w       r6, [r0, #0xb8]
101e29ee: strh.w       r6, [r0, #0xba]
101e29f2: strh.w       r6, [r0, #0xbc]
101e29f6: strh.w       r6, [r0, #0xbe]
101e29fa: strd         r6, r6, [r0, #0xc0]
101e29fe: strd         r6, r6, [r0, #0xdc]
101e2a02: str.w        r3, [r0, #0xe4]
101e2a06: movw         r3, #0xf8
101e2a0a: movt         r3, #0x102d
101e2a0e: str.w        r3, [r0, #0xec]
101e2a12: movw         r3, #0xe4
101e2a16: movt         r3, #0x102d
101e2a1a: strd         r6, r3, [r0, #0xf0]
101e2a1e: movw         r3, #0xd0
101e2a22: movt         r3, #0x102d
101e2a26: str.w        r3, [r0, #0xfc]
101e2a2a: strb.w       r6, [r0, #0x108]
101e2a2e: strd         r6, r6, [r0, #0x134]
101e2a32: add.w        r0, r0, #0x10c
101e2a36: bl           #0x101ea9cc
101e2a3a: str.w        r6, [r4, #0x13c]
101e2a3e: strb.w       r6, [r4, #0x140]
101e2a42: strb.w       r6, [r4, #0x141]
101e2a46: strd         r6, r5, [r4, #0x144]
101e2a4a: strb.w       r6, [r4, #0x14c]
101e2a4e: strb.w       r6, [r4, #0x14d]
101e2a52: strd         r6, r6, [r4, #0x150]
101e2a56: str.w        r6, [r4, #0xe8]
101e2a5a: str.w        r6, [r4, #0xf0]
101e2a5e: str.w        r6, [r4, #0xf8]
101e2a62: strd         r6, r6, [r4, #0x100]
101e2a66: vstr         s17, [r4, #0x74]
101e2a6a: vstr         s17, [r4, #0x78]
101e2a6e: vstr         s16, [r4, #0x80]
101e2a72: vstr         s16, [r4, #0x7c]
101e2a76: mov          r0, r4
101e2a78: vpop         {d8}
101e2a7c: pop.w        {r3, r4, r5, r6, fp, pc}
