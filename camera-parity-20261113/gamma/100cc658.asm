100cc658: push.w       {r4, r5, r6, r7, r8, sb, sl, fp, lr}
100cc65c: add.w        fp, sp, #0x1c
100cc660: bl           #0x10036108
100cc664: sub          sp, #0x38
100cc666: mov          r6, r0
100cc668: ldr          r0, [sp, #0x60]
100cc66a: mov          r7, r3
100cc66c: mov          sl, r2
100cc66e: cmp          r0, #5
100cc670: mov          sb, r1
100cc672: bls          #0x100cc700
100cc674: movs         r3, #0
100cc676: strb.w       r3, [sp, #0x10]
100cc67a: str.w        r3, [sp, #0x11]
100cc67e: str.w        r3, [sp, #0x15]
100cc682: str.w        r3, [sp, #0x19]
100cc686: str.w        r3, [sp, #0x1d]
100cc68a: strh.w       r3, [sp, #0x21]
100cc68e: strb.w       r3, [sp, #0x23]
100cc692: movw         r3, #0x60d4
100cc696: movt         r3, #0x1024
100cc69a: movw         r2, #0x7684
100cc69e: movt         r2, #0x102d
100cc6a2: movs         r1, #0x14
100cc6a4: ldr          r3, [r3]
100cc6a6: add          r0, sp, #0x10
100cc6a8: blx          r3
100cc6aa: ldr          r3, [r6, #0x10]
100cc6ac: ldr          r5, [pc, #0x2c0] ; 0xfffffefa
100cc6ae: cbz          r3, #0x100cc6f4
100cc6b0: mov          r0, r3
100cc6b2: ldr          r3, [r3]
100cc6b4: ldr          r3, [r3, #4]
100cc6b6: blx          r3
100cc6b8: cbz          r0, #0x100cc6f4
100cc6ba: ldr          r3, [r6, #0x10]
100cc6bc: mov          r0, r3
100cc6be: ldr          r3, [r3]
100cc6c0: ldr          r3, [r3, #4]
100cc6c2: blx          r3
100cc6c4: ldr          r4, [r0, #4]
100cc6c6: cbz          r4, #0x100cc6f4
100cc6c8: add          r3, sp, #0x10
100cc6ca: mov          r0, r4
100cc6cc: ldr          r4, [r4]
100cc6ce: str          r3, [sp, #8]
100cc6d0: movw         r3, #0x90f4
100cc6d4: movt         r3, #0x102d
100cc6d8: movw         r2, #0x90d8
100cc6dc: movt         r2, #0x102d
100cc6e0: movw         r1, #0x76e8
100cc6e4: movt         r1, #0x102d
100cc6e8: ldr          r4, [r4, #0xc]
100cc6ea: str          r3, [sp]
100cc6ec: mov.w        r3, #0x10c
100cc6f0: str          r5, [sp, #4]
100cc6f2: blx          r4
100cc6f4: mov          r0, r5
100cc6f6: add          sp, #0x38
100cc6f8: bl           #0x10036120
100cc6fc: pop.w        {r4, r5, r6, r7, r8, sb, sl, fp, pc}
100cc700: movs         r5, #1
100cc702: cmp          r0, #1
100cc704: bls          #0x100cc712
100cc706: subs         r2, r0, #1
100cc708: add.w        r3, r5, r5, lsl #2
100cc70c: lsls         r5, r3, #1
100cc70e: subs         r2, r2, #1
100cc710: bne          #0x100cc708
100cc712: ldr          r3, [pc, #0x264] ; 0x1869f
100cc714: cmp          r7, r3
100cc716: bhi.w        #0x100cc8e2
100cc71a: add.w        r3, r5, r5, lsl #2
100cc71e: lsls         r3, r3, #1
100cc720: subs         r3, r3, #1
100cc722: cmp          r7, r3
100cc724: bhi.w        #0x100cc8e2
100cc728: movw         r4, #0x60c8
100cc72c: movt         r4, #0x1024
100cc730: movs         r3, #0
100cc732: strb.w       r3, [sp, #0x30]
100cc736: ldr          r4, [r4]
100cc738: str.w        r3, [sp, #0x31]
100cc73c: strb.w       r3, [sp, #0x35]
100cc740: strb.w       r3, [sp, #0x28]
100cc744: str.w        r3, [sp, #0x29]
100cc748: strb.w       r3, [sp, #0x2d]
100cc74c: movs         r3, #0xa
100cc74e: movs         r2, #6
100cc750: add          r1, sp, #0x30
100cc752: mov          r0, r7
100cc754: blx          r4
100cc756: cmp          r7, r5
100cc758: bhs          #0x100cc784
100cc75a: ldr          r4, [pc, #0x218] ; 0xcccccccd
100cc75c: movw         r8, #0x60dc
100cc760: movt         r8, #0x1024
100cc764: cmp          r5, #1
100cc766: bls          #0x100cc784
100cc768: movw         r2, #0x9120
100cc76c: movt         r2, #0x102d
100cc770: ldr.w        r3, [r8]
100cc774: movs         r1, #6
100cc776: add          r0, sp, #0x28
100cc778: blx          r3
100cc77a: umull        r3, r2, r5, r4
100cc77e: lsrs         r5, r2, #3
100cc780: cmp          r7, r5
100cc782: blo          #0x100cc764
100cc784: movw         r3, #0x60dc
100cc788: movt         r3, #0x1024
100cc78c: add          r2, sp, #0x30
100cc78e: movs         r1, #6
100cc790: ldr          r3, [r3]
100cc792: add          r0, sp, #0x28
100cc794: blx          r3
100cc796: ldr          r3, [r6]
100cc798: cmp.w        sb, #1
100cc79c: mov          r0, r6
100cc79e: bne          #0x100cc7a8
100cc7a0: ldr          r3, [r3, #0x30]
100cc7a2: add          r1, sp, #0x28
100cc7a4: blx          r3
100cc7a6: b            #0x100cc7b6
100cc7a8: movw         r2, #0x9124
100cc7ac: movt         r2, #0x102d
100cc7b0: ldr          r3, [r3, #0x34]
100cc7b2: add          r1, sp, #0x28
100cc7b4: blx          r3
100cc7b6: mov          r5, r0
100cc7b8: cbz          r5, #0x100cc83a
100cc7ba: movs         r3, #0
100cc7bc: add          r1, sp, #0x10
100cc7be: strb.w       r3, [sp, #0x10]
100cc7c2: str.w        r3, [sp, #0x11]
100cc7c6: str.w        r3, [sp, #0x15]
100cc7ca: str.w        r3, [sp, #0x19]
100cc7ce: str.w        r3, [sp, #0x1d]
100cc7d2: strh.w       r3, [sp, #0x21]
100cc7d6: strb.w       r3, [sp, #0x23]
100cc7da: bl           #0x100b7898
100cc7de: ldr          r3, [r6, #0x10]
100cc7e0: cmp          r3, #0
100cc7e2: beq          #0x100cc6f4
100cc7e4: mov          r0, r3
100cc7e6: ldr          r3, [r3]
100cc7e8: ldr          r3, [r3, #4]
100cc7ea: blx          r3
100cc7ec: cmp          r0, #0
100cc7ee: beq          #0x100cc6f4
100cc7f0: ldr          r3, [r6, #0x10]
100cc7f2: mov          r0, r3
100cc7f4: ldr          r3, [r3]
100cc7f6: ldr          r3, [r3, #4]
100cc7f8: blx          r3
100cc7fa: ldr          r4, [r0, #4]
100cc7fc: cmp          r4, #0
100cc7fe: beq.w        #0x100cc6f4
100cc802: add          r3, sp, #0x10
100cc804: mov          r0, r4
100cc806: ldr          r4, [r4]
100cc808: str          r3, [sp, #8]
100cc80a: movw         r3, #0x90f4
100cc80e: movt         r3, #0x102d
100cc812: movw         r2, #0x90d8
100cc816: movt         r2, #0x102d
100cc81a: movw         r1, #0x76e8
100cc81e: movt         r1, #0x102d
100cc822: ldr          r4, [r4, #0xc]
100cc824: str          r3, [sp]
100cc826: movw         r3, #0x133
100cc82a: str          r5, [sp, #4]
100cc82c: blx          r4
100cc82e: mov          r0, r5
100cc830: add          sp, #0x38
100cc832: bl           #0x10036120
100cc836: pop.w        {r4, r5, r6, r7, r8, sb, sl, fp, pc}
100cc83a: ldr          r3, [r6]
100cc83c: movw         r2, #0x9128
100cc840: movt         r2, #0x102d
100cc844: mov          r1, sl
100cc846: ldr          r3, [r3, #0x34]
100cc848: mov          r0, r6
100cc84a: blx          r3
100cc84c: mov          r5, r0
100cc84e: cmp          r5, #0
100cc850: beq          #0x100cc8d6
100cc852: movs         r3, #0
100cc854: add          r1, sp, #0x10
100cc856: strb.w       r3, [sp, #0x10]
100cc85a: str.w        r3, [sp, #0x11]
100cc85e: str.w        r3, [sp, #0x15]
100cc862: str.w        r3, [sp, #0x19]
100cc866: str.w        r3, [sp, #0x1d]
100cc86a: strh.w       r3, [sp, #0x21]
100cc86e: strb.w       r3, [sp, #0x23]
100cc872: bl           #0x100b7898
100cc876: ldr          r3, [r6, #0x10]
100cc878: cmp          r3, #0
100cc87a: beq.w        #0x100cc6f4
100cc87e: mov          r0, r3
100cc880: ldr          r3, [r3]
100cc882: ldr          r3, [r3, #4]
100cc884: blx          r3
100cc886: cmp          r0, #0
100cc888: beq.w        #0x100cc6f4
100cc88c: ldr          r3, [r6, #0x10]
100cc88e: mov          r0, r3
100cc890: ldr          r3, [r3]
100cc892: ldr          r3, [r3, #4]
100cc894: blx          r3
100cc896: ldr          r4, [r0, #4]
100cc898: cmp          r4, #0
100cc89a: beq.w        #0x100cc6f4
100cc89e: add          r3, sp, #0x10
100cc8a0: mov          r0, r4
100cc8a2: ldr          r4, [r4]
100cc8a4: str          r3, [sp, #8]
100cc8a6: movw         r3, #0x90f4
100cc8aa: movt         r3, #0x102d
100cc8ae: movw         r2, #0x90d8
100cc8b2: movt         r2, #0x102d
100cc8b6: movw         r1, #0x76e8
100cc8ba: movt         r1, #0x102d
100cc8be: ldr          r4, [r4, #0xc]
100cc8c0: str          r3, [sp]
100cc8c2: movw         r3, #0x139
100cc8c6: str          r5, [sp, #4]
100cc8c8: blx          r4
100cc8ca: mov          r0, r5
100cc8cc: add          sp, #0x38
100cc8ce: bl           #0x10036120
100cc8d2: pop.w        {r4, r5, r6, r7, r8, sb, sl, fp, pc}
100cc8d6: movs         r0, #0
100cc8d8: add          sp, #0x38
100cc8da: bl           #0x10036120
100cc8de: pop.w        {r4, r5, r6, r7, r8, sb, sl, fp, pc}
100cc8e2: movs         r3, #0
100cc8e4: strb.w       r3, [sp, #0x10]
100cc8e8: str.w        r3, [sp, #0x11]
100cc8ec: str.w        r3, [sp, #0x15]
100cc8f0: str.w        r3, [sp, #0x19]
100cc8f4: str.w        r3, [sp, #0x1d]
100cc8f8: strh.w       r3, [sp, #0x21]
100cc8fc: strb.w       r3, [sp, #0x23]
100cc900: movw         r3, #0x60d4
100cc904: movt         r3, #0x1024
100cc908: movw         r2, #0x7684
100cc90c: movt         r2, #0x102d
100cc910: movs         r1, #0x14
100cc912: ldr          r3, [r3]
100cc914: add          r0, sp, #0x10
100cc916: blx          r3
100cc918: ldr          r3, [r6, #0x10]
100cc91a: ldr          r5, [pc, #0x54] ; 0xfffffefa
100cc91c: cbz          r3, #0x100cc962
100cc91e: mov          r0, r3
100cc920: ldr          r3, [r3]
100cc922: ldr          r3, [r3, #4]
100cc924: blx          r3
100cc926: cbz          r0, #0x100cc962
100cc928: ldr          r3, [r6, #0x10]
100cc92a: mov          r0, r3
100cc92c: ldr          r3, [r3]
100cc92e: ldr          r3, [r3, #4]
100cc930: blx          r3
100cc932: ldr          r4, [r0, #4]
100cc934: cbz          r4, #0x100cc962
100cc936: add          r3, sp, #0x10
100cc938: mov          r0, r4
100cc93a: ldr          r4, [r4]
100cc93c: str          r3, [sp, #8]
100cc93e: movw         r3, #0x90f4
100cc942: movt         r3, #0x102d
100cc946: movw         r2, #0x90d8
100cc94a: movt         r2, #0x102d
100cc94e: movw         r1, #0x76e8
100cc952: movt         r1, #0x102d
100cc956: ldr          r4, [r4, #0xc]
100cc958: str          r3, [sp]
100cc95a: mov.w        r3, #0x11c
100cc95e: str          r5, [sp, #4]
100cc960: blx          r4
100cc962: mov          r0, r5
100cc964: add          sp, #0x38
100cc966: bl           #0x10036120
100cc96a: pop.w        {r4, r5, r6, r7, r8, sb, sl, fp, pc}
