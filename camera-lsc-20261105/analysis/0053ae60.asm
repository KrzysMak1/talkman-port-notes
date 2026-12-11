0053ae60: push.w       {r4, r5, r6, r7, r8, fp, lr}
0053ae64: add.w        fp, sp, #0x14
0053ae68: sub          sp, #0x1c
0053ae6a: ldr          r1, [pc, #0x18c] ; literal 0x595a10 NokiaElfsPlugIn: ConfigFocusMode
0053ae6c: mov          r7, r0
0053ae6e: ldr          r0, [pc, #0x184] ; literal 0x5f22bc
0053ae70: bl           #0x426700
0053ae74: movs         r3, #0
0053ae76: str          r3, [sp, #0x14]
0053ae78: ldr          r3, [r7, #0x10]
0053ae7a: add          r1, sp, #0x14
0053ae7c: mov          r0, r3
0053ae7e: ldr          r3, [r3]
0053ae80: ldr.w        r3, [r3, #0x6f4]
0053ae84: blx          r3
0053ae86: movs         r3, #0
0053ae88: strb.w       r3, [sp, #0x10]
0053ae8c: ldr          r3, [r7, #0x10]
0053ae8e: mov          r8, r0
0053ae90: ldr          r4, [sp, #0x14]
0053ae92: mov          r0, r3
0053ae94: ldr          r3, [r3]
0053ae96: add          r1, sp, #0x10
0053ae98: ldr.w        r3, [r3, #0x714]
0053ae9c: blx          r3
0053ae9e: movs         r3, #0
0053aea0: strb.w       r3, [sp, #0x11]
0053aea4: ldr          r3, [r7, #0x10]
0053aea6: add.w        r1, sp, #0x11
0053aeaa: mov          r0, r3
0053aeac: ldr          r3, [r3]
0053aeae: ldr.w        r3, [r3, #0x718]
0053aeb2: blx          r3
0053aeb4: movs         r5, #0
0053aeb6: cbz          r4, #0x53aec8
0053aeb8: cmp          r4, #1
0053aeba: beq          #0x53aec4
0053aebc: cmp          r4, #2
0053aebe: bne          #0x53aeca
0053aec0: movs         r5, #2
0053aec2: b            #0x53aeca
0053aec4: movs         r5, #1
0053aec6: b            #0x53aeca
0053aec8: movs         r5, #0
0053aeca: ldrb.w       r3, [sp, #0x10]
0053aece: cbz          r3, #0x53af22
0053aed0: ldr          r4, [r7, #0x20]
0053aed2: add          r0, sp, #0x18
0053aed4: movs         r2, #0xd
0053aed6: ldr          r1, [r4, #8]
0053aed8: bl           #0x444760
0053aedc: ldr          r3, [r4, #4]
0053aede: ldr          r0, [r3, #0x18]
0053aee0: bl           #0x48d610
0053aee4: ldr          r6, [r0, #4]
0053aee6: ldr          r0, [r4, #8]
0053aee8: cbz          r0, #0x53af00
0053aeea: ldrb.w       r3, [r0, #0x28]
0053aeee: cbz          r3, #0x53af00
0053aef0: movs         r3, #0x27
0053aef2: str          r3, [sp]
0053aef4: movs         r3, #1
0053aef6: movs         r2, #0xbd
0053aef8: movs         r1, #0xd
0053aefa: str          r6, [sp, #4]
0053aefc: bl           #0x444990
0053af00: ldr          r2, [sp, #0x18]
0053af02: cbz          r2, #0x53af10
0053af04: ldrb.w       r3, [r2, #0x28]
0053af08: cbz          r3, #0x53af10
0053af0a: ldr          r3, [r2, #0x10]
0053af0c: subs         r3, r3, #1
0053af0e: str          r3, [r2, #0x10]
0053af10: cmp          r5, #1
0053af12: beq          #0x53af16
0053af14: cbnz         r5, #0x53af22
0053af16: cbz          r6, #0x53af20
0053af18: cmp          r6, #1
0053af1a: beq          #0x53af20
0053af1c: cmp          r6, #2
0053af1e: bne          #0x53af22
0053af20: movs         r5, #1
0053af22: ldrb.w       r3, [sp, #0x11]
0053af26: cbz          r3, #0x53af2a
0053af28: movs         r5, #1
0053af2a: ldr          r0, [r7, #0x20]
0053af2c: bl           #0x44349c
0053af30: cmp          r0, r5
0053af32: beq          #0x53afcc
0053af34: ldr          r7, [r7, #0x20]
0053af36: add          r0, sp, #0x18
0053af38: movs         r2, #0xd
0053af3a: ldr          r1, [r7, #8]
0053af3c: bl           #0x444760
0053af40: ldr          r4, [r7, #4]
0053af42: movs         r6, #0
0053af44: ldr          r0, [r4, #4]
0053af46: bl           #0x495f6c
0053af4a: cbz          r0, #0x53af88
0053af4c: ldr          r0, [r4, #0x18]
0053af4e: bl           #0x48d610
0053af52: ldr          r3, [r0]
0053af54: cmp          r3, #2
0053af56: beq          #0x53af66
0053af58: cmp          r5, #2
0053af5a: bne          #0x53af66
0053af5c: ldr          r3, [r4, #0x44]
0053af5e: movs         r2, #0
0053af60: strb         r2, [r3, #0x12]
0053af62: movs         r2, #1
0053af64: b            #0x53af78
0053af66: ldr          r0, [r4, #0x18]
0053af68: bl           #0x48d610
0053af6c: ldr          r3, [r0]
0053af6e: cmp          r3, #2
0053af70: bne          #0x53af7c
0053af72: cmp          r5, #2
0053af74: beq          #0x53af7c
0053af76: movs         r2, #0
0053af78: ldr          r3, [r4, #0x44]
0053af7a: strb         r2, [r3, #0x12]
0053af7c: ldr          r3, [r4, #0x18]
0053af7e: str.w        r5, [r3, #0xbc]
0053af82: ldr          r3, [r4, #4]
0053af84: str          r5, [r3, #0x44]
0053af86: b            #0x53af8a
0053af88: ldr          r6, [pc, #0x64] ; literal 0xfffffefe
0053af8a: ldr          r0, [r7, #8]
0053af8c: cbz          r0, #0x53afaa
0053af8e: ldrb.w       r3, [r0, #0x28]
0053af92: cbz          r3, #0x53afaa
0053af94: movs         r3, #0x1a
0053af96: str          r3, [sp, #8]
0053af98: movs         r3, #0x24
0053af9a: str          r3, [sp]
0053af9c: movs         r3, #2
0053af9e: movs         r2, #0xb2
0053afa0: movs         r1, #0xd
0053afa2: str          r6, [sp, #0xc]
0053afa4: str          r5, [sp, #4]
0053afa6: bl           #0x444990
0053afaa: ldr          r1, [sp, #0x18]
0053afac: cbz          r1, #0x53afba
0053afae: ldrb.w       r3, [r1, #0x28]
0053afb2: cbz          r3, #0x53afba
0053afb4: ldr          r3, [r1, #0x10]
0053afb6: subs         r3, r3, #1
0053afb8: str          r3, [r1, #0x10]
0053afba: cbz          r6, #0x53afcc
0053afbc: ldr          r1, [pc, #0x2c] ; literal 0x595968 NokiaElfsPlugIn: Error in setting AF mode to NIPS3A %d
0053afbe: ldr          r0, [pc, #0x28] ; literal 0x5f1658
0053afc0: mov          r2, r6
0053afc2: bl           #0x426700
0053afc6: mov.w        r8, #1
0053afca: b            #0x53afd6
0053afcc: ldr          r1, [pc, #0x14] ; literal 0x5959a0 NokiaElfsPlugIn: ConfigFocusMode return %d
0053afce: ldr          r0, [pc, #0x10] ; literal 0x5f1928
0053afd0: mov          r2, r8
0053afd2: bl           #0x426700
0053afd6: mov          r0, r8
0053afd8: add          sp, #0x1c
0053afda: pop.w        {r4, r5, r6, r7, r8, fp, pc}
