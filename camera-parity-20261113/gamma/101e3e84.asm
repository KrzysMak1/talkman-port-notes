101e3e84: push.w       {r3, r4, fp, lr}
101e3e88: add.w        fp, sp, #8
101e3e8c: ldrb.w       r4, [r0, #0x344]
101e3e90: cbnz         r4, #0x101e3e98
101e3e92: ldr          r0, [pc, #0x10] ; 0xfffffefe
101e3e94: pop.w        {r3, r4, fp, pc}
101e3e98: ldr          r0, [r0, #8]
101e3e9a: bl           #0x101ec1e8
101e3e9e: pop.w        {r3, r4, fp, pc}
