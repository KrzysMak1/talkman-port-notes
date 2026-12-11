101e2fe0: push.w       {r4, fp, lr}
101e2fe4: add.w        fp, sp, #4
101e2fe8: sub          sp, #0x44
101e2fea: movw         r3, #0xd0
101e2fee: movt         r3, #0x102d
101e2ff2: mov          r4, r0
101e2ff4: add          r2, sp, #0x20
101e2ff6: str          r3, [sp, #0x38]
101e2ff8: ldr.w        r3, [r0, #0x138]
101e2ffc: add          r1, sp, #0x28
101e2ffe: str          r3, [sp, #0x3c]
101e3000: ldr.w        r3, [r0, #0x13c]
101e3004: str          r3, [sp, #0x40]
101e3006: movw         r3, #0xf8
101e300a: movt         r3, #0x102d
101e300e: str          r3, [sp, #0x20]
101e3010: ldr.w        r3, [r0, #0x128]
101e3014: str          r3, [sp, #0x24]
101e3016: movw         r3, #0xe4
101e301a: movt         r3, #0x102d
101e301e: str          r3, [sp, #0x28]
101e3020: ldr.w        r3, [r0, #0x130]
101e3024: str          r3, [sp, #0x2c]
101e3026: movw         r3, #0x10c
101e302a: movt         r3, #0x102d
101e302e: str          r3, [sp, #0x30]
101e3030: ldr.w        r3, [r0, #0x120]
101e3034: str          r3, [sp, #0x34]
101e3036: ldr          r3, [r4, #0x34]
101e3038: str          r3, [sp, #0x1c]
101e303a: add.w        r3, r0, #0xc0
101e303e: str          r3, [sp, #0x18]
101e3040: add.w        r3, r0, #0xa8
101e3044: str          r3, [sp, #0x14]
101e3046: add.w        r3, r0, #0xe8
101e304a: str          r3, [sp, #0x10]
101e304c: add.w        r3, r0, #0x98
101e3050: str          r3, [sp, #0xc]
101e3052: add.w        r3, r0, #0x78
101e3056: str          r3, [sp, #8]
101e3058: add.w        r3, r0, #0x58
101e305c: str          r3, [sp, #4]
101e305e: add.w        r3, r0, #0x38
101e3062: str          r3, [sp]
101e3064: add          r3, sp, #0x38
101e3066: add          r0, sp, #0x30
101e3068: bl           #0x1003fe40
101e306c: str          r0, [r4, #0x20]
101e306e: cbnz         r0, #0x101e307a
101e3070: mvn          r0, #0x102
101e3074: add          sp, #0x44
101e3076: pop.w        {r4, fp, pc}
101e307a: movs         r0, #0
101e307c: add          sp, #0x44
101e307e: pop.w        {r4, fp, pc}
