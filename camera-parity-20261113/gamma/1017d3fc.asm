1017d3fc: push.w       {r4, r5, r6, r7, fp, lr}
1017d400: add.w        fp, sp, #0x10
1017d404: mov          r5, r3
1017d406: mov          r6, r2
1017d408: mov          r7, r0
1017d40a: cbz          r1, #0x1017d442
1017d40c: cbz          r6, #0x1017d442
1017d40e: cmp          r5, #0
1017d410: blt          #0x1017d442
1017d412: movw         r4, #0x60d8
1017d416: movt         r4, #0x1024
1017d41a: mov          r2, r1
1017d41c: movs         r1, #0x1e
1017d41e: ldr          r4, [r4]
1017d420: adds         r0, #0xac
1017d422: blx          r4
1017d424: movw         r4, #0x60d8
1017d428: movt         r4, #0x1024
1017d42c: mov          r2, r6
1017d42e: movs         r1, #0x1e
1017d430: ldr          r4, [r4]
1017d432: add.w        r0, r7, #0xca
1017d436: blx          r4
1017d438: str.w        r5, [r7, #0xe8]
1017d43c: movs         r0, #0
1017d43e: pop.w        {r4, r5, r6, r7, fp, pc}
1017d442: ldr          r0, [pc, #4] ; 0xfffffefa
1017d444: pop.w        {r4, r5, r6, r7, fp, pc}
