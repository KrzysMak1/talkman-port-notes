101e2ecc: push.w       {r4, fp, lr}
101e2ed0: add.w        fp, sp, #4
101e2ed4: sub          sp, #0x44
101e2ed6: movw         r3, #0xd0
101e2eda: movt         r3, #0x102d
101e2ede: mov          r4, r0
101e2ee0: add          r2, sp, #0x20
101e2ee2: str          r3, [sp, #0x38]
101e2ee4: ldr.w        r3, [r0, #0x138]
101e2ee8: add          r1, sp, #0x28
101e2eea: str          r3, [sp, #0x3c]
101e2eec: ldr.w        r3, [r0, #0x13c]
101e2ef0: str          r3, [sp, #0x40]
101e2ef2: movw         r3, #0xf8
101e2ef6: movt         r3, #0x102d
101e2efa: str          r3, [sp, #0x20]
101e2efc: ldr.w        r3, [r0, #0x128]
101e2f00: str          r3, [sp, #0x24]
101e2f02: movw         r3, #0xe4
101e2f06: movt         r3, #0x102d
101e2f0a: str          r3, [sp, #0x28]
101e2f0c: ldr.w        r3, [r0, #0x130]
101e2f10: str          r3, [sp, #0x2c]
101e2f12: movw         r3, #0x10c
101e2f16: movt         r3, #0x102d
101e2f1a: str          r3, [sp, #0x30]
101e2f1c: ldr.w        r3, [r0, #0x120]
101e2f20: str          r3, [sp, #0x34]
101e2f22: ldr          r3, [r4, #0x34]
101e2f24: str          r3, [sp, #0x18]
101e2f26: ldr.w        r3, [r0, #0xfc]
101e2f2a: str          r3, [sp, #0x14]
101e2f2c: ldr.w        r3, [r0, #0xf8]
101e2f30: str          r3, [sp, #0x10]
101e2f32: ldr.w        r3, [r0, #0xe0]
101e2f36: str          r3, [sp, #0xc]
101e2f38: ldr.w        r3, [r0, #0xdc]
101e2f3c: str          r3, [sp, #8]
101e2f3e: ldrh.w       r3, [r0, #0xf6]
101e2f42: str          r3, [sp, #4]
101e2f44: ldrh.w       r3, [r0, #0xf4]
101e2f48: add          r0, sp, #0x30
101e2f4a: str          r3, [sp]
101e2f4c: add          r3, sp, #0x38
101e2f4e: bl           #0x10091ba0
101e2f52: str          r0, [r4, #0x24]
101e2f54: cbnz         r0, #0x101e2f60
101e2f56: mvn          r0, #0x102
101e2f5a: add          sp, #0x44
101e2f5c: pop.w        {r4, fp, pc}
101e2f60: movs         r0, #0
101e2f62: add          sp, #0x44
101e2f64: pop.w        {r4, fp, pc}
