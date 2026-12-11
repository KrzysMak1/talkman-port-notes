00497048: push.w       {r2, r3, r4, r5, r6, r7, r8, sb, fp, lr}
0049704c: add.w        fp, sp, #0x20
00497050: movw         r4, #0x2030
00497054: movt         r4, #0x5a
00497058: mov          r7, r2
0049705a: ldr          r2, [pc, #0x9c]
0049705c: ldr          r4, [r4]
0049705e: mov          r8, r1
00497060: mov          sb, r0
00497062: movw         r1, #0x1c18
00497066: mov.w        r0, #0x200
0049706a: mov          r6, r3
0049706c: blx          r4
0049706e: cbz          r0, #0x4970e0
00497070: bl           #0x497104
00497074: mov          r5, r0
00497076: cbz          r5, #0x4970e2
00497078: addw         r0, r0, #0x414
0049707c: bl           #0x496b24
00497080: ldr          r4, [sp, #0x28]
00497082: mov          r3, r7
00497084: mov          r2, r8
00497086: mov          r1, sb
00497088: mov          r0, r5
0049708a: str          r4, [sp, #4]
0049708c: str          r6, [sp]
0049708e: bl           #0x497af0
00497092: mvn          r3, #0
00497096: strd         r3, r3, [r5, #0x2c0]
0049709a: str.w        r3, [r5, #0x2c8]
0049709e: vldr         d0, [pc, #0x5c]
004970a2: movs         r3, #0
004970a4: strd         r3, r3, [r5, #0x2cc]
004970a8: str.w        r3, [r5, #0x2d4]
004970ac: ldr          r3, [sp, #0x2c]
004970ae: vstr         d0, [r5, #0x2d8]
004970b2: mov          r4, r0
004970b4: ldrh         r2, [r3, #0xe]
004970b6: ldrh         r3, [r3, #0xc]
004970b8: add.w        r0, r5, #0x3dc
004970bc: mul          r1, r2, r3
004970c0: bl           #0x49688c
004970c4: cbz          r4, #0x4970e2
004970c6: ldr          r3, [r5]
004970c8: movs         r1, #0
004970ca: mov          r0, r5
004970cc: ldr          r3, [r3]
004970ce: blx          r3
004970d0: movw         r3, #0x2148
004970d4: movt         r3, #0x5a
004970d8: ldr          r1, [pc, #0x1c]
004970da: mov          r0, r5
004970dc: ldr          r3, [r3]
004970de: blx          r3
004970e0: movs         r5, #0
004970e2: movw         r0, #0xf848
004970e6: movt         r0, #0x57
004970ea: mov          r1, r5
004970ec: bl           #0x442b80
004970f0: mov          r0, r5
004970f2: pop.w        {r2, r3, r4, r5, r6, r7, r8, sb, fp, pc}
