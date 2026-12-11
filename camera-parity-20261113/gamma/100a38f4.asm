100a38f4: push.w       {fp, lr}
100a38f8: mov          fp, sp
100a38fa: movw         r3, #0xcf40
100a38fe: movt         r3, #0x1024
100a3902: str          r3, [r0]
100a3904: movs         r3, #0
100a3906: strb         r3, [r0, #4]
100a3908: strb         r3, [r0, #5]
100a390a: strb         r3, [r0, #6]
100a390c: strb         r3, [r0, #7]
100a390e: strh         r3, [r0, #8]
100a3910: strh         r3, [r0, #0xa]
100a3912: strh         r3, [r0, #0xc]
100a3914: strh         r3, [r0, #0xe]
100a3916: pop.w        {fp, pc}
