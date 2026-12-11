
android-19/vendor/msft/talkman/proprietary/vendor/lib/libmmcamera2_q3a_core.so:	file format elf32-littlearm

Disassembly of section .text:

0000b7e8 <af_pdaf_compute_defocus_statistics>:
    b7e8: b5f0         	push	{r4, r5, r6, r7, lr}
    b7ea: b081         	sub	sp, #0x4
    b7ec: ed2d 8b02    	vpush	{d8}
    b7f0: b082         	sub	sp, #0x8
    b7f2: ed9f 0a4c    	vldr	s0, [pc, #304]          @ 0xb924 <af_pdaf_compute_defocus_statistics+0x13c>
    b7f6: 4607         	mov	r7, r0
    b7f8: f24d 20e8    	movw	r0, #0xd2e8
    b7fc: 183c         	adds	r4, r7, r0
    b7fe: eeb0 8a40    	vmov.f32	s16, s0
    b802: f64c 40e8    	movw	r0, #0xcce8
    b806: 183d         	adds	r5, r7, r0
    b808: 2200         	movs	r2, #0x0
    b80a: 2310         	movs	r3, #0x10
    b80c: 4620         	mov	r0, r4
    b80e: 4629         	mov	r1, r5
    b810: f850 6b04    	ldr	r6, [r0], #4
    b814: eef7 2ac8    	vcvt.f64.f32	d18, s16
    b818: 3b01         	subs	r3, #0x1
    b81a: ee01 6a10    	vmov	s2, r6
    b81e: eef7 3ac0    	vcvt.f64.f32	d19, s0
    b822: eef8 0bc1    	vcvt.f64.s32	d16, s2
    b826: edd1 1b00    	vldr	d17, [r1]
    b82a: f101 0108    	add.w	r1, r1, #0x8
    b82e: ee61 0ba0    	vmul.f64	d16, d17, d16
    b832: ee72 1ba1    	vadd.f64	d17, d18, d17
    b836: ee73 0ba0    	vadd.f64	d16, d19, d16
    b83a: eeb7 8be1    	vcvt.f32.f64	s16, d17
    b83e: eeb7 0be0    	vcvt.f32.f64	s0, d16
    b842: d1e5         	bne	0xb810 <af_pdaf_compute_defocus_statistics+0x28> @ imm = #-0x36
    b844: 3201         	adds	r2, #0x1
    b846: 3440         	adds	r4, #0x40
    b848: 3580         	adds	r5, #0x80
    b84a: 2a0c         	cmp	r2, #0xc
    b84c: d1dd         	bne	0xb80a <af_pdaf_compute_defocus_statistics+0x22> @ imm = #-0x46
    b84e: ee80 0a08    	vdiv.f32	s0, s0, s16
    b852: 4935         	ldr	r1, [pc, #0xd4]         @ 0xb928 <af_pdaf_compute_defocus_statistics+0x140>
    b854: 4a35         	ldr	r2, [pc, #0xd4]         @ 0xb92c <af_pdaf_compute_defocus_statistics+0x144>
    b856: f64e 0008    	movw	r0, #0xe808
    b85a: 583b         	ldr	r3, [r7, r0]
    b85c: f64e 0610    	movw	r6, #0xe810
    b860: 51bb         	str	r3, [r7, r6]
    b862: 183e         	adds	r6, r7, r0
    b864: 4479         	add	r1, pc
    b866: 447a         	add	r2, pc
    b868: 2004         	movs	r0, #0x4
    b86a: eef7 0ac0    	vcvt.f64.f32	d16, s0
    b86e: ed86 0a00    	vstr	s0, [r6]
    b872: edcd 0b00    	vstr	d16, [sp]
    b876: f7fb eaf0    	blx	0x6e58 <mot_debug_log@plt> @ imm = #-0x4a20
    b87a: f64c 40e8    	movw	r0, #0xcce8
    b87e: 183d         	adds	r5, r7, r0
    b880: f24d 20e8    	movw	r0, #0xd2e8
    b884: ed9f 0a27    	vldr	s0, [pc, #156]          @ 0xb924 <af_pdaf_compute_defocus_statistics+0x13c>
    b888: 183c         	adds	r4, r7, r0
    b88a: ed96 1a00    	vldr	s2, [r6]
    b88e: 2200         	movs	r2, #0x0
    b890: 2310         	movs	r3, #0x10
    b892: 4628         	mov	r0, r5
    b894: 4621         	mov	r1, r4
    b896: f851 6b04    	ldr	r6, [r1], #4
    b89a: 3b01         	subs	r3, #0x1
    b89c: ee02 6a10    	vmov	s4, r6
    b8a0: eeb8 2ac2    	vcvt.f32.s32	s4, s4
    b8a4: edd0 1b00    	vldr	d17, [r0]
    b8a8: f100 0008    	add.w	r0, r0, #0x8
    b8ac: ee32 2a41    	vsub.f32	s4, s4, s2
    b8b0: ee22 2a02    	vmul.f32	s4, s4, s4
    b8b4: eef7 0ac2    	vcvt.f64.f32	d16, s4
    b8b8: ee61 0ba0    	vmul.f64	d16, d17, d16
    b8bc: eef7 1ac0    	vcvt.f64.f32	d17, s0
    b8c0: ee71 0ba0    	vadd.f64	d16, d17, d16
    b8c4: eeb7 0be0    	vcvt.f32.f64	s0, d16
    b8c8: d1e5         	bne	0xb896 <af_pdaf_compute_defocus_statistics+0xae> @ imm = #-0x36
    b8ca: 3201         	adds	r2, #0x1
    b8cc: 3580         	adds	r5, #0x80
    b8ce: 3440         	adds	r4, #0x40
    b8d0: 2a0c         	cmp	r2, #0xc
    b8d2: d1dd         	bne	0xb890 <af_pdaf_compute_defocus_statistics+0xa8> @ imm = #-0x46
    b8d4: ee80 1a08    	vdiv.f32	s2, s0, s16
    b8d8: f64e 000c    	movw	r0, #0xe80c
    b8dc: 183c         	adds	r4, r7, r0
    b8de: 5839         	ldr	r1, [r7, r0]
    b8e0: f64e 0214    	movw	r2, #0xe814
    b8e4: 50b9         	str	r1, [r7, r2]
    b8e6: eeb1 0ac1    	vsqrt.f32	s0, s2
    b8ea: eeb4 0ac0    	vcmpe.f32	s0, s0
    b8ee: eef1 fa10    	vmrs	APSR_nzcv, fpscr
    b8f2: d705         	bvc	0xb900 <af_pdaf_compute_defocus_statistics+0x118> @ imm = #0xa
    b8f4: ee11 0a10    	vmov	r0, s2
    b8f8: f7fb ebc8    	blx	0x708c <sqrtf@plt>      @ imm = #-0x4870
    b8fc: ee00 0a10    	vmov	s0, r0
    b900: eef7 0ac0    	vcvt.f64.f32	d16, s0
    b904: 490a         	ldr	r1, [pc, #0x28]         @ 0xb930 <af_pdaf_compute_defocus_statistics+0x148>
    b906: 4a0b         	ldr	r2, [pc, #0x2c]         @ 0xb934 <af_pdaf_compute_defocus_statistics+0x14c>
    b908: 2004         	movs	r0, #0x4
    b90a: 4479         	add	r1, pc
    b90c: 447a         	add	r2, pc
    b90e: ed84 0a00    	vstr	s0, [r4]
    b912: edcd 0b00    	vstr	d16, [sp]
    b916: f7fb eaa0    	blx	0x6e58 <mot_debug_log@plt> @ imm = #-0x4ac0
    b91a: b002         	add	sp, #0x8
    b91c: ecbd 8b02    	vpop	{d8}
    b920: b001         	add	sp, #0x4
    b922: bdf0         	pop	{r4, r5, r6, r7, pc}
    b924: 0000         	movs	r0, r0
    b926: 0000         	movs	r0, r0
    b928: 5911         	ldr	r1, [r2, r4]
    b92a: 0002         	movs	r2, r0
    b92c: 592b         	ldr	r3, [r5, r4]
    b92e: 0002         	movs	r2, r0
    b930: 58aa         	ldr	r2, [r5, r2]
    b932: 0002         	movs	r2, r0
    b934: 5885         	ldr	r5, [r0, r2]
    b936: 0002         	movs	r2, r0
