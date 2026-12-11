101f5640: push.w       {r4, r5, r6, r7, fp, lr}
101f5644: add.w        fp, sp, #0x10
101f5648: ldr          r7, [r3, #0x48]
101f564a: mov          r0, r1
101f564c: cbnz         r7, #0x101f5654
101f564e: ldr          r0, [pc, #0x90] ; 0xfffffefa
101f5650: pop.w        {r4, r5, r6, r7, fp, pc}
101f5654: ldr          r2, [pc, #0x84] ; 0x1050000e
101f5656: ldr          r1, [pc, #0x80] ; 0x1040001a
101f5658: mov.w        r3, #0xc00
101f565c: bl           #0x101ecd84
101f5660: mov          r6, r0
101f5662: cbnz         r6, #0x101f566c
101f5664: mvn          r0, #0x106
101f5668: pop.w        {r4, r5, r6, r7, fp, pc}
101f566c: movs         r3, #0
101f566e: mov          lr, r3
101f5670: add.w        r3, r7, r3, lsl #1
101f5674: ldrh.w       r0, [r3, #0x21e]
101f5678: ldrh.w       r2, [r3, #0x220]
101f567c: lsl.w        r1, lr, #1
101f5680: lsrs         r4, r0, #2
101f5682: adds         r3, r2, r0
101f5684: strh.w       r4, [r6, r1, lsl #1]
101f5688: add.w        r5, r6, r1, lsl #1
101f568c: lsrs         r1, r3, #3
101f568e: add.w        r3, lr, #1
101f5692: uxth         r3, r3
101f5694: mov          lr, r3
101f5696: cmp          r3, #0xff
101f5698: strh         r1, [r5, #2]
101f569a: strh.w       r4, [r5, #0x400]
101f569e: strh.w       r1, [r5, #0x402]
101f56a2: strh.w       r4, [r5, #0x800]
101f56a6: strh.w       r1, [r5, #0x802]
101f56aa: blo          #0x101f5670
101f56ac: ldrh.w       r3, [r7, #0x41c]
101f56b0: lsrs         r2, r3, #2
101f56b2: ldrh.w       r3, [r6, #0x3fa]
101f56b6: strh.w       r2, [r6, #0x3fe]
101f56ba: strh.w       r2, [r6, #0x7fe]
101f56be: add          r3, r2
101f56c0: asrs         r3, r3, #1
101f56c2: strh.w       r3, [r6, #0x3fc]
101f56c6: strh.w       r3, [r6, #0x7fc]
101f56ca: strh.w       r3, [r6, #0xbfc]
101f56ce: strh.w       r2, [r6, #0xbfe]
101f56d2: movs         r0, #0
101f56d4: pop.w        {r4, r5, r6, r7, fp, pc}
