004356dc: push.w       {r4, r5, fp, lr}
004356e0: add.w        fp, sp, #8
004356e4: ldrh         r3, [r1]
004356e6: mov          r4, r2
004356e8: mov          r5, r0
004356ea: cbz          r3, #0x43570c
004356ec: ldrh         r3, [r4]
004356ee: cbz          r3, #0x43570c
004356f0: ldr          r3, [pc, #0x34]
004356f2: movw         r2, #0xdd4
004356f6: adds         r0, r5, r3
004356f8: bl           #0x4010e0
004356fc: ldr          r3, [pc, #0x24]
004356fe: movw         r2, #0xdd4
00435702: mov          r1, r4
00435704: adds         r0, r5, r3
00435706: bl           #0x4010e0
0043570a: b            #0x435714
0043570c: ldr          r1, [pc, #0x10]
0043570e: ldr          r0, [pc, #0xc]
00435710: bl           #0x426700
00435714: movs         r0, #0
00435716: pop.w        {r4, r5, fp, pc}
