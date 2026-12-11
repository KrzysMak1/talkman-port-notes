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
