005055b0: push.w       {r4, r5, r6, r7, r8, sb, sl, fp, lr}
005055b4: add.w        fp, sp, #0x1c
005055b8: bl           #0x4018dc
005055bc: sub          sp, #0xe0
005055be: bic          r6, r1, #1
005055c2: movs         r4, #0
005055c4: movs         r7, #0
005055c6: cmp          r6, #0x20
005055c8: it           ls
005055ca: movls        r6, #0x20
005055cc: movs         r3, #0
005055ce: mov          r5, r0
005055d0: add          r0, sp, #0x3c
005055d2: movs         r2, #0x14
005055d4: movs         r1, #0
005055d6: strd         r3, r3, [sp, #0x30]
005055da: str          r3, [sp, #0x38]
005055dc: mov          r8, r4
005055de: strd         r7, r4, [sp, #0x20]
005055e2: bl           #0x401040
005055e6: add          r0, sp, #0x50
005055e8: movs         r2, #0x4c
005055ea: movs         r1, #0
005055ec: bl           #0x401040
005055f0: add          r0, sp, #0x9c
005055f2: movs         r2, #0x38
005055f4: movs         r1, #0
005055f6: bl           #0x401040
005055fa: ldr          r1, [r5, #0x2c]
005055fc: movs         r3, #0
005055fe: add          r0, sp, #0x30
00505600: strd         r3, r3, [sp, #0xd4]
00505604: bl           #0x512a5c
00505608: ldr          r3, [r5, #0x40]
0050560a: cmp          r3, #0
0050560c: beq.w        #0x505848
00505610: ldrd         r2, r3, [sp, #0x64]
00505614: ldr          r1, [pc, #0x280]
00505616: ldr          r0, [pc, #0x27c]
00505618: subs         r3, r3, #1
0050561a: str          r3, [sp, #4]
0050561c: ldr          r3, [sp, #0x60]
0050561e: str          r6, [sp, #8]
00505620: str          r3, [sp]
00505622: ldr          r3, [sp, #0x6c]
00505624: subs         r3, r3, #1
00505626: bl           #0x426700
0050562a: ldrd         r1, r2, [sp, #0x68]
0050562e: ldr          r3, [sp, #0x64]
00505630: subs         r0, r2, r3
00505632: ldr          r3, [r5, #0x28]
00505634: str          r0, [sp, #0x10]
00505636: ldr          r2, [r3, #0x20]
00505638: movw         r3, #0xc180
0050563c: adds         r4, r2, r3
0050563e: ldr          r2, [sp, #0x60]
00505640: adds         r3, r4, #4
00505642: subs         r2, r1, r2
00505644: mov          r1, r0
00505646: mov          r0, r4
00505648: bl           #0x5191d4
0050564c: ldrh         r3, [r4, #0xc]
0050564e: ldr          r1, [pc, #0x240]
00505650: ldr          r0, [pc, #0x238]
00505652: adds         r3, r3, #1
00505654: lsl.w        sl, r3, #1
00505658: ldrh         r3, [r4, #0x1e]
0050565a: mov          r2, sl
0050565c: adds         r3, r3, #1
0050565e: str          r3, [sp, #0x18]
00505660: ldr          r3, [pc, #0x224]
00505662: ldrb         r3, [r4, r3]
00505664: str          r3, [sp, #0x28]
00505666: ldrh         r3, [r4, #0xe]
00505668: adds         r3, r3, #1
0050566a: lsls         r3, r3, #1
0050566c: bl           #0x426700
00505670: ldr.w        sb, [sp, #0x10]
00505674: movs         r3, #0
00505676: str          r3, [sp, #0x14]
00505678: str          r3, [sp, #0x1c]
0050567a: mov          r1, sb
0050567c: add          r3, sp, #0x1c
0050567e: add          r2, sp, #0x14
00505680: mov          r0, r5
00505682: bl           #0x505424
00505686: mov          r4, r0
00505688: cmp          r4, #0
0050568a: bne.w        #0x505818
0050568e: ldr          r3, [sp, #0x1c]
00505690: adds         r2, r3, r6
00505692: and          r3, r2, #1
00505696: add.w        sb, r3, r2
0050569a: cmp          sb, sl
0050569c: bls          #0x5056aa
0050569e: ldr          r1, [pc, #0x1e4]
005056a0: ldr          r0, [pc, #0x1dc]
005056a2: mov          r3, sl
005056a4: mov          r2, sb
005056a6: bl           #0x426700
005056aa: ldr          r2, [sp, #0x10]
005056ac: mov.w        r3, #-0x80000000
005056b0: subs         r3, r3, #2
005056b2: and.w        r2, r3, r2, lsr #1
005056b6: ldr          r3, [sp, #0x14]
005056b8: ldr          r0, [pc, #0x1c0]
005056ba: str.w        sb, [sp, #4]
005056be: cmp          r3, r2
005056c0: it           ls
005056c2: movls        r3, r2
005056c4: bic          r1, r3, #1
005056c8: rsb          r3, r1, r2, lsl #1
005056cc: sub.w        r6, r3, sb
005056d0: movs         r3, #0
005056d2: str          r1, [sp, #0x2c]
005056d4: str          r1, [sp]
005056d6: ldr          r1, [pc, #0x1a0]
005056d8: str          r3, [sp, #0x1c]
005056da: mov          r3, r2
005056dc: mov          r2, r6
005056de: bl           #0x426700
005056e2: ldr          r3, [r5, #0x28]
005056e4: movw         r2, #0xa0a8
005056e8: add          r1, sp, #0x1c
005056ea: ldr          r3, [r3, #0x20]
005056ec: adds         r0, r3, r2
005056ee: ldr          r3, [r3, r2]
005056f0: ldr          r3, [r3, #0x34]
005056f2: blx          r3
005056f4: ldr          r1, [pc, #0x17c]
005056f6: ldr          r0, [pc, #0x178]
005056f8: ldr          r3, [sp, #0x1c]
005056fa: mov          r2, r6
005056fc: str.w        sb, [sp]
00505700: bl           #0x426700
00505704: movs         r4, #1
00505706: cmp          r6, #0
00505708: ble.w        #0x505814
0050570c: ldr          r3, [sp, #0x28]
0050570e: ldr          r2, [sp, #0x10]
00505710: mul          r3, r3, sl
00505714: subs         r3, r3, r2
00505716: str          r3, [sp, #0x14]
00505718: add.w        r1, r6, r3, lsr #1
0050571c: mov          r0, sl
0050571e: cbnz         r0, #0x505722
