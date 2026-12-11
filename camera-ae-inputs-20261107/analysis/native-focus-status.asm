00008ad8: push.w       {r4, r5, r6, r7, r8, sb, lr}
00008adc: sub          sp, #4
00008ade: vpush        {d8, d9, d10, d11}
00008ae2: sub          sp, #0x30
00008ae4: mov          r4, r0
00008ae6: ldr          r0, [pc, #0x240]
00008ae8: mov          r5, r1
00008aea: ldr          r1, [pc, #0x240]
00008aec: add          r0, pc
00008aee: mov          sb, r2
00008af0: ldr          r2, [pc, #0x23c]
00008af2: add          r1, pc
00008af4: ldr          r0, [r0]
00008af6: mov          r3, r5
00008af8: add          r2, pc
00008afa: ldr          r0, [r0]
00008afc: str          r0, [sp, #0x2c]
00008afe: movs         r0, #4
00008b00: blx          #0x6e58
00008b04: movw         r0, #0x4cb8
00008b08: ldrb         r1, [r4, r0]
00008b0a: tst.w        r1, #4
00008b0e: bne.w        #0x8cd2
00008b12: add.w        r8, r4, r0
00008b16: subs         r0, r5, #1
00008b18: cmp          r0, #2
00008b1a: blo          #0x8b22
00008b1c: cmp.w        sb, #1
00008b20: bne          #0x8b34
00008b22: movw         r0, #0x4818
00008b26: movs         r1, #0
00008b28: str          r1, [r4, r0]
00008b2a: movw         r0, #0x8798
00008b2e: mov.w        sb, #1
00008b32: str          r1, [r4, r0]
00008b34: add          r1, sp, #0x20
00008b36: mov          r0, r4
00008b38: blx          #0x6ef4
00008b3c: movw         r0, #0x3b60
00008b40: movw         r1, #0x3b64
00008b44: add          r0, r4
00008b46: vldr         s0, [r0]
00008b4a: adds         r0, r4, r1
00008b4c: vldr         s2, [r0]
00008b50: mov          r0, r4
00008b52: vcvt.f32.s32 s16, s0
00008b56: vcvt.f32.s32 s18, s2
00008b5a: blx          #0x6f00
00008b5e: movw         r1, #0x3c20
00008b62: movw         r2, #0x3c24
00008b66: ldr          r1, [r4, r1]
00008b68: ldr          r2, [r4, r2]
00008b6a: vldr         s8, [pc, #0x1dc]
00008b6e: uxth         r3, r1
00008b70: lsrs         r1, r1, #0x10
00008b72: vmov         s0, r3
00008b76: uxth         r3, r2
00008b78: vmov         s4, r1
00008b7c: lsrs         r1, r2, #0x10
00008b7e: vmov         s2, r3
00008b82: vldr         s10, [pc, #0x1c8]
00008b86: vcvt.f32.u32 s0, s0
00008b8a: ldr          r2, [pc, #0x1c8]
00008b8c: vcvt.f32.u32 s2, s2
00008b90: vcvt.f32.u32 s4, s4
00008b94: add          r2, pc
00008b96: vmov         s6, r1
00008b9a: ldr          r1, [pc, #0x1b4]
00008b9c: vcvt.f32.u32 s6, s6
00008ba0: add          r1, pc
00008ba2: vdiv.f32     s0, s0, s18
00008ba6: vdiv.f32     s4, s4, s16
00008baa: vdiv.f32     s2, s2, s18
00008bae: vdiv.f32     s6, s6, s16
00008bb2: vmul.f32     s0, s0, s8
00008bb6: vmul.f32     s4, s4, s8
00008bba: vmul.f32     s2, s2, s8
00008bbe: vmul.f32     s6, s6, s8
00008bc2: vmov         s8, r0
00008bc6: movw         r0, #0x260c
00008bca: movt         r0, #1
00008bce: ldr          r7, [r4, r0]
00008bd0: movw         r0, #0x3d0c
00008bd4: vadd.f32     s0, s0, s10
00008bd8: vadd.f32     s4, s4, s10
00008bdc: ldr          r6, [r4, r0]
00008bde: vmul.f32     s16, s8, s2
00008be2: vmul.f32     s18, s8, s6
00008be6: movs         r0, #4
00008be8: vcvt.f64.f32 d16, s8
00008bec: vmul.f32     s20, s8, s0
00008bf0: vmul.f32     s22, s8, s4
00008bf4: vcvt.s32.f32 s0, s18
00008bf8: vcvt.s32.f32 s2, s16
00008bfc: vcvt.s32.f32 s4, s22
00008c00: vcvt.s32.f32 s6, s20
00008c04: strd         r7, r6, [sp, #8]
00008c08: vstr         d16, [sp]
00008c0c: vstr         s6, [sp, #0x10]
00008c10: vstr         s4, [sp, #0x14]
00008c14: vstr         s2, [sp, #0x18]
00008c18: vstr         s0, [sp, #0x1c]
00008c1c: blx          #0x6e58
00008c20: ldr          r1, [pc, #0x134]
00008c22: movs         r0, #4
00008c24: ldr          r2, [pc, #0x134]
00008c26: movs         r3, #4
00008c28: add          r1, pc
00008c2a: add          r2, pc
00008c2c: blx          #0x6e58
00008c30: ldr.w        r0, [r8]
00008c34: movw         r2, #0x4dc4
00008c38: movw         r3, #0x4dc0
00008c3c: movw         r1, #0x4dd0
00008c40: orr          r0, r0, #4
00008c44: str.w        r0, [r8]
00008c48: vcvt.s32.f32 s0, s18
00008c4c: movw         r0, #0x4dd4
00008c50: vcvt.s32.f32 s2, s16
00008c54: str.w        sb, [r4, r3]
00008c58: str          r5, [r4, r2]
00008c5a: vldr         d16, [sp, #0x20]
00008c5e: vcvt.s32.f32 s4, s22
00008c62: ldr          r2, [sp, #0x28]
00008c64: vcvt.s32.f32 s6, s20
00008c68: str          r2, [r4, r1]
00008c6a: movw         r1, #0x4dc8
00008c6e: add          r1, r4
00008c70: vstr         d16, [r1]
00008c74: movw         r1, #0x4dd8
00008c78: str          r6, [r4, r0]
00008c7a: vmov         r0, s6
00008c7e: str          r0, [r4, r1]
00008c80: vmov         r0, s4
00008c84: movw         r1, #0x4ddc
00008c88: str          r0, [r4, r1]
00008c8a: vmov         r0, s2
00008c8e: movw         r1, #0x4de0
00008c92: str          r0, [r4, r1]
00008c94: vmov         r0, s0
00008c98: movw         r1, #0x4de4
00008c9c: str          r0, [r4, r1]
00008c9e: movw         r0, #0x4dec
00008ca2: movw         r1, #0x5698
00008ca6: str          r7, [r4, r0]
00008ca8: movw         r0, #0x5a34
00008cac: ldr          r0, [r4, r0]
00008cae: str          r0, [r4, r1]
00008cb0: movw         r0, #0x8794
00008cb4: ldr          r0, [r4, r0]
00008cb6: movw         r1, #0x592c
00008cba: str          r0, [r4, r1]
00008cbc: movw         r0, #0x4cb4
00008cc0: movs         r1, #1
00008cc2: str          r1, [r4, r0]
00008cc4: mov.w        r0, #0x10a0
00008cc8: movw         r1, #0x5690
00008ccc: ldr          r0, [r4, r0]
00008cce: str          r0, [r4, r1]
00008cd0: b            #0x8d08
00008cd2: ldr          r3, [pc, #0x68]
00008cd4: movw         r0, #0x205
00008cd8: ldr          r1, [pc, #0x58]
00008cda: ldr          r2, [pc, #0x5c]
00008cdc: add          r3, pc
00008cde: add          r1, pc
00008ce0: add          r2, pc
00008ce2: strd         r0, r3, [sp]
00008ce6: movs         r0, #6
00008ce8: blx          #0x6d98
00008cec: subs         r0, r5, #1
00008cee: cmp          r0, #1
00008cf0: bhi          #0x8d08
00008cf2: ldr          r1, [pc, #0x4c]
00008cf4: movs         r0, #4
00008cf6: ldr          r2, [pc, #0x4c]
00008cf8: add          r1, pc
00008cfa: add          r2, pc
00008cfc: blx          #0x6e58
00008d00: movw         r0, #0x4dc0
00008d04: movs         r1, #1
00008d06: str          r1, [r4, r0]
00008d08: ldr          r0, [pc, #0x54]
00008d0a: ldr          r1, [sp, #0x2c]
00008d0c: add          r0, pc
00008d0e: ldr          r0, [r0]
00008d10: ldr          r0, [r0]
00008d12: subs         r0, r0, r1
00008d14: itttt        eq
00008d16: addeq        sp, #0x30
00008d18: vpopeq       {d8, d9, d10, d11}
00008d1c: addeq        sp, #4
00008d1e: popeq.w      {r4, r5, r6, r7, r8, sb, pc}
00008d22: blx          #0x6e34
00008d26: nop          
00008d28: ldr          r0, [r7, #0x74]
00008d2a: movs         r3, r0
00008d2c: strb         r3, [r6, #0x10]
00008d2e: movs         r2, r0
00008d30: strb         r7, [r0, #0x11]
00008d32: movs         r2, r0
00008d34: ldr          r6, [r3, #0x7c]
00008d36: movs         r2, r0
00008d38: strb         r3, [r7, #9]
00008d3a: movs         r2, r0
00008d3c: strb         r3, [r4, #9]
00008d3e: movs         r2, r0
00008d40: strb         r3, [r3, #0xa]
00008d42: movs         r2, r0
00008d44: strb         r5, [r0, #9]
00008d46: movs         r2, r0
00008d48: movs         r0, r0
00008d4a: add          sl, pc
00008d4c: movs         r0, r0
00008d4e: stm          r4!, {r1, r3, r4, r5, r6}
00008d50: strh         r1, [r0, #0xa]
00008d52: movs         r2, r0
00008d54: strh         r4, [r7, #0xa]
00008d56: movs         r2, r0
00008d58: ldrb         r4, [r5, #5]
00008d5a: movs         r2, r0
00008d5c: ldrb         r5, [r1, #6]
00008d5e: movs         r2, r0
00008d60: ldr          r0, [r3, #0x54]
00008d62: movs         r3, r0
