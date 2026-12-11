004fb984: push.w       {fp, lr}
004fb988: mov          fp, sp
004fb98a: ldr          r3, [pc, #0x74] ; 0x609fe4
004fb98c: ldr          r3, [r3]
004fb98e: cbnz         r3, #0x4fb994
004fb990: bl           #0x5332ac
004fb994: ldr          r3, [pc, #0x64] ; 0x6164ec
004fb996: ldr          r3, [r3]
004fb998: cmp          r3, #0x91
004fb99a: beq          #0x4fb9f6
004fb99c: cmp          r3, #0xc8
004fb99e: beq          #0x4fb9f6
004fb9a0: cmp          r3, #0xdf
004fb9a2: beq          #0x4fb9f6
004fb9a4: cmp          r3, #0xe0
004fb9a6: beq          #0x4fb9f6
004fb9a8: cmp          r3, #0xce
004fb9aa: it           eq
004fb9ac: moveq        r0, #0x11
004fb9ae: beq          #0x4fb9f8
004fb9b0: cmp          r3, #0xf7
004fb9b2: it           eq
004fb9b4: moveq        r0, #0x12
004fb9b6: beq          #0x4fb9f8
004fb9b8: cmp          r3, #0xcf
004fb9ba: it           eq
004fb9bc: moveq        r0, #0x15
004fb9be: beq          #0x4fb9f8
004fb9c0: cmp          r3, #0xf6
004fb9c2: it           eq
004fb9c4: moveq        r0, #0x16
004fb9c6: beq          #0x4fb9f8
004fb9c8: cmp          r3, #0xfc
004fb9ca: it           eq
004fb9cc: moveq        r0, #0x13
004fb9ce: beq          #0x4fb9f8
004fb9d0: cmp          r3, #0xfb
004fb9d2: it           eq
004fb9d4: moveq        r0, #0x14
004fb9d6: beq          #0x4fb9f8
004fb9d8: cmp.w        r3, #0x108
004fb9dc: it           eq
004fb9de: moveq        r0, #0x17
004fb9e0: beq          #0x4fb9f8
004fb9e2: cmp          r3, #0xf5
004fb9e4: it           eq
004fb9e6: moveq        r0, #0xc
004fb9e8: beq          #0x4fb9f8
004fb9ea: cmp          r3, #0x93
004fb9ec: it           eq
004fb9ee: moveq        r0, #0xe
004fb9f0: beq          #0x4fb9f8
004fb9f2: movs         r0, #0xf
004fb9f4: b            #0x4fb9f8
004fb9f6: movs         r0, #0x10
004fb9f8: pop.w        {fp, pc}
