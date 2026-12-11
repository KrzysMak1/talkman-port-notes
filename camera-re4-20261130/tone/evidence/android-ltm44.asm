
android-19/vendor/msft/talkman/proprietary/vendor/lib/libmmcamera_isp_ltm44.so:	file format elf32-littlearm



0x2ad8–0x2bf0
    2ad8:      	push.w	{r4, r5, r6, r7, r8, r9, lr}
    2adc:      	sub	sp, #4
    2ade:      	vpush	{d8}
    2ae2:      	sub	sp, #8
    2ae4:      	mov	r4, r1
    2ae6:      	cmp	r0, #0
    2ae8:      	beq.w	#258 <ltm44_stats_aec_update+0x116>
    2aec:      	cmp	r4, #0
    2aee:      	beq.w	#270 <ltm44_stats_aec_update+0x128>
    2af2:      	cmp	r2, #0
    2af4:      	beq.w	#282 <ltm44_stats_aec_update+0x13a>
    2af8:      	movw	r0, #12588
    2afc:      	ldr	r6, [r4, r0]
    2afe:      	cmp	r6, #0
    2b00:      	beq.w	#288 <ltm44_stats_aec_update+0x14c>
    2b04:      	ldr	r0, [r4, #80]
    2b06:      	cmp	r0, #0
    2b08:      	beq.w	#364 <ltm44_stats_aec_update+0x1a0>
    2b0c:      	ldr	r7, [r2, #20]
    2b0e:      	cmp	r7, #0
    2b10:      	beq.w	#290 <ltm44_stats_aec_update+0x15e>
    2b14:      	ldr	r5, [r4, #28]
    2b16:      	cmp	r5, #0
    2b18:      	beq.w	#320 <ltm44_stats_aec_update+0x184>
    2b1c:      	add.w	r9, r4, #16
    2b20:      	mov	r0, r9
    2b22:      	blx	#-4608 <.plt+0x1ae>
    2b26:      	movw	r0, #26904
    2b2a:      	movw	r1, #26908
    2b2e:      	ldrb	r0, [r5, r0]
    2b30:      	add	r1, r5
    2b32:      	mov	r2, r7
    2b34:      	blx	#-4508 <.plt+0x224>
    2b38:      	vmov.f32	s16, #1.000000e+00
    2b3c:      	vmov	s0, r0
    2b40:      	vcmpe.f32	s0, s16
    2b44:      	vmrs	APSR_nzcv, fpscr
    2b48:      	bgt	#16 <ltm44_stats_aec_update+0x84>
    2b4a:      	vcmpe.f32	s0, #0
    2b4e:      	vmrs	APSR_nzcv, fpscr
    2b52:      	vmov.f32	s16, s0
    2b56:      	it	mi
    2b58:      	vldrmi	s16, [pc, #332]
    2b5c:      	ldr	r0, [r4, #92]
    2b5e:      	cmp	r0, #0
    2b60:      	beq	#130 <ltm44_stats_aec_update+0x10e>
    2b62:      	movw	r0, #13048
    2b66:      	ldr	r0, [r6, r0]
    2b68:      	cbnz	r0, #122 <ltm44_stats_aec_update+0x10e>
    2b6a:      	movw	r0, #12964
    2b6e:      	add.w	r8, r6, r0
    2b72:      	vldr	d16, [pc, #300]
    2b76:      	vldr	s0, [r8]
    2b7a:      	vsub.f32	s0, s16, s0
    2b7e:      	vabs.f32	s0, s0
    2b82:      	vcvt.f64.f32	d17, s0
    2b86:      	vcmpe.f64	d17, d16
    2b8a:      	vmrs	APSR_nzcv, fpscr
    2b8e:      	bpl	#10 <ltm44_stats_aec_update+0xc4>
    2b90:      	movs	r0, #1
    2b92:      	mov	r1, r6
    2b94:      	str	r0, [r4, #72]
    2b96:      	mov	r0, r4
    2b98:      	blx	#-4596 <.plt+0x230>
    2b9c:      	ldr.w	r0, [r7, #160]
    2ba0:      	cbz	r0, #8 <ltm44_stats_aec_update+0xd4>
    2ba2:      	movw	r1, #10932
    2ba6:      	ldr	r1, [r6, r1]
    2ba8:      	cmp	r1, r0
    2baa:      	beq	#56 <ltm44_stats_aec_update+0x10e>
    2bac:      	movw	r0, #10772
    2bb0:      	mov	r1, r7
    2bb2:      	add	r0, r6
    2bb4:      	movw	r2, #1420
    2bb8:      	blx	#-4616 <.plt+0x23c>
    2bbc:      	movw	r0, #10764
    2bc0:      	ldr	r0, [r6, r0]
    2bc2:      	cbz	r0, #12 <ltm44_stats_aec_update+0xfa>
    2bc4:      	ldr	r2, [r0]
    2bc6:      	cbz	r2, #8 <ltm44_stats_aec_update+0xfa>
    2bc8:      	mov	r0, r4
    2bca:      	mov	r1, r6
    2bcc:      	blx	r2
    2bce:      	cmp	r0, #0
    2bd0:      	beq	#168 <ltm44_stats_aec_update+0x1a4>
    2bd2:      	mov	r0, r6
    2bd4:      	mov	r1, r4
    2bd6:      	blx	#-4632 <.plt+0x24a>
    2bda:      	cmp	r0, #1
    2bdc:      	itt	eq
    2bde:      	moveq	r0, #1
    2be0:      	streq	r0, [r4, #72]
    2be2:      	vstr	s16, [r8]
    2be6:      	mov	r0, r9
    2be8:      	blx	#-4772 <.plt+0x1d0>
    2bec:      	b	#136 <ltm44_stats_aec_update+0x1a0>
    2bee:      	ldr	r1, [pc, #260] <ltm44_stats_aec_update+0x21e>

0x2f5c–0x3100
    2f5c:      	push	{r4, lr}
    2f5e:      	sub	sp, #8
    2f60:      	mov	r12, r0
    2f62:      	cmp.w	r12, #0
    2f66:      	beq.w	#316 <ltm44_adjust_curve_strength+0x14a>
    2f6a:      	cmp	r1, #0
    2f6c:      	beq.w	#328 <ltm44_adjust_curve_strength+0x15c>
    2f70:      	ldr	r0, [r1, #92]
    2f72:      	cmp	r0, #0
    2f74:      	beq.w	#366 <ltm44_adjust_curve_strength+0x18a>
    2f78:      	movw	lr, #12976
    2f7c:      	movw	r2, #10824
    2f80:      	movw	r4, #13028
    2f84:      	ldr.w	r0, [r12, lr]
    2f88:      	ldr.w	r3, [r12, r2]
    2f8c:      	add	r4, r12
    2f8e:      	subs	r2, r3, r0
    2f90:      	vldr	s0, [r4]
    2f94:      	it	mi
    2f96:      	rsbmi	r2, r2, #0
    2f98:      	vmov	s2, r2
    2f9c:      	movw	r2, #13020
    2fa0:      	add	r2, r12
    2fa2:      	vcvt.f32.s32	s2, s2
    2fa6:      	vcvt.f32.s32	s4, s0
    2faa:      	vldr	s0, [r2]
    2fae:      	movw	r2, #13016
    2fb2:      	vcvt.f32.s32	s6, s0
    2fb6:      	add	r2, r12
    2fb8:      	vldr	s0, [pc, #304]
    2fbc:      	vcmpe.f32	s2, s4
    2fc0:      	vmrs	APSR_nzcv, fpscr
    2fc4:      	vmul.f32	s6, s6, s0
    2fc8:      	it	gt
    2fca:      	vmovgt.f32	s2, s4
    2fce:      	vldr	s8, [r2]
    2fd2:      	movw	r2, #13024
    2fd6:      	add	r2, r12
    2fd8:      	vcvt.f32.s32	s8, s8
    2fdc:      	vldr	s10, [r2]
    2fe0:      	vcvt.s32.f32	s2, s2
    2fe4:      	movw	r2, #10776
    2fe8:      	add	r2, r12
    2fea:      	vcvt.f32.s32	s10, s10
    2fee:      	vmul.f32	s8, s8, s0
    2ff2:      	vcvt.f32.s32	s2, s2
    2ff6:      	vldr	s12, [r2]
    2ffa:      	movw	r2, #13012
    2ffe:      	vcmpe.f32	s12, s6
    3002:      	add	r2, r12
    3004:      	vmrs	APSR_nzcv, fpscr
    3008:      	vcmpe.f32	s2, s10
    300c:      	it	gt
    300e:      	vmovgt.f32	s12, s6
    3012:      	vmrs	APSR_nzcv, fpscr
    3016:      	vcmpe.f32	s12, s8
    301a:      	it	mi
    301c:      	vmovmi.f32	s2, s10
    3020:      	vmrs	APSR_nzcv, fpscr
    3024:      	vsub.f32	s10, s4, s10
    3028:      	it	mi
    302a:      	vmovmi.f32	s12, s8
    302e:      	vcvt.s32.f32	s2, s2
    3032:      	vsub.f32	s8, s6, s8
    3036:      	vsub.f32	s6, s6, s12
    303a:      	vcvt.f32.s32	s2, s2
    303e:      	vdiv.f32	s8, s6, s8
    3042:      	vsub.f32	s2, s4, s2
    3046:      	vldr	s4, [r2]
    304a:      	movw	r2, #12972
    304e:      	vcvt.f32.s32	s4, s4
    3052:      	vdiv.f32	s2, s2, s10
    3056:      	vcmpe.f32	s8, s2
    305a:      	vmrs	APSR_nzcv, fpscr
    305e:      	vmov.f32	s6, s2
    3062:      	it	mi
    3064:      	vmovmi.f32	s6, s8
    3068:      	str.w	r3, [r12, lr]
    306c:      	str.w	r0, [r12, r2]
    3070:      	movw	r0, #10764
    3074:      	ldr.w	r0, [r12, r0]
    3078:      	cbz	r0, #80 <ltm44_adjust_curve_strength+0x170>
    307a:      	ldr	r2, [r0, #4]
    307c:      	cbz	r2, #76 <ltm44_adjust_curve_strength+0x170>
    307e:      	vmul.f32	s2, s4, s2
    3082:      	mov	r4, r2
    3084:      	vmul.f32	s4, s4, s6
    3088:      	mov	r0, r1
    308a:      	mov	r1, r12
    308c:      	mov	r12, r4
    308e:      	vmul.f32	s2, s2, s0
    3092:      	vmul.f32	s0, s4, s0
    3096:      	vmov	r3, s2
    309a:      	vmov	r2, s0
    309e:      	add	sp, #8
    30a0:      	pop.w	{r4, lr}
    30a4:      	bx	r12
    30a6:      	ldr	r1, [pc, #96] <ltm44_adjust_curve_strength+0x1ae>
    30a8:      	movw	r0, #1609
    30ac:      	ldr	r2, [pc, #92] <ltm44_adjust_curve_strength+0x1b0>
    30ae:      	ldr	r3, [pc, #96] <ltm44_adjust_curve_strength+0x1b6>
    30b0:      	add	r1, pc
    30b2:      	add	r2, pc
    30b4:      	add	r3, pc
    30b6:      	b	#14 <ltm44_adjust_curve_strength+0x16c>
    30b8:      	ldr	r1, [pc, #64] <ltm44_adjust_curve_strength+0x1a0>
    30ba:      	movw	r0, #1610
    30be:      	ldr	r2, [pc, #64] <ltm44_adjust_curve_strength+0x1a6>
    30c0:      	ldr	r3, [pc, #64] <ltm44_adjust_curve_strength+0x1a8>
    30c2:      	add	r1, pc
    30c4:      	add	r2, pc
    30c6:      	add	r3, pc
    30c8:      	str	r0, [sp]
    30ca:      	b	#18 <ltm44_adjust_curve_strength+0x184>
    30cc:      	ldr	r1, [pc, #32] <ltm44_adjust_curve_strength+0x194>
    30ce:      	mov.w	r4, #1752
    30d2:      	ldr	r2, [pc, #32] <ltm44_adjust_curve_strength+0x19a>
    30d4:      	ldr	r3, [pc, #32] <ltm44_adjust_curve_strength+0x19c>
    30d6:      	add	r1, pc
    30d8:      	add	r2, pc
    30da:      	strd	r4, r0, [sp]
    30de:      	add	r3, pc
    30e0:      	movs	r0, #6
    30e2:      	blx	#-6428 <.plt+0x52>
    30e6:      	movs	r0, #0
    30e8:      	add	sp, #8
    30ea:      	pop	{r4, pc}
    30ec:      	movs	r0, r0
    30ee:      	subs	r3, #128
    30f0:      	subs	r0, #130
    30f2:      	movs	r0, r0
    30f4:      	subs	r5, #35
    30f6:      	movs	r0, r0
    30f8:      	subs	r5, #1
    30fa:      	movs	r0, r0
    30fc:      	subs	r0, #150
    30fe:      	movs	r0, r0

0x3594–0x3666
    3594:      	push.w	{r4, r5, r6, r7, r8, r9, r10, lr}
    3598:      	sub	sp, #8
    359a:      	mov	r5, r1
    359c:      	mov	r8, r0
    359e:      	ldrd	r2, r1, [r5, #72]
    35a2:      	movw	r0, #10768
    35a6:      	ldrb	r0, [r5, r0]
    35a8:      	movs	r3, #0
    35aa:      	cmp	r2, #5
    35ac:      	it	hi
    35ae:      	movhi	r3, #1
    35b0:      	cmp	r1, #0
    35b2:      	ite	ne
    35b4:      	movne	r1, #1
    35b6:      	moveq	r1, r3
    35b8:      	mov.w	r10, #42
    35bc:      	cmp	r0, #1
    35be:      	mov.w	r9, #38
    35c2:      	mov.w	r6, #36
    35c6:      	mov.w	r4, #34
    35ca:      	mov.w	r7, #32
    35ce:      	it	eq
    35d0:      	moveq.w	r10, #43
    35d4:      	it	eq
    35d6:      	moveq.w	r9, #39
    35da:      	it	eq
    35dc:      	moveq	r6, #37
    35de:      	cmp	r0, #1
    35e0:      	it	eq
    35e2:      	moveq	r4, #35
    35e4:      	it	eq
    35e6:      	moveq	r7, #33
    35e8:      	cbnz	r1, #82 <write_lut_to_dmi+0xaa>
    35ea:      	movs	r1, #40
    35ec:      	add.w	r2, r5, #1104
    35f0:      	cmp	r0, #1
    35f2:      	it	eq
    35f4:      	moveq	r1, #41
    35f6:      	mov	r0, r8
    35f8:      	mov.w	r3, #256
    35fc:      	blx	#-7196 <.plt+0x26c>
    3600:      	cmp	r0, #0
    3602:      	beq	#130 <write_lut_to_dmi+0xf4>
    3604:      	add.w	r2, r5, #336
    3608:      	mov	r0, r8
    360a:      	mov	r1, r4
    360c:      	mov.w	r3, #256
    3610:      	blx	#-7216 <.plt+0x26c>
    3614:      	cmp	r0, #0
    3616:      	beq	#128 <write_lut_to_dmi+0x106>
    3618:      	add.w	r2, r5, #848
    361c:      	mov	r0, r8
    361e:      	mov	r1, r6
    3620:      	mov.w	r3, #256
    3624:      	blx	#-7236 <.plt+0x26c>
    3628:      	cmp	r0, #0
    362a:      	beq	#126 <write_lut_to_dmi+0x118>
    362c:      	add.w	r2, r5, #1360
    3630:      	mov	r0, r8
    3632:      	mov	r1, r10
    3634:      	movs	r3, #72
    3636:      	blx	#-7252 <.plt+0x26e>
    363a:      	cmp	r0, #0
    363c:      	beq	#126 <write_lut_to_dmi+0x12a>
    363e:      	add.w	r2, r5, #80
    3642:      	mov	r0, r8
    3644:      	mov	r1, r7
    3646:      	mov.w	r3, #256
    364a:      	blx	#-7272 <.plt+0x26e>
    364e:      	cbz	r0, #36 <write_lut_to_dmi+0xe2>
    3650:      	add.w	r2, r5, #592
    3654:      	mov	r0, r8
    3656:      	mov	r1, r9
    3658:      	mov.w	r3, #256
    365c:      	blx	#-7292 <.plt+0x26c>
    3660:      	cmp	r0, #0
    3662:      	bne	#136 <write_lut_to_dmi+0x15a>
    3664:      	ldr	r1, [pc, #144] <write_lut_to_dmi+0x164>

0x3c26–0x3c5c
    3c26:      	ldr	r0, [r7, #80]
    3c28:      	cmp	r0, #0
    3c2a:      	beq.w	#642 <ltm44_trigger_update+0x334>
    3c2e:      	ldr	r0, [r7, #76]
    3c30:      	cbz	r0, #2 <ltm44_trigger_update+0xba>
    3c32:      	movs	r0, #0
    3c34:      	str	r0, [r7, #76]
    3c36:      	ldr	r0, [r7, #72]
    3c38:      	cmp	r0, #1
    3c3a:      	bne.w	#432 <ltm44_trigger_update+0x272>
    3c3e:      	ldr	r0, [r7, #92]
    3c40:      	cmp	r0, #1
    3c42:      	beq	#204 <ltm44_trigger_update+0x196>
    3c44:      	cmp	r0, #0
    3c46:      	bne.w	#420 <ltm44_trigger_update+0x272>
    3c4a:      	ldr	r0, [r7, #80]
    3c4c:      	cmp	r0, #1
    3c4e:      	bne.w	#412 <ltm44_trigger_update+0x272>
    3c52:      	mov	r0, r7
    3c54:      	mov	r1, r4
    3c56:      	bl	#750 <ltm44_trigger_update+0x3cc>
    3c5a:      	cmp	r0, #0

0x3dc6–0x3de0
    3dc6:      	ldr	r0, [r7, #80]
    3dc8:      	cmp	r0, #1
    3dca:      	bne	#32 <ltm44_trigger_update+0x272>
    3dcc:      	mov	r0, r7
    3dce:      	mov	r1, r4
    3dd0:      	bl	#372 <ltm44_trigger_update+0x3cc>
    3dd4:      	cbnz	r0, #22 <ltm44_trigger_update+0x272>
    3dd6:      	ldr	r1, [pc, #236] <ltm44_trigger_update+0x34a>
    3dd8:      	movw	r0, #2493
    3ddc:      	ldr	r2, [pc, #232] <ltm44_trigger_update+0x34c>
    3dde:      	ldr	r3, [pc, #236] <ltm44_trigger_update+0x352>

0x4172–0x419a
    4172:      	mov	r0, r9
    4174:      	mov	r1, r4
    4176:      	blx	#-10240 <.plt+0x202>
    417a:      	cbz	r0, #30 <ltm44_trigger_update+0x620>
    417c:      	add.w	r1, r7, r10
    4180:      	ldrb	r2, [r1]
    4182:      	cmp	r2, #0
    4184:      	it	eq
    4186:      	moveq	r6, #1
    4188:      	strb	r6, [r1]
    418a:      	mov	r6, r0
    418c:      	ldrd	r1, r2, [r7, #72]
    4190:      	orrs	r1, r2
    4192:      	itt	ne
    4194:      	movne	r1, #0
    4196:      	strne.w	r1, [r9, #72]

0x4bbc–0x4c46
    4bbc:      	push.w	{r4, r5, r6, r7, r8, r9, lr}
    4bc0:      	sub	sp, #4
    4bc2:      	cmp	r1, #0
    4bc4:      	beq	#128 <load_default_tables+0x8c>
    4bc6:      	ldr	r0, [pc, #160] <load_default_tables+0xae>
    4bc8:      	add.w	r12, r1, #12928
    4bcc:      	ldr	r3, [pc, #156] <load_default_tables+0xb0>
    4bce:      	movs	r2, #0
    4bd0:      	ldr	r4, [pc, #156] <load_default_tables+0xb4>
    4bd2:      	add	r0, pc
    4bd4:      	ldr	r5, [pc, #156] <load_default_tables+0xb8>
    4bd6:      	add	r3, pc
    4bd8:      	ldr	r6, [pc, #156] <load_default_tables+0xbc>
    4bda:      	add	r4, pc
    4bdc:      	add	r5, pc
    4bde:      	ldr.w	lr, [r0]
    4be2:      	add	r6, pc
    4be4:      	ldr	r0, [r3]
    4be6:      	ldr	r3, [r4]
    4be8:      	ldr	r4, [r5]
    4bea:      	ldr	r5, [r6]
    4bec:      	ldr	r6, [pc, #144] <load_default_tables+0xc4>
    4bee:      	add	r6, pc
    4bf0:      	ldr.w	r8, [r6]
    4bf4:      	ldr	r6, [pc, #132] <load_default_tables+0xc0>
    4bf6:      	add	r6, pc
    4bf8:      	ldr.w	r9, [r6]
    4bfc:      	add.w	r6, r1, r2, lsl #2
    4c00:      	ldr.w	r7, [lr, r2, lsl #2]
    4c04:      	cmp	r2, #17
    4c06:      	str	r7, [r6, #80]
    4c08:      	ldr.w	r7, [r3, r2, lsl #2]
    4c0c:      	str.w	r7, [r6, #336]
    4c10:      	ldr.w	r7, [r0, r2, lsl #2]
    4c14:      	str.w	r7, [r6, #848]
    4c18:      	ldr.w	r7, [r4, r2, lsl #2]
    4c1c:      	str.w	r7, [r6, #592]
    4c20:      	ldr.w	r7, [r5, r2, lsl #2]
    4c24:      	str.w	r7, [r6, #1104]
    4c28:      	bgt	#18 <load_default_tables+0x82>
    4c2a:      	ldr.w	r7, [r12]
    4c2e:      	cmp	r7, #0
    4c30:      	ite	eq
    4c32:      	ldreq.w	r7, [r8, r2, lsl #2]
    4c36:      	ldrne.w	r7, [r9, r2, lsl #2]
    4c3a:      	str.w	r7, [r6, #1360]
    4c3e:      	adds	r2, #1
    4c40:      	cmp	r2, #64
    4c42:      	bne	#-74 <load_default_tables+0x40>
    4c44:      	movs	r0, #1
