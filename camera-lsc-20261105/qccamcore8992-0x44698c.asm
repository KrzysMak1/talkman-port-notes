0044698c: push.w       {r3, r4, r5, r6, fp, lr}
00446990: add.w        fp, sp, #0x10
00446994: mov          r5, r3
00446996: mov          r6, r2
00446998: mov          r4, r1
0044699a: cmp.w        r1, #0x100
0044699e: bhs          #0x4469a6
004469a0: ldr          r0, [pc, #0x30]
004469a2: pop.w        {r3, r4, r5, r6, fp, pc}
004469a6: ldr          r3, [r0, #4]
004469a8: cbnz         r3, #0x4469b0
004469aa: ldr          r0, [pc, #0x24]
004469ac: pop.w        {r3, r4, r5, r6, fp, pc}
004469b0: movw         r3, #0x9fc0
004469b4: movt         r3, #0x60
004469b8: ldr          r3, [r3]
004469ba: cbnz         r3, #0x4469c2
004469bc: ldr          r0, [pc, #0x10]
004469be: pop.w        {r3, r4, r5, r6, fp, pc}
004469c2: mov          r2, r5
004469c4: mov          r1, r6
004469c6: mov          r0, r4
004469c8: bl           #0x459618
004469cc: pop.w        {r3, r4, r5, r6, fp, pc}
