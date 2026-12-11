1009f40c: push.w       {r4, r5, fp, lr}
1009f410: add.w        fp, sp, #8
1009f414: vldr         s0, [pc, #0xc0]
1009f418: mov          r4, r0
1009f41a: movs         r3, #0x2d
1009f41c: str.w        r3, [r4, #0x684]
1009f420: movs         r0, #0
1009f422: add.w        r3, r4, #0x6b0
1009f426: mov.w        r5, #0x100
1009f42a: mvns         r2, r0
1009f42c: vstr         s0, [r3]
1009f430: strd         r5, r5, [r4, #4]
1009f434: strd         r5, r0, [r4, #0xc]
1009f438: strd         r0, r0, [r4, #0x14]
1009f43c: str.w        r2, [r4, #0x670]
1009f440: str.w        r5, [r4, #0x674]
1009f444: str.w        r5, [r4, #0x678]
1009f448: str.w        r5, [r4, #0x67c]
1009f44c: str.w        r5, [r4, #0x680]
1009f450: str.w        r5, [r4, #0x688]
1009f454: str.w        r5, [r4, #0x68c]
1009f458: str.w        r5, [r4, #0x690]
1009f45c: str.w        r5, [r4, #0x694]
1009f460: str.w        r5, [r4, #0x698]
1009f464: str.w        r5, [r4, #0x69c]
1009f468: str.w        r5, [r4, #0x6a0]
1009f46c: str.w        r2, [r4, #0x6a4]
1009f470: str.w        r2, [r4, #0x6a8]
1009f474: str.w        r2, [r4, #0x6ac]
1009f478: str.w        r0, [r4, #0x6cc]
1009f47c: str.w        r2, [r4, #0x6d0]
1009f480: str.w        r2, [r4, #0x6d4]
1009f484: strb         r1, [r4, #0x1c]
1009f486: cbz          r1, #0x1009f4a8
1009f488: add.w        r0, r4, #0x1e
1009f48c: movs         r2, #0x2d
1009f48e: bl           #0x1009f370
1009f492: ldr.w        r2, [r4, #0x684]
1009f496: addw         r0, r4, #0x21e
1009f49a: bl           #0x1009f370
1009f49e: ldr.w        r2, [r4, #0x684]
1009f4a2: addw         r0, r4, #0x41e
1009f4a6: b            #0x1009f4ae
1009f4a8: addw         r0, r4, #0x21e
1009f4ac: movs         r2, #0x2d
1009f4ae: bl           #0x1009f370
1009f4b2: addw         r2, r4, #0x8d8
1009f4b6: adds.w       r1, r4, #0x6d8
1009f4ba: beq          #0x1009f4ce
1009f4bc: cbz          r2, #0x1009f4ce
1009f4be: movs         r3, #0
1009f4c0: subs         r1, r1, r2
1009f4c2: strh         r3, [r1, r2]
1009f4c4: adds         r3, r3, #1
1009f4c6: cmp          r3, r5
1009f4c8: strh         r5, [r2], #2
1009f4cc: blt          #0x1009f4c2
1009f4ce: strh.w       r5, [r4, #0xad8]
1009f4d2: movs         r0, #0
1009f4d4: pop.w        {r4, r5, fp, pc}
