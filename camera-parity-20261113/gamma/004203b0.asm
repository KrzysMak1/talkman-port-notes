004203b0: push.w       {r4, r5, fp, lr}
004203b4: add.w        fp, sp, #8
004203b8: mov          r4, r1
004203ba: mov          r0, r4
004203bc: movs         r2, #0x2c
004203be: movs         r1, #0
004203c0: bl           #0x401040
004203c4: movs         r5, #1
004203c6: str          r5, [r4]
004203c8: bl           #0x4fb984
004203cc: cmp          r0, #0xf
004203ce: blt          #0x4203e0
004203d0: cmp          r0, #0x10
004203d2: ble          #0x4203fe
004203d4: cmp          r0, #0x13
004203d6: ble          #0x4203e0
004203d8: cmp          r0, #0x15
004203da: ble          #0x4203ea
004203dc: cmp          r0, #0x17
004203de: beq          #0x4203fe
004203e0: movs         r3, #0
004203e2: strb         r3, [r4, #4]
004203e4: movs         r0, #0
004203e6: pop.w        {r4, r5, fp, pc}
004203ea: vldr         s0, [pc, #0x4c]
004203ee: movs         r3, #0
004203f0: movs         r2, #0x11
004203f2: movs         r1, #0xd
004203f4: vstr         s0, [r4, #0x10]
004203f8: vldr         s0, [pc, #0x38]
004203fc: b            #0x42040c
004203fe: vldr         s0, [pc, #0x34]
00420402: movs         r3, #0
00420404: movs         r2, #0xd
00420406: movs         r1, #0xa
00420408: vstr         s0, [r4, #0x10]
0042040c: vldr         s1, [pc, #0x20]
00420410: vstr         s0, [r4, #0x18]
00420414: strb         r5, [r4, #0xc]
00420416: str          r5, [r4, #8]
00420418: vstr         s1, [r4, #0x1c]
0042041c: vstr         s1, [r4, #0x14]
00420420: strb         r5, [r4, #4]
00420422: strd         r2, r1, [r4, #0x20]
00420426: strb         r3, [r4, #0xd]
00420428: vstr         s0, [r4, #0x28]
0042042c: b            #0x4203e4
