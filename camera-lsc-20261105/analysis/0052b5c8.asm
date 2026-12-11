0052b5c8: push.w       {r3, r4, r5, r6, r7, r8, fp, lr}
0052b5cc: add.w        fp, sp, #0x18
0052b5d0: mov          r7, r0
0052b5d2: ldr          r6, [r7, #4]
0052b5d4: movs         r3, #0
0052b5d6: str          r3, [sp]
0052b5d8: ldr.w        r2, [r6, #0xd90]
0052b5dc: cbz          r2, #0x52b5f0
0052b5de: ldr          r3, [r2]
0052b5e0: mov          r1, sp
0052b5e2: mov          r0, r2
0052b5e4: ldr.w        r3, [r3, #0x3fc]
0052b5e8: blx          r3
0052b5ea: ldr          r3, [sp]
0052b5ec: mov          r5, r0
0052b5ee: b            #0x52b5f2
0052b5f0: movs         r5, #0x1d
0052b5f2: cbz          r3, #0x52b664
0052b5f4: cbnz         r5, #0x52b664
0052b5f6: mov          r0, r3
0052b5f8: ldr          r3, [r3]
0052b5fa: ldr          r3, [r3, #0x24]
0052b5fc: blx          r3
0052b5fe: movw         r3, #0x3864
0052b602: ldrb         r3, [r0, r3]
0052b604: mov          r8, r0
0052b606: cbz          r3, #0x52b660
0052b608: movw         r3, #0x3866
0052b60c: adds         r2, r0, r3
0052b60e: mov.w        r3, #0x200
0052b612: movw         r4, #0x2398
0052b616: mov.w        r1, r3
0052b61a: adds         r0, r6, r4
0052b61c: bl           #0x55ae54
0052b620: movw         r3, #0x3c66
0052b624: add.w        r2, r8, r3
0052b628: movw         r3, #0x2598
0052b62c: adds         r0, r6, r3
0052b62e: mov.w        r3, #0x200
0052b632: mov.w        r1, r3
0052b636: bl           #0x55ae54
0052b63a: movw         r3, #0x4066
0052b63e: add.w        r2, r8, r3
0052b642: movw         r3, #0x2798
0052b646: adds         r0, r6, r3
0052b648: mov.w        r3, #0x200
0052b64c: mov.w        r1, r3
0052b650: bl           #0x55ae54
0052b654: ldr          r3, [r7]
0052b656: adds         r1, r6, r4
0052b658: mov          r0, r7
0052b65a: ldr          r3, [r3, #0xc]
0052b65c: blx          r3
0052b65e: b            #0x52b664
0052b660: movs         r3, #0
0052b662: strb         r3, [r6, #4]
0052b664: mov          r0, r5
0052b666: pop.w        {r3, r4, r5, r6, r7, r8, fp, pc}
