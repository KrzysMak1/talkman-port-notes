004d5bb0: push.w       {r4, r5, r6, r7, r8, sb, sl, fp, lr}
004d5bb4: add.w        fp, sp, #0x1c
004d5bb8: sub          sp, #0x2c
004d5bba: ldr.w        r8, [r0, #0xd4]
004d5bbe: movs         r3, #0
004d5bc0: movs         r7, #0
004d5bc2: cmp.w        r8, #0
004d5bc6: mov          lr, r1
004d5bc8: mov          r5, r0
004d5bca: strb.w       r3, [r0, #0x13c]
004d5bce: beq          #0x4d5bdc
004d5bd0: ldr.w        r3, [r8, #0xc]
004d5bd4: cbz          r3, #0x4d5bdc
004d5bd6: ldrb.w       r3, [r8]
004d5bda: cbnz         r3, #0x4d5bde
004d5bdc: ldr          r7, [pc, #0x2c0] ; literal 0xfffffefc
004d5bde: ldrd         r0, r1, [r5, #0x114]
004d5be2: cmp.w        lr, #0
004d5be6: mov          r4, r0
004d5be8: mov          r6, r1
004d5bea: ble          #0x4d5c00
004d5bec: cmp          r2, #0
004d5bee: ble          #0x4d5c00
004d5bf0: cmp          lr, r0
004d5bf2: mov          r4, lr
004d5bf4: it           hi
004d5bf6: movhi        r4, r0
004d5bf8: cmp          r2, r1
004d5bfa: mov          r6, r2
004d5bfc: it           hi
004d5bfe: movhi        r6, r1
004d5c00: cmp          r7, #0
004d5c02: bne.w        #0x4d5e92
004d5c06: ldrb.w       r3, [r5, #0x13d]
004d5c0a: str          r3, [sp, #0x28]
004d5c0c: cbnz         r3, #0x4d5c22
004d5c0e: ldr.w        r3, [r5, #0x11c]
004d5c12: cmp          r4, r3
004d5c14: beq.w        #0x4d5e92
004d5c18: ldr.w        r3, [r5, #0x120]
004d5c1c: cmp          r6, r3
004d5c1e: beq.w        #0x4d5e92
004d5c22: movs         r2, #0
004d5c24: strd         r2, r2, [sp, #0x18]
004d5c28: mov          lr, r2
004d5c2a: mov          sb, r2
004d5c2c: strd         r2, r2, [sp, #0x20]
004d5c30: mov          sl, r2
004d5c32: cbz          r4, #0x4d5c64
004d5c34: add          r3, sp, #0x24
004d5c36: str          r3, [sp, #0x14]
004d5c38: add          r3, sp, #0x20
004d5c3a: str          r3, [sp, #0x10]
004d5c3c: add          r3, sp, #0x1c
004d5c3e: str          r3, [sp, #0xc]
004d5c40: add          r3, sp, #0x18
004d5c42: str          r3, [sp, #8]
004d5c44: ldr.w        r3, [r5, #0x108]
004d5c48: mov          r2, r4
004d5c4a: str          r3, [sp, #4]
004d5c4c: ldr.w        r3, [r5, #0x104]
004d5c50: str          r3, [sp]
004d5c52: mov          r3, r6
004d5c54: bl           #0x4d5ea4
004d5c58: ldrd         r2, lr, [sp, #0x18]
004d5c5c: ldrd         sb, sl, [sp, #0x20]
004d5c60: mov          r7, r0
004d5c62: b            #0x4d5c66
004d5c64: ldr          r7, [pc, #0x234] ; literal 0xfffffefa
004d5c66: strd         r4, r6, [r5, #0x11c]
004d5c6a: strd         r4, r6, [r5, #0x60]
004d5c6e: ldrh.w       r3, [r8, #2]
004d5c72: str          r3, [r5, #0x5c]
004d5c74: ldr          r3, [sp, #0x28]
004d5c76: cbnz         r3, #0x4d5ca0
004d5c78: ldr.w        r3, [r5, #0x124]
004d5c7c: cmp          r2, r3
004d5c7e: bne          #0x4d5ca0
004d5c80: ldr.w        r3, [r5, #0x128]
004d5c84: cmp          lr, r3
004d5c86: bne          #0x4d5ca0
004d5c88: ldr.w        r3, [r5, #0x12c]
004d5c8c: cmp          sb, r3
004d5c8e: bne          #0x4d5ca0
004d5c90: ldr.w        r3, [r5, #0x130]
004d5c94: cmp          sl, r3
004d5c96: bne          #0x4d5ca0
004d5c98: movs         r0, #0
004d5c9a: add          sp, #0x2c
004d5c9c: pop.w        {r4, r5, r6, r7, r8, sb, sl, fp, pc}
004d5ca0: movs         r3, #0
004d5ca2: strb.w       r3, [r5, #0x13d]
004d5ca6: strd         r2, lr, [r5, #0x124]
004d5caa: strd         sb, sl, [r5, #0x12c]
004d5cae: cmp          r7, #0
004d5cb0: bne.w        #0x4d5e88
004d5cb4: ldrb.w       r3, [r8]
004d5cb8: movs         r6, #0
004d5cba: cmp          r3, #0
004d5cbc: beq.w        #0x4d5e7a
004d5cc0: ldr.w        r3, [r5, #0xd4]
004d5cc4: ldr          r3, [r3, #0xc]
004d5cc6: ldr.w        r2, [r3, r6, lsl #2]
004d5cca: ldr          r3, [r2, #0x1c]
004d5ccc: cmp          r3, #0
004d5cce: beq.w        #0x4d5e6a
004d5cd2: ldr          r3, [r2, #0x20]
004d5cd4: cmp          r3, #0
004d5cd6: beq.w        #0x4d5e6a
004d5cda: ldr          r3, [r2, #0x14]
004d5cdc: cmp          r3, #0
004d5cde: beq.w        #0x4d5e6a
004d5ce2: ldr          r3, [r2, #0x18]
004d5ce4: cmp          r3, #0
004d5ce6: beq.w        #0x4d5e6a
004d5cea: ldrh         r3, [r2]
004d5cec: cmp          r3, #0
004d5cee: beq.w        #0x4d5e6a
004d5cf2: ldrh         r3, [r2, #2]
004d5cf4: cmp          r3, #0
004d5cf6: beq.w        #0x4d5e6a
004d5cfa: ldr.w        r3, [r5, #0xdc]
004d5cfe: ldr          r3, [r3, #0xc]
004d5d00: ldr.w        r0, [r3, r6, lsl #2]
004d5d04: ldr.w        r3, [r5, #0x10c]
004d5d08: ldrh         r2, [r0]
004d5d0a: cmp          r3, r2
004d5d0c: bne          #0x4d5d18
004d5d0e: ldrh         r2, [r0, #2]
004d5d10: ldr.w        r3, [r5, #0x110]
004d5d14: cmp          r3, r2
004d5d16: beq          #0x4d5d36
004d5d18: bl           #0x4d3618
004d5d1c: ldr.w        r3, [r5, #0x110]
004d5d20: uxth         r2, r3
004d5d22: ldr.w        r3, [r5, #0x10c]
004d5d26: uxth         r1, r3
004d5d28: ldr.w        r3, [r5, #0xdc]
004d5d2c: ldr          r3, [r3, #0xc]
004d5d2e: ldr.w        r0, [r3, r6, lsl #2]
004d5d32: bl           #0x4d3518
004d5d36: ldrd         r3, r1, [r5, #0xd4]
004d5d3a: ldr          r2, [r3, #0xc]
004d5d3c: ldr          r0, [r1, #0xc]
004d5d3e: ldr.w        r2, [r2, r6, lsl #2]
004d5d42: ldr.w        r3, [r0, r6, lsl #2]
004d5d46: add.w        r0, r2, #8
004d5d4a: add.w        r4, r3, #8
004d5d4e: ldm          r0!, {r1, r2, r3}
004d5d50: stm          r4!, {r1, r2, r3}
004d5d52: ldrd         r2, r3, [r5, #0xd4]
004d5d56: ldr          r1, [r2, #0xc]
004d5d58: ldr          r0, [r3, #0xc]
004d5d5a: ldr.w        r2, [r1, r6, lsl #2]
004d5d5e: ldr.w        r1, [r0, r6, lsl #2]
004d5d62: ldrb         r2, [r2, #4]
004d5d64: strb         r2, [r1, #4]
004d5d66: ldrd         r3, r2, [r5, #0xd4]
004d5d6a: ldr          r1, [r3, #0xc]
004d5d6c: ldr          r0, [r2, #0xc]
004d5d6e: ldr.w        r3, [r1, r6, lsl #2]
004d5d72: ldr.w        r1, [r0, r6, lsl #2]
004d5d76: ldrb.w       r3, [r3, #0x24]
004d5d7a: strb.w       r3, [r1, #0x24]
004d5d7e: ldrd         r2, r3, [r5, #0xd4]
004d5d82: ldr          r1, [r2, #0xc]
004d5d84: ldr          r0, [r3, #0xc]
004d5d86: ldr.w        r2, [r1, r6, lsl #2]
004d5d8a: ldr.w        r1, [r0, r6, lsl #2]
004d5d8e: ldrb.w       r2, [r2, #0x25]
004d5d92: strb.w       r2, [r1, #0x25]
004d5d96: ldr.w        r3, [r5, #0xd4]
004d5d9a: ldr.w        r2, [r5, #0xdc]
004d5d9e: ldr          r1, [r3, #0xc]
004d5da0: ldr          r0, [r2, #0xc]
004d5da2: ldr.w        r1, [r1, r6, lsl #2]
004d5da6: ldr.w        r3, [r0, r6, lsl #2]
004d5daa: add.w        r0, r1, #8
004d5dae: add.w        r4, r3, #8
004d5db2: ldm          r0!, {r1, r2, r3}
004d5db4: stm          r4!, {r1, r2, r3}
004d5db6: ldr.w        r2, [r5, #0xd4]
004d5dba: ldr.w        r3, [r5, #0xdc]
004d5dbe: ldr          r1, [r2, #0xc]
004d5dc0: ldr          r0, [r3, #0xc]
004d5dc2: ldr.w        r2, [r1, r6, lsl #2]
004d5dc6: ldr.w        r1, [r0, r6, lsl #2]
004d5dca: ldrb         r2, [r2, #4]
004d5dcc: strb         r2, [r1, #4]
004d5dce: ldr.w        r3, [r5, #0xd4]
004d5dd2: ldr.w        r2, [r5, #0xdc]
004d5dd6: ldr          r1, [r3, #0xc]
004d5dd8: ldr          r0, [r2, #0xc]
004d5dda: ldr.w        r3, [r1, r6, lsl #2]
004d5dde: ldr.w        r1, [r0, r6, lsl #2]
004d5de2: ldrb.w       r3, [r3, #0x24]
004d5de6: strb.w       r3, [r1, #0x24]
004d5dea: ldr.w        r2, [r5, #0xd4]
004d5dee: ldr.w        r3, [r5, #0xdc]
004d5df2: ldr          r1, [r2, #0xc]
004d5df4: ldr          r0, [r3, #0xc]
004d5df6: ldr.w        r2, [r1, r6, lsl #2]
004d5dfa: ldr.w        r1, [r0, r6, lsl #2]
004d5dfe: ldrb.w       r2, [r2, #0x25]
004d5e02: strb.w       r2, [r1, #0x25]
004d5e06: ldrd         r1, r3, [r5, #0x12c]
004d5e0a: ldr.w        r2, [r5, #0x128]
004d5e0e: ldr.w        r0, [r5, #0xd8]
004d5e12: str          r1, [sp, #8]
004d5e14: ldr.w        r1, [r5, #0xdc]
004d5e18: str          r3, [sp, #0xc]
004d5e1a: ldr.w        r3, [r5, #0x124]
004d5e1e: str          r2, [sp, #4]
004d5e20: ldr          r2, [r1, #0xc]
004d5e22: ldr          r1, [r0, #0xc]
004d5e24: ldr.w        r0, [r5, #0xd4]
004d5e28: str          r3, [sp]
004d5e2a: ldr.w        r3, [r2, r6, lsl #2]
004d5e2e: ldr.w        r2, [r1, r6, lsl #2]
004d5e32: ldr          r1, [r0, #0xc]
004d5e34: mov          r0, r5
004d5e36: ldr.w        r1, [r1, r6, lsl #2]
004d5e3a: bl           #0x4d5f70
004d5e3e: orrs         r7, r0
004d5e40: bne          #0x4d5e6a
004d5e42: ldr.w        r1, [r5, #0xd8]
004d5e46: ldrd         r3, r2, [r5, #0x124]
004d5e4a: ldr          r0, [r1, #0xc]
004d5e4c: subs         r2, r2, r3
004d5e4e: adds         r2, r2, #1
004d5e50: ldr.w        r3, [r0, r6, lsl #2]
004d5e54: strh         r2, [r3]
004d5e56: ldr.w        r3, [r5, #0xd8]
004d5e5a: ldrd         r2, r1, [r5, #0x12c]
004d5e5e: ldr          r0, [r3, #0xc]
004d5e60: subs         r1, r1, r2
004d5e62: adds         r1, r1, #1
004d5e64: ldr.w        r2, [r0, r6, lsl #2]
004d5e68: strh         r1, [r2, #2]
004d5e6a: ldr.w        r3, [r5, #0xd4]
004d5e6e: adds         r6, r6, #1
004d5e70: ldrb         r3, [r3]
004d5e72: cmp          r6, r3
004d5e74: blt.w        #0x4d5cc0
004d5e78: cbnz         r7, #0x4d5e88
004d5e7a: movs         r3, #1
004d5e7c: strb.w       r3, [r5, #0x13c]
004d5e80: mov          r0, r7
004d5e82: add          sp, #0x2c
004d5e84: pop.w        {r4, r5, r6, r7, r8, sb, sl, fp, pc}
004d5e88: mvn          r3, #0
004d5e8c: strd         r3, r3, [r5, #0x5c]
004d5e90: str          r3, [r5, #0x64]
004d5e92: mov          r0, r7
004d5e94: add          sp, #0x2c
004d5e96: pop.w        {r4, r5, r6, r7, r8, sb, sl, fp, pc}
