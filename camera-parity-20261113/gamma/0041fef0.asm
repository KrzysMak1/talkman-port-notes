0041fef0: push.w       {r4, r5, fp, lr}
0041fef4: add.w        fp, sp, #8
0041fef8: mov          r5, r0
0041fefa: movs         r0, #0
0041fefc: mov.w        r1, #0x4d8
0041ff00: bl           #0x426a24
0041ff04: mov          r4, r0
0041ff06: cbz          r4, #0x41ff26
0041ff08: ldr          r3, [pc, #0x98] ; 0x5e4834
0041ff0a: movs         r2, #0
0041ff0c: strd         r3, r2, [r4]
0041ff10: movs         r3, #0
0041ff12: strd         r2, r2, [r4, #8]
0041ff16: str          r2, [r4, #0x10]
0041ff18: str.w        r2, [r0, #0x4cc]
0041ff1c: str.w        r3, [r0, #0x4d0]
0041ff20: str.w        r3, [r0, #0x4d4]
0041ff24: b            #0x41ff28
0041ff26: movs         r4, #0
0041ff28: cbz          r4, #0x41ff68
0041ff2a: cbz          r5, #0x41ff54
0041ff2c: ldr.w        r3, [r4, #0x4cc]
0041ff30: str          r5, [r4, #0x10]
0041ff32: cbnz         r3, #0x41ff68
0041ff34: movs         r1, #8
0041ff36: movs         r0, #0
0041ff38: bl           #0x426a24
0041ff3c: cbz          r0, #0x41ff44
0041ff3e: bl           #0x43d9b8
0041ff42: b            #0x41ff46
0041ff44: movs         r0, #0
0041ff46: str.w        r0, [r4, #0x4cc]
0041ff4a: cbnz         r0, #0x41ff6e
0041ff4c: ldr          r1, [pc, #0x50] ; 0x5703a8 CIcarosDmftDriver_QC::Construct(): Failed to create instance of ESP driver interface
0041ff4e: ldr          r0, [pc, #0x4c] ; 0x5e490c
0041ff50: bl           #0x426700
0041ff54: ldr          r3, [r4]
0041ff56: movs         r1, #0
0041ff58: mov          r0, r4
0041ff5a: ldr          r3, [r3]
0041ff5c: blx          r3
0041ff5e: mov          r1, r4
0041ff60: movs         r0, #0
0041ff62: bl           #0x426a8c
0041ff66: movs         r4, #0
0041ff68: mov          r0, r4
0041ff6a: pop.w        {r4, r5, fp, pc}
0041ff6e: bl           #0x43da30
0041ff72: mov          r2, r0
0041ff74: cbz          r2, #0x41ff80
0041ff76: ldr          r1, [pc, #0x20] ; 0x570400 CIcarosDmftDriver_QC::Construct(): Cannot open connection to ESP driver, result = %d
0041ff78: ldr          r0, [pc, #0x18] ; 0x5e47d4
0041ff7a: bl           #0x426700
0041ff7e: b            #0x41ff68
0041ff80: ldr          r1, [pc, #0xc] ; 0x570458 CIcarosDmftDriver_QC::Construct(): Connection to ESP driver opened
0041ff82: ldr          r0, [pc, #8] ; 0x5e4754
0041ff84: bl           #0x426700
0041ff88: b            #0x41ff68
