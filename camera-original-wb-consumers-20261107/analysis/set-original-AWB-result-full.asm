0048efa4: push.w       {r4, r5, r6, r7, fp, lr}
0048efa8: add.w        fp, sp, #0x10
0048efac: mov          r7, r1
0048efae: ldr          r3, [r7, #0x2c]
0048efb0: mov          r5, r0
0048efb2: vldr         s1, [pc, #0x1a8]
0048efb6: str.w        r3, [r0, #0x6f0]
0048efba: ldr          r3, [r7, #0x30]
0048efbc: str.w        r3, [r0, #0x6f4]
0048efc0: ldr          r3, [r7, #0x34]
0048efc2: str.w        r3, [r0, #0x6f8]
0048efc6: ldr          r3, [r7, #0x38]
0048efc8: str.w        r3, [r0, #0x6fc]
0048efcc: ldr          r3, [r7, #0x3c]
0048efce: str.w        r3, [r0, #0x700]
0048efd2: ldr          r3, [r7, #0x40]
0048efd4: str.w        r3, [r0, #0x704]
0048efd8: ldr          r3, [r7]
0048efda: str          r3, [r5, #0x6c]
0048efdc: ldr          r3, [r7, #4]
0048efde: str          r3, [r5, #0x70]
0048efe0: ldr          r3, [r7, #8]
0048efe2: str          r3, [r5, #0x74]
0048efe4: ldr          r3, [r7, #0x1c]
0048efe6: str.w        r3, [r0, #0x6dc]
0048efea: ldr          r3, [r7, #0x20]
0048efec: str.w        r3, [r0, #0x6e0]
0048eff0: ldr          r3, [r7, #0x24]
0048eff2: str.w        r3, [r0, #0x6e4]
0048eff6: ldr          r3, [r7, #0x28]
0048eff8: str.w        r3, [r0, #0x6e8]
0048effc: ldr          r3, [r7, #0x18]
0048effe: str.w        r3, [r0, #0x6d8]
0048f002: ldr          r3, [r7, #0xc]
0048f004: str          r3, [r5, #0x78]
0048f006: ldr          r3, [r7, #0x10]
0048f008: str          r3, [r5, #0x7c]
0048f00a: ldr          r3, [r7, #0x14]
0048f00c: str.w        r3, [r0, #0x80]
0048f010: ldr          r3, [r7, #0x50]
0048f012: str.w        r3, [r0, #0x70c]
0048f016: ldr          r3, [r7, #0x54]
0048f018: str.w        r3, [r0, #0x710]
0048f01c: ldr          r3, [r7, #0x58]
0048f01e: str.w        r3, [r0, #0x714]
0048f022: ldrb.w       r3, [r1, #0x5c]
0048f026: strb.w       r3, [r0, #0x720]
0048f02a: ldrb.w       r3, [r1, #0x5d]
0048f02e: strb.w       r3, [r0, #0x721]
0048f032: ldr          r3, [r7, #0x60]
0048f034: str.w        r3, [r0, #0x724]
0048f038: ldr          r3, [r7, #0x64]
0048f03a: str.w        r3, [r0, #0x728]
0048f03e: ldr          r3, [r7, #0x68]
0048f040: str.w        r3, [r0, #0x72c]
0048f044: ldr          r3, [r7, #0x6c]
0048f046: str.w        r3, [r0, #0x730]
0048f04a: ldr          r3, [r7, #0x48]
0048f04c: str.w        r3, [r0, #0x718]
0048f050: ldr          r2, [r7, #0x48]
0048f052: movw         r3, #0x19a8
0048f056: str          r2, [r5, r3]
0048f058: vldr         s0, [r1, #0x48]
0048f05c: movw         r3, #0x1930
0048f060: vadd.f32     s0, s0, s1
0048f064: vcvt.s32.f32 s0, s0
0048f068: vmov         r2, s0
0048f06c: str          r2, [r5, r3]
0048f06e: vldr         s0, [r1, #0x48]
0048f072: movw         r3, #0x18bc
0048f076: vadd.f32     s0, s0, s1
0048f07a: vcvt.s32.f32 s0, s0
0048f07e: vmov         r2, s0
0048f082: str          r2, [r5, r3]
0048f084: ldr          r0, [r7, #0x54]
0048f086: cmp          r0, #0
0048f088: ble          #0x48f0d4
0048f08a: ldr          r3, [r7, #0x58]
0048f08c: cmp          r3, #0
0048f08e: ble          #0x48f0d4
0048f090: mov.w        r2, #0x100
0048f094: cmp          r0, r2
0048f096: it           ge
0048f098: movge        r2, r0
0048f09a: cmp          r3, r2
0048f09c: it           ge
0048f09e: movge        r2, r3
0048f0a0: lsls         r4, r2, #8
0048f0a2: mov          r1, r4
0048f0a4: cbnz         r0, #0x48f0a8
0048f0a6: .byte        0xf9, 0xde
0048f0a8: bl           #0x4015ec
0048f0ac: movw         r3, #0x18b0
0048f0b0: str          r0, [r5, r3]
0048f0b2: asrs         r3, r4, #7
0048f0b4: add.w        r3, r4, r3, lsr #24
0048f0b8: asrs         r2, r3, #8
0048f0ba: movw         r3, #0x18b4
0048f0be: str          r2, [r5, r3]
0048f0c0: ldr          r0, [r7, #0x58]
0048f0c2: mov          r1, r4
0048f0c4: cbnz         r0, #0x48f0c8
0048f0c6: .byte        0xf9, 0xde
0048f0c8: bl           #0x4015ec
0048f0cc: movw         r3, #0x18b8
0048f0d0: str          r0, [r5, r3]
0048f0d2: b            #0x48f0e8
0048f0d4: movw         r3, #0x18b0
0048f0d8: mov.w        r2, #0x100
0048f0dc: str          r2, [r5, r3]
0048f0de: adds         r3, r3, #4
0048f0e0: str          r2, [r5, r3]
0048f0e2: movw         r3, #0x18b8
0048f0e6: str          r2, [r5, r3]
0048f0e8: ldr          r3, [r7, #0x4c]
0048f0ea: add.w        r6, r5, #0x19a0
0048f0ee: add.w        r4, r7, #0x5c
0048f0f2: str          r3, [r6]
0048f0f4: ldr          r3, [r7, #0x50]
0048f0f6: str          r3, [r6, #4]
0048f0f8: ldr          r3, [r7, #0x38]
0048f0fa: str          r3, [r6, #-0x28]
0048f0fe: ldr          r3, [r7, #0x3c]
0048f100: str          r3, [r6, #-0x24]
0048f104: ldr          r3, [r7, #0x40]
0048f106: str          r3, [r6, #-0x20]
0048f10a: ldr          r3, [r7, #0x2c]
0048f10c: str          r3, [r6, #-0x1c]
0048f110: ldr          r3, [r7, #0x30]
0048f112: str          r3, [r6, #-0x18]
0048f116: ldr          r3, [r7, #0x34]
0048f118: str          r3, [r6, #-0x14]
0048f11c: ldr          r3, [r7]
0048f11e: str          r3, [r6, #-0x10]
0048f122: ldr          r3, [r7, #4]
0048f124: str          r3, [r6, #-0xc]
0048f128: ldr          r3, [r7, #8]
0048f12a: str          r3, [r6, #-0x8]
0048f12e: movw         r3, #0x19bc
0048f132: add          r5, r3
0048f134: ldm.w        r4, {r0, r1, r2, r3}
0048f138: stm.w        r5, {r0, r1, r2, r3}
0048f13c: ldr          r3, [r4, #0x10]
0048f13e: str          r3, [r5, #0x10]
0048f140: ldrb.w       r3, [r7, #0x70]
0048f144: strb         r3, [r6, #0x18]
0048f146: ldrb.w       r3, [r7, #0x70]
0048f14a: strb         r3, [r6, #-0x30]
0048f14e: ldrb.w       r3, [r7, #0x70]
0048f152: strb.w       r3, [r6, #0xc8]
0048f156: pop.w        {r4, r5, r6, r7, fp, pc}
0048f15a: trap         
0048f15c: movs         r0, r0
0048f15e: subs         r7, #0
0048f160: push.w       {fp, lr}
0048f164: mov          fp, sp
0048f166: ldr          r3, [r1]
0048f168: str.w        r3, [r0, #0xb4c]
0048f16c: ldr          r3, [r1, #4]
0048f16e: str.w        r3, [r0, #0xb50]
0048f172: ldr          r3, [r1, #8]
0048f174: str.w        r3, [r0, #0xb54]
0048f178: ldr          r3, [r1, #0xc]
0048f17a: str.w        r3, [r0, #0xb58]
0048f17e: ldrb         r3, [r1, #0x10]
