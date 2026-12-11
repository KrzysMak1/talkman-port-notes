000054fc push.w {r4, r5, r6, r7, r8, sb, sl, fp, lr}
00005500 sub sp, #0x1c
00005502 mov r4, r0
00005504 movs r0, #1
00005506 cmp r4, #1
00005508 bhi.w #0x561a
0000550c ldr r1, [sp, #0x48]
0000550e cmp r1, #0
00005510 beq.w #0x561a
00005514 strd r2, r3, [sp, #0x10]
00005518 ldr r6, [pc, #0x104]
0000551a add r6, pc
0000551c mov r0, r6
0000551e blx #0x6e10
00005522 ldr r1, [pc, #0x100]
00005524 add.w r0, r4, r4, lsl #2
00005528 add r1, pc
0000552a ldr.w r8, [r1, r0, lsl #3]
0000552e add.w r0, r1, r0, lsl #3
00005532 ldr r2, [pc, #0xf4]
00005534 ldrd fp, r1, [r0, #4]
00005538 ldr r7, [r0, #0x24]
0000553a ldrd sl, r5, [r0, #0x10]
0000553e add r2, pc
00005540 str r1, [sp, #8]
00005542 ldr r1, [r0, #0xc]
00005544 ldr.w r2, [r2, r4, lsl #2]
00005548 str r1, [sp]
0000554a ldr r1, [r0, #0x18]
0000554c ldrd sb, r0, [r0, #0x1c]
00005550 str r2, [sp, #0xc]
00005552 str r0, [sp, #0x18]
00005554 mov r0, r6
00005556 str r1, [sp, #4]
00005558 blx #0x6ed0
0000555c movs r0, #2
0000555e cmp fp, r4
00005560 bne #0x561a
00005562 cmp.w sb, #0
00005566 bne #0x561a
00005568 cmp.w r8, #3
0000556c bne #0x561a
0000556e ldr r1, [sp, #0xc]
00005570 mov sb, r7
00005572 ldr.w r8, [sp, #0x48]
00005576 ldr r3, [sp, #0x18]
00005578 ldrd r6, r7, [sp, #0x10]
0000557c cmp r1, #0
0000557e beq #0x561a
00005580 mov fp, r5
00005582 ldr r5, [sp, #8]
00005584 subs r1, r3, #1
00005586 sbc r2, sb, #0
0000558a movs r0, #2
0000558c cmp r5, #0
0000558e bne #0x561a
00005590 subs r3, r3, r6
00005592 sbcs.w r3, sb, r7
00005596 blo #0x561a
00005598 ldrd r7, r3, [sp, #0x40]
0000559c subs r1, r1, r7
0000559e sbcs.w r1, r2, r3
000055a2 bhs #0x561a
000055a4 ldr r3, [sp, #4]
000055a6 mov r0, r4
000055a8 mov r1, sl
000055aa mov r2, fp
000055ac bl #0x51a4
000055b0 cbz r0, #0x5618
000055b2 movw r0, #0x4240
000055b6 lsr.w r5, fp, #1
000055ba movs r6, #0
000055bc mov r2, fp
000055be movs r3, #0
000055c0 movs r7, #0
000055c2 movt r0, #0xf
000055c6 umlal r5, r6, sl, r0
000055ca mov r0, r5
000055cc mov r1, r6
000055ce blx #0x7000
000055d2 mov r2, r0
000055d4 movs r0, #2
000055d6 subs.w r3, r5, fp
000055da sbcs r3, r6, #0
000055de blo #0x561a
000055e0 movw r3, #0x4800
000055e4 movt r3, #0x1e8
000055e8 subs r2, r3, r2
000055ea sbcs.w r1, r7, r1
000055ee ldr r1, [sp, #0x18]
000055f0 blo #0x561a
000055f2 str.w r1, [r8, #0x20]
000055f6 movs r1, #3
000055f8 movs r0, #0
000055fa add.w r2, r8, #0xc
000055fe strd r1, r4, [r8]
00005602 str.w r0, [r8, #8]
00005606 ldr r1, [sp]
00005608 stm.w r2, {r1, sl, fp}
0000560c ldr r1, [sp, #4]
0000560e strd r1, r0, [r8, #0x18]
00005612 str.w sb, [r8, #0x24]
00005616 b #0x561a
00005618 movs r0, #2
0000561a add sp, #0x1c
0000561c pop.w {r4, r5, r6, r7, r8, sb, sl, fp, pc}
00005620 ldr r0, [pc, #0x48]
00005622 movs r2, r0
00005624 ldr r0, [pc, #0x50]
00005626 movs r2, r0
