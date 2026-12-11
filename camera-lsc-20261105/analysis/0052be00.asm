0052be00: push.w       {r4, r5, fp, lr}
0052be04: add.w        fp, sp, #8
0052be08: sub          sp, #0x18
0052be0a: ldr.w        r2, [r0, #0xd90]
0052be0e: movs         r3, #0
0052be10: mov          r4, r0
0052be12: str          r3, [sp, #4]
0052be14: cbz          r2, #0x52be28
0052be16: ldr          r3, [r2]
0052be18: add          r1, sp, #4
0052be1a: mov          r0, r2
0052be1c: ldr.w        r3, [r3, #0x3fc]
0052be20: blx          r3
0052be22: ldr          r3, [sp, #4]
0052be24: mov          r5, r0
0052be26: b            #0x52be2a
0052be28: movs         r5, #0x1d
0052be2a: cmp          r3, #0
0052be2c: beq.w        #0x52bfc8
0052be30: cmp          r5, #0
0052be32: bne.w        #0x52bfc8
0052be36: ldr.w        r1, [r4, #0xd90]
0052be3a: movs         r3, #0
0052be3c: add          r0, sp, #8
0052be3e: str          r3, [sp, #8]
0052be40: bl           #0x43c27c
0052be44: ldr          r3, [sp, #8]
0052be46: mov          r5, r0
0052be48: cmp          r3, #0
0052be4a: beq.w        #0x52bfc8
0052be4e: cmp          r5, #0
0052be50: bne.w        #0x52bfc8
0052be54: movs         r3, #0
0052be56: strb.w       r3, [sp]
0052be5a: ldr          r3, [sp, #4]
0052be5c: ldr          r1, [pc, #0x188] ; literal 0x81500011
0052be5e: mov          r2, sp
0052be60: mov          r0, r3
0052be62: ldr          r3, [r3]
0052be64: ldr          r3, [r3, #0x34]
0052be66: blx          r3
0052be68: mov          r5, r0
0052be6a: cmp          r5, #0
0052be6c: bne.w        #0x52bfc8
0052be70: mov          r0, r4
0052be72: bl           #0x52b780
0052be76: mov          r5, r0
0052be78: cmp          r5, #0
0052be7a: bne.w        #0x52bfc8
0052be7e: ldrb.w       r3, [sp]
0052be82: cmp          r3, #0
0052be84: beq          #0x52bf64
0052be86: movs         r3, #0
0052be88: strb.w       r3, [sp, #1]
0052be8c: ldr          r3, [sp, #4]
0052be8e: ldr          r1, [pc, #0x154] ; literal 0x85000020
0052be90: add.w        r2, sp, #1
0052be94: mov          r0, r3
0052be96: ldr          r3, [r3]
0052be98: ldr          r3, [r3, #0x34]
0052be9a: blx          r3
0052be9c: mov          r5, r0
0052be9e: cbz          r5, #0x52beac
0052bea0: movs         r3, #0
0052bea2: str.w        r3, [r4, #0xd98]
0052bea6: str.w        r3, [r4, #0xe48]
0052beaa: b            #0x52bfc8
0052beac: ldrb.w       r3, [sp, #1]
0052beb0: cmp          r3, #0
0052beb2: beq          #0x52bea0
0052beb4: movs         r3, #0
0052beb6: str          r3, [sp, #0xc]
0052beb8: ldr          r3, [sp, #8]
0052beba: ldr          r1, [pc, #0x124] ; literal 0x85000023
0052bebc: add          r2, sp, #0xc
0052bebe: mov          r0, r3
0052bec0: ldr          r3, [r3]
0052bec2: ldr          r3, [r3, #0x34]
0052bec4: blx          r3
0052bec6: mov          r5, r0
0052bec8: cmp          r5, #0
0052beca: bne          #0x52bea0
0052becc: vldr         s0, [pc, #0x10c]
0052bed0: ldr          r3, [sp, #4]
0052bed2: ldr          r1, [pc, #0x104] ; literal 0x85000021
0052bed4: add          r2, sp, #0x10
0052bed6: vstr         s0, [sp, #0x10]
0052beda: mov          r0, r3
0052bedc: ldr          r3, [r3]
0052bede: ldr          r3, [r3, #0x30]
0052bee0: blx          r3
0052bee2: mov          r5, r0
0052bee4: cmp          r5, #0
0052bee6: bne          #0x52bea0
0052bee8: ldr          r3, [sp, #0xc]
0052beea: vldr         s1, [sp, #0x10]
0052beee: mov          r2, r4
0052bef0: subs         r0, r3, r4
0052bef2: movs         r1, #0x18
0052bef4: adds         r3, r0, r2
0052bef6: vldr         s0, [r3, #0x10]
0052befa: vmul.f32     s0, s0, s1
0052befe: vcvt.u32.f32 s0, s0
0052bf02: vmov         r3, s0
0052bf06: str.w        r3, [r2, #0xda0]
0052bf0a: adds         r2, r2, #4
0052bf0c: subs         r1, r1, #1
0052bf0e: bne          #0x52bef4
0052bf10: ldr          r3, [sp, #8]
0052bf12: ldr          r1, [pc, #0xc0] ; literal 0x85000027
0052bf14: add          r2, sp, #0xc
0052bf16: mov          r0, r3
0052bf18: ldr          r3, [r3]
0052bf1a: ldr          r3, [r3, #0x34]
0052bf1c: blx          r3
0052bf1e: mov          r5, r0
0052bf20: cmp          r5, #0
0052bf22: bne          #0x52bea0
0052bf24: ldr          r3, [sp, #4]
0052bf26: ldr          r1, [pc, #0xa8] ; literal 0x85000026
0052bf28: add          r2, sp, #0x10
0052bf2a: mov          r0, r3
0052bf2c: ldr          r3, [r3]
0052bf2e: ldr          r3, [r3, #0x30]
0052bf30: blx          r3
0052bf32: mov          r5, r0
0052bf34: cmp          r5, #0
0052bf36: bne          #0x52bea0
0052bf38: ldr          r3, [sp, #0xc]
0052bf3a: vldr         s1, [sp, #0x10]
0052bf3e: mov          r2, r4
0052bf40: subs         r0, r3, r4
0052bf42: movs         r1, #0x18
0052bf44: adds         r3, r2, r0
0052bf46: vldr         s0, [r3, #0x10]
0052bf4a: vmul.f32     s0, s0, s1
0052bf4e: vcvt.u32.f32 s0, s0
0052bf52: vmov         r3, s0
0052bf56: str.w        r3, [r2, #0xe50]
0052bf5a: adds         r2, r2, #4
0052bf5c: subs         r1, r1, #1
0052bf5e: bne          #0x52bf44
0052bf60: movs         r3, #1
0052bf62: b            #0x52bea2
0052bf64: ldr          r3, [sp, #8]
0052bf66: add          r1, sp, #0x10
0052bf68: mov          r0, r3
0052bf6a: ldr          r3, [r3]
0052bf6c: ldr          r3, [r3, #8]
0052bf6e: blx          r3
0052bf70: mov          r5, r0
0052bf72: cbnz         r5, #0x52bfc8
0052bf74: ldrb.w       r3, [r4, #0xef8]
0052bf78: cmp          r3, #1
0052bf7a: bne          #0x52bf9e
0052bf7c: ldr          r3, [sp, #0x10]
0052bf7e: movw         r1, #0x6184
0052bf82: addw         r0, r4, #0xefc
0052bf86: add          r1, r3
0052bf88: movw         r2, #0x714
0052bf8c: bl           #0x4010e0
0052bf90: addw         r2, r4, #0xd98
0052bf94: addw         r1, r4, #0xd98
0052bf98: mov          r0, r4
0052bf9a: bl           #0x52b8a8
0052bf9e: ldrb.w       r3, [r4, #0xef9]
0052bfa2: cmp          r3, #1
0052bfa4: bne          #0x52bfc8
0052bfa6: ldr          r3, [sp, #0x10]
0052bfa8: movw         r1, #0x6898
0052bfac: addw         r0, r4, #0xefc
0052bfb0: add          r1, r3
0052bfb2: movw         r2, #0x714
0052bfb6: bl           #0x4010e0
0052bfba: addw         r2, r4, #0xe48
0052bfbe: addw         r1, r4, #0xe48
0052bfc2: mov          r0, r4
0052bfc4: bl           #0x52b8a8
0052bfc8: mov          r0, r5
0052bfca: add          sp, #0x18
0052bfcc: pop.w        {r4, r5, fp, pc}
