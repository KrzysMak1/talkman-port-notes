00495ac8: push.w       {fp, lr}
00495acc: mov          fp, sp
00495ace: mov          r2, r0
00495ad0: ldr          r3, [r2, #4]
00495ad2: cbnz         r3, #0x495ad6
00495ad4: udf          #0xfc
00495ad6: ldr          r3, [r2, #4]
00495ad8: mov          r0, r2
00495ada: subs         r1, r3, #1
00495adc: ldr          r3, [r2]
00495ade: ldr          r3, [r3, #8]
00495ae0: blx          r3
00495ae2: pop.w        {fp, pc}
