00007ad8: push.w       {r4, r5, r6, r7, r8, sb, lr}
00007adc: sub          sp, #4
00007ade: vpush        {d8, d9, d10, d11}
00007ae2: sub          sp, #0x30
00007ae4: mov          r4, r0
00007ae6: ldr          r0, [pc, #0x240] ; 0x36f78
00007ae8: mov          r5, r1
00007aea: ldr          r1, [pc, #0x240] ; 0x27433
00007aec: add          r0, pc
00007aee: mov          sb, r2
00007af0: ldr          r2, [pc, #0x23c] ; 0x27447
00007af2: add          r1, pc
00007af4: ldr          r0, [r0]
00007af6: mov          r3, r5
00007af8: add          r2, pc
00007afa: ldr          r0, [r0]
00007afc: str          r0, [sp, #0x2c]
00007afe: movs         r0, #4
00007b00: blx          #0x5e58
00007b04: movw         r0, #0x4cb8
00007b08: ldrb         r1, [r4, r0]
00007b0a: tst.w        r1, #4
00007b0e: bne.w        #0x7cd2
00007b12: add.w        r8, r4, r0
00007b16: subs         r0, r5, #1
00007b18: cmp          r0, #2
00007b1a: blo          #0x7b22
00007b1c: cmp.w        sb, #1
00007b20: bne          #0x7b34
00007b22: movw         r0, #0x4818
00007b26: movs         r1, #0
00007b28: str          r1, [r4, r0]
00007b2a: movw         r0, #0x8798
00007b2e: mov.w        sb, #1
00007b32: str          r1, [r4, r0]
00007b34: add          r1, sp, #0x20
00007b36: mov          r0, r4
00007b38: blx          #0x5ef4
00007b3c: movw         r0, #0x3b60
00007b40: movw         r1, #0x3b64
00007b44: add          r0, r4
00007b46: vldr         s0, [r0]
00007b4a: adds         r0, r4, r1
00007b4c: vldr         s2, [r0]
00007b50: mov          r0, r4
00007b52: vcvt.f32.s32 s16, s0
00007b56: vcvt.f32.s32 s18, s2
00007b5a: blx          #0x5f00
00007b5e: movw         r1, #0x3c20
00007b62: movw         r2, #0x3c24
00007b66: ldr          r1, [r4, r1]
00007b68: ldr          r2, [r4, r2]
00007b6a: vldr         s8, [pc, #0x1dc]
00007b6e: uxth         r3, r1
00007b70: lsrs         r1, r1, #0x10
00007b72: vmov         s0, r3
00007b76: uxth         r3, r2
00007b78: vmov         s4, r1
00007b7c: lsrs         r1, r2, #0x10
00007b7e: vmov         s2, r3
00007b82: vldr         s10, [pc, #0x1c8]
00007b86: vcvt.f32.u32 s0, s0
00007b8a: ldr          r2, [pc, #0x1c8] ; 0x2817c
00007b8c: vcvt.f32.u32 s2, s2
00007b90: vcvt.f32.u32 s4, s4
00007b94: add          r2, pc
00007b96: vmov         s6, r1
00007b9a: ldr          r1, [pc, #0x1b4] ; 0x28141
00007b9c: vcvt.f32.u32 s6, s6
00007ba0: add          r1, pc
00007ba2: vdiv.f32     s0, s0, s18
00007ba6: vdiv.f32     s4, s4, s16
00007baa: vdiv.f32     s2, s2, s18
00007bae: vdiv.f32     s6, s6, s16
00007bb2: vmul.f32     s0, s0, s8
00007bb6: vmul.f32     s4, s4, s8
00007bba: vmul.f32     s2, s2, s8
00007bbe: vmul.f32     s6, s6, s8
00007bc2: vmov         s8, r0
00007bc6: movw         r0, #0x260c
00007bca: movt         r0, #1
00007bce: ldr          r7, [r4, r0]
00007bd0: movw         r0, #0x3d0c
00007bd4: vadd.f32     s0, s0, s10
00007bd8: vadd.f32     s4, s4, s10
00007bdc: ldr          r6, [r4, r0]
00007bde: vmul.f32     s16, s8, s2
00007be2: vmul.f32     s18, s8, s6
00007be6: movs         r0, #4
00007be8: vcvt.f64.f32 d16, s8
00007bec: vmul.f32     s20, s8, s0
00007bf0: vmul.f32     s22, s8, s4
00007bf4: vcvt.s32.f32 s0, s18
00007bf8: vcvt.s32.f32 s2, s16
00007bfc: vcvt.s32.f32 s4, s22
00007c00: vcvt.s32.f32 s6, s20
00007c04: strd         r7, r6, [sp, #8]
00007c08: vstr         d16, [sp]
00007c0c: vstr         s6, [sp, #0x10]
00007c10: vstr         s4, [sp, #0x14]
00007c14: vstr         s2, [sp, #0x18]
00007c18: vstr         s0, [sp, #0x1c]
00007c1c: blx          #0x5e58
00007c20: ldr          r1, [pc, #0x134] ; 0x2796c
00007c22: movs         r0, #4
00007c24: ldr          r2, [pc, #0x134] ; 0x2798d
00007c26: movs         r3, #4
00007c28: add          r1, pc
00007c2a: add          r2, pc
00007c2c: blx          #0x5e58
00007c30: ldr.w        r0, [r8]
00007c34: movw         r2, #0x4dc4
00007c38: movw         r3, #0x4dc0
00007c3c: movw         r1, #0x4dd0
00007c40: orr          r0, r0, #4
00007c44: str.w        r0, [r8]
00007c48: vcvt.s32.f32 s0, s18
00007c4c: movw         r0, #0x4dd4
00007c50: vcvt.s32.f32 s2, s16
00007c54: str.w        sb, [r4, r3]
00007c58: str          r5, [r4, r2]
00007c5a: vldr         d16, [sp, #0x20]
00007c5e: vcvt.s32.f32 s4, s22
00007c62: ldr          r2, [sp, #0x28]
00007c64: vcvt.s32.f32 s6, s20
00007c68: str          r2, [r4, r1]
00007c6a: movw         r1, #0x4dc8
00007c6e: add          r1, r4
00007c70: vstr         d16, [r1]
00007c74: movw         r1, #0x4dd8
00007c78: str          r6, [r4, r0]
00007c7a: vmov         r0, s6
00007c7e: str          r0, [r4, r1]
00007c80: vmov         r0, s4
00007c84: movw         r1, #0x4ddc
00007c88: str          r0, [r4, r1]
00007c8a: vmov         r0, s2
00007c8e: movw         r1, #0x4de0
00007c92: str          r0, [r4, r1]
00007c94: vmov         r0, s0
00007c98: movw         r1, #0x4de4
00007c9c: str          r0, [r4, r1]
00007c9e: movw         r0, #0x4dec
00007ca2: movw         r1, #0x5698
00007ca6: str          r7, [r4, r0]
00007ca8: movw         r0, #0x5a34
00007cac: ldr          r0, [r4, r0]
00007cae: str          r0, [r4, r1]
00007cb0: movw         r0, #0x8794
00007cb4: ldr          r0, [r4, r0]
00007cb6: movw         r1, #0x592c
00007cba: str          r0, [r4, r1]
00007cbc: movw         r0, #0x4cb4
00007cc0: movs         r1, #1
00007cc2: str          r1, [r4, r0]
00007cc4: mov.w        r0, #0x10a0
00007cc8: movw         r1, #0x5690
00007ccc: ldr          r0, [r4, r0]
00007cce: str          r0, [r4, r1]
00007cd0: b            #0x7d08
00007cd2: ldr          r3, [pc, #0x68] ; 0x27263
00007cd4: movw         r0, #0x205
00007cd8: ldr          r1, [pc, #0x58] ; 0x26fde
00007cda: ldr          r2, [pc, #0x5c] ; 0x2727b
00007cdc: add          r3, pc
00007cde: add          r1, pc
00007ce0: add          r2, pc
00007ce2: strd         r0, r3, [sp]
00007ce6: movs         r0, #6
00007ce8: blx          #0x5d98
00007cec: subs         r0, r5, #1
00007cee: cmp          r0, #1
00007cf0: bhi          #0x7d08
00007cf2: ldr          r1, [pc, #0x4c] ; 0x2729b
00007cf4: movs         r0, #4
00007cf6: ldr          r2, [pc, #0x4c] ; 0x27245
00007cf8: add          r1, pc
00007cfa: add          r2, pc
00007cfc: blx          #0x5e58
00007d00: movw         r0, #0x4dc0
00007d04: movs         r1, #1
00007d06: str          r1, [r4, r0]
00007d08: ldr          r0, [pc, #0x54] ; 0x36d58
00007d0a: ldr          r1, [sp, #0x2c]
00007d0c: add          r0, pc
00007d0e: ldr          r0, [r0]
00007d10: ldr          r0, [r0]
00007d12: subs         r0, r0, r1
00007d14: itttt        eq
00007d16: addeq        sp, #0x30
00007d18: vpopeq       {d8, d9, d10, d11}
00007d1c: addeq        sp, #4
00007d1e: popeq.w      {r4, r5, r6, r7, r8, sb, pc}
00007d22: blx          #0x5e34
00007d26: nop          
00007d28: ldr          r0, [r7, #0x74]
00007d2a: movs         r3, r0
00007d2c: strb         r3, [r6, #0x10]
00007d2e: movs         r2, r0
00007d30: strb         r7, [r0, #0x11]
00007d32: movs         r2, r0
00007d34: ldr          r6, [r3, #0x7c]
00007d36: movs         r2, r0
00007d38: strb         r3, [r7, #9]
00007d3a: movs         r2, r0
00007d3c: strb         r3, [r4, #9]
00007d3e: movs         r2, r0
00007d40: strb         r3, [r3, #0xa]
00007d42: movs         r2, r0
00007d44: strb         r5, [r0, #9]
00007d46: movs         r2, r0
00007d48: movs         r0, r0
00007d4a: add          sl, pc
00007d4c: movs         r0, r0
00007d4e: stm          r4!, {r1, r3, r4, r5, r6}
00007d50: strh         r1, [r0, #0xa]
00007d52: movs         r2, r0
00007d54: strh         r4, [r7, #0xa]
00007d56: movs         r2, r0
00007d58: ldrb         r4, [r5, #5]
00007d5a: movs         r2, r0
00007d5c: ldrb         r5, [r1, #6]
00007d5e: movs         r2, r0
00007d60: ldr          r0, [r3, #0x54]
00007d62: movs         r3, r0
