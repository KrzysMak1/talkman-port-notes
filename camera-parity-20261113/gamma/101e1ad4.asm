101e1ad4: push.w       {r4, r5, fp, lr}
101e1ad8: add.w        fp, sp, #8
101e1adc: ldr          r4, [r0, #4]
101e1ade: mov          r5, r3
101e1ae0: cbnz         r4, #0x101e1aec
101e1ae2: movs         r3, #1
101e1ae4: movs         r0, #0
101e1ae6: str          r3, [r1]
101e1ae8: pop.w        {r4, r5, fp, pc}
101e1aec: cmp          r4, r2
101e1aee: bne          #0x101e1b00
101e1af0: ldrb         r3, [r0, #8]
101e1af2: cmp          r3, r5
101e1af4: bne          #0x101e1b00
101e1af6: movs         r3, #2
101e1af8: movs         r0, #0
101e1afa: str          r3, [r1]
101e1afc: pop.w        {r4, r5, fp, pc}
101e1b00: movs         r3, #3
101e1b02: movs         r0, #0
101e1b04: str          r3, [r1]
101e1b06: pop.w        {r4, r5, fp, pc}
