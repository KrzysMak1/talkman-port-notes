1009ff48: push.w       {r3, r4, r5, r6, r7, r8, fp, lr}
1009ff4c: add.w        fp, sp, #0x18
1009ff50: mov          r7, r0
1009ff52: ldr          r3, [r7, #8]
1009ff54: adds         r0, #8
1009ff56: ldr          r3, [r3]
1009ff58: blx          r3
1009ff5a: ldr          r3, [r7, #0x60]
1009ff5c: mov          r8, r0
1009ff5e: add.w        r0, r7, #0x60
1009ff62: ldr          r3, [r3]
1009ff64: blx          r3
1009ff66: ldr.w        r3, [r7, #0xb40]
1009ff6a: mov          r6, r0
1009ff6c: add.w        r0, r7, #0xb40
1009ff70: ldr          r3, [r3]
1009ff72: blx          r3
1009ff74: ldr.w        r3, [r7, #0xbb0]
1009ff78: mov          r5, r0
1009ff7a: add.w        r0, r7, #0xbb0
1009ff7e: ldr          r3, [r3]
1009ff80: blx          r3
1009ff82: ldr.w        r3, [r7, #0xbe4]
1009ff86: mov          r4, r0
1009ff88: addw         r0, r7, #0xbe4
1009ff8c: ldr          r3, [r3]
1009ff8e: blx          r3
1009ff90: adds         r3, r0, r4
1009ff92: add          r3, r5
1009ff94: add          r3, r6
1009ff96: add          r3, r8
1009ff98: add.w        r0, r3, #0x10
1009ff9c: pop.w        {r3, r4, r5, r6, r7, r8, fp, pc}
