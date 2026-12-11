000029a0: push.w       {r4, r5, r6, r7, r8, sb, sl, fp, lr}
000029a4: sub          sp, #4
000029a6: vpush        {d8, d9}
000029aa: sub          sp, #8
000029ac: mov          r6, r0
000029ae: movs         r0, #0x14
000029b0: mov          sb, r3
000029b2: mov          r8, r2
000029b4: mov          sl, r1
000029b6: blx          #0x138c
000029ba: mov          r4, r0
000029bc: cbz          r4, #0x2a28
000029be: vmov.i32     q4, #0
000029c2: mov          r0, r4
000029c4: movs         r7, #0
000029c6: vst1.32      {d8, d9}, [r0]!
000029ca: str          r7, [r0]
000029cc: movs         r0, #0x10
000029ce: blx          #0x138c
000029d2: mov          r5, r0
000029d4: cbz          r5, #0x2a46
000029d6: movw         r0, #0xc04
000029da: vst1.32      {d8, d9}, [r5]
000029de: blx          #0x138c
000029e2: mov          r7, r0
000029e4: cbz          r7, #0x2a62
000029e6: mov          r0, r7
000029e8: mov          r1, r6
000029ea: movw         r2, #0xc04
000029ee: ldr.w        fp, [sp, #0x40]
000029f2: blx          #0x1350
000029f6: movs         r0, #1
000029f8: str          r7, [r4, #4]
000029fa: strh.w       sl, [r4, #2]
000029fe: mov          r1, r4
00002a00: str          r5, [r4, #8]
00002a02: strh         r0, [r4]
00002a04: lsl.w        r0, fp, #2
00002a08: strd         sb, r8, [r5]
00002a0c: ldr.w        r8, [sp, #0x48]
00002a10: str          r0, [r5, #8]
00002a12: ldr          r0, [sp, #0x44]
00002a14: str          r0, [r5, #0xc]
00002a16: mov          r0, r8
00002a18: blx          #0x13a4
00002a1c: mov          r6, r0
00002a1e: cbz          r6, #0x2a80
00002a20: movs         r0, #0
00002a22: str.w        r0, [r8, #0x48]
00002a26: b            #0x2aac
00002a28: ldr          r1, [pc, #0xb4] ; 0x2584
00002a2a: movs         r6, #0
00002a2c: ldr          r2, [pc, #0xb4] ; 0x298f
00002a2e: movw         r0, #0x569
00002a32: ldr          r3, [pc, #0xb4] ; 0x29a5
00002a34: add          r1, pc
00002a36: add          r2, pc
00002a38: strd         r0, r6, [sp]
00002a3c: add          r3, pc
00002a3e: movs         r0, #6
00002a40: blx          #0x11c4
00002a44: b            #0x2aac
00002a46: ldr          r1, [pc, #0x8c] ; 0x2568
00002a48: mov.w        r0, #0x570
00002a4c: ldr          r2, [pc, #0x88] ; 0x29ad
00002a4e: ldr          r3, [pc, #0x8c] ; 0x2989
00002a50: add          r1, pc
00002a52: add          r2, pc
00002a54: strd         r0, r7, [sp]
00002a58: add          r3, pc
00002a5a: movs         r0, #6
00002a5c: blx          #0x11c4
00002a60: b            #0x2aa4
00002a62: ldr          r1, [pc, #0x64] ; 0x254a
00002a64: movs         r0, #0
00002a66: ldr          r2, [pc, #0x64] ; 0x29ad
00002a68: movw         r7, #0x577
00002a6c: ldr          r3, [pc, #0x60] ; 0x296b
00002a6e: add          r1, pc
00002a70: add          r2, pc
00002a72: strd         r7, r0, [sp]
00002a76: add          r3, pc
00002a78: movs         r0, #6
00002a7a: blx          #0x11c4
00002a7e: b            #0x2a9e
00002a80: ldr          r1, [pc, #0x38] ; 0x252e
00002a82: movw         r0, #0x593
00002a86: ldr          r2, [pc, #0x38] ; 0x29ab
00002a88: ldr          r3, [pc, #0x38] ; 0x2951
00002a8a: add          r1, pc
00002a8c: add          r2, pc
00002a8e: str          r0, [sp]
00002a90: add          r3, pc
00002a92: movs         r0, #6
00002a94: blx          #0x11c4
00002a98: mov          r0, r7
00002a9a: blx          #0x1398
00002a9e: mov          r0, r5
00002aa0: blx          #0x1398
00002aa4: mov          r0, r4
00002aa6: blx          #0x1398
00002aaa: movs         r6, #0
00002aac: mov          r0, r6
00002aae: add          sp, #8
00002ab0: vpop         {d8, d9}
00002ab4: add          sp, #4
00002ab6: pop.w        {r4, r5, r6, r7, r8, sb, sl, fp, pc}
00002aba: nop          
00002abc: movs         r5, #0x2e
00002abe: movs         r0, r0
00002ac0: cmp          r1, #0xab
00002ac2: movs         r0, r0
00002ac4: cmp          r1, #0x51
00002ac6: movs         r0, r0
00002ac8: movs         r5, #0x4a
00002aca: movs         r0, r0
00002acc: cmp          r1, #0xad
00002ace: movs         r0, r0
00002ad0: cmp          r1, #0x6b
00002ad2: movs         r0, r0
00002ad4: movs         r5, #0x68
00002ad6: movs         r0, r0
00002ad8: cmp          r1, #0xad
00002ada: movs         r0, r0
00002adc: cmp          r1, #0x89
00002ade: movs         r0, r0
00002ae0: movs         r5, #0x84
00002ae2: movs         r0, r0
00002ae4: cmp          r1, #0x8f
00002ae6: movs         r0, r0
00002ae8: cmp          r1, #0xa5
00002aea: movs         r0, r0
