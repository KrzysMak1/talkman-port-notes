00442fa8: push.w       {r2, r3, r4, r5, r6, r7, fp, lr}
00442fac: add.w        fp, sp, #0x18
00442fb0: mov          r6, r0
00442fb2: ldr          r4, [r6, #8]
00442fb4: movs         r5, #0
00442fb6: cbz          r4, #0x442fd0
00442fb8: movs         r1, #0xd
00442fba: mov          r0, r4
00442fbc: bl           #0x4458b8
00442fc0: cbz          r0, #0x442fd0
00442fc2: ldrb.w       r3, [r4, #0x28]
00442fc6: mov          r5, r4
00442fc8: cbz          r3, #0x442fd0
00442fca: ldr          r3, [r4, #0x10]
00442fcc: adds         r3, r3, #1
00442fce: str          r3, [r4, #0x10]
00442fd0: ldr          r7, [r6, #4]
00442fd2: movs         r4, #0
00442fd4: ldr          r0, [r7, #0x18]
00442fd6: bl           #0x48d610
00442fda: ldr          r3, [r0]
00442fdc: cmp          r3, #1
00442fde: bne          #0x44300e
00442fe0: ldr          r0, [r7, #4]
00442fe2: bl           #0x496218
00442fe6: ldr          r0, [r7, #0x28]
00442fe8: movs         r7, #0
00442fea: movs         r1, #0xa
00442fec: ldr          r2, [r0, #4]
00442fee: ldr          r3, [r2, #4]
00442ff0: strb.w       r7, [r3, #0x4c]
00442ff4: str          r1, [r3, #0x30]
00442ff6: str          r7, [r3, #0x50]
00442ff8: strd         r7, r7, [r3, #0x44]
00442ffc: str          r1, [r2, #0x30]
00442ffe: add.w        r2, r0, #0x10
00443002: add.w        r1, r0, #0x68
00443006: ldr          r0, [r0, #0xc]
00443008: bl           #0x4b66d0
0044300c: b            #0x443010
0044300e: ldr          r4, [pc, #0x30] ; literal 0xfffffefe
00443010: ldr          r0, [r6, #8]
00443012: cbz          r0, #0x44302a
00443014: ldrb.w       r3, [r0, #0x28]
00443018: cbz          r3, #0x44302a
0044301a: movs         r3, #0x1a
0044301c: str          r3, [sp]
0044301e: movs         r3, #1
00443020: movs         r2, #0x91
00443022: movs         r1, #0xd
00443024: str          r4, [sp, #4]
00443026: bl           #0x444990
0044302a: mov          r0, r4
0044302c: cbz          r5, #0x44303a
0044302e: ldrb.w       r3, [r5, #0x28]
00443032: cbz          r3, #0x44303a
00443034: ldr          r3, [r5, #0x10]
00443036: subs         r3, r3, #1
00443038: str          r3, [r5, #0x10]
0044303a: pop.w        {r2, r3, r4, r5, r6, r7, fp, pc}
