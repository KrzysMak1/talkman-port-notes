004ae008: push.w       {r1, r2, r3, r4, r5, r6, r7, r8, sb, sl, fp, lr}
004ae00c: add.w        fp, sp, #0x28
004ae010: vldr         s1, [pc, #0xc4]
004ae014: mov          r7, r3
004ae016: mov          r4, r2
004ae018: mov          r5, r1
004ae01a: vcmpe.f32    s0, s1
004ae01e: vmrs         apsr_nzcv, fpscr
004ae022: bhs          #0x4ae0c0
004ae024: vsub.f32     s1, s1, s0
004ae028: vldr         s0, [pc, #0xa8]
004ae02c: ldr          r6, [sp, #0x30]
004ae02e: movs         r2, #0
004ae030: vmul.f32     s0, s1, s0
004ae034: ldr.w        r0, [r4, r6, lsl #2]
004ae038: vcvt.s32.f32 s0, s0
004ae03c: vmov         r8, s0
004ae040: rsbs.w       r1, r8, #0x400
004ae044: sbc.w        lr, r2, r8, asr #31
004ae048: ldr.w        r2, [r7, r6, lsl #2]
004ae04c: cmp          r0, #1
004ae04e: it           ls
004ae050: movls        r0, #1
004ae052: umull        r1, r3, r2, r1
004ae056: mla          r3, r2, lr, r3
004ae05a: adds.w       r2, r1, r0, lsr #1
004ae05e: adc          r3, r3, #0
004ae062: movs         r1, #0
004ae064: cbnz         r0, #0x4ae068
004ae066: .byte        0xf9, 0xde
004ae068: bl           #0x401770
004ae06c: strd         r0, r1, [sp]
004ae070: cmp          r6, #0
004ae072: blt          #0x4ae0ce
004ae074: sub.w        sb, r4, r7
004ae078: sub.w        sl, r5, r7
004ae07c: add.w        lr, r6, #1
004ae080: asr.w        r0, r8, #0x1f
004ae084: ldr.w        r2, [sb, r7]
004ae088: ldr          r3, [sp]
004ae08a: ldr          r4, [r7]
004ae08c: umull        r5, r3, r2, r3
004ae090: mla          r6, r2, r1, r3
004ae094: umull        r3, r2, r4, r8
004ae098: mla          r2, r4, r0, r2
004ae09c: adds         r3, r3, r5
004ae09e: adcs         r2, r6
004ae0a0: adds.w       r1, r3, #0x200
004ae0a4: adc          r3, r2, #0
004ae0a8: lsls         r2, r3, #0x16
004ae0aa: orr.w        r1, r2, r1, lsr #10
004ae0ae: str.w        r1, [sl, r7]
004ae0b2: ldr          r1, [sp, #4]
004ae0b4: adds         r7, r7, #4
004ae0b6: subs.w       lr, lr, #1
004ae0ba: bne          #0x4ae084
004ae0bc: pop.w        {r1, r2, r3, r4, r5, r6, r7, r8, sb, sl, fp, pc}
004ae0c0: ldr          r3, [sp, #0x30]
004ae0c2: mov          r1, r4
004ae0c4: mov          r0, r5
004ae0c6: adds         r3, r3, #1
004ae0c8: lsls         r2, r3, #2
004ae0ca: bl           #0x4010e0
004ae0ce: pop.w        {r1, r2, r3, r4, r5, r6, r7, r8, sb, sl, fp, pc}
