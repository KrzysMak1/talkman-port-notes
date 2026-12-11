100ce028: push.w       {r4, r5, r6, r7, fp, lr}
100ce02c: add.w        fp, sp, #0x10
100ce030: mov          r4, r0
100ce032: ldr          r7, [r4, #4]
100ce034: cbz          r7, #0x100ce05a
100ce036: ldr          r5, [r7, #-0x4]
100ce03a: cbz          r5, #0x100ce04c
100ce03c: movs         r6, #0
100ce03e: ldr          r3, [r4, #4]
100ce040: adds         r0, r6, r3
100ce042: bl           #0x100cdfc0
100ce046: adds         r6, #0x1c
100ce048: subs         r5, r5, #1
100ce04a: bne          #0x100ce03e
100ce04c: movw         r3, #0x6010
100ce050: movt         r3, #0x1024
100ce054: subs         r0, r7, #4
100ce056: ldr          r3, [r3]
100ce058: blx          r3
100ce05a: movs         r3, #0
100ce05c: strd         r3, r3, [r4]
100ce060: str          r3, [r4, #4]
100ce062: pop.w        {r4, r5, r6, r7, fp, pc}
