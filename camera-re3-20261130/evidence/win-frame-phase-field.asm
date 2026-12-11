00456620: adds     r0, #0xb8
00456622: movw     r3, #0x9318
00456626: movt     r3, #0x5e ; =005e9318 .rdata:005e9318
0045662a: movs     r2, #1
0045662c: str.w    r2, [r4, #0xbc]
00456630: strb.w   r5, [r4, #0xc0]
00456634: strd     r5, r5, [r4, #0xc4]
00456638: strd     r5, r5, [r4, #0xcc]
0045663c: strd     r5, r5, [r4, #0xd4]
00456640: strd     r5, r5, [r4, #0xdc]
00456644: strd     r5, r5, [r4, #0xe4]
00456648: str.w    r5, [r4, #0xec]
0045664c: strb.w   r5, [r4, #0xf0]
00456650: strd     r3, r2, [r4, #0xf4]
00456654: movw     r3, #0xa20c
00456658: movt     r3, #0x5e ; =005ea20c .rdata:005ea20c
0045665c: strd     r2, r3, [r4, #0xfc]
00456660: movw     r3, #0xa20c
00456664: movt     r3, #0x5e ; =005ea20c .rdata:005ea20c
00456668: strd     r5, r5, [r4, #0x104]
0045666c: strd     r3, r5, [r4, #0x10c]
00456670: str.w    r5, [r4, #0x114]
00456674: add.w    r0, r4, #0x11c
00456678: strb.w   r5, [r4, #0x118]
0045667c: strb.w   r5, [r4, #0x119]
00456680: bl       #0x453d48
00456684: movw     r3, #0x9304
00456688: movt     r3, #0x5e ; =005e9304 .rdata:005e9304
0045668c: vldr     s0, [pc, #0x98]
00456690: strd     r3, r5, [r4, #0x16c]
00456694: movw     r3, #0x9264
00456698: movt     r3, #0x5e ; =005e9264 .rdata:005e9264
0045669c: strb.w   r5, [r4, #0x174]
004566a0: strb.w   r5, [r4, #0x17c]
004566a4: str.w    r3, [r4, #0x178]
004566a8: movw     r3, #0x92f0
004566ac: movt     r3, #0x5e ; =005e92f0 .rdata:005e92f0
004566b0: vstr     s0, [r4, #0x180]
004566b4: vstr     s0, [r4, #0x184]
004566b8: vstr     s0, [r4, #0x188]
004566bc: strb.w   r5, [r4, #0x18c]
004566c0: vstr     s0, [r4, #0x190]
004566c4: vstr     s0, [r4, #0x194]
004566c8: vstr     s0, [r4, #0x198]
004566cc: strb.w   r5, [r4, #0x19c]
004566d0: vstr     s0, [r4, #0x1a0]
004566d4: vstr     s0, [r4, #0x1a4]
004566d8: vstr     s0, [r4, #0x1a8]
004566dc: strd     r1, r1, [r4, #0x1ac]
004566e0: strd     r1, r3, [r4, #0x1b4]
004566e4: strd     r5, r5, [r4, #0x1bc]
004566e8: strd     r5, r5, [r4, #0x1c4]
004566ec: str.w    r5, [r4, #0x1cc]
004566f0: movw     r3, #0x9278
004566f4: movt     r3, #0x5e ; =005e9278 .rdata:005e9278
004566f8: strd     r5, r5, [r4, #0x1d0]
004566fc: str.w    r5, [r4, #0x1d8]
