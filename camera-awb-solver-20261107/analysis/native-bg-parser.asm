000189a0: push.w       {r4, r5, r6, r7, r8, sb, sl, fp, lr}
000189a4: sub          sp, #0x5c
000189a6: cbz          r0, #0x189ae
000189a8: cbz          r1, #0x189ae
000189aa: cbz          r2, #0x189ae
000189ac: cbnz         r3, #0x189d0
000189ae: str          r1, [sp, #8]
000189b0: mov.w        r4, #0x21c
000189b4: str          r2, [sp, #0xc]
000189b6: str          r3, [sp, #0x10]
000189b8: ldr          r1, [pc, #0x220]
000189ba: ldr          r2, [pc, #0x224]
000189bc: ldr          r3, [pc, #0x224]
000189be: str          r0, [sp, #4]
000189c0: movs         r0, #6
000189c2: str          r4, [sp]
000189c4: add          r1, pc
000189c6: add          r2, pc
000189c8: add          r3, pc
000189ca: blx          #0x4fb8
000189ce: b            #0x18a1a
000189d0: ldr.w        r4, [r2, #0xc4]
000189d4: cbnz         r4, #0x189ec
000189d6: ldr          r1, [pc, #0x210]
000189d8: movw         r2, #0x226
000189dc: str          r2, [sp]
000189de: movs         r0, #6
000189e0: ldr          r2, [pc, #0x208]
000189e2: ldr          r3, [pc, #0x20c]
000189e4: add          r1, pc
000189e6: add          r2, pc
000189e8: add          r3, pc
000189ea: b            #0x18a38
000189ec: ldr.w        r5, [r1, #0xa4]
000189f0: ldr          r6, [pc, #0x1e4]
000189f2: ldr          r3, [r1, #0xc]
000189f4: cmp          r5, r6
000189f6: orr          r4, r3, #0x80
000189fa: str          r4, [r1, #0xc]
000189fc: beq          #0x18a1e
000189fe: ldr          r1, [pc, #0x1f4]
00018a00: mov.w        r2, #0x230
00018a04: stm.w        sp, {r2, r5}
00018a08: ldr          r3, [pc, #0x1ec]
00018a0a: movs         r0, #6
00018a0c: ldr          r2, [pc, #0x1ec]
00018a0e: str          r6, [sp, #8]
00018a10: add          r1, pc
00018a12: add          r2, pc
00018a14: add          r3, pc
00018a16: blx          #0x4fb8
00018a1a: movs         r4, #0
00018a1c: b            #0x18bd0
00018a1e: ldr.w        r4, [r1, #0xa0]
00018a22: cbnz         r4, #0x18a3e
00018a24: ldr          r1, [pc, #0x1d8]
00018a26: movw         r0, #0x235
00018a2a: ldr          r2, [pc, #0x1d8]
00018a2c: ldr          r3, [pc, #0x1d8]
00018a2e: str          r0, [sp]
00018a30: movs         r0, #6
00018a32: add          r1, pc
00018a34: add          r2, pc
00018a36: add          r3, pc
00018a38: blx          #0x4fb8
00018a3c: b            #0x18bd0
00018a3e: add.w        r7, r4, #0x3cc00
00018a42: movs         r3, #0
00018a44: str          r3, [sp, #0x1c]
00018a46: movs         r6, #7
00018a48: str          r3, [r7, #0x24]
00018a4a: add.w        sl, r4, #0x3cc0
00018a4e: str.w        r6, [r1, #0x9c]
00018a52: add.w        sb, r4, #0x7980
00018a56: str.w        r5, [r1, #0xa8]
00018a5a: add.w        r8, r4, #0xb600
00018a5e: ldr.w        r5, [r2, #0xcc]
00018a62: add.w        ip, r4, #0xf300
00018a66: ldr.w        r7, [r2, #0xd0]
00018a6a: add.w        lr, r4, #0x12e00
00018a6e: ldr.w        r1, [r2, #0xc8]
00018a72: add.w        fp, r4, #0x1a800
00018a76: str          r5, [sp, #0x24]
00018a78: add.w        sl, sl, #0x24
00018a7c: ldr.w        r6, [r2, #0xd4]
00018a80: add.w        sb, sb, #0x24
00018a84: str          r7, [sp, #0x28]
00018a86: add.w        r8, r8, #0x64
00018a8a: ldr          r7, [r4]
00018a8c: add.w        ip, ip, #0x24
00018a90: ldr          r5, [sp, #0x24]
00018a92: add.w        lr, lr, #0x1e4
00018a96: str          r1, [sp, #0x20]
00018a98: add.w        r1, r4, #0x24
00018a9c: str          r6, [sp, #0x2c]
00018a9e: add.w        r6, r4, #0x16c00
00018aa2: add          r7, r5
00018aa4: adds         r6, #0xa4
00018aa6: str          r1, [sp, #0x54]
00018aa8: adds         r7, #1
00018aaa: ldr          r1, [sp, #0x20]
00018aac: add.w        fp, fp, #0x164
00018ab0: ldr          r5, [sp, #0x2c]
00018ab2: subs         r7, r7, r1
00018ab4: str          r5, [r4, #4]
00018ab6: str          r7, [r4]
00018ab8: ldr.w        r1, [r2, #0xd8]
00018abc: ldr          r5, [sp, #0x28]
00018abe: str          r1, [r4, #8]
00018ac0: ldr.w        r7, [r2, #0xdc]
00018ac4: lsls         r1, r5, #2
00018ac6: str          r7, [r4, #0xc]
00018ac8: str          r1, [sp, #0x44]
00018aca: add.w        r7, fp, r3
00018ace: add.w        r1, lr, r3
00018ad2: str          r7, [sp, #0x50]
00018ad4: add.w        r7, ip, r3
00018ad8: adds         r5, r6, r3
00018ada: str          r1, [sp, #0x48]
00018adc: str          r7, [sp, #0x40]
00018ade: add.w        r1, sb, r3
00018ae2: add.w        r7, sl, r3
00018ae6: str          r5, [sp, #0x4c]
00018ae8: str          r1, [sp, #0x38]
00018aea: add.w        r5, r8, r3
00018aee: str          r7, [sp, #0x34]
00018af0: ldr          r1, [sp, #0x2c]
00018af2: ldr          r7, [sp, #0x1c]
00018af4: str          r5, [sp, #0x3c]
00018af6: ldr          r5, [sp, #0x54]
00018af8: cmp          r7, r1
00018afa: add          r5, r3
00018afc: str          r5, [sp, #0x30]
00018afe: beq          #0x18b94
00018b00: movs         r1, #0
00018b02: ldr          r5, [sp, #0x28]
00018b04: cmp          r1, r5
00018b06: beq          #0x18b88
00018b08: ldr          r5, [sp, #0x20]
00018b0a: cmp          r1, r5
00018b0c: blo          #0x18b84
00018b0e: ldr          r7, [sp, #0x24]
00018b10: cmp          r1, r7
00018b12: bhi          #0x18b84
00018b14: ldr          r5, [r0]
00018b16: adds         r0, #0x18
00018b18: ubfx         r7, r5, #0, #0x17
00018b1c: ldr          r5, [sp, #0x30]
00018b1e: str.w        r7, [r5, r1, lsl #2]
00018b22: ldr          r7, [r0, #-0x14]
00018b26: ldr          r5, [sp, #0x34]
00018b28: ubfx         r7, r7, #0, #0x17
00018b2c: str.w        r7, [r5, r1, lsl #2]
00018b30: ldr          r7, [r0, #-0x10]
00018b34: ldr          r5, [sp, #0x38]
00018b36: ubfx         r7, r7, #0, #0x17
00018b3a: str.w        r7, [r5, r1, lsl #2]
00018b3e: ldr          r7, [r0, #-0xc]
00018b42: ldr          r5, [sp, #0x3c]
00018b44: ubfx         r7, r7, #0, #0x17
00018b48: str.w        r7, [r5, r1, lsl #2]
00018b4c: ldr          r7, [r0, #-0x8]
00018b50: ldr          r5, [sp, #0x40]
00018b52: ubfx         r7, r7, #0, #0xf
00018b56: str.w        r7, [r5, r1, lsl #2]
00018b5a: ldr          r7, [r0, #-0x8]
00018b5e: ldr          r5, [sp, #0x48]
00018b60: ubfx         r7, r7, #0x10, #0xf
00018b64: str.w        r7, [r5, r1, lsl #2]
00018b68: ldr          r7, [r0, #-0x4]
00018b6c: ldr          r5, [sp, #0x4c]
00018b6e: ubfx         r7, r7, #0, #0xf
00018b72: str.w        r7, [r5, r1, lsl #2]
00018b76: ldr          r7, [r0, #-0x4]
00018b7a: ldr          r5, [sp, #0x50]
00018b7c: ubfx         r7, r7, #0x10, #0xf
00018b80: str.w        r7, [r5, r1, lsl #2]
00018b84: adds         r1, #1
00018b86: b            #0x18b02
00018b88: ldr          r7, [sp, #0x1c]
00018b8a: ldr          r1, [sp, #0x44]
00018b8c: adds         r7, #1
00018b8e: str          r7, [sp, #0x1c]
00018b90: add          r3, r1
00018b92: b            #0x18aca
00018b94: ldr.w        r0, [r2, #0x288]
00018b98: adds         r0, #1
00018b9a: str          r0, [r4, #0x14]
00018b9c: ldr.w        r3, [r2, #0x284]
00018ba0: adds         r3, #1
00018ba2: str          r3, [r4, #0x18]
00018ba4: ldr.w        r5, [r2, #0x284]
00018ba8: ldr.w        r6, [r2, #0x288]
00018bac: adds         r5, #1
00018bae: mla          r1, r6, r5, r5
00018bb2: str          r1, [r4, #0x10]
00018bb4: ldrh.w       r7, [r2, #0x29c]
00018bb8: strh         r7, [r4, #0x1c]
00018bba: ldrh.w       r0, [r2, #0x2a0]
00018bbe: strh         r0, [r4, #0x1e]
00018bc0: ldrh.w       sl, [r2, #0x29e]
00018bc4: strh.w       sl, [r4, #0x20]
00018bc8: ldrh.w       r2, [r2, #0x2a2]
00018bcc: strh         r2, [r4, #0x22]
00018bce: movs         r4, #1
00018bd0: mov          r0, r4
00018bd2: add          sp, #0x5c
00018bd4: pop.w        {r4, r5, r6, r7, r8, sb, sl, fp, pc}
00018bd8: ldm          r4!, {r3, r5}
00018bda: movs         r3, r0
00018bdc: ble          #0x18bc0
00018bde: movs         r0, r0