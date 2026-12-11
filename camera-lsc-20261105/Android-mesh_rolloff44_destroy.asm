0000594c: cbz          r0, #0x5958
0000594e: movw         r1, #0x312c
00005952: ldr          r0, [r0, r1]
00005954: b.w          #0x7b04
00005958: push         {r7, lr}
0000595a: sub          sp, #8
0000595c: ldr          r1, [pc, #0x20]
0000595e: mov.w        ip, #0
00005962: ldr          r2, [pc, #0x20]
00005964: movw         r0, #0xead
00005968: ldr          r3, [pc, #0x1c]
0000596a: add          r1, pc
0000596c: add          r2, pc
0000596e: strd         r0, ip, [sp]
00005972: add          r3, pc
00005974: movs         r0, #6
00005976: blx          #0x1614
0000597a: add          sp, #8
0000597c: pop          {r7, pc}
0000597e: nop          
00005980: movs         r4, #0x6e
00005982: movs         r0, r0
00005984: cmp          r7, #0xb
00005986: movs         r0, r0
00005988: cmp          r7, #0x3a
0000598a: movs         r0, r0
