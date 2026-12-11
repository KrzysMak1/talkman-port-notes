00451778: push.w       {r3, r4, r5, r6, fp, lr}
0045177c: add.w        fp, sp, #0x10
00451780: movw         r3, #0x922c
00451784: movt         r3, #0x5e
00451788: mov          r4, r0
0045178a: movs         r6, #0
0045178c: strd         r3, r6, [r4]
00451790: movw         r3, #0x9164
00451794: movt         r3, #0x5e
00451798: strd         r6, r6, [r4, #8]
0045179c: strd         r6, r6, [r4, #0x10]
004517a0: strd         r6, r6, [r4, #0x18]
004517a4: strd         r6, r6, [r4, #0x20]
004517a8: strd         r6, r6, [r4, #0x28]
004517ac: strd         r6, r6, [r4, #0x30]
004517b0: strd         r3, r6, [r4, #0x38]
004517b4: strd         r6, r6, [r4, #0x40]
004517b8: adds         r0, #0x48
004517ba: bl           #0x451640
004517be: mvns         r5, r6
004517c0: strd         r6, r5, [r4, #0x164]
004517c4: add.w        r0, r4, #0x16c
004517c8: bl           #0x4514a4
004517cc: vldr         s0, [pc, #0x6c]
004517d0: movw         r3, #0x8ad8
004517d4: movt         r3, #0x5e
004517d8: strd         r5, r5, [r4, #0x308]
004517dc: strd         r5, r5, [r4, #0x310]
004517e0: strd         r5, r5, [r4, #0x318]
004517e4: strd         r6, r3, [r4, #0x320]
004517e8: vstr         s0, [r4, #0x330]
004517ec: vstr         s0, [r4, #0x334]
004517f0: vstr         s0, [r4, #0x338]
004517f4: vstr         s0, [r4, #0x33c]
004517f8: vstr         s0, [r4, #0x348]
004517fc: vldr         s0, [pc, #0x38]
00451800: movw         r3, #0x934c
00451804: movt         r3, #0x5e
00451808: str.w        r6, [r4, #0x328]
0045180c: strb.w       r6, [r4, #0x32c]
00451810: strb.w       r6, [r4, #0x32d]
00451814: strd         r6, r6, [r4, #0x340]
00451818: strb.w       r6, [r4, #0x350]
0045181c: vstr         s0, [r4, #0x358]
00451820: vstr         s0, [r4, #0x35c]
00451824: str.w        r3, [r4, #0x354]
00451828: str.w        r6, [r4, #0x34c]
0045182c: str          r6, [r4, #0x48]
0045182e: str.w        r6, [r4, #0x164]
00451832: mov          r0, r4
00451834: pop.w        {r3, r4, r5, r6, fp, pc}
00451838: movs         r0, r0
0045183a: subs         r7, #0x80
0045183c: movs         r0, r0
0045183e: movs         r0, r0
00451840: push.w       {r4, r5, fp, lr}
00451844: add.w        fp, sp, #8
00451848: mov          r4, r1
0045184a: mov          r5, r0
0045184c: bl           #0x451950
00451850: tst.w        r4, #1
00451854: mov          r0, r5
00451856: beq          #0x451862
00451858: bl           #0x402260
0045185c: mov          r0, r5
0045185e: pop.w        {r4, r5, fp, pc}
00451862: pop.w        {r4, r5, fp, pc}
00451866: movs         r0, r0
