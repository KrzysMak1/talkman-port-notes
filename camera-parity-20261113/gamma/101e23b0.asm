101e23b0: push.w       {r4, r5, r6, r7, r8, sb, fp, lr}
101e23b4: add.w        fp, sp, #0x18
101e23b8: sub          sp, #0x18
101e23ba: ldr          r3, [r0, #0x10]
101e23bc: mov          r8, r2
101e23be: mov          sb, r1
101e23c0: cmp          r3, #0
101e23c2: mov          lr, r0
101e23c4: beq.w        #0x101e25fe
101e23c8: ldr          r0, [r0, #0x14]
101e23ca: cmp          r0, #0
101e23cc: beq.w        #0x101e25fe
101e23d0: ldr.w        r3, [lr, #0x18c]
101e23d4: mov          r6, sp
101e23d6: str          r3, [r0, #0x1c]
101e23d8: ldrh.w       r3, [lr, #0x1a4]
101e23dc: str          r3, [sp, #4]
101e23de: ldr.w        r3, [lr, #0x19c]
101e23e2: str          r3, [sp]
101e23e4: ldrh.w       r3, [lr, #0x1a8]
101e23e8: str          r3, [sp, #8]
101e23ea: ldrh.w       r3, [lr, #0x1ac]
101e23ee: str          r3, [sp, #0xc]
101e23f0: ldr.w        r3, [lr, #0x14]
101e23f4: add.w        r7, r3, #0xc
101e23f8: ldm          r6!, {r2, r3, r4, r5}
101e23fa: stm          r7!, {r2, r3, r4, r5}
101e23fc: ldr.w        r3, [lr, #0xd0]
101e2400: mov          r4, sp
101e2402: str          r3, [sp, #0xc]
101e2404: ldr.w        r3, [lr, #0xcc]
101e2408: str          r3, [sp, #4]
101e240a: ldr.w        r3, [lr, #0xe4]
101e240e: str          r3, [sp]
101e2410: ldr.w        r3, [lr, #0xd8]
101e2414: str          r3, [sp, #8]
101e2416: ldr.w        r3, [lr, #0xdc]
101e241a: str          r3, [sp, #0x10]
101e241c: ldr.w        r3, [lr, #0xe0]
101e2420: str          r3, [sp, #0x14]
101e2422: ldr.w        r3, [lr, #0x14]
101e2426: add.w        r5, r3, #0x24
101e242a: ldm          r4!, {r0, r1, r2, r3}
101e242c: stm          r5!, {r0, r1, r2, r3}
101e242e: ldm          r4!, {r2, r3}
101e2430: stm          r5!, {r2, r3}
101e2432: ldrb.w       r3, [lr, #0xec]
101e2436: ldr.w        r2, [lr, #0x14]
101e243a: ldrh.w       r1, [lr, #0xf6]
101e243e: strb.w       r3, [sp]
101e2442: ldrh.w       r3, [lr, #0xf0]
101e2446: strh.w       r3, [sp, #2]
101e244a: ldrh.w       r3, [lr, #0xf2]
101e244e: strh.w       r3, [sp, #4]
101e2452: ldrh.w       r3, [lr, #0xf4]
101e2456: strh.w       r1, [r2, #0x44]
101e245a: add.w        r1, lr, #0x1cc0
101e245e: strh.w       r3, [sp, #6]
101e2462: ldr          r3, [sp]
101e2464: str          r3, [r2, #0x3c]
101e2466: ldr          r3, [sp, #4]
101e2468: str          r3, [r2, #0x40]
101e246a: ldr.w        r2, [lr, #0x14]
101e246e: ldr.w        r3, [lr, #0xd70]
101e2472: str          r3, [r2, #0x4c]
101e2474: ldr.w        r3, [lr, #0x14]
101e2478: add.w        r2, lr, #0x1f0
101e247c: str          r2, [r3, #0x48]
101e247e: ldr.w        r2, [lr, #0x14]
101e2482: ldrb         r3, [r1]
101e2484: strb         r3, [r2, #9]
101e2486: ldr.w        r2, [lr, #0x14]
101e248a: ldrb         r3, [r1, #0xa]
101e248c: strb         r3, [r2, #0xa]
101e248e: ldr.w        r2, [lr, #0x14]
101e2492: ldrb         r3, [r1, #8]
101e2494: strb         r3, [r2, #0xb]
101e2496: ldr.w        r2, [lr, #0x14]
101e249a: ldrb.w       r3, [lr, #0x178]
101e249e: strb         r3, [r2, #8]
101e24a0: add.w        r2, lr, #0x38
101e24a4: ldr.w        r3, [r2, #0x154]
101e24a8: ldr          r3, [r3, #4]
101e24aa: cbz          r3, #0x101e24c0
101e24ac: ldrb.w       r3, [r3, #0x684]
101e24b0: cbz          r3, #0x101e24c0
101e24b2: movw         r3, #0x1a74
101e24b6: ldr          r3, [r2, r3]
101e24b8: cmp          r3, #1
101e24ba: it           eq
101e24bc: moveq        r2, #1
101e24be: beq          #0x101e24c2
101e24c0: movs         r2, #0
101e24c2: ldr.w        r3, [lr, #0x14]
101e24c6: strb.w       r2, [r3, #0x20]
101e24ca: movw         r3, #0x1a50
101e24ce: add.w        r2, lr, r3
101e24d2: ldr.w        r3, [lr, #0x14]
101e24d6: str          r2, [r3, #0x50]
101e24d8: movw         r3, #0x1cfa
101e24dc: ldrb.w       r3, [lr, r3]
101e24e0: ldr.w        r2, [lr, #0x14]
101e24e4: strb.w       r3, [r2, #0x54]
101e24e8: ldr.w        r3, [lr, #0x14]
101e24ec: add.w        r2, lr, #0x190
101e24f0: str          r2, [r3, #0x58]
101e24f2: movw         r3, #0x1cc4
101e24f6: ldr.w        r3, [lr, r3]
101e24fa: ldr.w        r2, [lr, #0x14]
101e24fe: str.w        r3, [r2, #0x98]
101e2502: ldr.w        r3, [lr, #0x18c]
101e2506: cbz          r3, #0x101e2520
101e2508: ldr          r3, [r3, #4]
101e250a: cbz          r3, #0x101e2520
101e250c: ldrh.w       r1, [r3, #0x54]
101e2510: ldrh.w       r3, [r3, #0x52]
101e2514: ldr.w        r2, [lr, #0x14]
101e2518: strh.w       r3, [r2, #0x5c]
101e251c: strh.w       r1, [r2, #0x5e]
101e2520: ldrd         r2, r1, [lr, #0x104]
101e2524: ldr.w        r0, [lr, #0x14]
101e2528: ldrd         r4, r5, [lr, #0x10c]
101e252c: ldr.w        r3, [lr, #0x100]
101e2530: strd         r3, r2, [r0, #0x60]
101e2534: movs         r2, #0
101e2536: cmp.w        r8, #3
101e253a: strd         r1, r4, [r0, #0x68]
101e253e: str          r5, [r0, #0x70]
101e2540: bne          #0x101e2574
101e2542: movw         r3, #0x1aac
101e2546: ldr.w        r3, [lr, r3]
101e254a: cmp          r3, #1
101e254c: bne          #0x101e2574
101e254e: movw         r3, #0x1cbc
101e2552: ldr.w        r2, [lr, r3]
101e2556: cmp          r2, #3
101e2558: bhi          #0x101e2572
101e255a: tbb          [pc, r2]
101e255e: lsls         r2, r0, #0x10
101e2560: lsrs         r6, r0, #0x20
101e2562: movs         r2, #1
101e2564: b            #0x101e2574
101e2566: movs         r2, #2
101e2568: b            #0x101e2574
101e256a: movs         r2, #3
101e256c: b            #0x101e2574
101e256e: movs         r2, #4
101e2570: b            #0x101e2574
101e2572: movs         r2, #0
101e2574: ldr.w        r3, [lr, #0x14]
101e2578: str          r2, [r3, #4]
101e257a: ldr.w        r3, [lr, #0x14]
101e257e: add.w        r2, lr, #0x12c
101e2582: str.w        r2, [r3, #0x9c]
101e2586: ldrb.w       r1, [lr, #0x185]
101e258a: ldr.w        r2, [lr, #0x14]
101e258e: ldrb.w       r3, [lr, #0x184]
101e2592: strb.w       r1, [r2, #0xa1]
101e2596: strb.w       r3, [r2, #0xa0]
101e259a: ldr.w        r2, [lr, #0x14]
101e259e: ldr.w        r3, [lr, #0x188]
101e25a2: str.w        r3, [r2, #0xa4]
101e25a6: movw         r3, #0x1cf9
101e25aa: ldrb.w       r3, [lr, r3]
101e25ae: ldr.w        r2, [lr, #0x14]
101e25b2: strb.w       r3, [r2, #0x74]
101e25b6: ldr.w        r3, [lr, #0x14]
101e25ba: movs         r2, #0
101e25bc: mov          r4, sp
101e25be: str.w        r2, [r3, #0x94]
101e25c2: movw         r3, #0x1cfc
101e25c6: ldr.w        r3, [lr, r3]
101e25ca: add.w        r2, lr, #0x1d00
101e25ce: str          r3, [sp]
101e25d0: ldr          r3, [r2]
101e25d2: str          r3, [sp, #4]
101e25d4: ldr          r3, [r2, #4]
101e25d6: str          r3, [sp, #8]
101e25d8: ldr          r3, [r2, #8]
101e25da: str          r3, [sp, #0xc]
101e25dc: ldr.w        r3, [lr, #0x14]
101e25e0: add.w        r5, r3, #0xa8
101e25e4: ldm          r4!, {r0, r1, r2, r3}
101e25e6: stm          r5!, {r0, r1, r2, r3}
101e25e8: ldrd         r4, r3, [lr, #0x10]
101e25ec: mov          r2, r8
101e25ee: mov          r1, sb
101e25f0: mov          r0, r4
101e25f2: ldr          r4, [r4]
101e25f4: ldr          r4, [r4, #8]
101e25f6: blx          r4
101e25f8: add          sp, #0x18
101e25fa: pop.w        {r4, r5, r6, r7, r8, sb, fp, pc}
101e25fe: ldr          r0, [pc, #8] ; 0xfffffefe
101e2600: add          sp, #0x18
101e2602: pop.w        {r4, r5, r6, r7, r8, sb, fp, pc}
