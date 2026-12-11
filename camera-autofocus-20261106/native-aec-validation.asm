00026c8c: push         {r7, lr}
00026c8e: sub          sp, #0x20
00026c90: ldr          r1, [pc, #0xa0] ; 0x17dd2
00026c92: add          r1, pc
00026c94: ldr          r1, [r1]
00026c96: ldr          r1, [r1]
00026c98: str          r1, [sp, #0x1c]
00026c9a: movw         r1, #0x4808
00026c9e: ldr          r1, [r0, r1]
00026ca0: cbnz         r1, #0x26caa
00026ca2: movw         r2, #0x8dd5
00026ca6: ldrb         r2, [r0, r2]
00026ca8: cbz          r2, #0x26cb2
00026caa: movw         r2, #0x8dd6
00026cae: ldrh         r3, [r0, r2]
00026cb0: cbz          r3, #0x26cc2
00026cb2: movw         r2, #0x8dd8
00026cb6: ldrb         r2, [r0, r2]
00026cb8: cbz          r2, #0x26cea
00026cba: movw         r1, #0x8dd6
00026cbe: add          r1, r0
00026cc0: b            #0x26cc4
00026cc2: adds         r1, r0, r2
00026cc4: movs         r2, #1
00026cc6: strh         r2, [r1]
00026cc8: movw         r2, #0x8dc8
00026ccc: ldr          r0, [r0, r2]
00026cce: str          r0, [sp]
00026cd0: movs         r0, #0xc
00026cd2: str          r0, [sp, #4]
00026cd4: movs         r0, #0
00026cd6: strd         r0, r1, [sp, #8]
00026cda: strd         r0, r0, [sp, #0x10]
00026cde: mov          r0, sp
00026ce0: blx          #0x6a1c
00026ce4: ldrb.w       r1, [sp, #0x18]
00026ce8: b            #0x26cf6
00026cea: cbnz         r1, #0x26cf4
00026cec: movw         r1, #0x8dd5
00026cf0: ldrb         r1, [r0, r1]
00026cf2: cbz          r1, #0x26d0e
00026cf4: movs         r1, #0
00026cf6: ldr          r0, [pc, #0x40] ; 0x17d6a
00026cf8: ldr          r2, [sp, #0x1c]
00026cfa: add          r0, pc
00026cfc: ldr          r0, [r0]
00026cfe: ldr          r0, [r0]
00026d00: subs         r0, r0, r2
00026d02: ittt         eq
00026d04: moveq        r0, r1
00026d06: addeq        sp, #0x20
00026d08: popeq        {r7, pc}
00026d0a: blx          #0x5e34
00026d0e: movw         r2, #0x8dd6
00026d12: movs         r1, #0
00026d14: ldrh         r3, [r0, r2]
00026d16: cmp          r3, #0
00026d18: beq          #0x26cf6
00026d1a: add          r2, r0
00026d1c: movw         r3, #0x8dc8
00026d20: strh         r1, [r2]
00026d22: ldr          r0, [r0, r3]
00026d24: add          r3, sp, #4
00026d26: str          r0, [sp]
00026d28: movs         r0, #0xc
00026d2a: stm          r3!, {r0, r1, r2}
00026d2c: strd         r1, r1, [sp, #0x10]
00026d30: b            #0x26cde
00026d32: nop          
00026d34: ldrb         r2, [r2, #0x17]
00026d36: movs         r1, r0
00026d38: ldrb         r2, [r5, #0x15]
00026d3a: movs         r1, r0
00026d3c: movs         r0, r0
00026d3e: movs         r0, r0
