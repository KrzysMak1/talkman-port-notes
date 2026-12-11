00445d2c: push.w       {r4, fp, lr}
00445d30: add.w        fp, sp, #4
00445d34: sub          sp, #0x44
00445d36: movw         r3, #0x8a84
00445d3a: movt         r3, #0x5e
00445d3e: mov          r4, r0
00445d40: add          r2, sp, #0x20
00445d42: str          r3, [sp, #0x38]
00445d44: ldr.w        r3, [r0, #0x138]
00445d48: add          r1, sp, #0x28
00445d4a: str          r3, [sp, #0x3c]
00445d4c: ldr.w        r3, [r0, #0x13c]
00445d50: str          r3, [sp, #0x40]
00445d52: movw         r3, #0x8b14
00445d56: movt         r3, #0x5e
00445d5a: str          r3, [sp, #0x20]
00445d5c: ldr.w        r3, [r0, #0x128]
00445d60: str          r3, [sp, #0x24]
00445d62: movw         r3, #0x8b00
00445d66: movt         r3, #0x5e
00445d6a: str          r3, [sp, #0x28]
00445d6c: ldr.w        r3, [r0, #0x130]
00445d70: str          r3, [sp, #0x2c]
00445d72: movw         r3, #0x8b28
00445d76: movt         r3, #0x5e
00445d7a: str          r3, [sp, #0x30]
00445d7c: ldr.w        r3, [r0, #0x120]
00445d80: str          r3, [sp, #0x34]
00445d82: ldr          r3, [r4, #0x34]
00445d84: str          r3, [sp, #0x1c]
00445d86: add.w        r3, r0, #0xc0
00445d8a: str          r3, [sp, #0x18]
00445d8c: add.w        r3, r0, #0xa8
00445d90: str          r3, [sp, #0x14]
00445d92: add.w        r3, r0, #0xe8
00445d96: str          r3, [sp, #0x10]
00445d98: add.w        r3, r0, #0x98
00445d9c: str          r3, [sp, #0xc]
00445d9e: add.w        r3, r0, #0x78
00445da2: str          r3, [sp, #8]
00445da4: add.w        r3, r0, #0x58
00445da8: str          r3, [sp, #4]
00445daa: add.w        r3, r0, #0x38
00445dae: str          r3, [sp]
00445db0: add          r3, sp, #0x38
00445db2: add          r0, sp, #0x30
00445db4: bl           #0x442c24
00445db8: str          r0, [r4, #0x20]
00445dba: cbnz         r0, #0x445dc6
00445dbc: mvn          r0, #0x102
00445dc0: add          sp, #0x44
00445dc2: pop.w        {r4, fp, pc}
00445dc6: movs         r0, #0
00445dc8: add          sp, #0x44
00445dca: pop.w        {r4, fp, pc}
