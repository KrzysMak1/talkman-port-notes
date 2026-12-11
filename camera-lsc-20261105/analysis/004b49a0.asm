004b49a0: push.w       {r3, r4, r5, r6, r7, r8, sb, sl, fp, lr}
004b49a4: add.w        fp, sp, #0x20
004b49a8: mov          r8, r2
004b49aa: mov          sb, r1
004b49ac: mov.w        sl, #0
004b49b0: cmp          r1, #0
004b49b2: beq.w        #0x4b4be0
004b49b6: add.w        r5, r1, #0xb4
004b49ba: ldm          r5!, {r0, r3, r4}
004b49bc: add.w        r6, r2, #0xb4
004b49c0: stm          r6!, {r0, r3, r4}
004b49c2: add.w        r6, r1, #0xcc
004b49c6: ldm          r6!, {r0, r3, r4, r5}
004b49c8: add.w        r7, r2, #0xcc
004b49cc: stm          r7!, {r0, r3, r4, r5}
004b49ce: add.w        r5, r1, #0xc0
004b49d2: ldm          r5!, {r0, r3, r4}
004b49d4: add.w        r6, r2, #0xc0
004b49d8: stm          r6!, {r0, r3, r4}
004b49da: ldr.w        r3, [r1, #0xa0]
004b49de: cbz          r3, #0x4b49ec
004b49e0: ldr.w        r3, [r1, #0xa4]
004b49e4: cbz          r3, #0x4b49ec
004b49e6: ldr.w        r3, [r1, #0xa8]
004b49ea: cbnz         r3, #0x4b49f2
004b49ec: ldr.w        r3, [sb, #0xac]
004b49f0: cbz          r3, #0x4b4a1e
004b49f2: ldrsh.w      r3, [sb, #0xb0]
004b49f6: cmp          r3, #0
004b49f8: ble          #0x4b4a1e
004b49fa: add.w        r4, sb, #0xa0
004b49fe: ldm.w        r4, {r0, r1, r2, r3}
004b4a02: add.w        r5, r8, #0xa0
004b4a06: stm.w        r5, {r0, r1, r2, r3}
004b4a0a: ldr          r3, [r4, #0x10]
004b4a0c: add.w        r0, r8, #0xa0
004b4a10: str          r3, [r5, #0x10]
004b4a12: bl           #0x4acb1c
004b4a16: cbnz         r0, #0x4b4a22
004b4a18: ldr.w        sl, [pc, #0x1d4] ; literal 0xfffffefc
004b4a1c: b            #0x4b4a22
004b4a1e: ldr.w        sl, [pc, #0x1cc] ; literal 0xfffffefa
004b4a22: ldr.w        r3, [sb]
004b4a26: movs         r6, #0
004b4a28: vldr         s0, [pc, #0x1bc]
004b4a2c: mvns         r7, r6
004b4a2e: cbz          r3, #0x4b4a74
004b4a30: ldr.w        r3, [sb, #4]
004b4a34: cbz          r3, #0x4b4a74
004b4a36: ldr.w        r3, [sb, #8]
004b4a3a: cbz          r3, #0x4b4a74
004b4a3c: ldr.w        r3, [sb, #0x18]
004b4a40: cbz          r3, #0x4b4a74
004b4a42: ldrsh.w      r3, [sb, #0x32]
004b4a46: cmp          r3, #0
004b4a48: ble          #0x4b4a74
004b4a4a: ldrsh.w      r3, [sb, #0x34]
004b4a4e: cmp          r3, #0
004b4a50: ble          #0x4b4a74
004b4a52: ldm.w        sb, {r0, r1, r2, r3}
004b4a56: mov          r4, sb
004b4a58: adds         r4, #0x10
004b4a5a: stm.w        r8, {r0, r1, r2, r3}
004b4a5e: ldm          r4!, {r0, r1, r2, r3}
004b4a60: mov          r5, r8
004b4a62: adds         r5, #0x10
004b4a64: stm          r5!, {r0, r1, r2, r3}
004b4a66: ldm          r4!, {r0, r1, r2, r3}
004b4a68: stm          r5!, {r0, r1, r2, r3}
004b4a6a: ldm          r4!, {r0, r1, r2, r3}
004b4a6c: stm          r5!, {r0, r1, r2, r3}
004b4a6e: ldm          r4!, {r0, r1, r2, r3}
004b4a70: stm          r5!, {r0, r1, r2, r3}
004b4a72: b            #0x4b4abc
004b4a74: strd         r6, r6, [r8]
004b4a78: strd         r6, r6, [r8, #8]
004b4a7c: strd         r6, r6, [r8, #0x14]
004b4a80: str.w        r6, [r8, #0x10]
004b4a84: str.w        r6, [r8, #0x1c]
004b4a88: strb.w       r6, [r8, #0x20]
004b4a8c: str.w        r6, [r8, #0x24]
004b4a90: strb.w       r6, [r8, #0x28]
004b4a94: str.w        r6, [r8, #0x2c]
004b4a98: strb.w       r6, [r8, #0x30]
004b4a9c: strb.w       r6, [r8, #0x36]
004b4aa0: str.w        r6, [r8, #0x38]
004b4aa4: strh.w       r7, [r8, #0x32]
004b4aa8: strh.w       r7, [r8, #0x34]
004b4aac: strd         r6, r6, [r8, #0x3c]
004b4ab0: str.w        r6, [r8, #0x44]
004b4ab4: vstr         s0, [r8, #0x48]
004b4ab8: strb.w       r6, [r8, #0x4c]
004b4abc: ldr.w        r3, [sb, #0x50]
004b4ac0: cbz          r3, #0x4b4b02
004b4ac2: ldr.w        r3, [sb, #0x54]
004b4ac6: cbz          r3, #0x4b4b02
004b4ac8: ldr.w        r3, [sb, #0x58]
004b4acc: cbz          r3, #0x4b4b02
004b4ace: ldr.w        r3, [sb, #0x68]
004b4ad2: cbz          r3, #0x4b4b02
004b4ad4: ldrsh.w      r3, [sb, #0x82]
004b4ad8: cmp          r3, #0
004b4ada: ble          #0x4b4b02
004b4adc: ldrsh.w      r3, [sb, #0x84]
004b4ae0: cmp          r3, #0
004b4ae2: ble          #0x4b4b02
004b4ae4: add.w        r4, sb, #0x50
004b4ae8: ldm          r4!, {r0, r1, r2, r3}
004b4aea: add.w        r5, r8, #0x50
004b4aee: stm          r5!, {r0, r1, r2, r3}
004b4af0: ldm          r4!, {r0, r1, r2, r3}
004b4af2: stm          r5!, {r0, r1, r2, r3}
004b4af4: ldm          r4!, {r0, r1, r2, r3}
004b4af6: stm          r5!, {r0, r1, r2, r3}
004b4af8: ldm          r4!, {r0, r1, r2, r3}
004b4afa: stm          r5!, {r0, r1, r2, r3}
004b4afc: ldm          r4!, {r0, r1, r2, r3}
004b4afe: stm          r5!, {r0, r1, r2, r3}
004b4b00: b            #0x4b4b4a
004b4b02: strd         r6, r6, [r8, #0x50]
004b4b06: strd         r6, r6, [r8, #0x58]
004b4b0a: strd         r6, r6, [r8, #0x64]
004b4b0e: str.w        r6, [r8, #0x60]
004b4b12: str.w        r6, [r8, #0x6c]
004b4b16: strb.w       r6, [r8, #0x70]
004b4b1a: str.w        r6, [r8, #0x74]
004b4b1e: strb.w       r6, [r8, #0x78]
004b4b22: str.w        r6, [r8, #0x7c]
004b4b26: strb.w       r6, [r8, #0x80]
004b4b2a: strb.w       r6, [r8, #0x86]
004b4b2e: str.w        r6, [r8, #0x88]
004b4b32: strh.w       r7, [r8, #0x82]
004b4b36: strh.w       r7, [r8, #0x84]
004b4b3a: strd         r6, r6, [r8, #0x8c]
004b4b3e: str.w        r6, [r8, #0x94]
004b4b42: vstr         s0, [r8, #0x98]
004b4b46: strb.w       r6, [r8, #0x9c]
004b4b4a: ldrb.w       r3, [sb, #0x120]
004b4b4e: mov          r0, sl
004b4b50: strb.w       r3, [r8, #0x120]
004b4b54: ldr.w        r3, [sb, #0x124]
004b4b58: str.w        r3, [r8, #0x124]
004b4b5c: ldr.w        r3, [sb, #0x128]
004b4b60: str.w        r3, [r8, #0x128]
004b4b64: ldr.w        r3, [sb, #0x12c]
004b4b68: str.w        r3, [r8, #0x12c]
004b4b6c: ldr.w        r3, [sb, #0x138]
004b4b70: str.w        r3, [r8, #0x138]
004b4b74: ldr.w        r3, [sb, #0x13c]
004b4b78: str.w        r3, [r8, #0x13c]
004b4b7c: ldr.w        r3, [sb, #0x144]
004b4b80: str.w        r3, [r8, #0x144]
004b4b84: ldr.w        r3, [sb, #0x130]
004b4b88: str.w        r3, [r8, #0x130]
004b4b8c: ldr.w        r3, [sb, #0x134]
004b4b90: str.w        r3, [r8, #0x134]
004b4b94: ldr.w        r3, [sb, #0x140]
004b4b98: str.w        r3, [r8, #0x140]
004b4b9c: ldr.w        r3, [sb, #0x148]
004b4ba0: str.w        r3, [r8, #0x148]
004b4ba4: ldr.w        r3, [sb, #0x14c]
004b4ba8: str.w        r3, [r8, #0x14c]
004b4bac: ldr.w        r3, [sb, #0x150]
004b4bb0: str.w        r3, [r8, #0x150]
004b4bb4: ldr.w        r3, [sb, #0x154]
004b4bb8: str.w        r3, [r8, #0x154]
004b4bbc: ldrh.w       r3, [sb, #0x158]
004b4bc0: strh.w       r3, [r8, #0x158]
004b4bc4: ldrh.w       r3, [sb, #0x15a]
004b4bc8: strh.w       r3, [r8, #0x15a]
004b4bcc: ldrh.w       r3, [sb, #0xdc]
004b4bd0: strh.w       r3, [r8, #0xdc]
004b4bd4: ldr.w        r3, [sb, #0x118]
004b4bd8: str.w        r3, [r8, #0x118]
004b4bdc: pop.w        {r3, r4, r5, r6, r7, r8, sb, sl, fp, pc}
004b4be0: mov          r0, sl
004b4be2: pop.w        {r3, r4, r5, r6, r7, r8, sb, sl, fp, pc}
