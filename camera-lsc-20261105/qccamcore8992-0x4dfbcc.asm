004dfbcc: push.w       {fp, lr}
004dfbd0: mov          fp, sp
004dfbd2: ldr          r3, [r0, #4]
004dfbd4: cmp          r1, r3
004dfbd6: blo          #0x4dfbda
004dfbd8: udf          #0xfc
004dfbda: ldr          r3, [r0, #0x38]
004dfbdc: add.w        r0, r3, r1, lsl #3
004dfbe0: pop.w        {fp, pc}
