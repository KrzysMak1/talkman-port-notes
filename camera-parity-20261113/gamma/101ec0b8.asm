101ec0b8: push.w       {r3, r4, r5, r6, fp, lr}
101ec0bc: add.w        fp, sp, #0x10
101ec0c0: movw         r3, #0x60e0
101ec0c4: movt         r3, #0x1024
101ec0c8: mov          r6, r0
101ec0ca: movs         r0, #0x84
101ec0cc: ldr          r3, [r3]
101ec0ce: strd         r1, r2, [r6, #0x10]
101ec0d2: blx          r3
101ec0d4: mov          r4, r0
101ec0d6: cbz          r4, #0x101ec11e
101ec0d8: vldr         s0, [pc, #0x90]
101ec0dc: mvn          r3, #0
101ec0e0: movs         r5, #0
101ec0e2: strd         r3, r3, [r4]
101ec0e6: vstr         s0, [r0, #0x18]
101ec0ea: vstr         s0, [r0, #0x1c]
101ec0ee: vstr         s0, [r0, #0x28]
101ec0f2: adds         r0, #0x3c
101ec0f4: strd         r3, r3, [r4, #8]
101ec0f8: str          r3, [r4, #0x10]
101ec0fa: strb         r5, [r4, #0x14]
101ec0fc: strd         r3, r3, [r4, #0x20]
101ec100: strd         r5, r5, [r4, #0x2c]
101ec104: strd         r5, r5, [r4, #0x34]
101ec108: strd         r5, r5, [r4, #0x3c]
101ec10c: strd         r5, r5, [r4, #0x44]
101ec110: strd         r5, r5, [r4, #0x4c]
101ec114: bl           #0x101aea48
101ec118: str.w        r5, [r4, #0x80]
101ec11c: b            #0x101ec120
101ec11e: movs         r4, #0
101ec120: str          r4, [r6, #0x18]
101ec122: cbnz         r4, #0x101ec12c
101ec124: mvn          r0, #0x102
101ec128: pop.w        {r3, r4, r5, r6, fp, pc}
101ec12c: bl           #0x101abd08
101ec130: mov          r5, r0
101ec132: str          r5, [r6, #4]
101ec134: cmp          r5, #0
101ec136: beq          #0x101ec124
101ec138: ldr          r2, [r5, #0x24]
101ec13a: ldr          r3, [r6, #0x14]
101ec13c: str          r3, [r2, #4]
101ec13e: ldr          r3, [r5, #0x28]
101ec140: cbnz         r3, #0x101ec158
101ec142: ldr          r4, [r5, #0x24]
101ec144: ldr          r3, [r4, #4]
101ec146: mov          r0, r3
101ec148: ldr          r3, [r3]
101ec14a: ldr          r3, [r3, #0x3c]
101ec14c: blx          r3
101ec14e: ldr          r3, [r4, #0xc]
101ec150: add          r3, r0
101ec152: add.w        r3, r3, #0x2000
101ec156: str          r3, [r5, #0x1c]
101ec158: ldr          r0, [r6, #0x14]
101ec15a: bl           #0x10203bfc
101ec15e: str          r0, [r6, #8]
101ec160: cmp          r0, #0
101ec162: beq          #0x101ec124
101ec164: movs         r0, #0
101ec166: pop.w        {r3, r4, r5, r6, fp, pc}
