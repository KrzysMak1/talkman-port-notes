00446f84: push.w       {r0, r1, r2, r3, r4, r5, fp, lr}
00446f88: add.w        fp, sp, #0x18
00446f8c: ldrb.w       r3, [r0, #0x344]
00446f90: mov          r5, r0
00446f92: cbz          r3, #0x446f9c
00446f94: movs         r0, #0
00446f96: add          sp, #0x10
00446f98: pop.w        {r4, r5, fp, pc}
00446f9c: ldr          r3, [r5, #0x10]
00446f9e: cbnz         r3, #0x446fa8
00446fa0: ldr          r0, [pc, #0x70]
00446fa2: add          sp, #0x10
00446fa4: pop.w        {r4, r5, fp, pc}
00446fa8: movs         r2, #0
00446faa: strd         r2, r2, [sp, #8]
00446fae: mov          r0, r3
00446fb0: ldr          r3, [r3]
00446fb2: add          r1, sp, #8
00446fb4: ldr.w        r3, [r3, #0x90]
00446fb8: blx          r3
00446fba: cmp          r0, #0
00446fbc: bne          #0x446f96
00446fbe: ldr          r0, [r5, #8]
00446fc0: ldrd         r2, r1, [sp, #8]
00446fc4: bl           #0x459a1c
00446fc8: cmp          r0, #0
00446fca: bne          #0x446f96
00446fcc: movs         r3, #0
00446fce: str          r3, [sp]
00446fd0: ldr.w        r3, [r5, #0x348]
00446fd4: movw         r1, #0x8078
00446fd8: movt         r1, #0x57
00446fdc: mov          r2, sp
00446fde: mov          r0, r3
00446fe0: ldr          r3, [r3]
00446fe2: ldr          r3, [r3, #0x14]
00446fe4: blx          r3
00446fe6: cmp          r0, #0
00446fe8: bne          #0x446f96
00446fea: ldr          r4, [sp]
00446fec: ldrd         r3, r2, [sp, #8]
00446ff0: movw         r1, #0x8080
00446ff4: movt         r1, #0x57
00446ff8: mov          r0, r4
00446ffa: ldr          r4, [r4]
00446ffc: ldr          r4, [r4, #0x70]
00446ffe: blx          r4
00447000: cmp          r0, #0
00447002: bne          #0x446f96
00447004: movs         r3, #1
00447006: strb.w       r3, [r5, #0x344]
0044700a: movs         r0, #0
0044700c: add          sp, #0x10
0044700e: pop.w        {r4, r5, fp, pc}
