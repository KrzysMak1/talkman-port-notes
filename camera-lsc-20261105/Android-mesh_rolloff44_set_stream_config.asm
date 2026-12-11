00004e28: push         {r4, r5, r6, r7, lr}
00004e2a: sub          sp, #0xc
00004e2c: mov          r4, r0
00004e2e: mov          r5, r1
00004e30: cbz          r4, #0x4e62
00004e32: cbz          r5, #0x4e62
00004e34: movw         r0, #0x312c
00004e38: ldr          r7, [r4, r0]
00004e3a: cbz          r7, #0x4e80
00004e3c: add.w        r6, r4, #0x10
00004e40: mov          r0, r6
00004e42: blx          #0x1794
00004e46: movw         r0, #0x29e4
00004e4a: mov          r1, r5
00004e4c: add          r0, r7
00004e4e: mov.w        r2, #0x27c
00004e52: blx          #0x17f4
00004e56: movs         r5, #1
00004e58: mov          r0, r6
00004e5a: str          r5, [r4, #0x48]
00004e5c: blx          #0x17a0
00004e60: b            #0x4e9c
00004e62: ldr          r1, [pc, #0x40]
00004e64: movw         r0, #0xcae
00004e68: ldr          r2, [pc, #0x3c]
00004e6a: ldr          r3, [pc, #0x40]
00004e6c: add          r1, pc
00004e6e: add          r2, pc
00004e70: stm.w        sp, {r0, r4, r5}
00004e74: add          r3, pc
00004e76: movs         r0, #6
00004e78: blx          #0x1614
00004e7c: movs         r5, #0
00004e7e: b            #0x4e9c
00004e80: ldr          r1, [pc, #0x2c]
00004e82: movs         r5, #0
00004e84: ldr          r2, [pc, #0x2c]
00004e86: movw         r0, #0xcb6
00004e8a: ldr          r3, [pc, #0x2c]
00004e8c: add          r1, pc
00004e8e: add          r2, pc
00004e90: strd         r0, r5, [sp]
00004e94: add          r3, pc
00004e96: movs         r0, #6
00004e98: blx          #0x1614
00004e9c: mov          r0, r5
00004e9e: add          sp, #0xc
00004ea0: pop          {r4, r5, r6, r7, pc}
00004ea2: nop          
00004ea4: cmp          r7, #0x6c
00004ea6: movs         r0, r0
00004ea8: adds         r0, #0x5c
00004eaa: movs         r0, r0
00004eac: adds         r7, #0x9e
00004eae: movs         r0, r0
00004eb0: cmp          r7, #0x4c
00004eb2: movs         r0, r0
00004eb4: adds         r4, #0x56
00004eb6: movs         r0, r0
00004eb8: adds         r7, #0x7e
00004eba: movs         r0, r0
