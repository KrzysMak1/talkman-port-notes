0046c3a8: push.w       {fp, lr}
0046c3ac: mov          fp, sp
0046c3ae: mov          r0, r1
0046c3b0: ldr          r3, [r0, #4]
0046c3b2: ldr          r2, [pc, #0x80] ; literal 0x10500021
0046c3b4: ldr          r1, [pc, #0x78] ; literal 0x10400026
0046c3b6: bic          r3, r3, #1
0046c3ba: str          r3, [r0, #4]
0046c3bc: movs         r3, #0x24
0046c3be: bl           #0x46bcb4
0046c3c2: cbnz         r0, #0x46c3cc
0046c3c4: mvn          r0, #0x106
0046c3c8: pop.w        {fp, pc}
0046c3cc: vldr         s0, [pc, #0x5c]
0046c3d0: vldr         s1, [pc, #0x54]
0046c3d4: vldr         s2, [pc, #0x4c]
0046c3d8: vldr         s3, [pc, #0x44]
0046c3dc: vldr         s4, [pc, #0x3c]
0046c3e0: vldr         s5, [pc, #0x34]
0046c3e4: vstr         s0, [r0]
0046c3e8: vldr         s0, [pc, #0x28]
0046c3ec: movs         r3, #0x32
0046c3ee: vstr         s1, [r0, #4]
0046c3f2: vstr         s2, [r0, #8]
0046c3f6: vstr         s0, [r0, #0x14]
0046c3fa: vstr         s0, [r0, #0x18]
0046c3fe: vstr         s3, [r0, #0xc]
0046c402: vstr         s4, [r0, #0x10]
0046c406: vstr         s5, [r0, #0x1c]
0046c40a: strb.w       r3, [r0, #0x20]
0046c40e: movs         r0, #0
0046c410: pop.w        {fp, pc}
