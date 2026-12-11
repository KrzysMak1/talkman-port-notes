0040bb18: push         {r0, r1}
0040bb1a: push.w       {r4, fp, lr}
0040bb1e: add.w        fp, sp, #4
0040bb22: bl           #0x4018dc
0040bb26: sub          sp, #0x50
0040bb28: ldr          r2, [pc, #0x190] ; 0x563f6c
0040bb2a: ldr          r3, [sp, #0x60]
0040bb2c: adds         r3, #0x18
0040bb2e: ldr          r3, [r3]
0040bb30: rsb.w        r1, r3, #0x7d000
0040bb34: ldr          r3, [sp, #0x60]
0040bb36: add.w        r0, r3, #0x14
0040bb3a: ldr          r3, [sp, #0x60]
0040bb3c: adds         r3, #0x18
0040bb3e: ldr          r0, [r0]
0040bb40: ldr          r3, [r3]
0040bb42: add          r0, r3
0040bb44: bl           #0x55abb0
0040bb48: str          r0, [sp, #0x2c]
0040bb4a: ldr          r3, [sp, #0x60]
0040bb4c: adds         r3, #0x18
0040bb4e: ldr          r2, [r3]
0040bb50: ldr          r3, [sp, #0x2c]
0040bb52: add          r2, r3
0040bb54: ldr          r3, [sp, #0x60]
0040bb56: adds         r3, #0x18
0040bb58: str          r2, [r3]
0040bb5a: movs         r3, #0
0040bb5c: str          r3, [sp, #0x14]
0040bb5e: movs         r3, #0
0040bb60: str          r3, [sp, #0x3c]
0040bb62: movs         r2, #0xc
0040bb64: movs         r1, #0
0040bb66: add          r0, sp, #0x40
0040bb68: bl           #0x40997c
0040bb6c: mov.w        r3, #0x304
0040bb70: strh.w       r3, [sp, #0x48]
0040bb74: add          r3, sp, #0x40
0040bb76: str          r3, [sp, #0x20]
0040bb78: ldr          r2, [pc, #0x128] ; 0x7467646d
0040bb7a: movw         r1, #0xe854
0040bb7e: mov.w        r0, #0x200
0040bb82: ldr          r3, [pc, #0x134] ; 0x5a2030
0040bb84: ldr          r3, [r3]
0040bb86: blx          r3
0040bb88: str          r0, [sp, #0x24]
0040bb8a: ldr          r3, [sp, #0x24]
0040bb8c: str          r3, [sp, #0x10]
0040bb8e: ldr          r3, [sp, #0x10]
0040bb90: cmp          r3, #0
0040bb92: bne          #0x40bbcc
0040bb94: ldr          r2, [pc, #0x11c] ; 0x563f88
0040bb96: ldr          r3, [sp, #0x60]
0040bb98: adds         r3, #0x18
0040bb9a: ldr          r3, [r3]
0040bb9c: rsb.w        r1, r3, #0x7d000
0040bba0: ldr          r3, [sp, #0x60]
0040bba2: add.w        r0, r3, #0x14
0040bba6: ldr          r3, [sp, #0x60]
0040bba8: adds         r3, #0x18
0040bbaa: ldr          r0, [r0]
0040bbac: ldr          r3, [r3]
0040bbae: add          r0, r3
0040bbb0: bl           #0x55abb0
0040bbb4: str          r0, [sp, #0x34]
0040bbb6: ldr          r3, [sp, #0x60]
0040bbb8: adds         r3, #0x18
0040bbba: ldr          r2, [r3]
0040bbbc: ldr          r3, [sp, #0x34]
0040bbbe: add          r2, r3
0040bbc0: ldr          r3, [sp, #0x60]
0040bbc2: adds         r3, #0x18
0040bbc4: str          r2, [r3]
0040bbc6: ldr          r3, [pc, #0xe8] ; 0xc0000017
0040bbc8: str          r3, [sp, #0x18]
0040bbca: b            #0x40bc90
0040bbcc: movw         r2, #0xe854
0040bbd0: movs         r1, #0
0040bbd2: ldr          r0, [sp, #0x10]
0040bbd4: bl           #0x401040
0040bbd8: ldr          r0, [sp, #0x60]
0040bbda: bl           #0x411308
0040bbde: str          r0, [sp, #0x1c]
0040bbe0: ldr          r3, [sp, #0x1c]
0040bbe2: cmp          r3, #0
0040bbe4: bne          #0x40bc78
0040bbe6: add          r3, sp, #0x3c
0040bbe8: str          r3, [sp, #8]
0040bbea: movw         r3, #0xe854
0040bbee: str          r3, [sp, #4]
0040bbf0: ldr          r3, [sp, #0x10]
0040bbf2: str          r3, [sp]
0040bbf4: movs         r3, #0xc
0040bbf6: ldr          r2, [sp, #0x20]
0040bbf8: movs         r1, #6
0040bbfa: ldr          r0, [sp, #0x60]
0040bbfc: adds         r0, #0x10
0040bbfe: ldr          r0, [r0]
0040bc00: bl           #0x4122cc
0040bc04: str          r0, [sp, #0x28]
0040bc06: ldr          r3, [sp, #0x28]
0040bc08: str          r3, [sp, #0x14]
0040bc0a: ldr          r3, [sp, #0x14]
0040bc0c: cmp          r3, #0
0040bc0e: bne          #0x40bc44
0040bc10: ldr          r2, [pc, #0x98] ; 0x563fc0
0040bc12: ldr          r3, [sp, #0x60]
0040bc14: adds         r3, #0x18
0040bc16: ldr          r3, [r3]
0040bc18: rsb.w        r1, r3, #0x7d000
0040bc1c: ldr          r3, [sp, #0x60]
0040bc1e: add.w        r0, r3, #0x14
0040bc22: ldr          r3, [sp, #0x60]
0040bc24: adds         r3, #0x18
0040bc26: ldr          r0, [r0]
0040bc28: ldr          r3, [r3]
0040bc2a: add          r0, r3
0040bc2c: bl           #0x55abb0
0040bc30: str          r0, [sp, #0x30]
0040bc32: ldr          r3, [sp, #0x60]
0040bc34: adds         r3, #0x18
0040bc36: ldr          r2, [r3]
0040bc38: ldr          r3, [sp, #0x30]
0040bc3a: add          r2, r3
0040bc3c: ldr          r3, [sp, #0x60]
0040bc3e: adds         r3, #0x18
0040bc40: str          r2, [r3]
0040bc42: b            #0x40bc78
0040bc44: ldr          r3, [sp, #0x14]
0040bc46: ldr          r2, [pc, #0x60] ; 0x563fe8
0040bc48: ldr          r1, [sp, #0x60]
0040bc4a: adds         r1, #0x18
0040bc4c: ldr          r1, [r1]
0040bc4e: rsb.w        r1, r1, #0x7d000
0040bc52: ldr          r0, [sp, #0x60]
0040bc54: add.w        r4, r0, #0x14
0040bc58: ldr          r0, [sp, #0x60]
0040bc5a: adds         r0, #0x18
0040bc5c: ldr          r4, [r4]
0040bc5e: ldr          r0, [r0]
0040bc60: add          r0, r4
0040bc62: bl           #0x55abb0
0040bc66: str          r0, [sp, #0x38]
0040bc68: ldr          r3, [sp, #0x60]
0040bc6a: adds         r3, #0x18
0040bc6c: ldr          r2, [r3]
0040bc6e: ldr          r3, [sp, #0x38]
0040bc70: add          r2, r3
0040bc72: ldr          r3, [sp, #0x60]
0040bc74: adds         r3, #0x18
0040bc76: str          r2, [r3]
0040bc78: ldr          r3, [sp, #0x10]
0040bc7a: cmp          r3, #0
0040bc7c: beq          #0x40bc8c
0040bc7e: ldr          r1, [pc, #0x24] ; 0x7467646d
0040bc80: ldr          r0, [sp, #0x10]
0040bc82: ldr          r3, [pc, #0x1c] ; 0x5a2148
0040bc84: ldr          r3, [r3]
0040bc86: blx          r3
0040bc88: movs         r3, #0
0040bc8a: str          r3, [sp, #0x10]
0040bc8c: ldr          r3, [sp, #0x14]
0040bc8e: str          r3, [sp, #0x18]
0040bc90: ldr          r0, [sp, #0x18]
0040bc92: add          sp, #0x50
0040bc94: bl           #0x4018f4
0040bc98: pop.w        {r4, fp}
0040bc9c: ldr          pc, [sp], #0xc
