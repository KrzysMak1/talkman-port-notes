100c488c: push.w       {fp, lr}
100c4890: mov          fp, sp
100c4892: ldr          r1, [r0, #0x24]
100c4894: cbnz         r1, #0x100c489e
100c4896: ldrd         r3, r2, [r0, #0x1c]
100c489a: mul          r1, r2, r3
100c489e: ldr          r3, [r0, #0x38]
100c48a0: cbnz         r3, #0x100c48aa
100c48a2: ldrd         r3, r2, [r0, #0x30]
100c48a6: mul          r3, r2, r3
100c48aa: add          r1, r3
100c48ac: ldr          r3, [r0, #0x4c]
100c48ae: cbnz         r3, #0x100c48b8
100c48b0: ldrd         r3, r2, [r0, #0x44]
100c48b4: mul          r3, r2, r3
100c48b8: adds         r0, r3, r1
100c48ba: pop.w        {fp, pc}
