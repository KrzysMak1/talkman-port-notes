00478230: push.w       {r3, r4, fp, lr}
00478234: add.w        fp, sp, #8
00478238: ldr          r4, [r3, #0x48]
0047823a: mov          r0, r1
0047823c: cbnz         r4, #0x478244
0047823e: ldr          r0, [pc, #0x60] ; literal 0xfffffefa
00478240: pop.w        {r3, r4, fp, pc}
00478244: ldr          r2, [pc, #0x54] ; literal 0x1050000e
00478246: ldr          r1, [pc, #0x50] ; literal 0x1040001a
00478248: movs         r3, #0x40
0047824a: bl           #0x46bcb4
0047824e: cbnz         r0, #0x478258
00478250: mvn          r0, #0x106
00478254: pop.w        {r3, r4, fp, pc}
00478258: ldrb         r3, [r4, #0x1c]
0047825a: cbnz         r3, #0x47827a
0047825c: movs         r2, #0
0047825e: movs         r1, #0
00478260: add.w        r3, r4, r2, lsl #3
00478264: ldrb.w       r3, [r3, #0x21f]
00478268: strb         r3, [r2, r0]
0047826a: adds         r3, r1, #1
0047826c: uxth         r2, r3
0047826e: mov          r1, r2
00478270: cmp          r2, #0x40
00478272: blo          #0x478260
00478274: movs         r0, #0
00478276: pop.w        {r3, r4, fp, pc}
0047827a: movs         r2, #0
0047827c: movs         r1, #0
0047827e: add.w        r3, r4, r2, lsl #3
00478282: ldrb.w       r3, [r3, #0x21f]
00478286: strb         r3, [r2, r0]
00478288: adds         r3, r1, #1
0047828a: uxth         r2, r3
0047828c: mov          r1, r2
0047828e: cmp          r2, #0x40
00478290: blo          #0x47827e
00478292: movs         r0, #0
00478294: pop.w        {r3, r4, fp, pc}
