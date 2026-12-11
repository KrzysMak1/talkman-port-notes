0041fffc: push.w       {r3, r4, fp, lr}
00420000: add.w        fp, sp, #8
00420004: ldr          r3, [pc, #0x38] ; 0x5e4834
00420006: mov          r4, r0
00420008: ldr.w        r0, [r0, #0x4cc]
0042000c: str          r3, [r4]
0042000e: cbz          r0, #0x420034
00420010: bl           #0x43dadc
00420014: ldr.w        r3, [r4, #0x4cc]
00420018: cbz          r3, #0x42002e
0042001a: mov          r0, r3
0042001c: ldr          r3, [r3]
0042001e: movs         r1, #0
00420020: ldr          r3, [r3]
00420022: blx          r3
00420024: ldr.w        r1, [r4, #0x4cc]
00420028: movs         r0, #0
0042002a: bl           #0x426a8c
0042002e: movs         r3, #0
00420030: str.w        r3, [r4, #0x4cc]
00420034: mov          r0, r4
00420036: pop.w        {r3, r4, fp, lr}
0042003a: b.w          #0x42167c
