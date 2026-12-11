   2493e:      	movs	r1, r0
   24940:      	movs	r6, #22
   24942:      	movs	r1, r0
   24944:      	movs	r2, #155

0x24cb0–0x24e70
   24cb0:      	sub	sp, #16
   24cb2:      	push.w	{r0, r1, r2, r3, r4, r5, r6, r7, r8, lr}
   24cb6:      	mov	r4, r0
   24cb8:      	add.w	r6, r4, #47360
   24cbc:      	add	r0, sp, #44
   24cbe:      	adds	r6, #128
   24cc0:      	stm.w	r0, {r1, r2, r3}
   24cc4:      	ldr	r5, [sp, #116]
   24cc6:      	mov	r0, r6
   24cc8:      	ldr.w	r8, [sp, #192]
   24ccc:      	blx	#-130528 <.plt+0x74>
   24cd0:      	ldr	r3, [sp, #44]
   24cd2:      	movw	r2, #45432
   24cd6:      	ldrb	r7, [r4, r2]
   24cd8:      	cmp	r3, #1
   24cda:      	bne	#20 <aec_port_update_aec_state+0x42>
   24cdc:      	ldr	r1, [sp, #48]
   24cde:      	cmp	r1, #0
   24ce0:      	beq	#200 <aec_port_update_aec_state+0xfc>
   24ce2:      	movw	r5, #47428
   24ce6:      	ldr	r0, [r4, r5]
   24ce8:      	cmp	r0, #2
   24cea:      	it	eq
   24cec:      	moveq	r3, #0
   24cee:      	strb	r3, [r4, r2]
   24cf0:      	b	#184 <aec_port_update_aec_state+0xfc>
   24cf2:      	cmp	r3, #0
   24cf4:      	bne	#154 <aec_port_update_aec_state+0xe2>
   24cf6:      	cmp	r7, #5
   24cf8:      	bhi	#114 <aec_port_update_aec_state+0xbe>
   24cfa:      	tbb	[pc, r7]
   24cfe:      	lsls	r0, r3, #12
   24d00:      	lsrs	r0, r3, #24
   24d02:      	adds	r2, #24
   24d04:      	movw	r12, #45440
   24d08:      	ldr.w	r3, [r4, r12]
   24d0c:      	cmp	r3, #0
   24d0e:      	bne	#202 <aec_port_update_aec_state+0x12c>
   24d10:      	movw	r2, #45448
   24d14:      	ldr	r1, [r4, r2]
   24d16:      	cbz	r1, #42 <aec_port_update_aec_state+0x94>
   24d18:      	b	#192 <aec_port_update_aec_state+0x12c>
   24d1a:      	movw	r1, #45440
   24d1e:      	ldr	r0, [r4, r1]
   24d20:      	cbnz	r0, #48 <aec_port_update_aec_state+0xa4>
   24d22:      	movw	r2, #45448
   24d26:      	ldr	r3, [r4, r2]
   24d28:      	cmp	r3, #0
   24d2a:      	beq	#158 <aec_port_update_aec_state+0x11c>
   24d2c:      	b	#36 <aec_port_update_aec_state+0xa4>
   24d2e:      	movw	r0, #45440
   24d32:      	ldr	r3, [r4, r0]
   24d34:      	cmp	r3, #0
   24d36:      	bne	#162 <aec_port_update_aec_state+0x12c>
   24d38:      	movw	r2, #45448
   24d3c:      	ldr	r1, [r4, r2]
   24d3e:      	cmp	r1, #0
   24d40:      	beq	#156 <aec_port_update_aec_state+0x130>
   24d42:      	b	#150 <aec_port_update_aec_state+0x12c>
   24d44:      	cbz	r5, #12 <aec_port_update_aec_state+0xa4>
   24d46:      	movw	r0, #45432
   24d4a:      	cmp.w	r8, #0
   24d4e:      	beq	#134 <aec_port_update_aec_state+0x128>
   24d50:      	movs	r5, #4
   24d52:      	strb	r5, [r4, r0]
   24d54:      	movw	lr, #45452
   24d58:      	ldr.w	r3, [r4, lr]
   24d5c:      	cmp	r3, #1
   24d5e:      	bne	#74 <aec_port_update_aec_state+0xfc>
   24d60:      	b	#94 <aec_port_update_aec_state+0x112>
   24d62:      	movw	r1, #45452
   24d66:      	ldr	r0, [r4, r1]
   24d68:      	cmp	r0, #1
   24d6a:      	bne	#198 <aec_port_update_aec_state+0x184>
   24d6c:      	b	#124 <aec_port_update_aec_state+0x13c>
   24d6e:      	ldr	r3, [pc, #264] <aec_port_update_aec_state+0x1ca>
   24d70:      	movw	r5, #45436
   24d74:      	ldr	r1, [pc, #260] <aec_port_update_aec_state+0x1cc>
   24d76:      	movw	r2, #930
   24d7a:      	add	r3, pc
   24d7c:      	ldr	r0, [r4, r5]
   24d7e:      	stm.w	sp, {r2, r3}
   24d82:      	ldr	r2, [pc, #252] <aec_port_update_aec_state+0x1d2>
   24d84:      	str	r0, [sp, #8]
   24d86:      	movs	r0, #6
   24d88:      	add	r1, pc
   24d8a:      	add	r2, pc
   24d8c:      	blx	#-130696 <.plt+0x8c>
   24d90:      	b	#24 <aec_port_update_aec_state+0xfc>
   24d92:      	ldr	r3, [pc, #240] <aec_port_update_aec_state+0x1d6>
   24d94:      	movw	r2, #935
   24d98:      	ldr	r1, [pc, #236] <aec_port_update_aec_state+0x1d8>
   24d9a:      	movs	r0, #6
   24d9c:      	add	r3, pc
   24d9e:      	stm.w	sp, {r2, r3}
   24da2:      	ldr	r2, [pc, #232] <aec_port_update_aec_state+0x1de>
   24da4:      	add	r1, pc
   24da6:      	add	r2, pc
   24da8:      	blx	#-130724 <.plt+0x8c>
   24dac:      	movw	r8, #45436
   24db0:      	mov	r0, r6
   24db2:      	str.w	r7, [r4, r8]
   24db6:      	add	sp, #16
   24db8:      	pop.w	{r4, r5, r6, r7, r8, lr}
   24dbc:      	add	sp, #16
   24dbe:      	b.w	#37322 <__ashldi3+0x5c>
   24dc2:      	movw	r1, #45432
   24dc6:      	movs	r2, #5
   24dc8:      	strb	r2, [r4, r1]
   24dca:      	b	#-34 <aec_port_update_aec_state+0xfc>
   24dcc:      	movw	r0, #45432
   24dd0:      	cmp	r5, #0
   24dd2:      	bne	#-140 <aec_port_update_aec_state+0x9a>
   24dd4:      	movs	r5, #1
   24dd6:      	b	#-136 <aec_port_update_aec_state+0xa2>
   24dd8:      	movs	r5, #2
   24dda:      	b	#-140 <aec_port_update_aec_state+0xa2>
   24ddc:      	movs	r5, #3
   24dde:      	b	#4 <aec_port_update_aec_state+0x136>
   24de0:      	cmp	r5, #0
   24de2:      	bne	#-146 <aec_port_update_aec_state+0xa4>
   24de4:      	movs	r5, #1
   24de6:      	movw	r0, #45432
   24dea:      	b	#-156 <aec_port_update_aec_state+0xa2>
   24dec:      	ldr	r5, [pc, #160] <aec_port_update_aec_state+0x1e0>
   24dee:      	ldr	r3, [pc, #164] <aec_port_update_aec_state+0x1e6>
   24df0:      	add	r5, pc
   24df2:      	ldr	r5, [r5]
   24df4:      	add	r3, pc
   24df6:      	ldr	r3, [r3]
   24df8:      	ldr	r0, [r5]
   24dfa:      	ldr	r2, [r3]
   24dfc:      	and	lr, r2, #3
   24e00:      	cmp	r0, lr
   24e02:      	bls	#2 <aec_port_update_aec_state+0x158>
   24e04:      	ldr	r5, [r5]
   24e06:      	b	#4 <aec_port_update_aec_state+0x15e>
   24e08:      	ldr	r1, [r3]
   24e0a:      	and	r5, r1, #3
   24e0e:      	cmp	r5, #1
   24e10:      	ite	ls
   24e12:      	movls	r5, #0
   24e14:      	movhi	r5, #1
   24e16:      	cbz	r5, #60 <aec_port_update_aec_state+0x1a6>
   24e18:      	ldr	r3, [pc, #124] <aec_port_update_aec_state+0x1e8>
   24e1a:      	movw	r2, #902
   24e1e:      	ldr	r1, [pc, #124] <aec_port_update_aec_state+0x1ee>
   24e20:      	movs	r0, #6
   24e22:      	add	r3, pc
   24e24:      	stm.w	sp, {r2, r3}
   24e28:      	ldr	r2, [pc, #116] <aec_port_update_aec_state+0x1f0>
   24e2a:      	add	r1, pc
   24e2c:      	add	r2, pc
   24e2e:      	blx	#-130856 <.plt+0x8e>
   24e32:      	b	#32 <aec_port_update_aec_state+0x1a6>
   24e34:      	movw	r2, #45440
   24e38:      	ldr	r3, [r4, r2]
   24e3a:      	cbnz	r3, #36 <aec_port_update_aec_state+0x1b2>
   24e3c:      	movw	r1, #45448
   24e40:      	ldr	r0, [r4, r1]
   24e42:      	cbnz	r0, #28 <aec_port_update_aec_state+0x1b2>
   24e44:      	cbz	r5, #34 <aec_port_update_aec_state+0x1ba>
   24e46:      	cmp.w	r8, #0
   24e4a:      	beq	#24 <aec_port_update_aec_state+0x1b6>
   24e4c:      	movs	r1, #4
   24e4e:      	movw	r12, #45432
   24e52:      	strb.w	r1, [r4, r12]
   24e56:      	movw	r8, #45460
   24e5a:      	movs	r0, #0
   24e5c:      	str.w	r0, [r4, r8]
   24e60:      	b	#-184 <aec_port_update_aec_state+0xfc>
   24e62:      	movs	r1, #3
   24e64:      	b	#-26 <aec_port_update_aec_state+0x19e>
   24e66:      	movs	r1, #2
   24e68:      	b	#-30 <aec_port_update_aec_state+0x19e>
   24e6a:      	movw	r5, #45460
   24e6e:      	ldr	r2, [r4, r5]

0x25108–0x25156
   25108:      	cmp	r3, #0
   2510a:      	beq	#188 <aec_port_update_aec_state+0x51a>
   2510c:      	ldr	r3, [pc, #556] <aec_port_update_aec_state+0x68c>
   2510e:      	movw	r1, #773
   25112:      	movw	r0, #47460
   25116:      	movw	lr, #45432
   2511a:      	add	r3, pc
   2511c:      	stm.w	sp, {r1, r3}
   25120:      	ldr.w	r1, [r4, #160]
   25124:      	str	r1, [sp, #8]
   25126:      	ldr	r1, [r5, r0]
   25128:      	str	r1, [sp, #12]
   2512a:      	vldr	s2, [r4, #4]
   2512e:      	vcvt.f64.f32	d2, s2
   25132:      	vstr	d2, [sp, #16]
   25136:      	ldr	r0, [r4, #8]
   25138:      	str	r0, [sp, #24]
   2513a:      	ldr	r1, [r4, #52]
   2513c:      	str	r1, [sp, #28]
   2513e:      	ldr	r0, [r4, #48]
   25140:      	str	r2, [sp, #36]
   25142:      	str	r0, [sp, #32]
   25144:      	movs	r0, #6
   25146:      	ldrb.w	r2, [r5, lr]
   2514a:      	ldr	r1, [pc, #500] <aec_port_update_aec_state+0x692>
   2514c:      	str	r2, [sp, #40]
   2514e:      	ldr	r2, [pc, #500] <aec_port_update_aec_state+0x696>
   25150:      	add	r1, pc
   25152:      	add	r2, pc
   25154:      	b	#110 <aec_port_update_aec_state+0x516>

Format z pliku 0x36b7f:
%s:%d  %s:sof:%d capt:%d real_gain:%f linecnt:%d exp_idx:%d cur_luma:%d est_state:%d aec_state:%d
