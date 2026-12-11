0044a714: push.w       {fp, lr}
0044a718: mov          fp, sp
0044a71a: movs         r2, #0
0044a71c: cmp.w        r0, #0x40000000
0044a720: blo          #0x44a72a
0044a722: sub.w        r0, r0, #0x40000000
0044a726: mov.w        r2, #0x10000
0044a72a: add.w        r3, r2, #0x4000
0044a72e: cmp.w        r0, r3, lsl #14
0044a732: blo          #0x44a73c
0044a734: sub.w        r0, r0, r3, lsl #14
0044a738: orr          r2, r2, #0x8000
0044a73c: add.w        r3, r2, #0x2000
0044a740: cmp.w        r0, r3, lsl #13
0044a744: blo          #0x44a74e
0044a746: sub.w        r0, r0, r3, lsl #13
0044a74a: orr          r2, r2, #0x4000
0044a74e: add.w        r3, r2, #0x1000
0044a752: cmp.w        r0, r3, lsl #12
0044a756: blo          #0x44a760
0044a758: sub.w        r0, r0, r3, lsl #12
0044a75c: orr          r2, r2, #0x2000
0044a760: add.w        r3, r2, #0x800
0044a764: cmp.w        r0, r3, lsl #11
0044a768: blo          #0x44a772
0044a76a: sub.w        r0, r0, r3, lsl #11
0044a76e: orr          r2, r2, #0x1000
0044a772: add.w        r3, r2, #0x400
0044a776: cmp.w        r0, r3, lsl #10
0044a77a: blo          #0x44a784
0044a77c: sub.w        r0, r0, r3, lsl #10
0044a780: orr          r2, r2, #0x800
0044a784: add.w        r3, r2, #0x200
0044a788: cmp.w        r0, r3, lsl #9
0044a78c: blo          #0x44a796
0044a78e: sub.w        r0, r0, r3, lsl #9
0044a792: orr          r2, r2, #0x400
0044a796: add.w        r3, r2, #0x100
0044a79a: cmp.w        r0, r3, lsl #8
0044a79e: blo          #0x44a7a8
0044a7a0: sub.w        r0, r0, r3, lsl #8
0044a7a4: orr          r2, r2, #0x200
0044a7a8: add.w        r3, r2, #0x80
0044a7ac: cmp.w        r0, r3, lsl #7
0044a7b0: blo          #0x44a7ba
0044a7b2: sub.w        r0, r0, r3, lsl #7
0044a7b6: orr          r2, r2, #0x100
0044a7ba: add.w        r3, r2, #0x40
0044a7be: cmp.w        r0, r3, lsl #6
0044a7c2: blo          #0x44a7cc
0044a7c4: sub.w        r0, r0, r3, lsl #6
0044a7c8: orr          r2, r2, #0x80
0044a7cc: add.w        r3, r2, #0x20
0044a7d0: cmp.w        r0, r3, lsl #5
0044a7d4: blo          #0x44a7de
0044a7d6: sub.w        r0, r0, r3, lsl #5
0044a7da: orr          r2, r2, #0x40
0044a7de: add.w        r3, r2, #0x10
0044a7e2: cmp.w        r0, r3, lsl #4
0044a7e6: blo          #0x44a7f0
0044a7e8: sub.w        r0, r0, r3, lsl #4
0044a7ec: orr          r2, r2, #0x20
0044a7f0: add.w        r3, r2, #8
0044a7f4: cmp.w        r0, r3, lsl #3
0044a7f8: blo          #0x44a802
0044a7fa: sub.w        r0, r0, r3, lsl #3
0044a7fe: orr          r2, r2, #0x10
0044a802: adds         r3, r2, #4
0044a804: cmp.w        r0, r3, lsl #2
0044a808: blo          #0x44a812
0044a80a: sub.w        r0, r0, r3, lsl #2
0044a80e: orr          r2, r2, #8
0044a812: adds         r3, r2, #2
0044a814: cmp.w        r0, r3, lsl #1
0044a818: blo          #0x44a822
0044a81a: sub.w        r0, r0, r3, lsl #1
0044a81e: orr          r2, r2, #4
0044a822: adds         r3, r2, #1
0044a824: cmp          r0, r3
0044a826: blo          #0x44a832
0044a828: orr          r3, r2, #2
0044a82c: lsrs         r0, r3, #1
0044a82e: pop.w        {fp, pc}
0044a832: lsrs         r0, r2, #1
0044a834: pop.w        {fp, pc}
