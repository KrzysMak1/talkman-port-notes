0x4204d0 0x1f8d0
4204d0 b          #0x420532
4204d2 movs       r2, #0x28
4204d4 movs       r1, #0
4204d6 mov        r0, r4
4204d8 bl         #0x401040
4204dc movs       r6, #1
4204de mov        r0, sp
4204e0 movs       r2, #0x20
4204e2 movs       r1, #0
4204e4 str        r6, [r4]
4204e6 bl         #0x401040
4204ea ldr        r3, [r5, #0x10]
4204ec mov        r1, sp
4204ee mov        r0, r3
4204f0 ldr        r3, [r3]
4204f2 ldr.w      r3, [r3, #0x6b4]
4204f6 blx        r3
4204f8 cbnz       r0, #0x420530
4204fa ldrh.w     r3, [sp]
4204fe add.w      r1, sp, #5
420502 add.w      r0, r4, #0xb
420506 strh       r3, [r4, #6]
420508 ldrb.w     r3, [sp, #2]
42050c movs       r2, #0x11
42050e strb       r6, [r4, #4]
420510 strb       r3, [r4, #8]
420512 ldrb.w     r3, [sp, #3]
420516 strb       r3, [r4, #9]
420518 ldrb.w     r3, [sp, #4]
42051c strb       r3, [r4, #0xa]
42051e bl         #0x55ab80
420522 add.w      r1, sp, #0x16
420526 movs       r2, #9
420528 add.w      r0, r4, #0x1d
42052c bl         #0x55ab80
420530 movs       r0, #0
420532 add        sp, #0x20
420534 bl         #0x4018f4
420538 pop.w      {r4, r5, r6, fp, pc}
42053c mrc2       p15, #7, apsr_nzcv, c14, c15, #7
420540 push.w     {fp, lr}
420544 mov        fp, sp
420546 ldr        r3, [r0, #0x10]
420548 cbnz       r3, #0x42054e
42054a ldr        r0, [pc, #0x18]
0x420d10 0x20110
420d10 ldr        r3, [r3, #0x28]
420d12 blx        r3
420d14 ldr        r3, [r4, #0x10]
420d16 add.w      r1, r4, #0x350
420d1a mov        r0, r3
420d1c ldr        r3, [r3]
420d1e ldr        r3, [r3, #0x2c]
420d20 blx        r3
420d22 ldr        r3, [r4, #0x10]
420d24 add.w      r1, r4, #0x120
420d28 mov        r0, r3
420d2a ldr        r3, [r3]
420d2c ldr.w      r3, [r3, #0x68c]
420d30 blx        r3
420d32 mov        r2, r0
420d34 cbz        r2, #0x420d3c
420d36 ldr        r1, [pc, #0xa8]
420d38 ldr        r0, [pc, #0xa0]
420d3a b          #0x420ba6
420d3c ldrb.w     r3, [sp, #8]
420d40 ldrd       sl, sb, [sp, #0xc]
420d44 cbz        r3, #0x420d64
420d46 ldr        r3, [r4, #0x10]
420d48 add.w      r1, r4, #0x120
420d4c mov        r0, r3
420d4e ldr        r3, [r3]
420d50 ldr.w      r3, [r3, #0x6dc]
420d54 blx        r3
420d56 mov        r2, r0
420d58 cbz        r2, #0x420d60
420d5a ldr        r1, [pc, #0x7c]
420d5c ldr        r0, [pc, #0x74]
420d5e b          #0x420ba6
420d60 ldrd       sl, sb, [sp, #0xc]
0x4954a0 0x948a0
4954a0 str        r3, [sp]
4954a2 ldr.w      r3, [r5, #0x134]
4954a6 bl         #0x494790
4954aa strb.w     sb, [r5, #0x163]
4954ae ldrb.w     r3, [r5, #0x164]
4954b2 cmp        r3, #0
4954b4 bne.w      #0x4955c6
4954b8 movw       r8, #0x8808
4954bc movt       r8, #0x5e
4954c0 cmp        r7, #0
4954c2 beq        #0x495564
4954c4 ldr.w      r3, [r6, #0x6b4]
4954c8 ldrsh.w    r2, [r5, #0x160]
4954cc ldr.w      r1, [r5, #0x11c]
4954d0 strd       r8, r3, [sp, #0x20]
4954d4 ldr.w      r3, [r6, #0x6b8]
4954d8 str        r3, [sp, #0x28]
4954da ldr.w      r3, [r6, #0x6bc]
4954de str        r3, [sp, #0x2c]
4954e0 ldr.w      r3, [r6, #0x6c0]
4954e4 str        r3, [sp, #0x30]
4954e6 ldr.w      r3, [r6, #0x6c4]
4954ea str        r3, [sp, #0x34]
4954ec ldr.w      r3, [r6, #0x6c8]
4954f0 str        r3, [sp, #0x38]
4954f2 ldr.w      r3, [r6, #0x6cc]
4954f6 str        r3, [sp, #0x3c]
4954f8 ldr.w      r3, [r6, #0x6d0]
4954fc str        r3, [sp, #0x40]
4954fe ldr.w      r3, [r6, #0x6d4]
495502 str        r3, [sp, #0x44]
495504 ldrsh.w    r3, [r5, #0x15e]
495508 mul        r3, r2, r3
49550c ldr.w      r2, [r5, #0x120]
495510 str        r3, [sp, #4]
495512 add        r3, sp, #0x20
495514 str        r3, [sp]
495516 ldr.w      r3, [r5, #0x124]
49551a bl         #0x4948a0
49551e add.w      r3, r5, #0x110
495522 ldrd       r1, r2, [r5, #0x11c]
495526 str        r3, [sp]
495528 ldr.w      r3, [r5, #0x124]
49552c mov        r0, r5
49552e bl         #0x495740
495532 ldrsh.w    r4, [r5, #0x160]
495536 ldrsh.w    r0, [r5, #0x15e]
49553a ldrd       r2, r3, [r5, #0x120]
49553e ldr.w      r1, [r5, #0x11c]
495542 mul        r0, r4, r0
495546 str        r3, [sp, #8]
495548 str        r2, [sp, #4]
49554a str        r0, [sp, #0x18]
49554c ldr.w      r0, [r6, #0x704]
495550 str        r1, [sp]
495552 str        r0, [sp, #0x14]
495554 ldr.w      r0, [r6, #0x700]
495558 str        r0, [sp, #0x10]
49555a ldr.w      r0, [r6, #0x6fc]
49555e str        r0, [sp, #0xc]
495560 bl         #0x494790
495564 ldr.w      r3, [r6, #0x68c]
495568 ldrsh.w    r2, [r5, #0x160]
49556c ldr.w      r1, [r5, #0x12c]
495570 strd       r8, r3, [sp, #0x20]
495574 ldr.w      r3, [r6, #0x690]
495578 str        r3, [sp, #0x28]
49557a ldr.w      r3, [r6, #0x694]
49557e str        r3, [sp, #0x2c]
495580 ldr.w      r3, [r6, #0x698]
495584 str        r3, [sp, #0x30]
495586 ldr.w      r3, [r6, #0x69c]
49558a str        r3, [sp, #0x34]
49558c ldr.w      r3, [r6, #0x6a0]
495590 str        r3, [sp, #0x38]
495592 ldr.w      r3, [r6, #0x6a4]
495596 str        r3, [sp, #0x3c]
495598 ldr.w      r3, [r6, #0x6a8]
49559c str        r3, [sp, #0x40]
49559e ldr.w      r3, [r6, #0x6ac]
4955a2 str        r3, [sp, #0x44]
4955a4 ldrsh.w    r3, [r5, #0x15e]
4955a8 mul        r3, r2, r3
4955ac ldr.w      r2, [r5, #0x130]
4955b0 str        r3, [sp, #4]
4955b2 add        r3, sp, #0x20
4955b4 str        r3, [sp]
4955b6 ldr.w      r3, [r5, #0x134]
4955ba bl         #0x4948a0
4955be strb.w     sb, [r5, #0x164]
4955c2 strb.w     sb, [r5, #0x165]
4955c6 strb.w     r7, [r5, #0x128]
4955ca add        sp, #0x48
4955cc pop.w      {r4, r5, r6, r7, r8, sb, fp, pc}
4955d0 push.w     {r4, r5, r6, r7, r8, sb, sl, fp, lr}
4955d4 add.w      fp, sp, #0x1c
4955d8 sub        sp, #0x14
4955da vldr       s0, [pc, #0x160]
4955de mov        r4, r1
4955e0 movs       r3, #0
4955e2 strd       r3, r3, [r4, #0x24]
4955e6 vstr       s0, [r1, #0x30]
4955ea str        r3, [r4, #0x2c]
4955ec strb.w     r3, [r1, #0x34]
4955f0 ldr        r1, [r4, #4]
4955f2 cmp        r1, #0
4955f4 beq.w      #0x495734
4955f8 ldr        r7, [r4, #0x10]
4955fa cmp        r7, #0
4955fc beq.w      #0x495734
495600 ldr        r0, [r4, #0xc]
495602 cmp        r0, #0
495604 .byte      0xc0, 0xf2
0x469ba4 0x68fa4
469ba4 movt       r3, #0x57
469ba8 ldr        r4, [r4, #0x74]
469baa mov.w      r2, #0x100
469bae str        r3, [sp]
469bb0 movs       r3, #1
469bb2 add.w      r1, r5, #0x6d8
469bb6 mov        r0, r7
469bb8 str.w      r8, [sp, #4]
469bbc blx        r4
469bbe ldr        r4, [r7]
469bc0 movw       r3, #0xd89c
469bc4 movt       r3, #0x57
469bc8 str        r0, [sp, #0x88]
469bca ldr        r4, [r4, #0x74]
469bcc str        r3, [sp]
469bce movs       r3, #1
469bd0 mov.w      r2, #0x100
469bd4 addw       r1, r5, #0x8d8
469bd8 mov        r0, r7
469bda str.w      r8, [sp, #4]
469bde blx        r4
469be0 ldr        r4, [r7]
469be2 movw       r2, #0xd8ac
469be6 movt       r2, #0x57
469bea ldrh.w     r1, [r5, #0xad8]
469bee ldr        r4, [r4, #0x3c]
469bf0 str        r0, [sp, #0x80]
469bf2 mov        r3, r8
469bf4 mov        r0, r7
469bf6 blx        r4
469bf8 ldr        r4, [r7]
469bfa movw       r2, #0xd8c0
469bfe movt       r2, #0x57
469c02 ldr.w      r1, [r5, #0x670]
469c06 ldr        r4, [r4, #0x3c]
469c08 str        r0, [sp, #0x78]
469c0a mov        r3, r8
469c0c mov        r0, r7
469c0e blx        r4
469c10 ldr        r4, [r7]
469c12 movw       r2, #0xd8d4
469c16 movt       r2, #0x57
469c1a ldr.w      r1, [r5, #0x6a4]
469c1e ldr        r4, [r4, #0x3c]
469c20 str        r0, [sp, #0x70]
0x43eff0 0x3e3f0
43eff0 .byte      0x6f, 0xff
43eff2 ldr.w      r2, [r4, #0x684]
43eff6 addw       r0, r4, #0x21e
43effa bl         #0x43eed0
43effe ldr.w      r2, [r4, #0x684]
43f002 addw       r0, r4, #0x41e
43f006 b          #0x43f00e
43f008 addw       r0, r4, #0x21e
43f00c movs       r2, #0x2d
43f00e bl         #0x43eed0
43f012 addw       r2, r4, #0x8d8
43f016 adds.w     r1, r4, #0x6d8
43f01a beq        #0x43f02e
43f01c cbz        r2, #0x43f02e
43f01e movs       r3, #0
43f020 subs       r1, r1, r2
43f022 strh       r3, [r1, r2]
43f024 adds       r3, r3, #1
43f026 cmp        r3, r5
43f028 strh       r5, [r2], #2
43f02c blt        #0x43f022
43f02e strh.w     r5, [r4, #0xad8]
43f032 movs       r0, #0
43f034 pop.w      {r4, r5, fp, pc}
43f038 movs       r0, r0
43f03a hint       #8
