101e2234: push.w       {r3, r4, r5, r6, fp, lr}
101e2238: add.w        fp, sp, #0x10
101e223c: ldr.w        r0, [r0, #0x18c]
101e2240: mov          r6, r3
101e2242: mov          r5, r2
101e2244: cbnz         r0, #0x101e224e
101e2246: mvn          r0, #0x106
101e224a: pop.w        {r3, r4, r5, r6, fp, pc}
101e224e: ldr          r4, [r0, #4]
101e2250: cmp          r4, #0
101e2252: beq          #0x101e2246
101e2254: ldrh.w       r3, [r4, #0x48a]
101e2258: strh         r3, [r1]
101e225a: ldrh.w       r3, [r4, #0x48c]
101e225e: strh         r3, [r5]
101e2260: ldrh.w       r0, [r4, #0x48e]
101e2264: strh         r0, [r6]
101e2266: ldrh         r2, [r1]
101e2268: ldrh         r3, [r5]
101e226a: subs         r1, r3, r2
101e226c: cbnz         r0, #0x101e2270
101e226e: .byte        0xf9, 0xde
101e2270: bl           #0x10035e18
101e2274: ldr          r3, [sp, #0x18]
101e2276: adds         r2, r0, #1
101e2278: movs         r0, #0
101e227a: strh         r2, [r3]
101e227c: ldr.w        r2, [r4, #0x490]
101e2280: ldr          r3, [sp, #0x1c]
101e2282: str          r2, [r3]
101e2284: pop.w        {r3, r4, r5, r6, fp, pc}
