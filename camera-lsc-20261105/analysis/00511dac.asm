00511dac: push.w       {fp, lr}
00511db0: mov          fp, sp
00511db2: ldr          r2, [r0, #0x28]
00511db4: cbnz         r2, #0x511dba
00511db6: ldr          r3, [r0, #0x2c]
00511db8: cbz          r3, #0x511dde
00511dba: movs         r1, #0
00511dbc: cbz          r2, #0x511dc2
00511dbe: strb         r1, [r2, #0xc]
00511dc0: str          r1, [r0, #0x28]
00511dc2: ldr          r3, [r0, #0x2c]
00511dc4: cbz          r3, #0x511dca
00511dc6: strb         r1, [r3, #0xc]
00511dc8: str          r1, [r0, #0x2c]
00511dca: movw         r3, #0x5eb0
00511dce: ldr          r2, [r0, r3]
00511dd0: movw         r3, #0x7f88
00511dd4: ldr          r0, [r2, r3]
00511dd6: pop.w        {fp, lr}
00511dda: b.w          #0x5122b4
00511dde: pop.w        {fp, pc}
