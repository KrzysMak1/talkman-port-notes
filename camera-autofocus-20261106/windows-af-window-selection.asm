004f62c0: push.w       {r4, r5, r6, r7, r8, fp, lr}
004f62c4: add.w        fp, sp, #0x14
004f62c8: sub          sp, #0x24
004f62ca: vldr         s8, [pc, #0xa4]
004f62ce: vldr         s9, [pc, #0x9c]
004f62d2: ldr          r7, [sp, #0x58]
004f62d4: vldr         s7, [r0, #0x1c]
004f62d8: vldr         s6, [r0, #0x20]
004f62dc: vldr         s5, [r0, #8]
004f62e0: vldr         s4, [r0, #0xc]
004f62e4: vldr         s3, [r0, #0x24]
004f62e8: vldr         s2, [r0, #0x28]
004f62ec: vldr         s1, [r0, #0x18]
004f62f0: mov          r4, r1
004f62f2: ldr          r1, [r4, #4]
004f62f4: mov          r8, r0
004f62f6: ldr          r0, [r4]
004f62f8: mov          r5, r3
004f62fa: ldr          r3, [r4, #0xc]
004f62fc: mov          r6, r2
004f62fe: ldr          r2, [r4, #8]
004f6300: add          r4, sp, #0x10
004f6302: vstr         s8, [sp, #0x10]
004f6306: vstr         s8, [sp, #0x14]
004f630a: vstr         s9, [sp, #0x18]
004f630e: vstr         s9, [sp, #0x1c]
004f6312: str          r4, [sp, #0xc]
004f6314: str          r7, [sp, #8]
004f6316: str          r5, [sp, #4]
004f6318: str          r6, [sp]
004f631a: bl           #0x4b5434
004f631e: vldr         s2, [sp, #0x10]
004f6322: vldr         s4, [sp, #0x18]
004f6326: vldr         s0, [pc, #0x40]
004f632a: vldr         s3, [sp, #0x14]
004f632e: vldr         s1, [sp, #0x1c]
004f6332: ldr          r0, [sp, #0x40]
004f6334: ldr          r1, [sp, #0x44]
004f6336: vmla.f32     s2, s4, s0
004f633a: ldr          r3, [sp, #0x48]
004f633c: vmla.f32     s3, s1, s0
004f6340: ldr          r2, [sp, #0x4c]
004f6342: vstr         s2, [r0]
004f6346: vstr         s3, [r1]
004f634a: vstr         s4, [r3]
004f634e: ldr          r3, [sp, #0x50]
004f6350: vstr         s1, [r2]
004f6354: ldr.w        r2, [r8, #0x10]
004f6358: ldr          r1, [sp, #0x54]
004f635a: str          r2, [r3]
004f635c: ldr.w        r3, [r8, #0x14]
004f6360: str          r3, [r1]
004f6362: add          sp, #0x24
004f6364: pop.w        {r4, r5, r6, r7, r8, fp, pc}
