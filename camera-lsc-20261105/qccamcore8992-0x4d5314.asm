004d5314: push.w       {r4, r5, fp, lr}
004d5318: add.w        fp, sp, #8
004d531c: mov          r4, r0
004d531e: adds         r0, #0x5c
004d5320: bl           #0x4d4b40
004d5324: add.w        r0, r4, #0x98
004d5328: bl           #0x4d4b40
004d532c: ldr.w        r0, [r4, #0xd8]
004d5330: cbz          r0, #0x4d534a
004d5332: bl           #0x4d37a0
004d5336: ldr.w        r0, [r4, #0xd8]
004d533a: cbz          r0, #0x4d534a
004d533c: movw         r3, #0x2148
004d5340: movt         r3, #0x5a
004d5344: ldr          r1, [pc, #0xd4]
004d5346: ldr          r3, [r3]
004d5348: blx          r3
004d534a: ldr.w        r0, [r4, #0xdc]
004d534e: movs         r5, #0
004d5350: str.w        r5, [r4, #0xd8]
004d5354: cbz          r0, #0x4d536e
004d5356: bl           #0x4d37a0
004d535a: ldr.w        r0, [r4, #0xdc]
004d535e: cbz          r0, #0x4d536e
004d5360: movw         r3, #0x2148
004d5364: movt         r3, #0x5a
004d5368: ldr          r1, [pc, #0xb0]
004d536a: ldr          r3, [r3]
004d536c: blx          r3
004d536e: ldr.w        r0, [r4, #0xe0]
004d5372: str.w        r5, [r4, #0xdc]
004d5376: cbz          r0, #0x4d5390
004d5378: bl           #0x4d402c
004d537c: ldr.w        r0, [r4, #0xe0]
004d5380: cbz          r0, #0x4d5390
004d5382: movw         r3, #0x2148
004d5386: movt         r3, #0x5a
004d538a: ldr          r1, [pc, #0x90]
004d538c: ldr          r3, [r3]
004d538e: blx          r3
004d5390: ldr.w        r0, [r4, #0xe4]
004d5394: str.w        r5, [r4, #0xe0]
004d5398: cbz          r0, #0x4d53b2
004d539a: bl           #0x4d402c
004d539e: ldr.w        r0, [r4, #0xe4]
004d53a2: cbz          r0, #0x4d53b2
004d53a4: movw         r3, #0x2148
004d53a8: movt         r3, #0x5a
004d53ac: ldr          r1, [pc, #0x6c]
004d53ae: ldr          r3, [r3]
004d53b0: blx          r3
004d53b2: ldr.w        r0, [r4, #0xe8]
004d53b6: str.w        r5, [r4, #0xe4]
004d53ba: cbz          r0, #0x4d53ca
004d53bc: movw         r3, #0x2148
004d53c0: movt         r3, #0x5a
004d53c4: ldr          r1, [pc, #0x54]
004d53c6: ldr          r3, [r3]
004d53c8: blx          r3
004d53ca: ldr.w        r0, [r4, #0xec]
004d53ce: str.w        r5, [r4, #0xe8]
004d53d2: cbz          r0, #0x4d53e2
004d53d4: movw         r3, #0x2148
004d53d8: movt         r3, #0x5a
004d53dc: ldr          r1, [pc, #0x3c]
004d53de: ldr          r3, [r3]
004d53e0: blx          r3
004d53e2: ldr.w        r0, [r4, #0xf0]
004d53e6: str.w        r5, [r4, #0xec]
004d53ea: cbz          r0, #0x4d53fa
004d53ec: movw         r3, #0x2148
004d53f0: movt         r3, #0x5a
004d53f4: ldr          r1, [pc, #0x24]
004d53f6: ldr          r3, [r3]
004d53f8: blx          r3
004d53fa: ldr.w        r0, [r4, #0xf8]
004d53fe: str.w        r5, [r4, #0xf0]
004d5402: cbz          r0, #0x4d5412
004d5404: movw         r3, #0x2148
004d5408: movt         r3, #0x5a
004d540c: ldr          r1, [pc, #0xc]
004d540e: ldr          r3, [r3]
004d5410: blx          r3
004d5412: str.w        r5, [r4, #0xf8]
004d5416: pop.w        {r4, r5, fp, pc}
