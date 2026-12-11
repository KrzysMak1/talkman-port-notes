004458b8: push.w       {fp, lr}
004458bc: mov          fp, sp
004458be: cmp.w        r1, #0x10000
004458c2: bhi          #0x445998
004458c4: movw         r3, #0xffff
004458c8: cmp          r1, r3
004458ca: bhs          #0x445992
004458cc: subs         r2, r1, #1
004458ce: cmp          r2, #0xc
004458d0: bhi          #0x445998
004458d2: tbb          [pc, r2]
004458d6: asrs         r7, r0, #4
004458d8: subs         r0, r3, #4
004458da: cmp          r5, #0x26
004458dc: subs         r3, #0x34
004458de: ldr          r1, [pc, #0x108] ; literal 0x408e9cd
004458e0: ldrsb        r0, [r2, r5]
004458e2: adds         r0, r3, r0
004458e4: ldr          r3, [r0, #0x34]
004458e6: tst.w        r3, #1
004458ea: beq          #0x4458f2
004458ec: movs         r0, #1
004458ee: pop.w        {fp, pc}
004458f2: movs         r0, #0
004458f4: pop.w        {fp, pc}
004458f8: ldr          r3, [r0, #0x34]
004458fa: tst.w        r3, #2
004458fe: beq          #0x4458f2
00445900: movs         r0, #1
00445902: pop.w        {fp, pc}
00445906: ldr          r3, [r0, #0x34]
00445908: tst.w        r3, #4
0044590c: beq          #0x4458f2
0044590e: movs         r0, #1
00445910: pop.w        {fp, pc}
00445914: ldr          r3, [r0, #0x34]
00445916: tst.w        r3, #8
0044591a: beq          #0x4458f2
0044591c: movs         r0, #1
0044591e: pop.w        {fp, pc}
00445922: ldr          r3, [r0, #0x34]
00445924: tst.w        r3, #0x10
00445928: beq          #0x4458f2
0044592a: movs         r0, #1
0044592c: pop.w        {fp, pc}
00445930: ldr          r3, [r0, #0x34]
00445932: tst.w        r3, #0x20
00445936: beq          #0x4458f2
00445938: movs         r0, #1
0044593a: pop.w        {fp, pc}
0044593e: ldr          r3, [r0, #0x34]
00445940: tst.w        r3, #0x40
00445944: beq          #0x4458f2
00445946: movs         r0, #1
00445948: pop.w        {fp, pc}
0044594c: ldr          r3, [r0, #0x34]
0044594e: tst.w        r3, #0x80
00445952: beq          #0x4458f2
00445954: movs         r0, #1
00445956: pop.w        {fp, pc}
0044595a: ldr          r3, [r0, #0x34]
0044595c: tst.w        r3, #0x100
00445960: beq          #0x4458f2
00445962: movs         r0, #1
00445964: pop.w        {fp, pc}
00445968: ldr          r3, [r0, #0x34]
0044596a: tst.w        r3, #0x200
0044596e: beq          #0x4458f2
00445970: movs         r0, #1
00445972: pop.w        {fp, pc}
00445976: ldr          r3, [r0, #0x34]
00445978: tst.w        r3, #0x400
0044597c: beq          #0x4458f2
0044597e: movs         r0, #1
00445980: pop.w        {fp, pc}
00445984: ldr          r3, [r0, #0x34]
00445986: tst.w        r3, #0x800
0044598a: beq          #0x4458f2
0044598c: movs         r0, #1
0044598e: pop.w        {fp, pc}
00445992: movs         r0, #1
00445994: pop.w        {fp, pc}
00445998: movs         r0, #0
0044599a: pop.w        {fp, pc}
