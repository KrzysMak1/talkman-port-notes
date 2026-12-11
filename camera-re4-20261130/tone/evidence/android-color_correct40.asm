
android-19/vendor/msft/talkman/proprietary/vendor/lib/libmmcamera_isp_color_correct40.so:	file format elf32-littlearm



0x3e90–0x3f74
    3e90:      	push.w	{r4, r5, r6, r7, r8, r9, lr}
    3e94:      	mov	r6, r1
    3e96:      	sub	sp, #20
    3e98:      	mov	r5, r2
    3e9a:      	cbz	r0, #2 <color_correct40_trigger_update+0x10>
    3e9c:      	cbz	r1, #0 <color_correct40_trigger_update+0x10>
    3e9e:      	cbnz	r2, #38 <color_correct40_trigger_update+0x38>
    3ea0:      	ldr.w	r1, [pc, #1172]
    3ea4:      	movw	r7, #1259
    3ea8:      	ldr.w	r2, [pc, #1168]
    3eac:      	ldr.w	r3, [pc, #1168]
    3eb0:      	str	r0, [sp, #4]
    3eb2:      	movs	r0, #6
    3eb4:      	str	r7, [sp]
    3eb6:      	str	r6, [sp, #8]
    3eb8:      	str	r5, [sp, #12]
    3eba:      	add	r1, pc
    3ebc:      	add	r2, pc
    3ebe:      	add	r3, pc
    3ec0:      	blx	#-7768 <.plt+0x38>
    3ec4:      	movs	r0, #0
    3ec6:      	b	#1908 <color_correct40_trigger_update+0x7ae>
    3ec8:      	ldr	r7, [r2, #20]
    3eca:      	cbnz	r7, #28 <color_correct40_trigger_update+0x5a>
    3ecc:      	ldr.w	r1, [pc, #1140]
    3ed0:      	movw	r3, #1267
    3ed4:      	stm.w	sp, {r3, r7}
    3ed8:      	ldr.w	r2, [pc, #1132]
    3edc:      	movs	r0, #6
    3ede:      	ldr.w	r3, [pc, #1132]
    3ee2:      	add	r1, pc
    3ee4:      	add	r2, pc
    3ee6:      	add	r3, pc
    3ee8:      	b	#36 <color_correct40_trigger_update+0x80>
    3eea:      	ldr.w	r9, [r7, #4]
    3eee:      	cmp.w	r9, #0
    3ef2:      	bne	#32 <color_correct40_trigger_update+0x86>
    3ef4:      	ldr.w	r1, [pc, #1112]
    3ef8:      	movw	r3, #1273
    3efc:      	stm.w	sp, {r3, r9}
    3f00:      	ldr.w	r2, [pc, #1104]
    3f04:      	movs	r0, #6
    3f06:      	ldr.w	r3, [pc, #1104]
    3f0a:      	add	r1, pc
    3f0c:      	add	r2, pc
    3f0e:      	add	r3, pc
    3f10:      	blx	#-7848 <.plt+0x38>
    3f14:      	b	#-84 <color_correct40_trigger_update+0x34>
    3f16:      	add.w	r8, r1, #16
    3f1a:      	mov	r0, r8
    3f1c:      	blx	#-7488 <.plt+0x1ac>
    3f20:      	movw	r3, #12588
    3f24:      	ldr	r4, [r6, r3]
    3f26:      	cbnz	r4, #38 <color_correct40_trigger_update+0xc0>
    3f28:      	ldr.w	r1, [pc, #1072]
    3f2c:      	movw	r3, #1282
    3f30:      	stm.w	sp, {r3, r4}
    3f34:      	ldr.w	r2, [pc, #1064]
    3f38:      	movs	r0, #6
    3f3a:      	ldr.w	r3, [pc, #1064]
    3f3e:      	add	r1, pc
    3f40:      	add	r2, pc
    3f42:      	add	r3, pc
    3f44:      	blx	#-7900 <.plt+0x38>
    3f48:      	mov	r0, r8
    3f4a:      	blx	#-7520 <.plt+0x1ba>
    3f4e:      	b	#-142 <color_correct40_trigger_update+0x34>
    3f50:      	ldr	r0, [r6, #76]
    3f52:      	movw	r2, #12572
    3f56:      	ldrsb	r1, [r6, r2]
    3f58:      	cbz	r1, #90 <color_correct40_trigger_update+0x126>
    3f5a:      	cbnz	r0, #88 <color_correct40_trigger_update+0x126>
    3f5c:      	strb	r0, [r6, r2]
    3f5e:      	ldr.w	r2, [r6, #136]
    3f62:      	ldrsb.w	r3, [r6, #248]
    3f66:      	cbnz	r2, #36 <color_correct40_trigger_update+0xfe>
    3f68:      	ldr.w	r1, [r6, #132]
    3f6c:      	ldr	r0, [r6, #112]
    3f6e:      	cmp	r1, #10
    3f70:      	bne	#2 <color_correct40_trigger_update+0xe6>
    3f72:      	cmp	r0, #1
