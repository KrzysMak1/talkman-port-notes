
android-19/vendor/msft/talkman/proprietary/vendor/lib/libSonyIMX230PdafLibrary.so:	file format elf32-littlearm

Disassembly of section .text:

00000be8 <.text>:
     be8: 2008         	movs	r0, #0x8
     bea: e59f         	b	0x72c                   @ imm = #-0x4c2
     bec: 1000         	asrs	r0, r0, #0x20
     bee: e3a0         	b	0x1332 <SonyPdLibGetDefocus+0x642> @ imm = #0x740
     bf0: 2002         	movs	r0, #0x2
     bf2: e08f         	b	0xd14 <SonyPdLibGetDefocus+0x24> @ imm = #0x11e
     bf4: ffe6 eaff    	<unknown>
     bf8: 3408         	adds	r4, #0x8
     bfa: 0000         	movs	r0, r0
     bfc: 0004         	movs	r4, r0
     bfe: e59f         	b	0x740                   @ imm = #-0x4c2
     c00: 0000         	movs	r0, r0
     c02: e08f         	b	0xd24 <SonyPdLibGetDefocus+0x34> @ imm = #0x11e
     c04: ffe5 eaff    	<unknown>
     c08: 33f8         	adds	r3, #0xf8
     c0a: 0000         	movs	r0, r0
     c0c: 0000         	movs	r0, r0
     c0e: 0000         	movs	r0, r0
     c10: b410         	push	{r4}
     c12: edd0 5a0a    	vldr	s11, [r0, #40]
     c16: eeb8 6be5    	vcvt.f64.s32	d6, s11
     c1a: 6983         	ldr	r3, [r0, #0x18]
     c1c: 6802         	ldr	r2, [r0]
     c1e: f853 4021    	ldr.w	r4, [r3, r1, lsl #2]
     c22: ee05 4a90    	vmov	s11, r4
     c26: 69c3         	ldr	r3, [r0, #0x1c]
     c28: eeb8 7be5    	vcvt.f64.s32	d7, s11
     c2c: ee05 2a90    	vmov	s11, r2
     c30: f853 3021    	ldr.w	r3, [r3, r1, lsl #2]
     c34: ee26 6b07    	vmul.f64	d6, d6, d7
     c38: eeb8 7be5    	vcvt.f64.s32	d7, s11
     c3c: ee05 3a90    	vmov	s11, r3
     c40: ee26 6b07    	vmul.f64	d6, d6, d7
     c44: ed9f 7b12    	vldr	d7, [pc, #72]           @ 0xc90 <.text+0xa8>
     c48: ee86 7b07    	vdiv.f64	d7, d6, d7
     c4c: eeb8 6be5    	vcvt.f64.s32	d6, s11
     c50: ee37 7b06    	vadd.f64	d7, d7, d6
     c54: ed9f 6b10    	vldr	d6, [pc, #64]           @ 0xc98 <.text+0xb0>
     c58: eeb4 7bc6    	vcmpe.f64	d7, d6
     c5c: eef1 fa10    	vmrs	APSR_nzcv, fpscr
     c60: d912         	bls	0xc88 <.text+0xa0>      @ imm = #0x24
     c62: ed9f 6b0f    	vldr	d6, [pc, #60]           @ 0xca0 <.text+0xb8>
     c66: eeb4 7bc6    	vcmpe.f64	d7, d6
     c6a: eef1 fa10    	vmrs	APSR_nzcv, fpscr
     c6e: bfa4         	itt	ge
     c70: f64f 70fe    	movwge	r0, #0xfffe
     c74: f6c7 70ff    	movtge	r0, #0x7fff
     c78: db01         	blt	0xc7e <.text+0x96>      @ imm = #0x2
     c7a: bc10         	pop	{r4}
     c7c: 4770         	bx	lr
     c7e: eefd 6bc7    	vcvt.s32.f64	s13, d7
     c82: ee16 0a90    	vmov	r0, s13
     c86: e7f8         	b	0xc7a <.text+0x92>      @ imm = #-0x10
     c88: 2001         	movs	r0, #0x1
     c8a: f2c8 0000    	movt	r0, #0x8000
     c8e: e7f4         	b	0xc7a <.text+0x92>      @ imm = #-0x18
     c90: 0000         	movs	r0, r0
     c92: 0000         	movs	r0, r0
     c94: 0000         	movs	r0, r0
     c96: 40a2         	lsls	r2, r4
     c98: 0000         	movs	r0, r0
     c9a: ffc0 ffff    	<unknown>
     c9e: c1df         	stm	r1!, {r0, r1, r2, r3, r4, r6, r7}
     ca0: 0000         	movs	r0, r0
     ca2: ff80 ffff    	<unknown>
     ca6: 41df         	rors	r7, r3
     ca8: eb01 0141    	add.w	r1, r1, r1, lsl #1
     cac: b510         	push	{r4, lr}
     cae: 0089         	lsls	r1, r1, #0x2
     cb0: 6b42         	ldr	r2, [r0, #0x34]
     cb2: b084         	sub	sp, #0x10
     cb4: 6ac3         	ldr	r3, [r0, #0x2c]
     cb6: 1854         	adds	r4, r2, r1
     cb8: 5852         	ldr	r2, [r2, r1]
     cba: 6860         	ldr	r0, [r4, #0x4]
     cbc: 68a1         	ldr	r1, [r4, #0x8]
     cbe: ac03         	add	r4, sp, #0xc
     cc0: 9400         	str	r4, [sp]
     cc2: f000 fc39    	bl	0x1538 <SonyPdLibGetDefocus+0x848> @ imm = #0x872
     cc6: 9803         	ldr	r0, [sp, #0xc]
     cc8: b004         	add	sp, #0x10
     cca: bd10         	pop	{r4, pc}

00000ccc <SonyPdLibGetVersion>:
     ccc: 2200         	movs	r2, #0x0
     cce: 230b         	movs	r3, #0xb
     cd0: e880 000c    	stm.w	r0, {r2, r3}
     cd4: 4770         	bx	lr
     cd6: bf00         	nop

00000cd8 <SonyPdLibGetImagerRegDataOnPdaf>:
     cd8: b918         	cbnz	r0, 0xce2 <SonyPdLibGetImagerRegDataOnPdaf+0xa> @ imm = #0x6
     cda: 6010         	str	r0, [r2]
     cdc: 6018         	str	r0, [r3]
     cde: 6008         	str	r0, [r1]
     ce0: 4770         	bx	lr
     ce2: 2000         	movs	r0, #0x0
     ce4: 6010         	str	r0, [r2]
     ce6: 6018         	str	r0, [r3]
     ce8: 6008         	str	r0, [r1]
     cea: 4770         	bx	lr
     cec: 0000         	movs	r0, r0
     cee: 0000         	movs	r0, r0
