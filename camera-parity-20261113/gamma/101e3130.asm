101e3130: push.w       {r3, r4, r5, r6, r7, r8, sb, sl, fp, lr}
101e3134: add.w        fp, sp, #0x20
101e3138: mov          r6, r0
101e313a: ldr          r7, [r6, #0x34]
101e313c: movs         r5, #0
101e313e: mov          r8, r3
101e3140: mov          sb, r2
101e3142: mov          sl, r1
101e3144: cbz          r7, #0x101e315e
101e3146: movs         r1, #1
101e3148: mov          r0, r7
101e314a: bl           #0x100a7ef8
101e314e: cbz          r0, #0x101e315e
101e3150: ldrb.w       r4, [r7, #0x28]
101e3154: mov          r5, r7
101e3156: cbz          r4, #0x101e315e
101e3158: ldr          r4, [r7, #0x10]
101e315a: adds         r4, r4, #1
101e315c: str          r4, [r7, #0x10]
101e315e: ldr          r3, [sp, #0x28]
101e3160: strd         sl, sb, [r6, #0x100]
101e3164: strd         r8, r3, [r6, #0x108]
101e3168: vstr         s0, [r6, #0x110]
101e316c: cbz          r5, #0x101e3180
101e316e: ldrb.w       r3, [r5, #0x28]
101e3172: cbz          r3, #0x101e317a
101e3174: ldr          r3, [r5, #0x10]
101e3176: subs         r3, r3, #1
101e3178: str          r3, [r5, #0x10]
101e317a: movs         r0, #0
101e317c: pop.w        {r3, r4, r5, r6, r7, r8, sb, sl, fp, pc}
101e3180: movs         r0, #0
101e3182: pop.w        {r3, r4, r5, r6, r7, r8, sb, sl, fp, pc}
