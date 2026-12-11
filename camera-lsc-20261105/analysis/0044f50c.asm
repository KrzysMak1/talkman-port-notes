0044f50c: push.w       {r4, r5, r6, r7, fp, lr}
0044f510: add.w        fp, sp, #0x10
0044f514: mul          r4, r2, r2
0044f518: mov          r5, r2
0044f51a: lsls         r2, r4, #3
0044f51c: cmp          r2, #0xc8
0044f51e: mov          r7, r3
0044f520: mov          r6, r0
0044f522: bhi          #0x44f550
0044f524: ldr          r4, [r6, #0x1c]
0044f526: add.w        r0, r4, #0x1ae0
0044f52a: bl           #0x4010e0
0044f52e: ldr          r4, [r6, #0x1c]
0044f530: movw         r1, #0x1c70
0044f534: movw         r2, #0x1c74
0044f538: str          r5, [r4, r1]
0044f53a: ldr          r1, [r6, #0x1c]
0044f53c: ldr          r3, [sp, #0x18]
0044f53e: str          r7, [r1, r2]
0044f540: ldr          r1, [r6, #0x1c]
0044f542: adds         r2, r2, #4
0044f544: str          r3, [r1, r2]
0044f546: ldr          r1, [r6, #0x1c]
0044f548: ldr          r3, [sp, #0x1c]
0044f54a: movw         r2, #0x1c7c
0044f54e: str          r3, [r1, r2]
0044f550: pop.w        {r4, r5, r6, r7, fp, pc}
