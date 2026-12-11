10031e70: ldrh     r7, [r7, #0x1e]
10031e72: mov      r0, r7
10031e74: b.w      #0x10005e7c
10031e78: push.w   {r3, r4, fp, lr}
10031e7c: add.w    fp, sp, #8
10031e80: movw     r3, #0x1d0
10031e84: movt     r3, #0x100e ; =100e01d0 .rdata:100e01d0
10031e88: mov      r4, r0
10031e8a: tst.w    r1, #1
10031e8e: str      r3, [r4]
10031e90: movw     r3, #0xf01c
10031e94: movt     r3, #0x1007 ; =1007f01c .rdata:1007f01c
10031e98: ldr      r3, [r3]
10031e9a: str      r3, [r4]
10031e9c: beq      #0x10031ea8
10031e9e: bl       #0x1007d738
10031ea2: mov      r0, r4
10031ea4: pop.w    {r3, r4, fp, pc}
10031ea8: pop.w    {r3, r4, fp, pc}
10031eac: push.w   {fp, lr}
10031eb0: mov      fp, sp
10031eb2: movw     r3, #0x1d0
10031eb6: movt     r3, #0x100e ; =100e01d0 .rdata:100e01d0
10031eba: str      r3, [r0]
10031ebc: movw     r3, #0xf01c
10031ec0: movt     r3, #0x1007 ; =1007f01c .rdata:1007f01c
10031ec4: ldr      r3, [r3]
10031ec6: str      r3, [r0]
10031ec8: pop.w    {fp, pc}
10031ecc: push.w   {r2, r3, fp, lr}
10031ed0: add.w    fp, sp, #8
10031ed4: mov      r0, r3
10031ed6: str      r2, [sp]
10031ed8: movw     r2, #0x1b8
10031edc: movt     r2, #0x100e ; =100e01b8 .rdata:100e01b8
10031ee0: str      r0, [sp, #4]
10031ee2: mov      r3, r1
10031ee4: movs     r0, #4
10031ee6: movw     r1, #0xffff
10031eea: bl       #0x10005d0c
10031eee: movs     r0, #0
10031ef0: pop.w    {r2, r3, fp, pc}
10031ef4: push.w   {r4, r5, fp, lr}
10031ef8: add.w    fp, sp, #8
10031efc: mov      r4, r1
10031efe: mov      r5, r0
10031f00: bl       #0x100323dc
10031f04: tst.w    r4, #1
10031f08: mov      r0, r5
10031f0a: beq      #0x10031f16
10031f0c: bl       #0x1007d738
10031f10: mov      r0, r5
10031f12: pop.w    {r4, r5, fp, pc}
10031f16: pop.w    {r4, r5, fp, pc}
10031f1a: movs     r0, r0
10031f1c: push.w   {r0, r1, r2, r3, r4, r7, fp, lr}
10031f20: add.w    fp, sp, #0x18
10031f24: mov      r7, sp
10031f26: movw     r1, #0x9200
10031f2a: movt     r1, #0x100f ; =100f9200 .data:100f9200
10031f2e: mvn      r3, #1
10031f32: movs     r0, #0x90
10031f34: strd     r3, r3, [r7, #8]
10031f38: bl       #0x1007d754
10031f3c: str      r0, [r7]
10031f3e: cbz      r0, #0x10031f48
10031f40: bl       #0x10031f78
10031f44: mov      r4, r0
10031f46: b        #0x10031f4a
10031f48: movs     r4, #0
10031f4a: cbz      r4, #0x10031f60
10031f4c: mov      r0, r4
10031f4e: bl       #0x10032028
10031f52: cbz      r0, #0x10031f60
10031f54: ldr      r3, [r4]
10031f56: movs     r1, #1
10031f58: mov      r0, r4
10031f5a: ldr      r3, [r3]
10031f5c: blx      r3
10031f5e: movs     r4, #0
10031f60: mov      r0, r4
10031f62: add      sp, #0x10
10031f64: pop.w    {r4, r7, fp, pc}
10031f68: movw     r1, #0x9200
10031f6c: movt     r1, #0x100f ; =100f9200 .data:100f9200
10031f70: ldr      r0, [r7]
10031f72: b.w      #0x1007d744
10031f76: movs     r0, r0
10031f78: push     {r0, r1}
10031f7a: push.w   {r2, r3, r4, r7, fp, lr}
10031f7e: add.w    fp, sp, #0x10
10031f82: mov      r7, sp
10031f84: mov      r4, r0
10031f86: mvn      r3, #1
10031f8a: str      r4, [r7, #0x18]
10031f8c: strd     r3, r3, [r7]
10031f90: movw     r3, #0x1d8
10031f94: movt     r3, #0x100e ; =100e01d8 .rdata:100e01d8
10031f98: adds     r0, #0xc
10031f9a: str      r3, [r4]
10031f9c: movw     r3, #0xf010
10031fa0: movt     r3, #0x1007 ; =1007f010 .rdata:1007f010
10031fa4: ldr      r3, [r3]
10031fa6: blx      r3
10031fa8: movw     r3, #0xf00c
10031fac: movt     r3, #0x1007 ; =1007f00c .rdata:1007f00c
10031fb0: add.w    r0, r4, #0x18
10031fb4: ldr      r3, [r3]
10031fb6: blx      r3
10031fb8: movs     r3, #0
10031fba: strh     r3, [r4, #0x24]
10031fbc: strh     r3, [r4, #0x26]
10031fbe: strd     r3, r3, [r4, #0x28]
10031fc2: strh     r3, [r4, #0x30]
10031fc4: strh     r3, [r4, #0x32]
10031fc6: str      r3, [r4, #0x34]
10031fc8: strd     r3, r3, [r4, #0x3c]
10031fcc: strd     r3, r3, [r4, #0x44]
10031fd0: str      r3, [r4, #0x4c]
10031fd2: strh.w   r3, [r4, #0x50]
10031fd6: strh.w   r3, [r4, #0x52]
10031fda: strd     r3, r3, [r4, #0x54]
10031fde: strd     r3, r3, [r4, #0x5c]
10031fe2: movw     r3, #0xf018
10031fe6: movt     r3, #0x1007 ; =1007f018 .rdata:1007f018
10031fea: add.w    r0, r4, #0x64
10031fee: ldr      r3, [r3]
10031ff0: blx      r3
10031ff2: mov      r0, r4
10031ff4: pop.w    {r2, r3, r4, r7, fp}
10031ff8: ldr      pc, [sp], #0xc
10031ffc: push     {r4, lr}
10031ffe: ldr      r3, [r7, #0x18]
10032000: add.w    r0, r3, #0xc
10032004: movw     r3, #0xf038
10032008: movt     r3, #0x1007 ; =1007f038 .rdata:1007f038
1003200c: ldr      r3, [r3]
1003200e: blx      r3
10032010: pop      {r4, pc}
10032012: push     {r4, lr}
