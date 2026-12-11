00495a7c: push.w       {fp, lr}
00495a80: mov          fp, sp
00495a82: ldr          r3, [r0, #4]
00495a84: cbnz         r3, #0x495a8c
00495a86: movs         r0, #1
00495a88: pop.w        {fp, pc}
00495a8c: movs         r0, #0
00495a8e: pop.w        {fp, pc}
