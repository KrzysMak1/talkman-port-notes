0x6454cc, plik 0x22d4cc
006454cc push.w     {r4, r5, r6, r7, r8, sb, sl, fp, lr}
006454d0 add.w      fp, sp, #0x1c
006454d4 vpush      {d8, d9, d10, d11}
006454d8 sub        sp, #0x3c
006454da movw       r7, #0x28bc
006454de movt       r7, #0x60
006454e2 mov        r4, r3
006454e4 mov        r3, r2
006454e6 ldr        r5, [r7]
006454e8 mov        r2, r1
006454ea movw       r8, #0x3fb8
006454ee movt       r8, #0x66
006454f2 mov.w      sl, #0x800
006454f6 tst.w      r5, sl
006454fa strd       r4, r3, [sp, #0x34]
006454fe str        r2, [sp, #0x30]
00645500 vmov.f32   s21, s1
00645504 vmov.f32   s17, s0
00645508 mov        r6, r0
0064550a mov.w      sb, #0
0064550e beq        #0x645554
00645510 vcvt.f64.f32 d2, s1
00645514 str        r4, [sp, #0x20]
00645516 str        r3, [sp, #0xc]
00645518 vmov       r4, r5, d2
0064551c vcvt.f64.f32 d2, s0
00645520 movw       r3, #0x3fe0
00645524 movt       r3, #0x66
00645528 str        r4, [sp, #0x18]
0064552a str        r5, [sp, #0x1c]
0064552c vmov       r4, r5, d2
00645530 str        r2, [sp, #8]
00645532 movw       r2, #0x22cc
00645536 movt       r2, #0x66
0064553a str        r3, [sp]
0064553c movs       r1, #3
0064553e movw       r3, #0x146b
00645542 movs       r0, #0
00645544 str        r4, [sp, #0x10]
00645546 str        r5, [sp, #0x14]
00645548 str.w      r8, [sp, #4]
0064554c bl         #0x543bf4
00645550 ldr        r5, [r7]
00645552 ldr        r4, [sp, #0x34]
00645554 ldrb.w     r3, [r6, #0xd0]
00645558 cmp        r3, #1
0064555a bne        #0x6455a4
0064555c tst.w      r5, #1
00645560 beq        #0x645584
00645562 movw       r3, #0x3f50
00645566 movt       r3, #0x66
0064556a movw       r2, #0x22cc
0064556e movt       r2, #0x66
00645572 movs       r1, #5
00645574 str        r3, [sp]
00645576 movw       r3, #0x146f
0064557a movs       r0, #0
0064557c str.w      r8, [sp, #4]
00645580 bl         #0x543bf4
00645584 cbz        r4, #0x645596
00645586 vldr       s16, [pc, #0x2c]
0064558a vstr       s16, [r6, #0x254]
0064558e vstr       s16, [r6, #0x250]
00645592 vstr       s16, [r6, #0x24c]
00645596 ldr.w      r0, [r6, #0x7a4]
0064559a add        sp, #0x3c
0064559c vpop       {d8, d9, d10, d11}
006455a0 pop.w      {r4, r5, r6, r7, r8, sb, sl, fp, pc}
006455a4 vcmpe.f32  s17, #0
006455a8 vldr       s0, [pc, #4]
006455ac b          #0x6455b8
006455ae trap       
006455b0 ldm        r4!, {r0, r2, r3, r6, r7}
006455b2 subs       r5, #0xcc
006455b4 movs       r0, r0
006455b6 subs       r7, #0x80
006455b8 vmrs       apsr_nzcv, fpscr
006455bc bhi        #0x6455c6
006455be vmov.f32   s17, s0
006455c2 mov.w      sb, #1
006455c6 vcmpe.f32  s21, #0
006455ca vmrs       apsr_nzcv, fpscr
006455ce bhi        #0x6455d8
006455d0 vmov.f32   s21, s0
006455d4 mov.w      sb, #1
006455d8 vldr       s16, [pc, #0x368]
006455dc ldr.w      r3, [r6, #0x7d8]
006455e0 vmov.f32   s20, s16
006455e4 cbz        r3, #0x645636
006455e6 addw       r3, r6, #0x7dc
006455ea vldr       s0, [r3]
006455ee vcmpe.f32  s0, #0
006455f2 vmrs       apsr_nzcv, fpscr
006455f6 ble        #0x6455fe
006455f8 vmov.f32   s20, s0
006455fc b          #0x64564a
006455fe tst.w      r5, #1
00645602 beq        #0x64564a
00645604 vcvt.f64.f32 d0, s0
00645608 movs       r1, #5
0064560a vmov       r3, r2, d0
0064560e movs       r0, #0
00645610 str.w      r8, [sp, #4]
00645614 str        r3, [sp, #8]
00645616 movw       r3, #0x3f84
0064561a movt       r3, #0x66
0064561e str        r2, [sp, #0xc]
00645620 movw       r2, #0x22cc
00645624 movt       r2, #0x66
00645628 str        r3, [sp]
0064562a movw       r3, #0x1488
0064562e bl         #0x543bf4
00645632 ldr        r5, [r7]
00645634 b          #0x64564a
00645636 add.w      r3, r6, #0x7c8
0064563a addw       r2, r6, #0x7c4
0064563e vldr       s1, [r3]
00645642 vldr       s0, [r2]
00645646 vdiv.f32   s20, s1, s0
0064564a ldr.w      r3, [r6, #0x2a4]
0064564e ldr        r4, [sp, #0x38]
00645650 ldr        r7, [sp, #0x30]
00645652 vdiv.f32   s2, s17, s21
00645656 add.w      r2, r3, r4, lsl #3
0064565a add.w      r3, r3, r7, lsl #3
0064565e ldrh       r1, [r2]
00645660 ldr        r0, [r2, #4]
00645662 ldrh       r2, [r3]
00645664 ldr        r3, [r3, #4]
00645666 vmov       s0, r1
0064566a mul        r3, r2, r3
0064566e vcvt.f32.s32 s0, s0
00645672 vmov       s1, r0
00645676 vmul.f32   s3, s2, s0
0064567a vcvt.f32.u32 s2, s1
0064567e vmov       s4, r3
00645682 vldr       d0, [pc, #0x2b8]
00645686 subs       r0, r7, r4
00645688 vmul.f32   s22, s3, s2
0064568c vcvt.f32.u32 s18, s4
00645690 bl         #0x428700
00645694 vcvt.f64.f32 d1, s21
00645698 vmul.f64   d0, d1, d0
0064569c vcvt.f32.f64 s4, d0
006456a0 vcmpe.f32  s4, s17
006456a4 vmrs       apsr_nzcv, fpscr
006456a8 bhi        #0x6456b0
006456aa vmov.f32   s19, s18
006456ae b          #0x6456c4
006456b0 vsub.f32   s0, s4, s17
006456b4 vmov.f32   s4, s17
006456b8 vmul.f32   s1, s18, s17
006456bc vmla.f32   s4, s0, s20
006456c0 vdiv.f32   s19, s1, s4
006456c4 ldrb.w     r3, [r6, #0x1fc]
006456c8 ldr.w      r7, [r6, #0x22c]
006456cc cbz        r3, #0x64571c
006456ce ldrb.w     r3, [r6, #0x230]
006456d2 cbz        r3, #0x64571c
006456d4 ldr.w      r2, [r6, #0x1f8]
006456d8 cbz        r2, #0x64571c
006456da ldr.w      r3, [r6, #0x238]
006456de vmov       s1, r2
006456e2 vmov       s3, r7
006456e6 vmov       s0, r3
006456ea vcvt.f32.u32 s2, s1
006456ee vcvt.f32.s32 s0, s0
006456f2 ldr.w      r2, [r6, #0x234]
006456f6 vcvt.f32.s32 s1, s3
006456fa vdiv.f32   s0, s0, s2
006456fe vmul.f32   s0, s0, s4
00645702 vsub.f32   s0, s0, s1
00645706 vcvt.s32.f32 s0, s0
0064570a vmov       r3, s0
0064570e cmp        r3, r2
00645710 ble        #0x645714
00645712 mov        r3, r2
00645714 cmp        r3, #0
00645716 bge        #0x64571a
00645718 movs       r3, #0
0064571a add        r7, r3
0064571c vldr       s1, [r6, #0x23c]
00645720 vdiv.f32   s0, s18, s19
00645724 vcmpe.f32  s0, s1
00645728 vmrs       apsr_nzcv, fpscr
0064572c bhi        #0x645734
0064572e ldr.w      r7, [r6, #0xe8]
00645732 b          #0x645776
00645734 vldr       s4, [r6, #0x240]
00645738 vcmpe.f32  s0, s4
0064573c vmrs       apsr_nzcv, fpscr
00645740 bge        #0x645776
00645742 ldr.w      r3, [r6, #0xe8]
00645746 vmov       s2, r7
0064574a vsub.f32   s3, s0, s1
0064574e vsub.f32   s0, s4, s1
00645752 vmov       s1, r3
00645756 vcvt.f32.s32 s2, s2
0064575a vdiv.f32   s0, s3, s0
0064575e vcvt.f32.s32 s1, s1
00645762 vmul.f32   s2, s2, s0
00645766 vsub.f32   s0, s16, s0
0064576a vmla.f32   s2, s0, s1
0064576e vcvt.s32.f32 s0, s2
00645772 vmov       r7, s0
00645776 vmov       s0, r7
0064577a vdiv.f32   s1, s19, s18
0064577e vcvt.f32.s32 s0, s0
00645782 vmul.f32   s0, s1, s0
00645786 vdiv.f32   s0, s0, s17
0064578a bl         #0x55d108
0064578e movw       r3, #0x32e8
00645792 add        r3, r6
00645794 ldr        r1, [sp, #0x30]
00645796 vldr       s4, [r3]
0064579a vmul.f32   s0, s0, s4
0064579e vcvt.s32.f32 s0, s0
006457a2 vmov       r3, s0
006457a6 adds       r4, r3, r1
006457a8 cmp        r4, #0
006457aa str.w      r3, [r6, #0x258]
006457ae bge        #0x6457b2
006457b0 movs       r4, #0
006457b2 ldr.w      r2, [r6, #0x2a8]
006457b6 subs       r3, r2, #1
006457b8 cmp        r4, r3
006457ba bls        #0x6457be
006457bc subs       r4, r2, #1
006457be ldr        r3, [sp, #0x34]
006457c0 cbz        r3, #0x6457ea
006457c2 cmp.w      sb, #0
006457c6 beq        #0x6457de
006457c8 vldr       s0, [pc, #0x16c]
006457cc vldr       s1, [pc, #0x164]
006457d0 vstr       s16, [r6, #0x254]
006457d4 vstr       s0, [r6, #0x24c]
006457d8 vstr       s1, [r6, #0x250]
006457dc b          #0x6457ea
006457de vstr       s18, [r6, #0x24c]
006457e2 vstr       s22, [r6, #0x250]
006457e6 vstr       s19, [r6, #0x254]
006457ea tst.w      r5, sl
006457ee beq        #0x645852
006457f0 vcvt.f64.f32 d0, s20
006457f4 movs       r1, #3
006457f6 vmov       r3, r2, d0
006457fa vcvt.f64.f32 d0, s19
006457fe movs       r0, #0
00645800 str        r7, [sp, #0x28]
00645802 str        r3, [sp, #0x20]
00645804 str        r2, [sp, #0x24]
00645806 vmov       r3, r2, d0
0064580a vcvt.f64.f32 d0, s22
0064580e str.w      r8, [sp, #4]
00645812 str        r3, [sp, #0x18]
00645814 str        r2, [sp, #0x1c]
00645816 vmov       r3, r2, d0
0064581a vcvt.f64.f32 d0, s18
0064581e str        r3, [sp, #0x10]
00645820 str        r2, [sp, #0x14]
00645822 vmov       r3, r2, d0
00645826 str        r3, [sp, #8]
00645828 movw       r3, #0x4078
0064582c movt       r3, #0x66
00645830 str        r2, [sp, #0xc]
00645832 movw       r2, #0x22cc
00645836 movt       r2, #0x66
0064583a str        r3, [sp]
0064583c movw       r3, #0x14d5
00645840 bl         #0x543bf4
00645844 movw       r7, #0x28bc
00645848 movt       r7, #0x60
0064584c ldr        r1, [sp, #0x30]
0064584e ldr        r5, [r7]
00645850 b          #0x64585a
00645852 movw       r7, #0x28bc
00645856 movt       r7, #0x60
0064585a tst.w      r5, sl
0064585e beq        #0x64589a
00645860 vcvt.f64.f32 d0, s20
00645864 str.w      sb, [sp, #0x10]
00645868 str        r4, [sp, #0xc]
0064586a vmov       r3, r2, d0
0064586e str.w      r8, [sp, #4]
00645872 str        r3, [sp, #0x18]
00645874 subs       r3, r4, r1
00645876 str        r3, [sp, #8]
00645878 movw       r3, #0x40c0
0064587c movt       r3, #0x66
00645880 str        r2, [sp, #0x1c]
00645882 movw       r2, #0x22cc
00645886 movt       r2, #0x66
0064588a str        r3, [sp]
0064588c movs       r1, #3
0064588e movw       r3, #0x14d7
00645892 movs       r0, #0
00645894 bl         #0x543bf4
00645898 ldr        r5, [r7]
0064589a movw       r3, #0x8f88
0064589e ldr        r3, [r6, r3]
006458a0 cmp        r3, #1
006458a2 bne        #0x645928
006458a4 ldr.w      r3, [r6, #0x328]
006458a8 vcvt.f64.f32 d1, s21
006458ac vmov       s0, r3
006458b0 vcvt.f64.u32 d0, s0
006458b4 vdiv.f64   d0, d0, d1
006458b8 bl         #0x55ce80
006458bc movw       r2, #0x32e8
006458c0 adds       r3, r6, r2
006458c2 ldr        r2, [sp, #0x38]
006458c4 vldr       s4, [r3]
006458c8 ldr.w      r3, [r6, #0x2a8]
006458cc vmov       s6, r2
006458d0 vcvt.f64.f32 d2, s4
006458d4 vcvt.f32.s32 s6, s6
006458d8 vmul.f64   d0, d0, d2
006458dc subs       r3, r3, #1
006458de vcvt.f32.f64 s0, d0
006458e2 vadd.f32   s0, s0, s6
006458e6 vcvt.s32.f32 s0, s0
006458ea vmov       r4, s0
006458ee cmp        r4, r3
006458f0 ble        #0x6458f6
006458f2 mov        r4, r3
006458f4 b          #0x6458fc
006458f6 cmp        r4, #0
006458f8 bge        #0x6458fc
006458fa movs       r4, #0
006458fc tst.w      r5, sl
00645900 beq        #0x645928
00645902 movw       r3, #0x402c
00645906 movt       r3, #0x66
0064590a str        r2, [sp, #0xc]
0064590c movw       r2, #0x22cc
00645910 movt       r2, #0x66
00645914 str        r3, [sp]
00645916 movs       r1, #3
00645918 movw       r3, #0x14e6
0064591c movs       r0, #0
0064591e str        r4, [sp, #8]
00645920 str.w      r8, [sp, #4]
00645924 bl         #0x543bf4
00645928 mov        r0, r4
0064592a add        sp, #0x3c
0064592c vpop       {d8, d9, d10, d11}
00645930 pop.w      {r4, r5, r6, r7, r8, sb, sl, fp, pc}
00645934 movs       r0, r0
00645936 cmn        r0, r1
00645938 movs       r0, r0
0064593a add        r2, pc
0064593c asrs       r3, r7, #0x11
0064593e blxns      r5
00645940 ldrb       r1, [r4, #0xb]
00645942 subs       r7, #0xf0
00645944 movs       r0, r0
00645946 subs       r7, #0x80
0x6490ac, plik 0x2310ac
006490ac push.w     {r4, r5, r6, r7, fp, lr}
006490b0 add.w      fp, sp, #0x10
006490b4 vpush      {d8}
006490b8 mov        r5, r0
006490ba movw       r3, #0x37d8
006490be adds       r0, r5, r3
006490c0 movs       r2, #0x14
006490c2 movs       r1, #0
006490c4 bl         #0x425480
006490c8 add.w      r0, r5, #0x330
006490cc mov.w      r2, #0x400
006490d0 movs       r1, #0
006490d2 bl         #0x425480
006490d6 movw       r3, #0x3438
006490da adds       r0, r5, r3
006490dc movs       r2, #0xe8
006490de movs       r1, #0
006490e0 bl         #0x425480
006490e4 movw       r3, #0x8088
006490e8 adds       r0, r5, r3
006490ea movs       r2, #0x34
006490ec movs       r1, #0
006490ee bl         #0x425480
006490f2 vldr       s0, [r5, #0x2e0]
006490f6 movw       r3, #0x33c8
006490fa movs       r6, #1
006490fc str        r6, [r5, r3]
006490fe movw       r3, #0x3929
00649102 movs       r7, #0
00649104 strb       r7, [r5, r3]
00649106 vcmp.f32   s0, #0
0064910a sub.w      r3, r3, #1
0064910e movw       r1, #0x33e4
00649112 vldr       s17, [pc, #0x1d0]
00649116 strb       r7, [r5, r3]
00649118 vmrs       apsr_nzcv, fpscr
0064911c strb       r6, [r5, r1]
0064911e str.w      r6, [r5, #0x2d0]
00649122 bne        #0x649128
00649124 vstr       s17, [r5, #0x2e0]
00649128 movw       r3, #0x80d8
0064912c strb       r7, [r5, r3]
0064912e mov.w      r3, #0x100
00649132 movw       r2, #0x8e48
00649136 str        r3, [r5, r2]
00649138 movw       r3, #0x811c
0064913c vldr       s16, [pc, #0x1a0]
00649140 str        r7, [r5, r3]
00649142 adds       r3, r3, #4
00649144 str        r7, [r5, r3]
00649146 movw       r3, #0x362c
0064914a mov        r0, r5
0064914c strb       r6, [r5, r3]
0064914e strb.w     r7, [r5, #0xd1]
00649152 str.w      r7, [r5, #0x258]
00649156 vstr       s16, [r5, #0x2ec]
0064915a bl         #0x63c7e8
0064915e movw       r3, #0x36f8
00649162 strb       r7, [r5, r3]
00649164 movw       r3, #0x3958
00649168 str        r6, [r5, r3]
0064916a movw       r3, #0x371c
0064916e add        r3, r5
00649170 strb       r6, [r5, r1]
00649172 vstr       s16, [r3]
00649176 movw       r3, #0x3730
0064917a add        r3, r5
0064917c add.w      r4, r5, #0x3740
00649180 vstr       s16, [r3]
00649184 movw       r3, #0x3720
00649188 add        r3, r5
0064918a vstr       s16, [r4]
0064918e vstr       s16, [r3]
00649192 movw       r3, #0x3734
00649196 add        r3, r5
00649198 movs       r1, #1
0064919a vstr       s16, [r3]
0064919e movw       r3, #0x3724
006491a2 add        r3, r5
006491a4 vstr       s16, [r3]
006491a8 movw       r3, #0x3738
006491ac add        r3, r5
006491ae vstr       s16, [r3]
006491b2 movw       r3, #0x3728
006491b6 add        r3, r5
006491b8 vstr       s16, [r3]
006491bc movw       r3, #0x373c
006491c0 add        r3, r5
006491c2 vstr       s16, [r3]
006491c6 movw       r3, #0x372c
006491ca add        r3, r5
006491cc vstr       s16, [r3]
006491d0 movw       r3, #0x36fc
006491d4 add        r3, r5
006491d6 strd       r7, r6, [r4, #-0x2c]
006491da vstr       s16, [r3]
006491de movw       r3, #0x3708
006491e2 add        r3, r5
006491e4 str        r7, [r4, #-0x40]
006491e8 vstr       s16, [r3]
006491ec movw       r3, #0x370c
006491f0 add        r3, r5
006491f2 vstr       s17, [r3]
006491f6 movw       r3, #0x3710
006491fa add        r3, r5
006491fc vstr       s17, [r3]
00649200 bl         #0x648628
00649204 movw       r3, #0x8134
00649208 str        r7, [r5, r3]
0064920a adds       r3, r3, #4
0064920c str        r7, [r5, r3]
0064920e movw       r3, #0x813c
00649212 add        r3, r5
00649214 vstr       s17, [r4, #0xd0]
00649218 vstr       s16, [r3]
0064921c movw       r3, #0x80fc
00649220 add        r3, r5
00649222 strb.w     r6, [r4, #0xd4]
00649226 vstr       s17, [r3]
0064922a str.w      r7, [r4, #0xd8]
0064922e movs       r3, #3
00649230 strd       r7, r3, [r5, #0x2bc]
00649234 movs       r3, #2
00649236 strb.w     r3, [r4, #0xe9]
0064923a movw       r3, #0x8944
0064923e str        r6, [r5, r3]
00649240 strd       r7, r7, [r4, #0xdc]
00649244 str.w      r7, [r4, #0xe4]
00649248 strb.w     r7, [r4, #0xe8]
0064924c strb.w     r6, [r4, #0xea]
00649250 strd       r7, r7, [r4, #0xec]
00649254 movw       r3, #0x8104
00649258 add.w      r4, r5, #0x8100
0064925c mov        r0, r5
0064925e str        r7, [r5, r3]
00649260 str.w      r7, [r5, #0xcc]
00649264 strb       r7, [r4]
00649266 str.w      r7, [r5, #0x294]
0064926a bl         #0x647718
0064926e movw       r3, #0x8f68
00649272 add        r3, r5
00649274 strb.w     r7, [r4, #0xe8c]
00649278 vstr       s16, [r3]
0064927c movw       r3, #0x33a0
00649280 ldr        r3, [r5, r3]
00649282 strb.w     r7, [r4, #0xe8d]
00649286 str.w      r7, [r4, #0xe80]
0064928a vmov       s0, r3
0064928e movw       r3, #0x33a4
00649292 ldr        r3, [r5, r3]
00649294 vcvt.f32.u32 s1, s0
00649298 vmov       s0, r3
0064929c movw       r3, #0x8e54
006492a0 add        r3, r5
006492a2 vcvt.f32.u32 s0, s0
006492a6 vstr       s17, [r3]
006492aa movw       r3, #0x8094
006492ae add        r3, r5
006492b0 vdiv.f32   s2, s1, s0
006492b4 vldr       s0, [pc, #0x24]
006492b8 vldr       s1, [pc, #0x1c]
006492bc vmla.f32   s1, s2, s0
006492c0 vldr       s0, [pc, #0x10]
006492c4 vstr       s1, [r4, #0x40]
006492c8 vstr       s0, [r3]
006492cc vpop       {d8}
006492d0 pop.w      {r4, r5, r6, r7, fp, pc}
006492d4 movs       r0, r0
006492d6 asrs       r0, r4
006492d8 movs       r0, r0
006492da subs       r7, #0
006492dc bvc        #0x6492f4
006492de subs       r4, #0x23
006492e0 movs       r0, r0
006492e2 movs       r0, r0
006492e4 movs       r0, r0
006492e6 subs       r7, #0x80
