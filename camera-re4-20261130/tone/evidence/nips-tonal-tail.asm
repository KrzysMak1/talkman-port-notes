0x452b30 0x51f30
452b30 ldr        r3, [sp, #0x14]
452b32 str        r3, [r2, #0x50]
452b34 ldr        r3, [sp, #0x18]
452b36 str        r3, [r2, #0x54]
452b38 ldrh.w     r3, [sp, #0x10]
452b3c strh.w     r3, [r2, #0x58]
452b40 ldr.w      r3, [r8, #4]
452b44 ldr.w      r2, [r8, #0x14]
452b48 ldr        r3, [r3, #0x48]
452b4a str.w      r3, [r2, #0xbe8]
452b4e ldr.w      r3, [r8, #4]
452b52 ldr.w      r0, [r8, #0x14]
452b56 ldrd       r1, r6, [r3, #0x88]
452b5a ldrd       r4, r5, [r3, #0x98]
452b5e ldrd       r3, r2, [r3, #0x90]
452b62 str.w      r1, [r0, #0xbf0]
452b66 str.w      r4, [r0, #0xc00]
452b6a str.w      r3, [r0, #0xbf8]
452b6e str.w      r2, [r0, #0xbfc]
452b72 str.w      r5, [r0, #0xc04]
452b76 str.w      r6, [r0, #0xbf4]
452b7a ldr.w      r4, [r8, #0x14]
452b7e movw       r3, #0x1954
452b82 adds       r1, r4, r3
452b84 add.w      r2, r4, #8
452b88 bl         #0x48f41c
452b8c movw       r3, #0x1a6c
452b90 adds       r1, r4, r3
452b92 add.w      r2, r4, #8
452b96 bl         #0x48f1b8
452b9a ldr.w      r2, [r8, #0x14]
452b9e ldrb.w     r3, [r2, #0xb5d]
452ba2 cbnz       r3, #0x452bb2
452ba4 ldr        r3, [r2, #0x34]
452ba6 cmp        r3, #2
452ba8 beq        #0x452bb2
452baa cmp        r3, #3
452bac it         ne
452bae movne      r3, #0
452bb0 bne        #0x452bb4
452bb2 movs       r3, #1
452bb4 cbnz       r3, #0x452bc2
452bb6 add.w      r1, r2, #8
452bba addw       r0, r2, #0xc18
452bbe bl         #0x43f8fc
452bc2 ldr.w      r2, [r8, #0x14]
452bc6 ldrb.w     r3, [r2, #0xb5d]
452bca cbnz       r3, #0x452bda
452bcc ldr        r3, [r2, #0x34]
452bce cmp        r3, #2
452bd0 beq        #0x452bda
452bd2 cmp        r3, #3
452bd4 it         ne
452bd6 movne      r3, #0
452bd8 bne        #0x452bdc
452bda movs       r3, #1
452bdc cbnz       r3, #0x452bf4
452bde ldr.w      r3, [r8, #4]
452be2 ldr        r3, [r3, #0x3c]
452be4 cbnz       r3, #0x452bf4
452be6 movw       r3, #0x1828
452bea adds       r0, r2, r3
452bec add.w      r1, r2, #0x10
452bf0 bl         #0x41dc74
452bf4 ldr.w      r2, [r8, #0x14]
452bf8 ldrb.w     r3, [r2, #0xb5d]
452bfc cbnz       r3, #0x452c0c
452bfe ldr        r3, [r2, #0x34]
452c00 cmp        r3, #2
452c02 beq        #0x452c0c
452c04 cmp        r3, #3
452c06 it         ne
452c08 movne      r3, #0
452c0a bne        #0x452c0e
452c0c movs       r3, #1
452c0e ldr        r1, [sp, #0x1c]
452c10 cmp        r1, r3
452c12 bne        #0x452c32
452c14 ldr        r3, [r2, #0x34]
452c16 cmp        r3, #2
452c18 beq        #0x452c22
452c1a cmp        r3, #3
452c1c it         ne
452c1e movne      r3, #0
452c20 bne        #0x452c24
452c22 movs       r3, #1
452c24 cbnz       r3, #0x452c32
452c26 ldr.w      r3, [r8, #0x20]
452c2a ldr        r3, [r3, #8]
452c2c ldrb.w     r3, [r3, #0x4a4]
452c30 cbz        r3, #0x452c3c
452c32 ldr.w      r3, [r8, #0x10]
452c36 movs       r2, #1
452c38 strb.w     r2, [r3, #0x9c9]
0x4920aa 0x914aa
4920aa ldr        r4, [r6, #8]
4920ac str.w      r6, [r4, #0x8b8]
4920b0 str.w      r3, [r4, #0x8c0]
4920b4 str.w      r3, [r4, #0x8c4]
4920b8 strb.w     r7, [r4, #0x8bc]
4920bc str.w      r7, [r4, #0x8c8]
4920c0 str.w      r7, [r4, #0x8cc]
4920c4 str.w      r7, [r4, #0x8d0]
4920c8 str.w      r6, [r4, #0x8d8]
4920cc str.w      r6, [r4, #0x8dc]
4920d0 str.w      r6, [r4, #0x8e0]
4920d4 str.w      r7, [r4, #0x8e8]
4920d8 str.w      r7, [r4, #0x8ec]
4920dc str.w      r7, [r4, #0x8f0]
4920e0 str.w      r7, [r4, #0x8f4]
4920e4 str.w      r7, [r4, #0x8f8]
4920e8 str.w      r7, [r4, #0x8fc]
4920ec strb.w     r7, [r4, #0x900]
4920f0 str.w      r7, [r4, #0x904]
4920f4 str.w      r7, [r4, #0x908]
4920f8 str.w      r7, [r4, #0x90c]
4920fc str.w      r7, [r4, #0x910]
492100 strb.w     r7, [r4, #0x914]
492104 str.w      r7, [r4, #0x918]
492108 strb.w     r7, [r4, #0x91c]
49210c str.w      r7, [r4, #0x920]
492110 strb.w     r7, [r4, #0x924]
492114 str.w      r7, [r4, #0x928]
492118 strb.w     r7, [r4, #0x92c]
49211c str.w      r7, [r4, #0x930]
492120 strb.w     r7, [r4, #0x934]
492124 strh.w     r6, [r4, #0x936]
492128 strh.w     r6, [r4, #0x938]
49212c strb.w     r7, [r4, #0x93a]
492130 strb.w     r7, [r4, #0x93b]
492134 strb.w     r7, [r4, #0x93c]
492138 strb.w     r7, [r4, #0x93d]
49213c str.w      r6, [r4, #0x940]
492140 str.w      r6, [r4, #0x944]
492144 str.w      r6, [r4, #0x948]
0x49457c 0x9397c
49457c mul        r5, r1, r2
494580 str        r6, [r7, #0xc]
494582 pop.w      {fp, pc}
494586 trap       
494588 movs       r0, r0
49458a movs       r0, r0
49458c movs       r0, r0
49458e subs       r7, #0x70
494590 push.w     {r4, r5, r6, r7, fp, lr}
494594 add.w      fp, sp, #0x10
494598 ldr.w      r3, [r0, #0xd0]
49459c add.w      r5, r0, #0x110
4945a0 addw       r6, r0, #0x8e8
4945a4 str.w      r3, [r0, #0x8c8]
4945a8 ldr.w      r3, [r0, #0xd4]
4945ac mov        r7, r0
4945ae str.w      r3, [r0, #0x8cc]
4945b2 ldr.w      r3, [r0, #0xd8]
4945b6 str.w      r3, [r0, #0x8d0]
4945ba ldr.w      r3, [r0, #0xb0]
4945be str.w      r3, [r0, #0x8d8]
4945c2 .byte      0xd0, 0xf8
0x48f1b8 0x8e5b8
48f1b8 push.w     {r4, r5, r6, r7, r8, sb, sl, fp, lr}
48f1bc add.w      fp, sp, #0x1c
48f1c0 sub        sp, #0x1c
48f1c2 mov        r7, r1
48f1c4 ldrd       r6, r3, [r7]
48f1c8 mov        lr, r2
48f1ca str        r2, [sp, #0x10]
48f1cc movs       r2, #1
48f1ce lsl.w      r3, r2, r3
48f1d2 subs       r3, r3, #1
48f1d4 vldr       d4, [pc, #0x23c]
48f1d8 vmov       s0, r3
48f1dc movs       r4, #0
48f1de str        r7, [sp]
48f1e0 vcvt.f64.s32 d0, s0
48f1e4 vdiv.f64   d5, d4, d0
48f1e8 cbz        r6, #0x48f222
48f1ea vldr       d3, [pc, #0x220]
48f1ee mov        r5, lr
48f1f0 ldr        r3, [r7, #8]
48f1f2 vmov.f64   d2, d3
48f1f6 ldrb       r0, [r3, r4]
48f1f8 vmov       s0, r0
48f1fc vcvt.f64.u32 d1, s0
48f200 vmla.f64   d2, d1, d5
48f204 vcvt.u32.f64 s1, d2
48f208 vmov       r3, s1
48f20c strh.w     r3, [r5, #0x738]
48f210 ldr        r2, [r7, #0xc]
48f212 ldrh.w     r1, [r2, r4, lsl #1]
48f216 adds       r4, r4, #1
48f218 strh.w     r1, [r5, #0x938]
48f21c adds       r5, r5, #2
48f21e cmp        r4, r6
48f220 blo        #0x48f1f0
48f222 movs       r0, #0
48f224 movs       r4, #0xff
48f226 movs       r2, #0
48f228 cbz        r6, #0x48f258
48f22a ldr        r5, [r7, #8]
48f22c subs       r7, r6, #1
48f22e subs       r1, r6, #1
48f230 add.w      lr, r5, #1
48f234 ldrb       r3, [r5, r2]
48f236 cmp        r3, #0
48f238 add.w      r3, lr, r1
48f23c ldrb       r3, [r3, #-0x1]
48f240 it         eq
48f242 moveq      r0, r2
48f244 cmp        r3, r7
48f246 it         eq
48f248 moveq      r4, r1
48f24a adds       r2, r2, #1
48f24c subs       r1, r1, #1
48f24e cmp        r2, r6
48f250 blo        #0x48f234
48f252 ldr        r7, [sp]
48f254 ldr.w      lr, [sp, #0x10]
48f258 subs       r5, r4, #1
48f25a adds       r1, r0, #1
48f25c strd       r5, r1, [sp, #0x14]
48f260 cmp        r1, r5
48f262 bge.w      #0x48f3fe
48f266 subs       r3, r6, #2
48f268 cmp        r0, r3
48f26a bge.w      #0x48f3fe
48f26e cmp        r4, #1
48f270 ble.w      #0x48f3fe
48f274 subs       r6, r1, r0
48f276 subs       r3, r0, #1
48f278 sub.w      r8, r4, r1
48f27c vldr       d3, [pc, #0x184]
48f280 strd       r8, r3, [sp, #8]
48f284 mov        sb, r1
48f286 str        r6, [sp, #4]
48f288 add.w      sl, lr, r1, lsl #1
48f28c cmp        r6, r8
48f28e mov        r3, r6
48f290 it         gt
48f292 movgt      r3, r8
48f294 cmp        r3, #0xf
48f296 it         ge
48f298 movge      r2, #0xf
48f29a bge        #0x48f2a4
48f29c cmp        r6, r8
48f29e mov        r2, r6
0x4527d0 0x51bd0
4527d0 ldr.w      r3, [r2, #0xa4]
4527d4 str.w      r3, [r1, #0xb6c]
4527d8 ldr.w      r3, [r2, #0xa8]
4527dc str.w      r3, [r1, #0xb70]
4527e0 ldr.w      r3, [r2, #0xac]
4527e4 str.w      r3, [r1, #0xb74]
4527e8 ldr.w      r3, [r2, #0xb0]
4527ec str.w      r3, [r1, #0xb78]
4527f0 ldr.w      r3, [r2, #0xb4]
4527f4 str.w      r3, [r1, #0xb7c]
4527f8 ldr.w      r2, [r8, #0x28]
4527fc ldr.w      r1, [r8, #0x14]
452800 ldr.w      r3, [r2, #0xb8]
452804 str.w      r3, [r1, #0xb84]
452808 ldr.w      r3, [r2, #0xbc]
45280c str.w      r3, [r1, #0xb88]
452810 ldr.w      r3, [r2, #0xc0]
452814 str.w      r3, [r1, #0xb8c]
452818 ldr.w      r3, [r2, #0xc4]
45281c str.w      r3, [r1, #0xb90]
452820 ldr.w      r3, [r2, #0xc8]
452824 str.w      r3, [r1, #0xb94]
452828 ldr.w      r3, [r2, #0xcc]
45282c str.w      r3, [r1, #0xb98]
452830 ldr.w      r3, [r2, #0xd0]
452834 str.w      r3, [r1, #0xb9c]
452838 ldr.w      r3, [r8, #0x28]
45283c ldr.w      r2, [r8, #0x14]
452840 ldr        r3, [r3, #4]
452842 ldr        r3, [r3, #8]
452844 ldr        r3, [r3, #0xc]
452846 ldrb       r3, [r3, #9]
452848 strb.w     r3, [r2, #0xb5f]
45284c ldr.w      r3, [r8, #0x14]
452850 ldr.w      r0, [r8, #4]
452854 add.w      r1, r3, #8
452858 bl         #0x4960f0
45285c ldr.w      r3, [r8, #0x28]
452860 ldr        r3, [r3, #0xc]
452862 add.w      r2, r3, #8
452866 ldr.w      r3, [r8, #0x40]
45286a str        r2, [r3, #0x24]
45286c ldr.w      r2, [r8, #0x40]
452870 movw       r3, #0x1788
452874 str        r3, [r2, #0x1c]
452876 ldr.w      r2, [r8, #4]
45287a ldrb.w     r3, [r2, #0xa7]
45287e cmp        r3, #0
452880 beq        #0x45293c
452882 ldr        r3, [r2, #0x4c]
452884 cmp        r3, #5
452886 beq        #0x45293c
452888 ldr.w      r5, [r8, #0x10]
45288c movw       r0, #0xf6f8
452890 movt       r0, #0x57
452894 ldrb.w     r3, [r5, #0x6e]
452898 add.w      r1, r5, #0x8b0
45289c strb.w     r3, [r5, #0x8b0]
4528a0 ldr        r3, [r5, #0x4c]
4528a2 str.w      r3, [r5, #0x8b4]
4528a6 ldr        r3, [r5, #0x50]
4528a8 str.w      r3, [r5, #0x8b8]
4528ac bl         #0x442b80
4528b0 ldr.w      r4, [r8, #0x18]
4528b4 movw       r0, #0xe72c
4528b8 movt       r0, #0x57
4528bc add.w      r1, r4, #0x140
4528c0 bl         #0x442b80
4528c4 ldr.w      r1, [r8, #0x14]
4528c8 ldrh       r2, [r1, #0x24]
4528ca ldrh       r3, [r1, #0x20]
4528cc mul        r3, r2, r3
4528d0 asrs       r2, r3, #8
4528d2 ldrh       r3, [r1, #0x1c]
4528d4 mul        r3, r2, r3
4528d8 asrs       r2, r3, #8
4528da movw       r3, #0x194c
4528de str        r2, [r1, r3]
4528e0 ldr        r2, [r1, #0x44]
4528e2 movw       r3, #0x1948
4528e6 str        r2, [r1, r3]
4528e8 ldr.w      r2, [r8, #4]
4528ec ldr        r3, [r2, #0x3c]
4528ee str        r3, [r2, #0x28]
4528f0 add.w      r3, r2, #0x24
4528f4 str        r3, [sp]
4528f6 ldr.w      r0, [r8, #0x2c]
4528fa movw       r3, #0x1944
4528fe add        r3, r1
452900 add.w      r1, r5, #0x8b0
452904 add.w      r2, r4, #0x140
452908 bl         #0x48bba8
45290c ldr.w      r3, [r8, #0x2c]
452910 ldr.w      r2, [r8, #0x14]
452914 ldr        r3, [r3, #4]
452916 str.w      r3, [r2, #0x6ec]
45291a ldr.w      r2, [r8, #4]
45291e ldr        r3, [r2, #0x7c]
452920 adds       r3, r3, #1
452922 movs       r7, #0
452924 str.w      r7, [r2, #0x98]
452928 str        r3, [r2, #0x7c]
45292a ldr.w      r3, [r8, #0x14]
45292e ldr.w      r0, [r8, #4]
452932 add.w      r1, r3, #8
452936 bl         #0x4960f0
45293a b          #0x45293e
45293c movs       r7, #0
45293e ldr.w      r2, [r8, #4]
452942 ldrb.w     r3, [r2, #0xa9]
452946 cbz        r3, #0x4529ba
452948 ldr        r3, [r2, #0x4c]
45294a cmp        r3, #5
