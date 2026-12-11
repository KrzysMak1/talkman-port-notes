
android-19/vendor/msft/talkman/proprietary/vendor/lib/libmmcamera2_q3a_core.so:	file format elf32-littlearm

Disassembly of section .text:

0000b0b8 <af_pdaf_compute_total_weight>:
    b0b8: e92d 4ff0    	push.w	{r4, r5, r6, r7, r8, r9, r10, r11, lr}
    b0bc: b08b         	sub	sp, #0x2c
    b0be: 4605         	mov	r5, r0
    b0c0: f64f 303c    	movw	r0, #0xfb3c
    b0c4: 4428         	add	r0, r5
    b0c6: f505 3190    	add.w	r1, r5, #0x12000
    b0ca: 9009         	str	r0, [sp, #0x24]
    b0cc: f501 60c1    	add.w	r0, r1, #0x608
    b0d0: f249 3210    	movw	r2, #0x9310
    b0d4: ed9f 0a77    	vldr	s0, [pc, #476]          @ 0xb2b4 <af_pdaf_compute_total_weight+0x1fc>
    b0d8: ed9f 1a77    	vldr	s2, [pc, #476]          @ 0xb2b8 <af_pdaf_compute_total_weight+0x200>
    b0dc: 18ab         	adds	r3, r5, r2
    b0de: 9008         	str	r0, [sp, #0x20]
    b0e0: 2000         	movs	r0, #0x0
    b0e2: f243 4eba    	movw	lr, #0x34ba
    b0e6: f249 38a8    	movw	r8, #0x93a8
    b0ea: f24c 09e8    	movw	r9, #0xc0e8
    b0ee: f24c 6ae8    	movw	r10, #0xc6e8
    b0f2: f64c 4be8    	movw	r11, #0xcce8
    b0f6: f248 77ac    	movw	r7, #0x87ac
    b0fa: f248 76b4    	movw	r6, #0x87b4
    b0fe: e88d 08c0    	stm.w	sp, {r6, r7, r11}
    b102: 4632         	mov	r2, r6
    b104: e9cd a903    	strd	r10, r9, [sp, #12]
    b108: e9cd 8e05    	strd	r8, lr, [sp, #20]
    b10c: 9007         	str	r0, [sp, #0x1c]
    b10e: 2010         	movs	r0, #0x10
    b110: 900a         	str	r0, [sp, #0x28]
    b112: 9908         	ldr	r1, [sp, #0x20]
    b114: 59e8         	ldr	r0, [r5, r7]
    b116: f815 c002    	ldrb.w	r12, [r5, r2]
    b11a: 780e         	ldrb	r6, [r1]
    b11c: f510 7f00    	cmn.w	r0, #0x200
    b120: bf08         	it	eq
    b122: f04f 0c00    	moveq.w	r12, #0x0
    b126: 2e00         	cmp	r6, #0x0
    b128: d007         	beq	0xb13a <af_pdaf_compute_total_weight+0x82> @ imm = #0xe
    b12a: eb05 000e    	add.w	r0, r5, lr
    b12e: f890 0569    	ldrb.w	r0, [r0, #0x569]
    b132: 42b0         	cmp	r0, r6
    b134: bf88         	it	hi
    b136: f04f 0c00    	movhi.w	r12, #0x0
    b13a: 9909         	ldr	r1, [sp, #0x24]
    b13c: 461c         	mov	r4, r3
    b13e: f855 002e    	ldr.w	r0, [r5, lr, lsl #2]
    b142: eb05 0308    	add.w	r3, r5, r8
    b146: 320c         	adds	r2, #0xc
    b148: 680e         	ldr	r6, [r1]
    b14a: eb04 01cc    	add.w	r1, r4, r12, lsl #3
    b14e: edd3 0b00    	vldr	d16, [r3]
    b152: 370c         	adds	r7, #0xc
    b154: 1a30         	subs	r0, r6, r0
    b156: f108 0808    	add.w	r8, r8, #0x8
    b15a: eeb7 2be0    	vcvt.f32.f64	s4, d16
    b15e: f10e 0e01    	add.w	lr, lr, #0x1
    b162: eb04 00c0    	add.w	r0, r4, r0, lsl #3
    b166: 4623         	mov	r3, r4
    b168: f600 6098    	addw	r0, r0, #0xe98
    b16c: edd0 1b00    	vldr	d17, [r0]
    b170: f501 60d3    	add.w	r0, r1, #0x698
    b174: eb05 0109    	add.w	r1, r5, r9
    b178: f109 0908    	add.w	r9, r9, #0x8
    b17c: eeb7 3be1    	vcvt.f32.f64	s6, d17
    b180: edd0 2b00    	vldr	d18, [r0]
    b184: ee23 2a02    	vmul.f32	s4, s6, s4
    b188: edd1 0b00    	vldr	d16, [r1]
    b18c: eb05 000a    	add.w	r0, r5, r10
    b190: eeb7 4be2    	vcvt.f32.f64	s8, d18
    b194: f10a 0a08    	add.w	r10, r10, #0x8
    b198: eeb7 3be0    	vcvt.f32.f64	s6, d16
    b19c: ee24 2a02    	vmul.f32	s4, s8, s4
    b1a0: edd0 1b00    	vldr	d17, [r0]
    b1a4: eef7 2ac1    	vcvt.f64.f32	d18, s2
    b1a8: eb05 000b    	add.w	r0, r5, r11
    b1ac: f10b 0b08    	add.w	r11, r11, #0x8
    b1b0: eeb7 4be1    	vcvt.f32.f64	s8, d17
    b1b4: ee23 2a02    	vmul.f32	s4, s6, s4
    b1b8: eef7 0ac0    	vcvt.f64.f32	d16, s0
    b1bc: ee24 2a02    	vmul.f32	s4, s8, s4
    b1c0: eeb4 0ac2    	vcmpe.f32	s0, s4
    b1c4: eef1 fa10    	vmrs	APSR_nzcv, fpscr
    b1c8: eef7 1ac2    	vcvt.f64.f32	d17, s4
    b1cc: eef4 2be1    	vcmpe.f64	d18, d17
    b1d0: eef0 3b61    	vmov.f64	d19, d17
    b1d4: bf48         	it	mi
    b1d6: eef0 3b60    	vmovmi.f64	d19, d16
    b1da: eef1 fa10    	vmrs	APSR_nzcv, fpscr
    b1de: eef0 0b61    	vmov.f64	d16, d17
    b1e2: eeb7 0be3    	vcvt.f32.f64	s0, d19
    b1e6: bfc8         	it	gt
    b1e8: eef0 0b62    	vmovgt.f64	d16, d18
    b1ec: edc0 1b00    	vstr	d17, [r0]
    b1f0: 980a         	ldr	r0, [sp, #0x28]
    b1f2: 3801         	subs	r0, #0x1
    b1f4: eeb7 1be0    	vcvt.f32.f64	s2, d16
    b1f8: d18a         	bne	0xb110 <af_pdaf_compute_total_weight+0x58> @ imm = #-0xec
    b1fa: 9e00         	ldr	r6, [sp]
    b1fc: 9f01         	ldr	r7, [sp, #0x4]
    b1fe: f8dd b008    	ldr.w	r11, [sp, #0x8]
    b202: 36c0         	adds	r6, #0xc0
    b204: f8dd a00c    	ldr.w	r10, [sp, #0xc]
    b208: 37c0         	adds	r7, #0xc0
    b20a: f8dd 9010    	ldr.w	r9, [sp, #0x10]
    b20e: f10b 0b80    	add.w	r11, r11, #0x80
    b212: f8dd 8014    	ldr.w	r8, [sp, #0x14]
    b216: f10a 0a80    	add.w	r10, r10, #0x80
    b21a: f8dd e018    	ldr.w	lr, [sp, #0x18]
    b21e: f109 0980    	add.w	r9, r9, #0x80
    b222: 9807         	ldr	r0, [sp, #0x1c]
    b224: f108 0880    	add.w	r8, r8, #0x80
    b228: f10e 0e10    	add.w	lr, lr, #0x10
    b22c: 3001         	adds	r0, #0x1
    b22e: 280c         	cmp	r0, #0xc
    b230: f47f af65    	bne.w	0xb0fe <af_pdaf_compute_total_weight+0x46> @ imm = #-0x136
    b234: eeb4 1ac0    	vcmpe.f32	s2, s0
    b238: eef1 fa10    	vmrs	APSR_nzcv, fpscr
    b23c: dd1d         	ble	0xb27a <af_pdaf_compute_total_weight+0x1c2> @ imm = #0x3a
    b23e: eeb7 2a00    	vmov.f32	s4, #1.000000e+00
    b242: f64c 40e8    	movw	r0, #0xcce8
    b246: ee31 1a40    	vsub.f32	s2, s2, s0
    b24a: 4428         	add	r0, r5
    b24c: eef7 0ac0    	vcvt.f64.f32	d16, s0
    b250: 2100         	movs	r1, #0x0
    b252: ee82 1a01    	vdiv.f32	s2, s4, s2
    b256: eef7 1ac1    	vcvt.f64.f32	d17, s2
    b25a: 2210         	movs	r2, #0x10
    b25c: 4603         	mov	r3, r0
    b25e: edd3 2b00    	vldr	d18, [r3]
    b262: 3a01         	subs	r2, #0x1
    b264: ee72 2be0    	vsub.f64	d18, d18, d16
    b268: ee61 2ba2    	vmul.f64	d18, d17, d18
    b26c: ece3 2b02    	vstmia	r3!, {d18}
    b270: d1f5         	bne	0xb25e <af_pdaf_compute_total_weight+0x1a6> @ imm = #-0x16
    b272: 3101         	adds	r1, #0x1
    b274: 3080         	adds	r0, #0x80
    b276: 290c         	cmp	r1, #0xc
    b278: d1ef         	bne	0xb25a <af_pdaf_compute_total_weight+0x1a2> @ imm = #-0x22
    b27a: 4628         	mov	r0, r5
    b27c: f7fb eef4    	blx	0x7068 <af_metadata_add_pdaf_weights@plt> @ imm = #-0x4218
    b280: f249 3011    	movw	r0, #0x9311
    b284: 5c28         	ldrb	r0, [r5, r0]
    b286: f010 0f02    	tst.w	r0, #0x2
    b28a: d102         	bne	0xb292 <af_pdaf_compute_total_weight+0x1da> @ imm = #0x4
    b28c: b00b         	add	sp, #0x2c
    b28e: e8bd 8ff0    	pop.w	{r4, r5, r6, r7, r8, r9, r10, r11, pc}
    b292: 490a         	ldr	r1, [pc, #0x28]         @ 0xb2bc <af_pdaf_compute_total_weight+0x204>
    b294: 2004         	movs	r0, #0x4
    b296: 4a0a         	ldr	r2, [pc, #0x28]         @ 0xb2c0 <af_pdaf_compute_total_weight+0x208>
    b298: 4479         	add	r1, pc
    b29a: 447a         	add	r2, pc
    b29c: f7fb eddc    	blx	0x6e58 <mot_debug_log@plt> @ imm = #-0x4448
    b2a0: 4a08         	ldr	r2, [pc, #0x20]         @ 0xb2c4 <af_pdaf_compute_total_weight+0x20c>
    b2a2: f64c 40e8    	movw	r0, #0xcce8
    b2a6: 1829         	adds	r1, r5, r0
    b2a8: 447a         	add	r2, pc
    b2aa: b00b         	add	sp, #0x2c
    b2ac: e8bd 4ff0    	pop.w	{r4, r5, r6, r7, r8, r9, r10, r11, lr}
    b2b0: f023 be8a    	b.w	0x2efc8 <__ashldi3+0x8c> @ imm = #0x23d14
    b2b4: 02f9         	lsls	r1, r7, #0xb
    b2b6: 5015         	str	r5, [r2, r0]
    b2b8: 0000         	movs	r0, r0
    b2ba: 0000         	movs	r0, r0
    b2bc: 5c65         	ldrb	r5, [r4, r1]
    b2be: 0002         	movs	r2, r0
    b2c0: 5c80         	ldrb	r0, [r0, r2]
    b2c2: 0002         	movs	r2, r0
    b2c4: 5c8f         	ldrb	r7, [r1, r2]
    b2c6: 0002         	movs	r2, r0
