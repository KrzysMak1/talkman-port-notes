00008434: push         {r4, r5, r6, lr}
00008436: sub          sp, #8
00008438: mov          r4, r0
0000843a: mov.w        r0, #0x3500
0000843e: ldr          r0, [r4, r0]
00008440: mov          r5, r1
00008442: cbz          r0, #0x8452
00008444: movw         r0, #0x3504
00008448: movw         r1, #0x10d4
0000844c: ldrh         r0, [r4, r0]
0000844e: str          r0, [r4, r1]
00008450: b            #0x8504
00008452: ldr          r1, [pc, #0x120] ; 0x26cba
00008454: movs         r0, #4
00008456: ldr          r2, [pc, #0x120] ; 0x26cc7
00008458: mov          r3, r5
0000845a: add          r1, pc
0000845c: add          r2, pc
0000845e: blx          #0x5e58
00008462: cbz          r5, #0x84cc
00008464: movw         r5, #0x34b4
00008468: movw         r1, #0x34f4
0000846c: ldr          r0, [r4, r5]
0000846e: movw         r6, #0x10d4
00008472: adds         r0, #1
00008474: str          r0, [r4, r5]
00008476: movw         r0, #0x34f8
0000847a: ldr          r2, [r4, r1]
0000847c: ldr          r0, [r4, r0]
0000847e: ldr          r3, [r4, r6]
00008480: cmp          r2, #0
00008482: it           eq
00008484: rsbeq        r0, r0, #0
00008486: add          r0, r3
00008488: movw         r2, #0x87a0
0000848c: movs         r3, #1
0000848e: str          r0, [r4, r6]
00008490: str          r3, [r4, r2]
00008492: movw         r2, #0x10b4
00008496: ldr          r1, [pc, #0xe4] ; 0x27889
00008498: ldr          r3, [r4, r2]
0000849a: ldr          r2, [pc, #0xe4] ; 0x278ac
0000849c: add          r1, pc
0000849e: str          r0, [sp]
000084a0: add          r2, pc
000084a2: movs         r0, #4
000084a4: blx          #0x5e58
000084a8: ldr          r0, [r4, #4]
000084aa: sub.w        r1, r0, #8
000084ae: cmp          r1, #2
000084b0: blo          #0x84be
000084b2: cmp          r0, #0xe
000084b4: beq          #0x8504
000084b6: ldr          r1, [r4, #0xc]
000084b8: subs         r1, #1
000084ba: cmp          r1, #1
000084bc: bhi          #0x8504
000084be: movw         r1, #0x34bc
000084c2: ldr          r1, [r4, r1]
000084c4: cbz          r1, #0x850a
000084c6: movs         r0, #0xb
000084c8: str          r0, [r4, #4]
000084ca: b            #0x8504
000084cc: ldr          r3, [pc, #0xdc] ; 0x26c4d
000084ce: movw         r0, #0x313
000084d2: ldr          r1, [pc, #0xd0] ; 0x267e4
000084d4: ldr          r2, [pc, #0xd0] ; 0x26c60
000084d6: add          r3, pc
000084d8: add          r1, pc
000084da: add          r2, pc
000084dc: strd         r0, r3, [sp]
000084e0: movs         r0, #6
000084e2: blx          #0x5d98
000084e6: movw         r0, #0x34b8
000084ea: movs         r2, #1
000084ec: ldr          r1, [r4, r0]
000084ee: movs         r3, #0
000084f0: adds         r1, #1
000084f2: str          r1, [r4, r0]
000084f4: mov          r0, r4
000084f6: movs         r1, #1
000084f8: blx          #0x5f6c
000084fc: mov          r0, r4
000084fe: movs         r1, #0
00008500: blx          #0x5f78
00008504: movs         r0, #0
00008506: add          sp, #8
00008508: pop          {r4, r5, r6, pc}
0000850a: movw         r1, #0x4ca0
0000850e: ldr          r1, [r4, r1]
00008510: ldrb.w       r1, [r1, #0x48c]
00008514: cmp          r1, #1
00008516: bne          #0x8528
00008518: ldr          r1, [pc, #0x80] ; 0x26c42
0000851a: movs         r0, #4
0000851c: ldr          r2, [pc, #0x80] ; 0x26c03
0000851e: add          r1, pc
00008520: add          r2, pc
00008522: blx          #0x5e58
00008526: b            #0x8504
00008528: cmp          r0, #9
0000852a: itt          ne
0000852c: ldrne        r0, [r4, #0xc]
0000852e: cmpne        r0, #2
00008530: bne          #0x8542
00008532: ldr          r1, [pc, #0x60] ; 0x26c4c
00008534: ldr          r2, [pc, #0x60] ; 0x26beb
00008536: add          r1, pc
00008538: add          r2, pc
0000853a: movs         r0, #4
0000853c: blx          #0x5e58
00008540: b            #0x84fc
00008542: adds         r0, r4, r6
00008544: movw         r1, #0x3d64
00008548: ldr          r1, [r4, r1]
0000854a: ldr          r0, [r0]
0000854c: cmp          r1, r0
0000854e: bne          #0x855a
00008550: ldr          r1, [pc, #0x38] ; 0x26c52
00008552: ldr          r2, [pc, #0x3c] ; 0x26bcd
00008554: add          r1, pc
00008556: add          r2, pc
00008558: b            #0x853a
0000855a: adds         r0, r4, r5
0000855c: ldr          r1, [pc, #0x24] ; 0x26c72
0000855e: ldr          r2, [pc, #0x28] ; 0x26bbf
00008560: ldr          r3, [r0]
00008562: add          r1, pc
00008564: add          r2, pc
00008566: movs         r0, #4
00008568: blx          #0x5e58
0000856c: mov          r0, r4
0000856e: movs         r1, #1
00008570: b            #0x8500
00008572: nop          
00008574: ldr          r2, [r7, #0x48]
00008576: movs         r2, r0
00008578: ldr          r7, [r0, #0x4c]
0000857a: movs         r2, r0
0000857c: ldrb         r1, [r1, #2]
0000857e: movs         r2, r0
00008580: ldrb         r4, [r5, #2]
00008582: movs         r2, r0
00008584: ldr          r2, [r6, #0x44]
00008586: movs         r2, r0
00008588: ldr          r7, [r7, #0x38]
0000858a: movs         r2, r0
0000858c: ldr          r2, [r2, #0x44]
0000858e: movs         r2, r0
00008590: ldr          r5, [r1, #0x3c]
00008592: movs         r2, r0
00008594: ldr          r4, [r1, #0x44]
00008596: movs         r2, r0
00008598: ldr          r3, [r5, #0x3c]
0000859a: movs         r2, r0
0000859c: ldr          r2, [r0, #0x44]
0000859e: movs         r2, r0
000085a0: ldr          r3, [r0, #0x40]
000085a2: movs         r2, r0
000085a4: str          r4, [r4, #0x7c]
000085a6: movs         r2, r0
000085a8: ldr          r0, [r4, #0x44]
000085aa: movs         r2, r0
000085ac: ldr          r5, [r1, #0x44]
000085ae: movs         r2, r0
