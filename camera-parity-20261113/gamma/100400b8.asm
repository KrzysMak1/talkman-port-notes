100400b8: push.w       {r4, r5, r6, r7, r8, sb, fp, lr}
100400bc: add.w        fp, sp, #0x18
100400c0: sub          sp, #0x18
100400c2: mov          r6, r0
100400c4: ldr          r7, [r6, #0xc]
100400c6: movw         r3, #0x6168
100400ca: movt         r3, #0x1024
100400ce: mov          r8, r2
100400d0: ldr          r0, [r7]
100400d2: ldr          r3, [r3]
100400d4: mov          sb, r1
100400d6: blx          r3
100400d8: ldr          r5, [r6, #8]
100400da: movs         r4, #0
100400dc: cbz          r5, #0x100400f6
100400de: movs         r1, #0xd
100400e0: mov          r0, r5
100400e2: bl           #0x100a7ef8
100400e6: cbz          r0, #0x100400f6
100400e8: ldrb.w       r3, [r5, #0x28]
100400ec: mov          r4, r5
100400ee: cbz          r3, #0x100400f6
100400f0: ldr          r3, [r5, #0x10]
100400f2: adds         r3, r3, #1
100400f4: str          r3, [r5, #0x10]
100400f6: ldr          r0, [r6, #4]
100400f8: mov          r2, r8
100400fa: mov          r1, sb
100400fc: bl           #0x10045d2c
10040100: mov          r5, r0
10040102: ldr          r0, [r6, #8]
10040104: cbz          r0, #0x1004012a
10040106: ldrb.w       r3, [r0, #0x28]
1004010a: cbz          r3, #0x1004012a
1004010c: movs         r3, #0x1a
1004010e: str          r3, [sp, #0x10]
10040110: movs         r3, #0x19
10040112: str          r3, [sp, #8]
10040114: str          r3, [sp]
10040116: movs         r3, #3
10040118: movs         r2, #0x8c
1004011a: movs         r1, #0xd
1004011c: str          r5, [sp, #0x14]
1004011e: str.w        r8, [sp, #0xc]
10040122: str.w        sb, [sp, #4]
10040126: bl           #0x100a6ed8
1004012a: cbz          r4, #0x10040138
1004012c: ldrb.w       r3, [r4, #0x28]
10040130: cbz          r3, #0x10040138
10040132: ldr          r3, [r4, #0x10]
10040134: subs         r3, r3, #1
10040136: str          r3, [r4, #0x10]
10040138: movw         r3, #0x616c
1004013c: movt         r3, #0x1024
10040140: ldr          r0, [r7]
10040142: ldr          r3, [r3]
10040144: blx          r3
10040146: mov          r0, r5
10040148: add          sp, #0x18
1004014a: pop.w        {r4, r5, r6, r7, r8, sb, fp, pc}
