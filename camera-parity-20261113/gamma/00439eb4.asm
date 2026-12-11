00439eb4: push.w       {fp, lr}
00439eb8: mov          fp, sp
00439eba: add.w        r3, r0, #8
00439ebe: cbnz         r0, #0x439ec2
00439ec0: movs         r3, #0
00439ec2: str          r3, [r1]
00439ec4: movs         r0, #0
00439ec6: pop.w        {fp, pc}
