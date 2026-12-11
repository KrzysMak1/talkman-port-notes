00004538: push         {r4, r5, r6, r7, lr}
0000453a: sub          sp, #0xc
0000453c: mov          r4, r0
0000453e: mov          r5, r1
00004540: cbz          r4, #0x458c
00004542: cbz          r5, #0x458c
00004544: movw         r0, #0x312c
00004548: ldr          r7, [r4, r0]
0000454a: cbz          r7, #0x45aa
0000454c: add.w        r6, r4, #0x10
00004550: mov          r0, r6
00004552: blx          #0x1794
00004556: vldr         s0, [r5, #0x14]
0000455a: vldr         s2, [pc, #0x7c]
0000455e: vcvt.f32.u32 s0, s0
00004562: ldr          r0, [r4, #0x48]
00004564: cmp          r0, #0
00004566: vdiv.f32     s0, s2, s0
0000456a: bne          #0x457e
0000456c: vldr         s2, [r7]
00004570: vcmpe.f32    s2, s0
00004574: vmrs         apsr_nzcv, fpscr
00004578: itt          ne
0000457a: movne        r0, #1
0000457c: strne        r0, [r4, #0x48]
0000457e: mov          r0, r6
00004580: vstr         s0, [r7]
00004584: blx          #0x17a0
00004588: movs         r4, #1
0000458a: b            #0x45c6
0000458c: ldr          r1, [pc, #0x3c]
0000458e: movw         r0, #0xbdb
00004592: ldr          r2, [pc, #0x3c]
00004594: ldr          r3, [pc, #0x3c]
00004596: add          r1, pc
00004598: add          r2, pc
0000459a: stm.w        sp, {r0, r4, r5}
0000459e: add          r3, pc
000045a0: movs         r0, #6
000045a2: blx          #0x1614
000045a6: movs         r4, #0
000045a8: b            #0x45c6
000045aa: ldr          r1, [pc, #0x30]
000045ac: movs         r4, #0
000045ae: ldr          r2, [pc, #0x30]
000045b0: movw         r0, #0xbe1
000045b4: ldr          r3, [pc, #0x2c]
000045b6: add          r1, pc
000045b8: add          r2, pc
000045ba: strd         r0, r4, [sp]
000045be: add          r3, pc
000045c0: movs         r0, #6
000045c2: blx          #0x1614
000045c6: mov          r0, r4
000045c8: add          sp, #0xc
000045ca: pop          {r4, r5, r6, r7, pc}
000045cc: subs         r0, #0x42
000045ce: movs         r0, r0
000045d0: subs         r1, #0x32
000045d2: movs         r0, r0
000045d4: subs         r7, #0x96
000045d6: movs         r0, r0
000045d8: movs         r4, #0
000045da: ldr          r1, [pc, #0x1d0]
000045dc: subs         r0, #0x22
000045de: movs         r0, r0
000045e0: subs         r5, #0x2c
000045e2: movs         r0, r0
000045e4: subs         r7, #0x76
000045e6: movs         r0, r0
