10181db8: push.w       {r3, r4, fp, lr}
10181dbc: add.w        fp, sp, #8
10181dc0: vldr         s0, [pc, #0x90]
10181dc4: mov          r4, r0
10181dc6: movs         r3, #0x80
10181dc8: movs         r2, #0
10181dca: str          r3, [r4, #0x14]
10181dcc: movs         r3, #0
10181dce: vstr         s0, [r0, #0x10]
10181dd2: strd         r2, r2, [r4]
10181dd6: strd         r2, r2, [r4, #8]
10181dda: strd         r3, r3, [r4, #0x18]
10181dde: strd         r3, r3, [r4, #0x20]
10181de2: strd         r3, r2, [r4, #0x28]
10181de6: str          r2, [r4, #0x30]
10181de8: movs         r2, #0x80
10181dea: adds         r0, #0xb4
10181dec: movs         r1, #0
10181dee: bl           #0x102453f8
10181df2: add.w        r0, r4, #0x134
10181df6: movs         r2, #0x80
10181df8: movs         r1, #0
10181dfa: bl           #0x102453f8
10181dfe: add.w        r0, r4, #0x1b4
10181e02: movs         r2, #0x80
10181e04: movs         r1, #0
10181e06: bl           #0x102453f8
10181e0a: movs         r3, #0
10181e0c: strd         r3, r3, [r4, #0x34]
10181e10: strd         r3, r3, [r4, #0x3c]
10181e14: strd         r3, r3, [r4, #0x44]
10181e18: strd         r3, r3, [r4, #0x4c]
10181e1c: strd         r3, r3, [r4, #0x54]
10181e20: strd         r3, r3, [r4, #0x5c]
10181e24: strd         r3, r3, [r4, #0x64]
10181e28: strd         r3, r3, [r4, #0x6c]
10181e2c: strd         r3, r3, [r4, #0x74]
10181e30: strd         r3, r3, [r4, #0x7c]
10181e34: strd         r3, r3, [r4, #0x84]
10181e38: strd         r3, r3, [r4, #0x8c]
10181e3c: strd         r3, r3, [r4, #0x94]
10181e40: strd         r3, r3, [r4, #0x9c]
10181e44: strd         r3, r3, [r4, #0xa4]
10181e48: strd         r3, r3, [r4, #0xac]
10181e4c: mov          r0, r4
10181e4e: pop.w        {r3, r4, fp, pc}
