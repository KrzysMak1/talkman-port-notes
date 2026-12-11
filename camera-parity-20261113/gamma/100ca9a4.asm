100ca9a4: push.w       {r4, r5, r6, r7, r8, sb, sl, fp, lr}
100ca9a8: add.w        fp, sp, #0x1c
100ca9ac: sub          sp, #0x14
100ca9ae: mov          r6, r0
100ca9b0: ldr          r0, [r6, #0x10]
100ca9b2: mov          r4, r3
100ca9b4: mov          r8, r2
100ca9b6: str          r2, [sp, #0x10]
100ca9b8: mov          r7, r1
100ca9ba: movs         r5, #0
100ca9bc: bl           #0x100a82d4
100ca9c0: cmp          r4, #1
100ca9c2: bne          #0x100ca9e4
100ca9c4: movs         r3, #6
100ca9c6: mov          r1, r7
100ca9c8: mov          r0, r6
100ca9ca: str          r3, [sp]
100ca9cc: bl           #0x100cabac
100ca9d0: mov          r5, r0
100ca9d2: mvn          r4, #0x102
100ca9d6: cmp          r5, r4
100ca9d8: bne.w        #0x100cab08
100ca9dc: mov          r0, r4
100ca9de: add          sp, #0x14
100ca9e0: pop.w        {r4, r5, r6, r7, r8, sb, sl, fp, pc}
100ca9e4: cmp          r4, #2
100ca9e6: beq.w        #0x100cab08
100ca9ea: cmp          r4, #0
100ca9ec: bne.w        #0x100cab06
100ca9f0: mov          r1, r7
100ca9f2: mov          r0, r6
100ca9f4: bl           #0x100cb0a0
100ca9f8: mov          r4, r0
100ca9fa: cmp          r4, #0
100ca9fc: bne.w        #0x100cab0a
100caa00: movs         r3, #0
100caa02: strd         r3, r3, [sp, #8]
100caa06: mov          sb, r3
100caa08: add          r3, sp, #0xc
100caa0a: str          r3, [sp, #4]
100caa0c: add          r3, sp, #8
100caa0e: str          r3, [sp]
100caa10: mov          r3, r8
100caa12: mov          r2, r7
100caa14: movs         r1, #6
100caa16: bl           #0x100cae44
100caa1a: cmp          r0, #0
100caa1c: mvn          r4, #0x102
100caa20: movw         sl, #0xfe9c
100caa24: bne          #0x100caaaa
100caa26: ldr          r1, [sp, #8]
100caa28: cbz          r1, #0x100caa3e
100caa2a: ldr          r3, [sp, #0xc]
100caa2c: cbz          r3, #0x100caa3e
100caa2e: movs         r3, #6
100caa30: mov          r0, r6
100caa32: str          r3, [sp]
100caa34: bl           #0x100cabac
100caa38: cmp          r0, r4
100caa3a: beq          #0x100cab0a
100caa3c: cbnz         r0, #0x100caaaa
100caa3e: movw         r5, #0xfe9b
100caa42: movw         r8, #0xfe9d
100caa46: add          r3, sp, #0xc
100caa48: str          r3, [sp, #4]
100caa4a: ldr          r3, [sp, #0x10]
100caa4c: add          r2, sp, #8
100caa4e: str          r2, [sp]
100caa50: mov          r2, r7
100caa52: mov          r1, r5
100caa54: bl           #0x100cae44
100caa58: cmp          r0, r4
100caa5a: beq          #0x100cab0a
100caa5c: cbnz         r0, #0x100caa9a
100caa5e: ldr          r1, [sp, #8]
100caa60: cbz          r1, #0x100caa9a
100caa62: ldr          r2, [sp, #0xc]
100caa64: cbz          r2, #0x100caa9a
100caa66: cmp          r5, sl
100caa68: mov          r0, r6
100caa6a: bne          #0x100caa7e
100caa6c: mov          r3, sl
100caa6e: bl           #0x100cad5c
100caa72: cmp          r0, r4
100caa74: beq          #0x100cab0a
100caa76: cbnz         r0, #0x100caa9a
100caa78: mov.w        sb, #1
100caa7c: b            #0x100caa9a
100caa7e: cmp          r5, r8
100caa80: bne          #0x100caa8a
100caa82: mov          r3, r8
100caa84: bl           #0x100cace4
100caa88: b            #0x100caa96
100caa8a: movw         r3, #0xfe9b
100caa8e: str          r3, [sp]
100caa90: mov          r3, r5
100caa92: bl           #0x100cabac
100caa96: cmp          r0, r4
100caa98: beq          #0x100cab0a
100caa9a: adds         r5, r5, #1
100caa9c: movw         r3, #0xfeff
100caaa0: cmp          r5, r3
100caaa2: bls          #0x100caa46
100caaa4: cmp.w        sb, #0
100caaa8: bne          #0x100caaba
100caaaa: mov          r3, sl
100caaac: movs         r2, #0
100caaae: movs         r1, #0
100caab0: mov          r0, r6
100caab2: bl           #0x100cad5c
100caab6: cmp          r0, r4
100caab8: beq          #0x100cab0a
100caaba: add          r3, sp, #0xc
100caabc: ldr.w        r8, [sp, #0x10]
100caac0: str          r3, [sp, #4]
100caac2: add          r3, sp, #8
100caac4: str          r3, [sp]
100caac6: mov          r3, r8
100caac8: mov          r2, r7
100caaca: movs         r1, #0x21
100caacc: bl           #0x100cae44
100caad0: mov          r5, r0
100caad2: cmp          r5, r4
100caad4: beq          #0x100cab0a
100caad6: cbnz         r5, #0x100cab08
100caad8: ldr          r1, [sp, #8]
100caada: cbz          r1, #0x100caaee
100caadc: ldr          r2, [sp, #0xc]
100caade: cbz          r2, #0x100caaee
100caae0: mov          r0, r6
100caae2: bl           #0x100cac44
100caae6: mov          r5, r0
100caae8: cmp          r5, r4
100caaea: beq          #0x100cab0a
100caaec: cbnz         r5, #0x100cab08
100caaee: mov          r2, r8
100caaf0: mov          r1, r7
100caaf2: mov          r0, r6
100caaf4: bl           #0x100cab18
100caaf8: mov          r5, r0
100caafa: cmp          r5, r4
100caafc: bne          #0x100cab08
100caafe: mov          r0, r4
100cab00: add          sp, #0x14
100cab02: pop.w        {r4, r5, r6, r7, r8, sb, sl, fp, pc}
100cab06: ldr          r5, [pc, #0xc] ; 0xfffffefc
100cab08: mov          r4, r5
100cab0a: mov          r0, r4
100cab0c: add          sp, #0x14
100cab0e: pop.w        {r4, r5, r6, r7, r8, sb, sl, fp, pc}
