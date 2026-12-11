00004f64: push         {r4, r5, r6, r7, lr}
00004f66: sub          sp, #0xc
00004f68: mov          r5, r0
00004f6a: mov          r4, r1
00004f6c: cbz          r5, #0x4f8e
00004f6e: cbz          r4, #0x4f8e
00004f70: movw         r0, #0x312c
00004f74: ldr          r7, [r5, r0]
00004f76: cbz          r7, #0x4fae
00004f78: add.w        r6, r5, #0x10
00004f7c: mov          r0, r6
00004f7e: blx          #0x1794
00004f82: ldr          r0, [r5, #0x48]
00004f84: cbz          r0, #0x4fcc
00004f86: movw         r0, #0xcb60
00004f8a: add          r0, r7
00004f8c: b            #0x4fde
00004f8e: ldr          r1, [pc, #0x60]
00004f90: movw         r0, #0xd0a
00004f94: ldr          r2, [pc, #0x5c]
00004f96: ldr          r3, [pc, #0x60]
00004f98: add          r1, pc
00004f9a: add          r2, pc
00004f9c: strd         r0, r5, [sp]
00004fa0: add          r3, pc
00004fa2: movs         r0, #6
00004fa4: str          r4, [sp, #8]
00004fa6: blx          #0x1614
00004faa: movs         r4, #0
00004fac: b            #0x4fea
00004fae: ldr          r1, [pc, #0x4c]
00004fb0: movs         r4, #0
00004fb2: ldr          r2, [pc, #0x4c]
00004fb4: movw         r0, #0xd12
00004fb8: ldr          r3, [pc, #0x48]
00004fba: add          r1, pc
00004fbc: add          r2, pc
00004fbe: strd         r0, r4, [sp]
00004fc2: add          r3, pc
00004fc4: movs         r0, #6
00004fc6: blx          #0x1614
00004fca: b            #0x4fea
00004fcc: movw         r0, #0xcb60
00004fd0: ldr          r2, [r4]
00004fd2: ldr          r1, [r7, r0]
00004fd4: add          r0, r7
00004fd6: cmp          r1, r2
00004fd8: itt          ne
00004fda: movne        r1, #1
00004fdc: strne        r1, [r5, #0x48]
00004fde: ldr          r1, [r4]
00004fe0: str          r1, [r0]
00004fe2: mov          r0, r6
00004fe4: blx          #0x17a0
00004fe8: movs         r4, #1
00004fea: mov          r0, r4
00004fec: add          sp, #0xc
00004fee: pop          {r4, r5, r6, r7, pc}
00004ff0: cmp          r6, #0x40
00004ff2: movs         r0, r0
00004ff4: cmp          r7, #0x30
00004ff6: movs         r0, r0
00004ff8: adds         r6, #0xb8
00004ffa: movs         r0, r0
00004ffc: cmp          r6, #0x1e
00004ffe: movs         r0, r0
00005000: adds         r3, #0x28
00005002: movs         r0, r0
00005004: adds         r6, #0x96
00005006: movs         r0, r0
