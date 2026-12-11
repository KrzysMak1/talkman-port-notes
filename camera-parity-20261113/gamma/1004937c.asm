1004937c: push.w       {r3, r4, r5, r6, fp, lr}
10049380: add.w        fp, sp, #0x10
10049384: mov          r4, r0
10049386: cmp          r4, #0
10049388: mov          r5, r1
1004938a: beq          #0x1004941e
1004938c: cmp          r5, #0
1004938e: beq          #0x1004941e
10049390: mov.w        r2, #0x2a0
10049394: movs         r1, #0
10049396: bl           #0x1007e150
1004939a: str          r5, [r4]
1004939c: adds.w       r6, r4, #0x18
100493a0: beq          #0x100493b2
100493a2: movs         r2, #0x70
100493a4: movs         r1, #0
100493a6: mov          r0, r6
100493a8: bl           #0x1007e150
100493ac: str          r5, [r6]
100493ae: movs         r0, #0
100493b0: b            #0x100493b8
100493b2: mov.w        r0, #-0x80000000
100493b6: adds         r0, r0, #1
100493b8: movs         r3, #8
100493ba: movs         r1, #0
100493bc: str.w        r3, [r4, #0x90]
100493c0: mvns         r3, r1
100493c2: strd         r1, r3, [r4, #0xa4]
100493c6: movs         r3, #3
100493c8: strd         r3, r3, [r4, #0xac]
100493cc: movs         r3, #4
100493ce: str.w        r3, [r4, #0xb4]
100493d2: mov.w        r3, #0x100
100493d6: strd         r3, r3, [r4, #0xcc]
100493da: mov.w        r3, #0x258
100493de: str.w        r3, [r4, #0xc8]
100493e2: movw         r3, #0x4ccc
100493e6: str.w        r3, [r4, #0xbc]
100493ea: mov.w        r3, #0x40000000
100493ee: str.w        r3, [r4, #0xc0]
100493f2: movs         r2, #1
100493f4: movs         r3, #2
100493f6: str.w        r3, [r4, #0xc4]
100493fa: strd         r2, r1, [r4, #0x94]
100493fe: strd         r1, r1, [r4, #0x9c]
10049402: str.w        r2, [r4, #0xb8]
10049406: strd         r2, r1, [r4, #0xdc]
1004940a: str.w        r2, [r4, #0xd8]
1004940e: strd         r2, r1, [r4, #0xe4]
10049412: strd         r1, r1, [r4, #0xec]
10049416: str.w        r1, [r4, #0xf4]
1004941a: pop.w        {r3, r4, r5, r6, fp, pc}
1004941e: mov.w        r3, #-0x80000000
10049422: adds         r0, r3, #1
10049424: pop.w        {r3, r4, r5, r6, fp, pc}
