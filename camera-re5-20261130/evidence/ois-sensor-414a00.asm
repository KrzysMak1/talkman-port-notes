00414a00: cbnz     r3, #0x414a14
00414a02: ldr      r3, [pc, #0x54] ; =0083b340 .data:0083b340
00414a04: movs     r2, #0
00414a06: movs     r1, #0
00414a08: ldr      r3, [r3, #8]
00414a0a: movs     r0, #4
00414a0c: blx      r3
00414a0e: ldr      r1, [pc, #0x44] ; =0042f3fc '  Flash strobe triggering delayed to next FSC'
00414a10: ldr      r0, [pc, #0x3c] ; =00437384 .rdata:00437384
00414a12: b        #0x414a28
00414a14: mov      r0, sp
00414a16: movs     r2, #1
00414a18: movw     r1, #0xc1b
00414a1c: bl       #0x40f0cc
00414a20: movs     r3, #0
00414a22: ldr      r1, [pc, #0x28] ; =0042a5f4 'Flash strobe triggered'
00414a24: ldr      r0, [pc, #0x20] ; =00438e38 .rdata:00438e38
00414a26: str      r3, [r5, #0x2c]
00414a28: bl       #0x41f458
00414a2c: ldr      r6, [sp]
00414a2e: ldr      r1, [pc, #0x14] ; =0042f42c ' <- cam_drv_SMIApp_set_flash_strobe (ret_val: %d)'
00414a30: ldr      r0, [pc, #0xc] ; =00438f88 .rdata:00438f88
00414a32: mov      r2, r6
00414a34: bl       #0x41f458
00414a38: mov      r0, r6
00414a3a: add      sp, #0x2c
00414a3c: pop.w    {r4, r5, r6, r7, r8, sb, sl, fp, pc}
00414a40: ldrh     r0, [r1, #0x3c]
00414a42: lsls     r3, r0, #1
00414a44: bic      r0, ip, #0xc20000
00414a48: ldrh     r0, [r7, #0x30]
00414a4a: lsls     r3, r0, #1
00414a4c: adr      r5, #0x3d0
00414a4e: lsls     r2, r0, #1
00414a50: strb     r4, [r0, #0xe]
00414a52: lsls     r3, r0, #1
