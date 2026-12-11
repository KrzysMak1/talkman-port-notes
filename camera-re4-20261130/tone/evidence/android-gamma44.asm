
android-19/vendor/msft/talkman/proprietary/vendor/lib/libmmcamera_isp_gamma44.so:	file format elf32-littlearm



0x2adc–0x2c20
    2adc:      	push.w	{r4, r5, r6, r7, r8, lr}
    2ae0:      	sub	sp, #16
    2ae2:      	mov	r5, r1
    2ae4:      	cbz	r5, #94 <gamma44_stats_aec_update+0x6a>
    2ae6:      	cbz	r0, #92 <gamma44_stats_aec_update+0x6a>
    2ae8:      	cbz	r2, #90 <gamma44_stats_aec_update+0x6a>
    2aea:      	movw	r0, #12588
    2aee:      	ldr	r7, [r5, r0]
    2af0:      	cbz	r7, #116 <gamma44_stats_aec_update+0x8c>
    2af2:      	ldr	r6, [r2, #20]
    2af4:      	cmp	r6, #0
    2af6:      	beq	#128 <gamma44_stats_aec_update+0x9e>
    2af8:      	add.w	r8, r5, #16
    2afc:      	mov	r0, r8
    2afe:      	blx	#-2076 <.plt+0x172>
    2b02:      	ldrb.w	r1, [r6, #256]
    2b06:      	add.w	r4, r7, #664
    2b0a:      	movw	r0, #16072
    2b0e:      	strb	r1, [r7, r0]
    2b10:      	cbnz	r1, #28 <gamma44_stats_aec_update+0x54>
    2b12:      	ldr	r0, [r5, #28]
    2b14:      	cmp	r0, #0
    2b16:      	beq	#130 <gamma44_stats_aec_update+0xc0>
    2b18:      	movw	r0, #16068
    2b1c:      	ldr	r0, [r7, r0]
    2b1e:      	cmp	r0, #0
    2b20:      	beq	#158 <gamma44_stats_aec_update+0xe6>
    2b22:      	ldr	r3, [r0, #4]
    2b24:      	cmp	r3, #0
    2b26:      	beq	#152 <gamma44_stats_aec_update+0xe6>
    2b28:      	mov	r0, r7
    2b2a:      	mov	r1, r5
    2b2c:      	mov	r2, r6
    2b2e:      	blx	r3
    2b30:      	mov	r0, r4
    2b32:      	mov	r1, r6
    2b34:      	movw	r2, #1420
    2b38:      	blx	#-2028 <.plt+0x1dc>
    2b3c:      	mov	r0, r8
    2b3e:      	blx	#-2104 <.plt+0x196>
    2b42:      	movs	r6, #1
    2b44:      	b	#76 <gamma44_stats_aec_update+0xb8>
    2b46:      	ldr	r7, [pc, #160] <gamma44_stats_aec_update+0x10e>
    2b48:      	movs	r6, #164
    2b4a:      	ldr	r1, [pc, #152] <gamma44_stats_aec_update+0x10a>
    2b4c:      	ldr	r3, [pc, #156] <gamma44_stats_aec_update+0x110>
    2b4e:      	add	r7, pc
    2b50:      	add	r1, pc
    2b52:      	strd	r6, r0, [sp]
    2b56:      	add	r3, pc
    2b58:      	strd	r2, r5, [sp, #8]
    2b5c:      	movs	r0, #6
    2b5e:      	mov	r2, r7
    2b60:      	blx	#-2464 <.plt+0x50>
    2b64:      	movs	r6, #0
    2b66:      	b	#42 <gamma44_stats_aec_update+0xb8>
    2b68:      	ldr	r1, [pc, #168] <gamma44_stats_aec_update+0x138>
    2b6a:      	movs	r6, #0
    2b6c:      	ldr	r2, [pc, #168] <gamma44_stats_aec_update+0x13c>
    2b6e:      	movs	r0, #170
    2b70:      	ldr	r3, [pc, #168] <gamma44_stats_aec_update+0x140>
    2b72:      	add	r1, pc
    2b74:      	add	r2, pc
    2b76:      	add	r3, pc
    2b78:      	b	#14 <gamma44_stats_aec_update+0xae>
    2b7a:      	ldr	r1, [pc, #140] <gamma44_stats_aec_update+0x12e>
    2b7c:      	movs	r6, #0
    2b7e:      	ldr	r2, [pc, #140] <gamma44_stats_aec_update+0x132>
    2b80:      	movs	r0, #176
    2b82:      	ldr	r3, [pc, #140] <gamma44_stats_aec_update+0x136>
    2b84:      	add	r1, pc
    2b86:      	add	r2, pc
    2b88:      	add	r3, pc
    2b8a:      	strd	r0, r6, [sp]
    2b8e:      	movs	r0, #6
    2b90:      	blx	#-2512 <.plt+0x50>
    2b94:      	mov	r0, r6
    2b96:      	add	sp, #16
    2b98:      	pop.w	{r4, r5, r6, r7, r8, pc}
    2b9c:      	ldr	r1, [pc, #92] <gamma44_stats_aec_update+0x120>
    2b9e:      	movs	r0, #0
    2ba0:      	ldr	r2, [pc, #92] <gamma44_stats_aec_update+0x124>
    2ba2:      	movs	r7, #194
    2ba4:      	ldr	r3, [pc, #92] <gamma44_stats_aec_update+0x128>
    2ba6:      	add	r1, pc
    2ba8:      	add	r2, pc
    2baa:      	strd	r7, r0, [sp]
    2bae:      	add	r3, pc
    2bb0:      	movs	r0, #6
    2bb2:      	blx	#-2544 <.plt+0x52>
    2bb6:      	movs	r6, #1
    2bb8:      	mov	r0, r8
    2bba:      	str	r6, [r5, #72]
    2bbc:      	blx	#-2232 <.plt+0x194>
    2bc0:      	b	#-48 <gamma44_stats_aec_update+0xb8>
    2bc2:      	ldr	r1, [pc, #44] <gamma44_stats_aec_update+0x116>
    2bc4:      	movs	r7, #206
    2bc6:      	ldr	r2, [pc, #44] <gamma44_stats_aec_update+0x11a>
    2bc8:      	ldr	r3, [pc, #44] <gamma44_stats_aec_update+0x11c>
    2bca:      	add	r1, pc
    2bcc:      	add	r2, pc
    2bce:      	strd	r7, r0, [sp]
    2bd2:      	add	r3, pc
    2bd4:      	movs	r0, #6
    2bd6:      	blx	#-2580 <.plt+0x52>
    2bda:      	mov	r0, r8
    2bdc:      	blx	#-2264 <.plt+0x194>
    2be0:      	movs	r6, #0
    2be2:      	b	#-82 <gamma44_stats_aec_update+0xb8>
    2be4:      	adds	r4, #104
    2be6:      	movs	r0, r0
    2be8:      	adds	r5, #146
    2bea:      	movs	r0, r0
    2bec:      	adds	r6, #39
    2bee:      	movs	r0, r0
    2bf0:      	adds	r3, #238
    2bf2:      	movs	r0, r0
    2bf4:      	adds	r6, #9
    2bf6:      	movs	r0, r0
    2bf8:      	adds	r5, #171
    2bfa:      	movs	r0, r0
    2bfc:      	adds	r4, #18
    2bfe:      	movs	r0, r0
    2c00:      	adds	r6, #13
    2c02:      	movs	r0, r0
    2c04:      	adds	r5, #207
    2c06:      	movs	r0, r0
    2c08:      	adds	r4, #52
    2c0a:      	movs	r0, r0
    2c0c:      	adds	r6, #16
    2c0e:      	movs	r0, r0
    2c10:      	adds	r5, #245
    2c12:      	movs	r0, r0
    2c14:      	adds	r4, #70
    2c16:      	movs	r0, r0
    2c18:      	adds	r5, #243
    2c1a:      	movs	r0, r0
    2c1c:      	adds	r6, #7
    2c1e:      	movs	r0, r0
