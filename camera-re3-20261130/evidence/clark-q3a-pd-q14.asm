
android-19/vendor/msft/talkman/proprietary/vendor/lib/libmmcamera2_q3a_core.so:	file format elf32-littlearm

Disassembly of section .text:

0000a898 <af_util_save_pdaf_to_txt_file>:
    a906: f248 70b4    	movw	r0, #0x87b4
    a90a: f8df 90e4    	ldr.w	r9, [pc, #0xe4]         @ 0xa9f0 <af_util_save_pdaf_to_txt_file+0x158>
    a90e: 182f         	adds	r7, r5, r0
    a910: 4d35         	ldr	r5, [pc, #0xd4]         @ 0xa9e8 <af_util_save_pdaf_to_txt_file+0x150>
    a912: 44f8         	add	r8, pc
    a914: f8df a0dc    	ldr.w	r10, [pc, #0xdc]        @ 0xa9f4 <af_util_save_pdaf_to_txt_file+0x15c>
    a918: 44f9         	add	r9, pc
    a91a: ed9f 8a31    	vldr	s16, [pc, #196]         @ 0xa9e0 <af_util_save_pdaf_to_txt_file+0x148>
    a91e: 447d         	add	r5, pc
    a920: ed9f 9a30    	vldr	s18, [pc, #192]         @ 0xa9e4 <af_util_save_pdaf_to_txt_file+0x14c>
    a924: 44fa         	add	r10, pc
    a926: 2600         	movs	r6, #0x0
    a928: ed17 0a01    	vldr	s0, [r7, #-4]
    a92c: eeb8 0ac0    	vcvt.f32.s32	s0, s0
    a930: ed17 1a02    	vldr	s2, [r7, #-8]
    a934: eeb8 1ac1    	vcvt.f32.s32	s2, s2
    a938: 7838         	ldrb	r0, [r7]
    a93a: 9002         	str	r0, [sp, #0x8]
    a93c: 17f0         	asrs	r0, r6, #0x1f
    a93e: eb06 7010    	add.w	r0, r6, r0, lsr #28
    a942: f020 010f    	bic	r1, r0, #0xf
    a946: 1a73         	subs	r3, r6, r1
    a948: 1102         	asrs	r2, r0, #0x4
    a94a: ee20 0a08    	vmul.f32	s0, s0, s16
    a94e: 4620         	mov	r0, r4
    a950: 4629         	mov	r1, r5
    a952: ee21 1a09    	vmul.f32	s2, s2, s18
    a956: eef7 0ac0    	vcvt.f64.f32	d16, s0
    a95a: eef7 1ac1    	vcvt.f64.f32	d17, s2
    a95e: edcd 0b04    	vstr	d16, [sp, #16]
    a962: edcd 1b00    	vstr	d17, [sp]
    a966: f7fc eb50    	blx	0x7008 <fprintf@plt>    @ imm = #-0x3960
    a96a: f1b0 3fff    	cmp.w	r0, #0xffffffff
    a96e: dc05         	bgt	0xa97c <af_util_save_pdaf_to_txt_file+0xe4> @ imm = #0xa
    a970: 2006         	movs	r0, #0x6
    a972: 4641         	mov	r1, r8
    a974: 464a         	mov	r2, r9
    a976: 4653         	mov	r3, r10
    a978: f7fc ea0e    	blx	0x6d98 <__android_log_print@plt> @ imm = #-0x3be4
    a97c: 3601         	adds	r6, #0x1
    a97e: 370c         	adds	r7, #0xc
    a980: 2ec0         	cmp	r6, #0xc0
    a982: d1d1         	bne	0xa928 <af_util_save_pdaf_to_txt_file+0x90> @ imm = #-0x5e
    a984: 4620         	mov	r0, r4
    a986: f7fc eb46    	blx	0x7014 <fclose@plt>     @ imm = #-0x3974
    a98a: e00f         	b	0xa9ac <af_util_save_pdaf_to_txt_file+0x114> @ imm = #0x1e
    a98c: f7fc eb48    	blx	0x7020 <__errno@plt>    @ imm = #-0x3970
    a990: 6800         	ldr	r0, [r0]
    a992: f7fc eb4c    	blx	0x702c <strerror@plt>   @ imm = #-0x3968
    a996: 4918         	ldr	r1, [pc, #0x60]         @ 0xa9f8 <af_util_save_pdaf_to_txt_file+0x160>
    a998: 4a18         	ldr	r2, [pc, #0x60]         @ 0xa9fc <af_util_save_pdaf_to_txt_file+0x164>
    a99a: 4b19         	ldr	r3, [pc, #0x64]         @ 0xaa00 <af_util_save_pdaf_to_txt_file+0x168>
    a99c: 4479         	add	r1, pc
    a99e: 447a         	add	r2, pc
    a9a0: e9cd 6000    	strd	r6, r0, [sp]
    a9a4: 447b         	add	r3, pc
    a9a6: 2006         	movs	r0, #0x6
    a9a8: f7fc e9f6    	blx	0x6d98 <__android_log_print@plt> @ imm = #-0x3c14
    a9ac: 4815         	ldr	r0, [pc, #0x54]         @ 0xaa04 <af_util_save_pdaf_to_txt_file+0x16c>
    a9ae: 9969         	ldr	r1, [sp, #0x1a4]
    a9b0: 4478         	add	r0, pc
    a9b2: 6800         	ldr	r0, [r0]
    a9b4: 6800         	ldr	r0, [r0]
    a9b6: 1a40         	subs	r0, r0, r1
    a9b8: bf02         	ittt	eq
    a9ba: b06a         	addeq	sp, #0x1a8
    a9bc: ecbd 8b04    	vpopeq	{d8, d9}
    a9c0: e8bd 87f0    	popeq.w	{r4, r5, r6, r7, r8, r9, r10, pc}
    a9c4: f7fc ea36    	blx	0x6e34 <__stack_chk_fail@plt> @ imm = #-0x3b94
    a9c8: 51ba         	str	r2, [r7, r6]
    a9ca: 0003         	movs	r3, r0
    a9cc: 6338         	str	r0, [r7, #0x30]
    a9ce: 0002         	movs	r2, r0
    a9d0: 635c         	str	r4, [r3, #0x34]
    a9d2: 0002         	movs	r2, r0
    a9d4: 634e         	str	r6, [r1, #0x34]
    a9d6: 0002         	movs	r2, r0
    a9d8: 633b         	str	r3, [r7, #0x30]
    a9da: 0002         	movs	r2, r0
    a9dc: 6344         	str	r4, [r0, #0x34]
    a9de: 0002         	movs	r2, r0
    a9e0: 0000         	movs	r0, r0
    a9e2: 3880         	subs	r0, #0x80
    a9e4: 0000         	movs	r0, r0
    a9e6: 3d80         	subs	r5, #0x80
