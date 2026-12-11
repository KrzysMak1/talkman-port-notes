00446ee8: push.w       {r4, r5, fp, lr}
00446eec: add.w        fp, sp, #8
00446ef0: mov          r4, r0
00446ef2: adds         r0, #0x20
00446ef4: mov.w        r2, #0x308
00446ef8: mov          r5, r1
00446efa: bl           #0x4010e0
00446efe: movs         r3, #1
00446f00: ldr          r0, [r4, #8]
00446f02: strb.w       r3, [r4, #0x328]
00446f06: mov          r1, r5
00446f08: pop.w        {r4, r5, fp, lr}
00446f0c: b.w          #0x459a8c
