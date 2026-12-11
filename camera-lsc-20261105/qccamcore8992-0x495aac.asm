00495aac: push.w       {fp, lr}
00495ab0: mov          fp, sp
00495ab2: mov          r2, r0
00495ab4: ldr          r3, [r2, #4]
00495ab6: cbnz         r3, #0x495aba
00495ab8: udf          #0xfc
00495aba: ldr          r3, [r2]
00495abc: movs         r1, #0
00495abe: mov          r0, r2
00495ac0: ldr          r3, [r3, #8]
00495ac2: blx          r3
00495ac4: pop.w        {fp, pc}
