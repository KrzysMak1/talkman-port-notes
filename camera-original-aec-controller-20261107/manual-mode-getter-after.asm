0000556c push.w {r4, r5, r6, r7, r8, sb, sl, fp, lr}
00005570 sub sp, #0xb4
00005572 mov r4, r0
00005574 ldr r0, [pc, #0x1a4]
00005576 add r0, pc
00005578 ldr r7, [r0]
0000557a ldr r0, [r7]
0000557c str r0, [sp, #0xb0]
0000557e movs r0, #1
00005580 cmp r4, #1
00005582 bhi #0x565c
00005584 ldr r1, [sp, #0xe0]
00005586 cmp r1, #0
00005588 beq #0x565c
0000558a ldr r6, [pc, #0x194]
0000558c mov fp, r3
0000558e mov r5, r2
00005590 add r6, pc
00005592 mov r0, r6
00005594 blx #0x6f20
00005598 ldr r1, [pc, #0x188]
0000559a add.w r0, r4, r4, lsl #2
0000559e add r1, pc
000055a0 ldr.w r2, [r1, r0, lsl #3]
000055a4 add.w r0, r1, r0, lsl #3
000055a8 ldr r1, [r0, #0x24]
000055aa str r2, [sp, #0x48]
000055ac str r1, [sp, #0x44]
000055ae ldrd r8, r1, [r0, #4]
000055b2 str r1, [sp, #0x40]
000055b4 ldr r1, [r0, #0xc]
000055b6 str r1, [sp, #0x30]
000055b8 ldr r1, [r0, #0x10]
000055ba str r1, [sp, #0x3c]
000055bc ldr r1, [r0, #0x14]
000055be str r1, [sp, #0x38]
000055c0 ldr r1, [r0, #0x18]
000055c2 ldrd sb, r0, [r0, #0x1c]
000055c6 str r1, [sp, #0x34]
000055c8 str r0, [sp, #0x4c]
000055ca ldr r0, [pc, #0x15c]
000055cc add r0, pc
000055ce ldr.w sl, [r0, r4, lsl #2]
000055d2 mov r0, r6
000055d4 blx #0x6fe0
000055d8 add r6, sp, #0x50
000055da movs r1, #0x5c
000055dc mov r0, r6
000055de blx #0x6f60
000055e2 ldr r0, [pc, #0x148]
000055e4 mov r1, r6
000055e6 add r0, pc
000055e8 blx #0x6f70
000055ec mov r0, sl
000055ee cmp.w sl, #0
000055f2 it ne
000055f4 movne r0, #1
000055f6 ldrb.w r1, [sp, #0x50]
000055fa cmp r1, #0x34
000055fc bne #0x5648
000055fe ldrb.w r1, [sp, #0x51]
00005602 cbnz r1, #0x5648
00005604 ldr r1, [pc, #0x128]
00005606 add r1, pc
00005608 ldr r2, [r1]
0000560a adds r3, r2, #1
0000560c cmp r2, #7
0000560e str r3, [r1]
00005610 bhi #0x5648
00005612 ldr r1, [sp, #0x4c]
00005614 mov r3, r4
00005616 str r1, [sp, #0x18]
00005618 ldr r1, [sp, #0x44]
0000561a add r2, sp, #0x1c
0000561c stm.w r2, {r1, r5, fp}
00005620 str r0, [sp]
00005622 ldr r0, [sp, #0x48]
00005624 ldr r1, [sp, #0xd8]
00005626 str r0, [sp, #4]
00005628 ldr r0, [sp, #0x3c]
0000562a str r1, [sp, #0x28]
0000562c ldr r1, [sp, #0xdc]
0000562e str r0, [sp, #8]
00005630 ldr r0, [sp, #0x38]
00005632 str r1, [sp, #0x2c]
00005634 str r0, [sp, #0xc]
00005636 ldr r0, [sp, #0x34]
00005638 str r0, [sp, #0x10]
0000563a movs r0, #4
0000563c ldr r1, [pc, #0xf4]
0000563e ldr r2, [pc, #0xf8]
00005640 add r1, pc
00005642 add r2, pc
00005644 blx #0x6f80
00005648 movs r0, #2
0000564a cmp r8, r4
0000564c bne #0x565c
0000564e cmp.w sb, #0
00005652 it eq
00005654 ldreq r1, [sp, #0x48]
00005656 it eq
00005658 cmpeq r1, #3
0000565a beq #0x566a
0000565c ldr r1, [r7]
0000565e ldr r2, [sp, #0xb0]
00005660 subs r1, r1, r2
00005662 bne #0x5718
00005664 add sp, #0xb4
00005666 pop.w {r4, r5, r6, r7, r8, sb, sl, fp, pc}
0000566a ldr.w sb, [sp, #0x44]
0000566e ldr r3, [sp, #0x4c]
00005670 cmp.w sl, #0
00005674 beq #0x565c
00005676 ldr r6, [sp, #0x40]
00005678 subs r1, r3, #1
0000567a sbc r2, sb, #0
0000567e movs r0, #2
00005680 cmp r6, #0
00005682 bne #0x565c
00005684 subs r3, r3, r5
00005686 sbcs.w r3, sb, fp
0000568a blo #0x565c
0000568c ldr r3, [sp, #0xd8]
0000568e subs r1, r1, r3
00005690 ldr r1, [sp, #0xdc]
00005692 sbcs.w r1, r2, r1
00005696 bhs #0x565c
00005698 ldr.w sl, [sp, #0x3c]
0000569c ldr r5, [sp, #0x38]
0000569e ldr r3, [sp, #0x34]
000056a0 mov r0, r4
000056a2 mov r1, sl
000056a4 mov r2, r5
000056a6 bl #0x5214
000056aa cbz r0, #0x5714
000056ac movw r0, #0x4240
000056b0 lsr.w fp, r5, #1
000056b4 movs r6, #0
000056b6 mov r2, r5
000056b8 movs r3, #0
000056ba mov.w r8, #0
000056be movt r0, #0xf
000056c2 umlal fp, r6, sl, r0
000056c6 mov r0, fp
000056c8 mov r1, r6
000056ca blx #0x7110
000056ce mov r2, r0
000056d0 movs r0, #2
000056d2 subs.w r3, fp, r5
000056d6 sbcs r3, r6, #0
000056da blo #0x565c
000056dc movw r3, #0x4800
000056e0 movt r3, #0x1e8
000056e4 subs r2, r3, r2
000056e6 sbcs.w r1, r8, r1
000056ea ldr r1, [sp, #0x4c]
000056ec blo #0x565c
000056ee ldr r2, [sp, #0xe0]
000056f0 movs r0, #0
000056f2 str r1, [r2, #0x20]
000056f4 movs r1, #3
000056f6 strd r1, r4, [r2]
000056fa str r0, [r2, #8]
000056fc ldr r1, [sp, #0x30]
000056fe str r1, [r2, #0xc]
00005700 ldr r1, [sp, #0x3c]
00005702 str r1, [r2, #0x10]
00005704 ldr r1, [sp, #0x38]
00005706 str r1, [r2, #0x14]
00005708 ldr r1, [sp, #0x34]
0000570a strd r1, r0, [r2, #0x18]
0000570e str.w sb, [r2, #0x24]
00005712 b #0x565c
00005714 movs r0, #2
00005716 b #0x565c
00005718 blx #0x7010
0000571c cmp r5, #0xba
0000571e movs r0, r0
00005720 ldr r0, [pc, #0x2b0]
00005722 movs r2, r0
00005724 ldr r0, [pc, #0x2b8]
00005726 movs r2, r0
00005728 ldr r0, [pc, #0x1d0]
0000572a movs r2, r0
0000572c rev r3, r1
0000572e vtbx.8 d20, {d31}, d22
00005732 movs r2, r0
00005734 stm r2!, {r5, r6}
