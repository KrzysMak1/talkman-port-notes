00512058: push.w       {r4, fp, lr}
0051205c: add.w        fp, sp, #4
00512060: sub          sp, #0x1c
00512062: ldr          r0, [r0, #4]
00512064: movs         r3, #0
00512066: strd         r1, r3, [sp, #0x10]
0051206a: ldr          r1, [r0, #0x20]
0051206c: ldr          r3, [pc, #0x54] ; literal 0x21104
0051206e: ldrb         r3, [r1, r3]
00512070: cmp          r3, #0
00512072: movw         r3, #0x7fcc
00512076: beq          #0x51208e
00512078: str          r2, [sp, #0x14]
0051207a: ldr          r0, [r0, r3]
0051207c: cbz          r0, #0x512092
0051207e: movs         r3, #0
00512080: str          r3, [sp, #8]
00512082: str          r3, [sp, #4]
00512084: str          r3, [sp]
00512086: movs         r3, #8
00512088: add          r2, sp, #0x10
0051208a: movs         r1, #0xec
0051208c: b            #0x5120a4
0051208e: ldr          r0, [r0, r3]
00512090: cbnz         r0, #0x512096
00512092: movs         r4, #0xd
00512094: b            #0x5120aa
00512096: movs         r3, #0
00512098: str          r3, [sp, #8]
0051209a: str          r3, [sp, #4]
0051209c: str          r3, [sp]
0051209e: movs         r3, #4
005120a0: add          r2, sp, #0x10
005120a2: movs         r1, #0xda
005120a4: bl           #0x4122cc
005120a8: mov          r4, r0
005120aa: cbz          r4, #0x5120b4
005120ac: ldr          r1, [pc, #0x10] ; literal 0x586a2c ***!!! ERROR ACKING BF STATS !!!***
005120ae: ldr          r0, [pc, #0xc] ; literal 0x5ed3a4
005120b0: bl           #0x426700
005120b4: mov          r0, r4
005120b6: add          sp, #0x1c
005120b8: pop.w        {r4, fp, pc}
