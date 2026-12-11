00628584: push.w       {r4, r5, r6, r7, r8, fp, lr}
00628588: add.w        fp, sp, #0x14
0062858c: sub          sp, #0x1c
0062858e: vldr         s0, [pc, #0x1a8]
00628592: mov          r6, r2
00628594: ldr          r2, [sp, #0x38]
00628596: movw         r4, #0x1d4c
0062859a: vstr         s0, [sp, #0x10]
0062859e: vstr         s0, [sp, #0x14]
006285a2: cmp          r2, r4
006285a4: mov          r5, r3
006285a6: mov          r7, r1
006285a8: mov          r8, r0
006285aa: blo          #0x6285ba
006285ac: ldr          r2, [r6, #4]
006285ae: str          r2, [r0]
006285b0: ldr          r3, [r5, #4]
006285b2: str          r3, [r7]
006285b4: add          sp, #0x1c
006285b6: pop.w        {r4, r5, r6, r7, r8, fp, pc}
006285ba: movw         r3, #0x1964
006285be: cmp          r2, r3
006285c0: bls          #0x6285e6
006285c2: movs         r3, #1
006285c4: str          r3, [sp, #8]
006285c6: movs         r3, #0
006285c8: str          r3, [sp, #4]
006285ca: add          r1, sp, #0x14
006285cc: mov          r3, r6
006285ce: add          r0, sp, #0x10
006285d0: str          r5, [sp]
006285d2: bl           #0x6284b4
006285d6: ldr          r3, [sp, #0x10]
006285d8: str.w        r3, [r8]
006285dc: ldr          r3, [sp, #0x14]
006285de: str          r3, [r7]
006285e0: add          sp, #0x1c
006285e2: pop.w        {r4, r5, r6, r7, r8, fp, pc}
006285e6: bne          #0x6285f8
006285e8: ldr          r3, [r6]
006285ea: str.w        r3, [r8]
006285ee: ldr          r3, [r5]
006285f0: str          r3, [r7]
006285f2: add          sp, #0x1c
006285f4: pop.w        {r4, r5, r6, r7, r8, fp, pc}
006285f8: movw         r3, #0x1388
006285fc: cmp          r2, r3
006285fe: bls          #0x628624
00628600: movs         r3, #0
00628602: str          r3, [sp, #8]
00628604: movs         r3, #6
00628606: str          r3, [sp, #4]
00628608: add          r1, sp, #0x14
0062860a: mov          r3, r6
0062860c: add          r0, sp, #0x10
0062860e: str          r5, [sp]
00628610: bl           #0x6284b4
00628614: ldr          r3, [sp, #0x10]
00628616: str.w        r3, [r8]
0062861a: ldr          r3, [sp, #0x14]
0062861c: str          r3, [r7]
0062861e: add          sp, #0x1c
00628620: pop.w        {r4, r5, r6, r7, r8, fp, pc}
00628624: bne          #0x628636
00628626: ldr          r3, [r6, #0x18]
00628628: str.w        r3, [r8]
0062862c: ldr          r3, [r5, #0x18]
0062862e: str          r3, [r7]
00628630: add          sp, #0x1c
00628632: pop.w        {r4, r5, r6, r7, r8, fp, pc}
00628636: movw         r3, #0x10cc
0062863a: cmp          r2, r3
0062863c: blo          #0x628662
0062863e: movs         r3, #6
00628640: str          r3, [sp, #8]
00628642: movs         r3, #4
00628644: str          r3, [sp, #4]
00628646: add          r1, sp, #0x14
00628648: mov          r3, r6
0062864a: add          r0, sp, #0x10
0062864c: str          r5, [sp]
0062864e: bl           #0x6284b4
00628652: ldr          r3, [sp, #0x10]
00628654: str.w        r3, [r8]
00628658: ldr          r3, [sp, #0x14]
0062865a: str          r3, [r7]
0062865c: add          sp, #0x1c
0062865e: pop.w        {r4, r5, r6, r7, r8, fp, pc}
00628662: movw         r3, #0x1054
00628666: cmp          r2, r3
00628668: blo          #0x62867a
0062866a: ldr          r3, [r6, #0x10]
0062866c: str.w        r3, [r8]
00628670: ldr          r3, [r5, #0x10]
00628672: str          r3, [r7]
00628674: add          sp, #0x1c
00628676: pop.w        {r4, r5, r6, r7, r8, fp, pc}
0062867a: movw         r3, #0x1004
0062867e: cmp          r2, r3
00628680: blo          #0x6286a6
00628682: movs         r3, #4
00628684: str          r3, [sp, #8]
00628686: movs         r3, #3
00628688: str          r3, [sp, #4]
0062868a: add          r1, sp, #0x14
0062868c: mov          r3, r6
0062868e: add          r0, sp, #0x10
00628690: str          r5, [sp]
00628692: bl           #0x6284b4
00628696: ldr          r3, [sp, #0x10]
00628698: str.w        r3, [r8]
0062869c: ldr          r3, [sp, #0x14]
0062869e: str          r3, [r7]
006286a0: add          sp, #0x1c
006286a2: pop.w        {r4, r5, r6, r7, r8, fp, pc}
006286a6: movw         r3, #0xed8
006286aa: cmp          r2, r3
006286ac: blo          #0x6286be
006286ae: ldr          r3, [r6, #0xc]
006286b0: str.w        r3, [r8]
006286b4: ldr          r3, [r5, #0xc]
006286b6: str          r3, [r7]
006286b8: add          sp, #0x1c
006286ba: pop.w        {r4, r5, r6, r7, r8, fp, pc}
006286be: movw         r3, #0xb22
006286c2: cmp          r2, r3
006286c4: bls          #0x6286ea
006286c6: movs         r3, #3
006286c8: str          r3, [sp, #8]
006286ca: movs         r3, #2
006286cc: str          r3, [sp, #4]
006286ce: add          r1, sp, #0x14
006286d0: mov          r3, r6
006286d2: add          r0, sp, #0x10
006286d4: str          r5, [sp]
006286d6: bl           #0x6284b4
006286da: ldr          r3, [sp, #0x10]
006286dc: str.w        r3, [r8]
006286e0: ldr          r3, [sp, #0x14]
006286e2: str          r3, [r7]
006286e4: add          sp, #0x1c
006286e6: pop.w        {r4, r5, r6, r7, r8, fp, pc}
006286ea: bne          #0x6286fc
006286ec: ldr          r3, [r6, #8]
006286ee: str.w        r3, [r8]
006286f2: ldr          r3, [r5, #8]
006286f4: str          r3, [r7]
006286f6: add          sp, #0x1c
006286f8: pop.w        {r4, r5, r6, r7, r8, fp, pc}
006286fc: movw         r3, #0x8fc
00628700: cmp          r2, r3
00628702: bls          #0x628728
00628704: movs         r3, #2
00628706: str          r3, [sp, #8]
00628708: movs         r3, #5
0062870a: str          r3, [sp, #4]
0062870c: add          r1, sp, #0x14
0062870e: mov          r3, r6
00628710: add          r0, sp, #0x10
00628712: str          r5, [sp]
00628714: bl           #0x6284b4
00628718: ldr          r3, [sp, #0x10]
0062871a: str.w        r3, [r8]
0062871e: ldr          r3, [sp, #0x14]
00628720: str          r3, [r7]
00628722: add          sp, #0x1c
00628724: pop.w        {r4, r5, r6, r7, r8, fp, pc}
00628728: ldr          r3, [r6, #0x14]
0062872a: str.w        r3, [r8]
0062872e: ldr          r3, [r5, #0x14]
00628730: str          r3, [r7]
00628732: add          sp, #0x1c
00628734: pop.w        {r4, r5, r6, r7, r8, fp, pc}
