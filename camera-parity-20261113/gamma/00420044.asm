00420044: push.w       {r2, r3, r4, r5, r6, r7, fp, lr}
00420048: add.w        fp, sp, #0x18
0042004c: ldr          r4, [r0, #0x10]
0042004e: mov          r5, r3
00420050: mov          r6, r2
00420052: mov          r7, r1
00420054: cbnz         r4, #0x42005a
00420056: ldr          r0, [pc, #0x34] ; 0xfffffefe
00420058: b            #0x420086
0042005a: movs         r3, #0
0042005c: strd         r3, r3, [sp]
00420060: ldr          r3, [r4]
00420062: add          r2, sp, #4
00420064: mov          r1, sp
00420066: ldr.w        r3, [r3, #0x67c]
0042006a: mov          r0, r4
0042006c: blx          r3
0042006e: cbz          r0, #0x420076
00420070: mvn          r0, #0x106
00420074: b            #0x420086
00420076: ldr          r3, [sp]
00420078: movs         r0, #0
0042007a: str          r3, [r7]
0042007c: ldr          r3, [sp, #4]
0042007e: str          r3, [r6]
00420080: mov.w        r3, #0x10000
00420084: str          r3, [r5]
00420086: pop.w        {r2, r3, r4, r5, r6, r7, fp, pc}
