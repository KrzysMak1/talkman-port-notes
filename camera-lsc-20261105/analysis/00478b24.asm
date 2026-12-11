00478b24: push.w       {fp, lr}
00478b28: mov          fp, sp
00478b2a: mov          r0, r1
00478b2c: ldr          r3, [r0, #4]
00478b2e: ldr          r2, [pc, #0x54] ; literal 0x10500004
00478b30: ldr          r1, [pc, #0x4c] ; literal 0x1040000d
00478b32: orr          r3, r3, #1
00478b36: str          r3, [r0, #4]
00478b38: movs         r3, #0x18
00478b3a: bl           #0x46bcb4
00478b3e: cbnz         r0, #0x478b48
00478b40: mvn          r0, #0x106
00478b44: pop.w        {fp, pc}
00478b48: vldr         s0, [pc, #0x30]
00478b4c: movs         r3, #0xfe
00478b4e: strb         r3, [r0]
00478b50: strb         r3, [r0, #1]
00478b52: vstr         s0, [r0, #4]
00478b56: vstr         s0, [r0, #8]
00478b5a: vldr         s0, [pc, #0x1c]
00478b5e: strb         r3, [r0, #2]
00478b60: strb         r3, [r0, #3]
00478b62: movs         r3, #0x48
00478b64: strh         r3, [r0, #0x14]
00478b66: movs         r3, #0x36
00478b68: vstr         s0, [r0, #0xc]
00478b6c: vstr         s0, [r0, #0x10]
00478b70: strh         r3, [r0, #0x16]
00478b72: movs         r0, #0
00478b74: pop.w        {fp, pc}
