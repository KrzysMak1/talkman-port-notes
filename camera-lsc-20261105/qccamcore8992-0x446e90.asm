00446e90: push.w       {r3, r4, fp, lr}
00446e94: add.w        fp, sp, #8
00446e98: mov          r4, r2
00446e9a: ldr          r2, [r0, #8]
00446e9c: ldr          r3, [r2, #0xc]
00446e9e: cbnz         r3, #0x446ebc
00446ea0: ldrb         r0, [r4, #0x14]
00446ea2: ldr          r3, [r4, #4]
00446ea4: mul          r0, r0, r3
00446ea8: ldr          r3, [r4]
00446eaa: mul          r3, r0, r3
00446eae: lsrs         r3, r3, #3
00446eb0: add.w        r3, r3, #0x400000
00446eb4: movs         r0, #0
00446eb6: str          r3, [r1]
00446eb8: pop.w        {r3, r4, fp, pc}
00446ebc: cmp          r3, #1
00446ebe: bne          #0x446ece
00446ec0: ldr          r0, [r2, #4]
00446ec2: mov          r2, r1
00446ec4: mov          r1, r4
00446ec6: bl           #0x4a0078
00446eca: pop.w        {r3, r4, fp, pc}
00446ece: ldrb         r2, [r4, #0x14]
00446ed0: ldr          r3, [r4, #4]
00446ed2: mul          r2, r2, r3
00446ed6: ldr          r3, [r4]
00446ed8: mul          r3, r2, r3
00446edc: lsrs         r3, r3, #3
00446ede: movs         r0, #0
00446ee0: str          r3, [r1]
00446ee2: pop.w        {r3, r4, fp, pc}
