100c1130: push         {r0, r1, r2, r3}
100c1132: push.w       {r1, r2, r3, r4, fp, lr}
100c1136: add.w        fp, sp, #0x10
100c113a: ldr          r4, [r0, #4]
100c113c: ldr          r1, [sp, #0x28]
100c113e: mov          r0, r4
100c1140: ldr          r4, [r4]
100c1142: str          r1, [sp]
100c1144: add          r1, sp, #0x1c
100c1146: ldr.w        r4, [r4, #0x124]
100c114a: blx          r4
100c114c: pop.w        {r1, r2, r3, r4, fp}
100c1150: ldr          pc, [sp], #0x14
