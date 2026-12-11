0040ec68: subs     r7, r5, #3
0040ec6a: lsls     r3, r0, #2
0040ec6c: strh     r0, [r3, #0x32]
0040ec6e: lsls     r3, r0, #1
0040ec70: cbz      r4, #0x40ecde
0040ec72: lsls     r3, r0, #2
0040ec74: cbz      r0, #0x40ecd8
0040ec76: lsls     r3, r0, #2
0040ec78: strh     r0, [r5, #0x28]
0040ec7a: lsls     r3, r0, #1
0040ec7c: cbz      r4, #0x40ecd2
0040ec7e: lsls     r2, r0, #1
0040ec80: push.w   {r3, r4, r5, r6, r7, r8, fp, lr}
0040ec84: add.w    fp, sp, #0x18
0040ec88: ldr      r4, [pc, #0x98] ; =0083a8f0 .data:0083a8f0
0040ec8a: mov      r6, r1
0040ec8c: ldr      r1, [pc, #0x90] ; =0042b398 '-> cam_drv_SMIApp_interpret_frame_stats'
0040ec8e: mov      r8, r0
0040ec90: ldr      r0, [pc, #0x88] ; =00436e74 .rdata:00436e74
0040ec92: ldr      r7, [r4, #4]
0040ec94: movs     r5, #0
0040ec96: bl       #0x41f458
0040ec9a: ldr      r3, [pc, #0x7c] ; =0083b3ac .data:0083b3ac
0040ec9c: ldr      r2, [r3]
0040ec9e: ldrb.w   r3, [r2, #0x16d]
0040eca2: cmp      r3, #0xa
0040eca4: bne      #0x40ecea
0040eca6: ldrh.w   r2, [r2, #0x164]
0040ecaa: movw     r3, #0xeaca
0040ecae: cmp      r2, r3
0040ecb0: bne      #0x40ecea
0040ecb2: ldr      r0, [r4, #4]
0040ecb4: cbz      r0, #0x40ecea
0040ecb6: ldr      r3, [pc, #0x5c] ; =00831f54 .data:00831f54
0040ecb8: ldr      r3, [r3]
0040ecba: cbnz     r3, #0x40ecd8
0040ecbc: ldrh     r3, [r4]
0040ecbe: add      r3, r0
0040ecc0: b        #0x40ecd0
0040ecc2: ldr      r3, [r8], #5
0040ecc6: str      r3, [r7], #4
0040ecca: ldrh     r2, [r4]
0040eccc: ldr      r3, [r4, #4]
0040ecce: add      r3, r2
0040ecd0: subs     r3, r3, #4
0040ecd2: cmp      r7, r3
0040ecd4: bls      #0x40ecc2
0040ecd6: b        #0x40ece0
0040ecd8: ldrh     r2, [r4]
0040ecda: mov      r1, r8
0040ecdc: bl       #0x401580
0040ece0: ldr      r3, [r4]
0040ece2: str      r3, [r6]
0040ece4: ldr      r3, [r4, #4]
0040ece6: str      r3, [r6, #4]
0040ece8: b        #0x40ecf4
0040ecea: ldr      r1, [pc, #0x24] ; =0042b3c0 'cam_drv_SMIApp_interpret_frame_stats called for non-supported camera'
0040ecec: ldr      r0, [pc, #0x1c] ; =00439368 .rdata:00439368
0040ecee: bl       #0x41f458
0040ecf2: movs     r5, #6
0040ecf4: ldr      r1, [pc, #0x10] ; =0042b408 '<- cam_drv_SMIApp_interpret_frame_stats(ret_val: %u)'
0040ecf6: ldr      r0, [pc, #0xc] ; =00439808 .rdata:00439808
0040ecf8: mov      r2, r5
0040ecfa: bl       #0x41f458
0040ecfe: mov      r0, r5
0040ed00: pop.w    {r3, r4, r5, r6, r7, r8, fp, pc}
0040ed04: ldr      r0, [sp, #0x20]
0040ed06: lsls     r3, r0, #1
0040ed08: push     {r3}
0040ed0a: lsls     r2, r0, #1
0040ed0c: str      r3, [sp, #0x1a0]
0040ed0e: lsls     r3, r0, #1
0040ed10: cbz      r0, #0x40ed84
0040ed12: lsls     r2, r0, #1
0040ed14: subs     r4, r2, #5
0040ed16: lsls     r3, r0, #2
0040ed18: cbz      r4, #0x40ed86
0040ed1a: lsls     r3, r0, #2
0040ed1c: ldr      r4, [r6, #0x64]
0040ed1e: lsls     r3, r0, #1
0040ed20: cbz      r0, #0x40ed8a
0040ed22: lsls     r2, r0, #1
0040ed24: add      r0, sp, #0x3c0
0040ed26: lsls     r3, r0, #2
