00492ad8: push.w       {r2, r3, r4, r5, fp, lr}
00492adc: add.w        fp, sp, #0x10
00492ae0: mov          r4, r1
00492ae2: ldr          r3, [r4, #8]
00492ae4: mov          r5, r2
00492ae6: cmp          r3, #0
00492ae8: bne          #0x492b80
00492aea: ldrsh.w      r3, [r1, #0x30]
00492aee: cmp          r3, #0x24
00492af0: blt.w        #0x492c92
00492af4: ldrsh.w      r1, [r1, #0x32]
00492af8: cmp          r1, #0x1a
00492afa: blt.w        #0x492c92
00492afe: cmp          r3, #0x6c
00492b00: bgt.w        #0x492c92
00492b04: cmp          r1, #0x51
00492b06: bgt.w        #0x492c92
00492b0a: ldr          r3, [r4, #0x10]
00492b0c: cbnz         r3, #0x492b38
00492b0e: ldr          r1, [r4, #0x14]
00492b10: cbz          r1, #0x492b1e
00492b12: ldr          r3, [r4, #0x18]
00492b14: cbz          r3, #0x492b1e
00492b16: ldr          r3, [r4, #0x24]
00492b18: cbz          r3, #0x492b1e
00492b1a: ldr          r3, [r4, #0x2c]
00492b1c: cbnz         r3, #0x492b52
00492b1e: ldr          r3, [r4, #0x2c]
00492b20: ldr          r2, [r4, #0x18]
00492b22: movw         r0, #0xea18
00492b26: movt         r0, #0x57
00492b2a: str          r3, [sp]
00492b2c: ldr          r3, [r4, #0x24]
00492b2e: bl           #0x442b80
00492b32: movs         r0, #0
00492b34: pop.w        {r2, r3, r4, r5, fp, pc}
00492b38: cmp          r3, #1
00492b3a: bne.w        #0x492c92
00492b3e: ldr          r1, [r4, #0x14]
00492b40: cbz          r1, #0x492b62
00492b42: ldr          r3, [r4, #0x1c]
00492b44: cbz          r3, #0x492b62
00492b46: ldr          r3, [r4, #0x20]
00492b48: cbz          r3, #0x492b62
00492b4a: ldr          r3, [r4, #0x24]
00492b4c: cbz          r3, #0x492b62
00492b4e: ldr          r3, [r4, #0x2c]
00492b50: cbz          r3, #0x492b62
00492b52: movs         r3, #1
00492b54: mov          r1, r4
00492b56: strb         r3, [r5]
00492b58: bl           #0x49320c
00492b5c: movs         r0, #0
00492b5e: pop.w        {r2, r3, r4, r5, fp, pc}
00492b62: ldr          r3, [r4, #0x2c]
00492b64: ldr          r2, [r4, #0x1c]
00492b66: movw         r0, #0xea70
00492b6a: movt         r0, #0x57
00492b6e: str          r3, [sp, #4]
00492b70: ldr          r3, [r4, #0x24]
00492b72: str          r3, [sp]
00492b74: ldr          r3, [r4, #0x20]
00492b76: bl           #0x442b80
00492b7a: movs         r0, #0
00492b7c: pop.w        {r2, r3, r4, r5, fp, pc}
00492b80: cmp          r3, #1
00492b82: bne.w        #0x492c92
00492b86: ldrsh.w      r3, [r4, #0x70]
00492b8a: cmp          r3, #0x24
00492b8c: blt.w        #0x492c92
00492b90: ldrsh.w      r2, [r4, #0x72]
00492b94: cmp          r2, #0x1a
00492b96: blt          #0x492c92
00492b98: cmp          r3, #0x6c
00492b9a: bgt          #0x492c92
00492b9c: cmp          r2, #0x51
00492b9e: bgt          #0x492c92
00492ba0: ldr          r3, [r4, #0x38]
00492ba2: cbnz         r3, #0x492c0c
00492ba4: ldr          r1, [r4, #0x54]
00492ba6: cbz          r1, #0x492bdc
00492ba8: ldr          r3, [r4, #0x58]
00492baa: cbz          r3, #0x492bdc
00492bac: ldr          r3, [r4, #0x64]
00492bae: cbz          r3, #0x492bdc
00492bb0: ldr          r3, [r4, #0x40]
00492bb2: cbz          r3, #0x492bdc
00492bb4: ldr          r3, [r4, #0x44]
00492bb6: cbz          r3, #0x492bdc
00492bb8: ldr          r3, [r4, #0x50]
00492bba: cbz          r3, #0x492bdc
00492bbc: ldr          r3, [r4, #0x6c]
00492bbe: cbz          r3, #0x492bdc
00492bc0: ldr          r3, [r4, #0x68]
00492bc2: cbz          r3, #0x492bdc
00492bc4: ldrb.w       r3, [r4, #0x3c]
00492bc8: cmp          r3, #8
00492bca: blo          #0x492bdc
00492bcc: ldrsh.w      r3, [r4, #0x74]
00492bd0: cmp          r3, #0
00492bd2: ble          #0x492bdc
00492bd4: ldrsh.w      r3, [r4, #0x76]
00492bd8: cmp          r3, #0
00492bda: bgt          #0x492c50
00492bdc: ldr          r3, [r4, #0x6c]
00492bde: ldr          r2, [r4, #0x58]
00492be0: movw         r0, #0xead8
00492be4: movt         r0, #0x57
00492be8: str          r3, [sp]
00492bea: ldr          r3, [r4, #0x64]
00492bec: bl           #0x442b80
00492bf0: ldr          r3, [r4, #0x68]
00492bf2: ldrd         r1, r2, [r4, #0x40]
00492bf6: movw         r0, #0xeb40
00492bfa: movt         r0, #0x57
00492bfe: str          r3, [sp]
00492c00: ldr          r3, [r4, #0x50]
00492c02: bl           #0x442b80
00492c06: movs         r0, #0
00492c08: pop.w        {r2, r3, r4, r5, fp, pc}
00492c0c: cmp          r3, #1
00492c0e: bne          #0x492c92
00492c10: ldr          r1, [r4, #0x54]
00492c12: cbz          r1, #0x492c60
00492c14: ldr          r3, [r4, #0x5c]
00492c16: cbz          r3, #0x492c60
00492c18: ldr          r3, [r4, #0x60]
00492c1a: cbz          r3, #0x492c60
00492c1c: ldr          r3, [r4, #0x64]
00492c1e: cbz          r3, #0x492c60
00492c20: ldr          r3, [r4, #0x40]
00492c22: cbz          r3, #0x492c60
00492c24: ldr          r3, [r4, #0x48]
00492c26: cbz          r3, #0x492c60
00492c28: ldr          r3, [r4, #0x4c]
00492c2a: cbz          r3, #0x492c60
00492c2c: ldr          r3, [r4, #0x50]
00492c2e: cbz          r3, #0x492c60
00492c30: ldr          r3, [r4, #0x6c]
00492c32: cbz          r3, #0x492c60
00492c34: ldr          r3, [r4, #0x68]
00492c36: cbz          r3, #0x492c60
00492c38: ldrb.w       r3, [r4, #0x3c]
00492c3c: cmp          r3, #8
00492c3e: blo          #0x492c60
00492c40: ldrsh.w      r3, [r4, #0x74]
00492c44: cmp          r3, #0
00492c46: ble          #0x492c60
00492c48: ldrsh.w      r3, [r4, #0x76]
00492c4c: cmp          r3, #0
00492c4e: ble          #0x492c60
00492c50: movs         r3, #1
00492c52: mov          r1, r4
00492c54: strb         r3, [r5]
00492c56: bl           #0x493368
00492c5a: movs         r0, #0
00492c5c: pop.w        {r2, r3, r4, r5, fp, pc}
00492c60: ldr          r3, [r4, #0x6c]
00492c62: ldr          r2, [r4, #0x5c]
00492c64: movw         r0, #0xeba8
00492c68: movt         r0, #0x57
00492c6c: str          r3, [sp, #4]
00492c6e: ldr          r3, [r4, #0x64]
00492c70: str          r3, [sp]
00492c72: ldr          r3, [r4, #0x60]
00492c74: bl           #0x442b80
00492c78: ldr          r3, [r4, #0x68]
00492c7a: ldr          r2, [r4, #0x48]
00492c7c: ldr          r1, [r4, #0x40]
00492c7e: str          r3, [sp, #4]
00492c80: ldr          r3, [r4, #0x50]
00492c82: movw         r0, #0xec20
00492c86: movt         r0, #0x57
00492c8a: str          r3, [sp]
00492c8c: ldr          r3, [r4, #0x4c]
00492c8e: bl           #0x442b80
00492c92: movs         r0, #0
00492c94: pop.w        {r2, r3, r4, r5, fp, pc}
