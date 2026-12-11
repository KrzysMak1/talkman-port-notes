005049a4: push.w       {r2, r3, r4, r5, r6, r7, fp, lr}
005049a8: add.w        fp, sp, #0x18
005049ac: ldr.w        r3, [r0, #0xd8c]
005049b0: mov          r5, r0
005049b2: movs         r2, #0
005049b4: ldr          r3, [r3, #0x18]
005049b6: movs         r1, #2
005049b8: mov          r0, r3
005049ba: ldr          r3, [r3]
005049bc: ldr          r3, [r3, #0x28]
005049be: blx          r3
005049c0: ldr.w        r2, [r5, #0xd8c]
005049c4: mov          r3, r0
005049c6: ldr          r1, [pc, #0x90] ; literal 0x57757c Gamma-Enable
005049c8: ldr          r4, [r2, #0x18]
005049ca: movs         r6, #0
005049cc: movs         r7, #1
005049ce: mov          r0, r4
005049d0: ldr          r4, [r4]
005049d2: addw         r2, r5, #0xd94
005049d6: str          r6, [sp, #4]
005049d8: ldr          r4, [r4, #0x18]
005049da: str          r7, [sp]
005049dc: blx          r4
005049de: ldr.w        r3, [r5, #0xd8c]
005049e2: movs         r2, #0
005049e4: movs         r1, #2
005049e6: ldr          r3, [r3, #0x18]
005049e8: mov          r0, r3
005049ea: ldr          r3, [r3]
005049ec: ldr          r3, [r3, #0x28]
005049ee: blx          r3
005049f0: ldr.w        r2, [r5, #0xd8c]
005049f4: mov          r3, r0
005049f6: ldr          r1, [pc, #0x5c] ; literal 0x57758c Gamma-ControlEnable
005049f8: ldr          r4, [r2, #0x18]
005049fa: addw         r2, r5, #0xd96
005049fe: str          r6, [sp, #4]
00504a00: mov          r0, r4
00504a02: ldr          r4, [r4]
00504a04: str          r7, [sp]
00504a06: ldr          r4, [r4, #0x18]
00504a08: blx          r4
00504a0a: ldr.w        r3, [r5, #0xd8c]
00504a0e: ldr          r1, [pc, #0x40] ; literal 0x582c98 Gamma-hwTable
00504a10: movw         r2, #0x1618
00504a14: ldr          r4, [r3, #0x18]
00504a16: mov.w        r3, #0x100
00504a1a: str          r3, [sp]
00504a1c: mov          r0, r4
00504a1e: ldr          r4, [r4]
00504a20: movs         r3, #4
00504a22: add          r2, r5
00504a24: ldr          r4, [r4, #0x18]
00504a26: str          r7, [sp, #4]
00504a28: blx          r4
00504a2a: ldr.w        r3, [r5, #0xd8c]
00504a2e: ldr          r1, [pc, #0x1c] ; literal 0x582c88 Gamma-tagTable
00504a30: movw         r2, #0x2218
00504a34: ldr          r4, [r3, #0x18]
00504a36: movs         r3, #0x40
00504a38: str          r3, [sp]
00504a3a: mov          r0, r4
00504a3c: ldr          r4, [r4]
00504a3e: movs         r3, #2
00504a40: add          r2, r5
00504a42: ldr          r4, [r4, #0x18]
00504a44: str          r7, [sp, #4]
00504a46: blx          r4
00504a48: pop.w        {r2, r3, r4, r5, r6, r7, fp, pc}
