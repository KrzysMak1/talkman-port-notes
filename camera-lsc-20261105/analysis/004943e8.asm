004943e8: push.w       {fp, lr}
004943ec: mov          fp, sp
004943ee: ldrb.w       r3, [r0, #0x2e4]
004943f2: movs         r1, #0
004943f4: mov          r2, r0
004943f6: strb.w       r3, [r0, #0x7f0]
004943fa: ldrb.w       r3, [r0, #0x314]
004943fe: str.w        r1, [r0, #0x800]
00494402: str.w        r1, [r0, #0x7fc]
00494406: str.w        r1, [r0, #0x808]
0049440a: str.w        r1, [r0, #0x804]
0049440e: str.w        r1, [r0, #0x810]
00494412: str.w        r1, [r0, #0x80c]
00494416: str.w        r1, [r0, #0x818]
0049441a: str.w        r1, [r0, #0x814]
0049441e: str.w        r1, [r0, #0x820]
00494422: str.w        r1, [r0, #0x81c]
00494426: cbz          r3, #0x494438
00494428: ldr.w        r3, [r0, #0x2a8]
0049442c: str.w        r3, [r0, #0x800]
00494430: ldr.w        r3, [r0, #0x2a4]
00494434: str.w        r3, [r0, #0x7fc]
00494438: ldrb.w       r3, [r2, #0x315]
0049443c: cbz          r3, #0x49444e
0049443e: ldr.w        r3, [r2, #0x2b0]
00494442: str.w        r3, [r2, #0x808]
00494446: ldr.w        r3, [r2, #0x2ac]
0049444a: str.w        r3, [r2, #0x804]
0049444e: ldrb.w       r3, [r2, #0x316]
00494452: cbz          r3, #0x494464
00494454: ldr.w        r3, [r2, #0x2b8]
00494458: str.w        r3, [r2, #0x810]
0049445c: ldr.w        r3, [r2, #0x2b4]
00494460: str.w        r3, [r2, #0x80c]
00494464: ldrb.w       r3, [r2, #0x317]
00494468: cbz          r3, #0x49447a
0049446a: ldr.w        r3, [r2, #0x2c0]
0049446e: str.w        r3, [r2, #0x818]
00494472: ldr.w        r3, [r2, #0x2bc]
00494476: str.w        r3, [r2, #0x814]
0049447a: ldrb.w       r3, [r2, #0x318]
0049447e: cbz          r3, #0x494490
00494480: ldr.w        r3, [r2, #0x2c8]
00494484: str.w        r3, [r2, #0x820]
00494488: ldr.w        r3, [r2, #0x2c4]
0049448c: str.w        r3, [r2, #0x81c]
00494490: ldr.w        r3, [r2, #0x29c]
00494494: vldr         d2, [pc, #0xf0]
00494498: str.w        r3, [r2, #0x7f4]
0049449c: ldrb.w       r3, [r2, #0x2a0]
004944a0: strb.w       r3, [r2, #0x7f8]
004944a4: ldr.w        r3, [r2, #0x2dc]
004944a8: str.w        r3, [r2, #0x834]
004944ac: ldr.w        r3, [r2, #0x2e0]
004944b0: str.w        r3, [r2, #0x838]
004944b4: ldr.w        r3, [r2, #0x12c]
004944b8: str.w        r3, [r2, #0x840]
004944bc: ldr.w        r3, [r2, #0x130]
004944c0: str.w        r3, [r2, #0x844]
004944c4: ldr.w        r3, [r2, #0x134]
004944c8: str.w        r3, [r2, #0x848]
004944cc: ldr.w        r3, [r2, #0x138]
004944d0: str.w        r3, [r2, #0x868]
004944d4: ldrh.w       r3, [r2, #0x15e]
004944d8: strh.w       r3, [r2, #0x88e]
004944dc: ldrh.w       r3, [r2, #0x160]
004944e0: strh.w       r3, [r2, #0x890]
004944e4: ldr.w        r3, [r2, #0x250]
004944e8: str.w        r3, [r2, #0x8a0]
004944ec: ldr.w        r3, [r2, #0x248]
004944f0: str.w        r3, [r2, #0x898]
004944f4: ldr.w        r3, [r2, #0x24c]
004944f8: str.w        r3, [r2, #0x89c]
004944fc: ldr          r3, [r2, #0x50]
004944fe: vmov         s0, r3
00494502: ldr          r3, [r2, #0x4c]
00494504: vcvt.f64.s32 d0, s0
00494508: vmul.f64     d1, d0, d2
0049450c: vmov         s0, r3
00494510: ldr          r3, [r2, #0x48]
00494512: vcvt.f64.s32 d0, s0
00494516: vmul.f64     d0, d0, d2
0049451a: vmul.f64     d1, d1, d0
0049451e: vmov         s0, r3
00494522: vcvt.f64.s32 d0, s0
00494526: vmul.f64     d0, d1, d0
0049452a: vcvt.u32.f64 s0, d0
0049452e: vmov         r3, s0
00494532: str.w        r3, [r2, #0x8a8]
00494536: ldrb.w       r3, [r2, #0x31c]
0049453a: cbz          r3, #0x49455e
0049453c: ldr.w        r3, [r2, #0x2cc]
00494540: str.w        r3, [r2, #0x824]
00494544: ldr.w        r3, [r2, #0x2d0]
00494548: str.w        r3, [r2, #0x828]
0049454c: ldr.w        r3, [r2, #0x2d8]
00494550: str.w        r3, [r2, #0x830]
00494554: ldr.w        r3, [r2, #0x2d4]
00494558: str.w        r3, [r2, #0x82c]
0049455c: b            #0x49456e
0049455e: str.w        r1, [r2, #0x824]
00494562: str.w        r1, [r2, #0x828]
00494566: str.w        r1, [r2, #0x830]
0049456a: str.w        r1, [r2, #0x82c]
0049456e: movw         r0, #0xf6a8
00494572: movt         r0, #0x57
00494576: add.w        r1, r2, #0x7f0
0049457a: bl           #0x442b80
0049457e: add.w        r0, r2, #0x7f0
00494582: pop.w        {fp, pc}
