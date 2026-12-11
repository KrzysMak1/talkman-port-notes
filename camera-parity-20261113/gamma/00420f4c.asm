00420f4c: push.w       {r4, r5, r6, r7, r8, fp, lr}
00420f50: add.w        fp, sp, #0x14
00420f54: bl           #0x4018dc
00420f58: sub          sp, #0x80
00420f5a: mov          r6, r0
00420f5c: ldr          r4, [r6, #0x10]
00420f5e: mov          r5, r1
00420f60: cbnz         r4, #0x420f66
00420f62: ldr          r0, [pc, #0x148] ; 0xfffffefa
00420f64: b            #0x421082
00420f66: movs         r3, #0
00420f68: strb.w       r3, [sp]
00420f6c: mov          r0, r4
00420f6e: ldr          r4, [r4]
00420f70: add          r3, sp, #0x18
00420f72: mov          r2, sp
00420f74: ldr.w        r4, [r4, #0x568]
00420f78: movs         r1, #5
00420f7a: blx          r4
00420f7c: mov          r2, r0
00420f7e: cbz          r2, #0x420f8e
00420f80: ldr          r1, [pc, #0x124] ; 0x5708d8 CIcarosDmftDriver_QC::GetRawFrameHeader: iCameraSettings->GetStillOutputFormat() FAILED!!!, result = %d
00420f82: ldr          r0, [pc, #0x120] ; 0x5e4734
00420f84: bl           #0x426700
00420f88: mvn          r0, #0x104
00420f8c: b            #0x421082
00420f8e: ldr          r3, [r6, #0x10]
00420f90: add          r1, sp, #8
00420f92: mov          r0, r3
00420f94: ldr          r3, [r3]
00420f96: ldr.w        r3, [r3, #0x374]
00420f9a: blx          r3
00420f9c: ldrd         r7, r3, [sp, #0x20]
00420fa0: movs         r2, #1
00420fa2: str          r2, [r5]
00420fa4: strd         r7, r3, [r5, #8]
00420fa8: ldr          r3, [sp, #0x28]
00420faa: strb         r2, [r5, #4]
00420fac: mov.w        r8, #3
00420fb0: str          r3, [r5, #0x10]
00420fb2: ldr          r3, [sp, #0x10]
00420fb4: str          r3, [r5, #0x18]
00420fb6: ldr          r3, [sp, #8]
00420fb8: cmp          r3, #1
00420fba: beq          #0x420fda
00420fbc: cmp          r3, #2
00420fbe: beq          #0x420fd4
00420fc0: cmp          r3, #3
00420fc2: beq          #0x420fd0
00420fc4: cmp          r3, #4
00420fc6: it           ne
00420fc8: movne        r3, #0
00420fca: bne          #0x420fdc
00420fcc: movs         r3, #2
00420fce: b            #0x420fdc
00420fd0: str          r2, [r5, #0x14]
00420fd2: b            #0x420fde
00420fd4: str.w        r8, [r5, #0x14]
00420fd8: b            #0x420fde
00420fda: movs         r3, #4
00420fdc: str          r3, [r5, #0x14]
00420fde: ldrb.w       r0, [sp, #0x69]
00420fe2: ldrb.w       r1, [sp, #0x68]
00420fe6: adds         r3, r0, r1
00420fe8: str          r3, [r5, #0x24]
00420fea: cbz          r1, #0x421000
00420fec: cbz          r0, #0x421000
00420fee: ldr          r1, [pc, #0xb0] ; 0x570940 CIcarosDmftDriver_QC::GetRawFrameHeader : iBlackPixelCount is incorrect
00420ff0: ldr          r0, [pc, #0xa8] ; 0x5e492c
00420ff2: bl           #0x426700
00420ff6: ldrb.w       r0, [sp, #0x69]
00420ffa: ldrb.w       r1, [sp, #0x68]
00420ffe: ldr          r7, [sp, #0x20]
00421000: ldrb.w       r4, [sp, #0x78]
00421004: ldrb.w       r6, [sp, #0x70]
00421008: movs         r2, #0
0042100a: cbz          r1, #0x42101e
0042100c: ldr          r3, [sp, #0x6c]
0042100e: cmp          r3, #2
00421010: ldr          r3, [sp, #0x74]
00421012: it           eq
00421014: moveq        r2, r6
00421016: cmp          r3, #2
00421018: bne          #0x42103c
0042101a: add          r2, r4
0042101c: b            #0x42103c
0042101e: cbz          r0, #0x42103c
00421020: adds         r3, r4, r6
00421022: adds         r2, r3, r7
00421024: ldr          r3, [sp, #0x6c]
00421026: cmp          r3, #1
00421028: bne          #0x421030
0042102a: ldrb.w       r3, [sp, #0x71]
0042102e: add          r2, r3
00421030: ldr          r3, [sp, #0x74]
00421032: cmp          r3, #1
00421034: bne          #0x42103c
00421036: ldrb.w       r3, [sp, #0x79]
0042103a: add          r2, r3
0042103c: add.w        r3, r2, r2, lsl #2
00421040: lsrs         r3, r3, #2
00421042: str          r3, [r5, #0x20]
00421044: tst.w        r2, r8
00421048: beq          #0x42105e
0042104a: ldr          r1, [pc, #0x4c] ; 0x570988 CIcarosDmftDriver_QC::GetRawFrameHeader : iBlackPixelStartOffset is incorrect
0042104c: ldr          r0, [pc, #0x44] ; 0x5e4804
0042104e: bl           #0x426700
00421052: ldrb.w       r4, [sp, #0x78]
00421056: ldrb.w       r6, [sp, #0x70]
0042105a: ldrb.w       r1, [sp, #0x68]
0042105e: adds         r3, r4, r6
00421060: adds         r2, r3, r1
00421062: add.w        r3, r2, r2, lsl #2
00421066: lsrs         r3, r3, #2
00421068: str          r3, [r5, #0x1c]
0042106a: tst.w        r2, r8
0042106e: beq          #0x421078
00421070: ldr          r1, [pc, #0x1c] ; 0x5709d8 CIcarosDmftDriver_QC::GetRawFrameHeader : iFrameStartOffset is incorrect
00421072: ldr          r0, [pc, #0x18] ; 0x5e4824
00421074: bl           #0x426700
00421078: ldrb.w       r3, [sp, #0x7d]
0042107c: movs         r0, #0
0042107e: strb.w       r3, [r5, #0x28]
00421082: add          sp, #0x80
00421084: bl           #0x4018f4
00421088: pop.w        {r4, r5, r6, r7, r8, fp, pc}
