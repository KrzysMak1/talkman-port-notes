0046c368: push.w       {fp, lr}
0046c36c: mov          fp, sp
0046c36e: movs         r3, #0
0046c370: strd         r3, r3, [r1]
0046c374: ldr          r3, [pc, #0x2c] ; literal 0x10400026
0046c376: str          r3, [r1, #8]
0046c378: ldr          r3, [r1]
0046c37a: add.w        r3, r3, r3, lsl #1
0046c37e: add.w        r2, r1, r3, lsl #2
0046c382: ldr          r3, [pc, #0x1c] ; literal 0x10500021
0046c384: str          r3, [r2, #0xc]
0046c386: ldr          r3, [r1]
0046c388: movs         r2, #0x24
0046c38a: add.w        r3, r3, r3, lsl #1
0046c38e: add.w        r3, r1, r3, lsl #2
0046c392: str          r2, [r3, #0x10]
0046c394: ldr          r3, [r1]
0046c396: adds         r3, r3, #1
0046c398: str          r3, [r1]
0046c39a: movs         r0, #0
0046c39c: pop.w        {fp, pc}
