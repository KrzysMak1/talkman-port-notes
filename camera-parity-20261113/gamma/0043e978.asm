0043e978: push.w       {r3, r4, r5, r6, fp, lr}
0043e97c: add.w        fp, sp, #0x10
0043e980: movw         r3, #0x8790
0043e984: movt         r3, #0x5e
0043e988: vldr         s0, [pc, #0xe8]
0043e98c: mov.w        r4, #0x100
0043e990: strd         r3, r4, [r0]
0043e994: movw         r3, #0x8808
0043e998: movt         r3, #0x5e
0043e99c: movs         r6, #0
0043e99e: mov.w        r2, #0x4000
0043e9a2: strd         r4, r4, [r0, #8]
0043e9a6: strd         r6, r6, [r0, #0x10]
0043e9aa: str          r6, [r0, #0x18]
0043e9ac: strb         r6, [r0, #0x1c]
0043e9ae: add.w        r1, r0, #0x648
0043e9b2: str.w        r3, [r0, #0x620]
0043e9b6: str.w        r2, [r0, #0x624]
0043e9ba: str.w        r6, [r0, #0x628]
0043e9be: str.w        r6, [r0, #0x62c]
0043e9c2: str.w        r6, [r0, #0x630]
0043e9c6: str.w        r2, [r0, #0x634]
0043e9ca: str.w        r6, [r0, #0x638]
0043e9ce: str.w        r6, [r0, #0x63c]
0043e9d2: str.w        r6, [r0, #0x640]
0043e9d6: str.w        r2, [r0, #0x644]
0043e9da: strd         r3, r2, [r1]
0043e9de: mvns         r5, r6
0043e9e0: movs         r3, #0x64
0043e9e2: strd         r6, r6, [r1, #8]
0043e9e6: strd         r6, r2, [r1, #0x10]
0043e9ea: strd         r6, r6, [r1, #0x18]
0043e9ee: strd         r6, r2, [r1, #0x20]
0043e9f2: vstr         s0, [r1, #0x68]
0043e9f6: vldr         s0, [pc, #0x78]
0043e9fa: str.w        r3, [r0, #0x684]
0043e9fe: movw         r3, #0x8754
0043ea02: movt         r3, #0x5e
0043ea06: addw         r2, r0, #0x6b4
0043ea0a: str.w        r5, [r0, #0x670]
0043ea0e: str.w        r4, [r0, #0x674]
0043ea12: str.w        r4, [r0, #0x678]
0043ea16: str.w        r4, [r0, #0x67c]
0043ea1a: str.w        r4, [r0, #0x680]
0043ea1e: str.w        r4, [r0, #0x688]
0043ea22: str.w        r4, [r0, #0x68c]
0043ea26: str.w        r4, [r0, #0x690]
0043ea2a: str.w        r4, [r0, #0x694]
0043ea2e: str.w        r4, [r0, #0x698]
0043ea32: str.w        r4, [r0, #0x69c]
0043ea36: str.w        r4, [r0, #0x6a0]
0043ea3a: str.w        r5, [r0, #0x6a4]
0043ea3e: str.w        r5, [r0, #0x6a8]
0043ea42: str.w        r5, [r0, #0x6ac]
0043ea46: str          r3, [r2]
0043ea48: strb         r5, [r2, #4]
0043ea4a: strb         r5, [r2, #5]
0043ea4c: vstr         s0, [r2, #8]
0043ea50: vstr         s0, [r2, #0xc]
0043ea54: vstr         s0, [r2, #0x10]
0043ea58: vstr         s0, [r2, #0x14]
0043ea5c: str.w        r6, [r0, #0x6cc]
0043ea60: str.w        r5, [r0, #0x6d0]
0043ea64: str.w        r5, [r0, #0x6d4]
0043ea68: strh.w       r4, [r0, #0xad8]
0043ea6c: pop.w        {r3, r4, r5, r6, fp, pc}
