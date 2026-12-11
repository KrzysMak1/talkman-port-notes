0048b4a4: push.w       {r4, r5, fp, lr}
0048b4a8: add.w        fp, sp, #8
0048b4ac: ldr          r4, [r0, #4]
0048b4ae: cmp.w        r1, #0x3e8
0048b4b2: ldr          r0, [r4, #0x14]
0048b4b4: ldrsh.w      r2, [r0, #0xe]
0048b4b8: bhi          #0x48b4f0
0048b4ba: ldr          r2, [r0, #4]
0048b4bc: ldrsh.w      r3, [r0, #0xc]
0048b4c0: adds         r5, r3, r2
0048b4c2: ldrsh.w      r3, [r0, #0x12]
0048b4c6: subs         r3, r3, r2
0048b4c8: subs         r0, r3, r5
0048b4ca: cmp          r0, #0
0048b4cc: bgt          #0x48b4dc
0048b4ce: ldr          r3, [r4, #0x10]
0048b4d0: mvn          r2, #0
0048b4d4: ldr          r3, [r3, #0x18]
0048b4d6: subs         r0, r2, r3
0048b4d8: pop.w        {r4, r5, fp, pc}
0048b4dc: ldr          r3, [pc, #0x1c] ; literal 0x10624dd3
0048b4de: mul          r1, r0, r1
0048b4e2: smull        r3, r2, r1, r3
0048b4e6: asrs         r3, r2, #6
0048b4e8: add.w        r3, r3, r3, lsr #31
0048b4ec: subs         r3, r0, r3
0048b4ee: adds         r2, r3, r5
0048b4f0: ldr          r3, [r4, #0x10]
0048b4f2: ldr          r3, [r3, #0x18]
0048b4f4: subs         r0, r2, r3
0048b4f6: pop.w        {r4, r5, fp, pc}
