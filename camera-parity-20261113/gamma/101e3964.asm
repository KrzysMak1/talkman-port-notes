101e3964: push.w       {r3, r4, r5, r6, fp, lr}
101e3968: add.w        fp, sp, #0x10
101e396c: movw         r3, #0x60e0
101e3970: movt         r3, #0x1024
101e3974: mov          r6, r0
101e3976: mov.w        r0, #0x350
101e397a: ldr          r3, [r3]
101e397c: mov          r5, r1
101e397e: blx          r3
101e3980: mov          r4, r0
101e3982: cbz          r4, #0x101e3a04
101e3984: movw         r3, #0xbf08
101e3988: movt         r3, #0x102e
101e398c: movs         r1, #0
101e398e: adds         r0, #0x20
101e3990: strd         r3, r1, [r4, #4]
101e3994: movw         r3, #0xbf10
101e3998: movt         r3, #0x102e
101e399c: strd         r6, r1, [r4, #0xc]
101e39a0: strd         r1, r1, [r4, #0x14]
101e39a4: str          r3, [r4]
101e39a6: movw         r3, #0xbf0c
101e39aa: movt         r3, #0x102e
101e39ae: str          r1, [r4, #0x1c]
101e39b0: str          r3, [r4, #4]
101e39b2: bl           #0x1019ce18
101e39b6: movs         r3, #0x20
101e39b8: mov          r0, r4
101e39ba: strd         r1, r3, [r4, #0x334]
101e39be: strb.w       r1, [r4, #0x328]
101e39c2: strd         r1, r1, [r4, #0x32c]
101e39c6: strb.w       r1, [r4, #0x33c]
101e39ca: str.w        r1, [r4, #0x340]
101e39ce: strb.w       r1, [r4, #0x344]
101e39d2: str.w        r1, [r4, #0x348]
101e39d6: bl           #0x101e3a34
101e39da: mov          r6, r0
101e39dc: cbz          r6, #0x101e39fc
101e39de: ldr          r3, [r4]
101e39e0: movs         r1, #0
101e39e2: mov          r0, r4
101e39e4: ldr          r3, [r3, #0x38]
101e39e6: blx          r3
101e39e8: movw         r3, #0x6010
101e39ec: movt         r3, #0x1024
101e39f0: mov          r0, r4
101e39f2: ldr          r3, [r3]
101e39f4: blx          r3
101e39f6: mov          r0, r6
101e39f8: pop.w        {r3, r4, r5, r6, fp, pc}
101e39fc: str          r4, [r5]
101e39fe: movs         r0, #0
101e3a00: pop.w        {r3, r4, r5, r6, fp, pc}
101e3a04: mvn          r0, #0x102
101e3a08: pop.w        {r3, r4, r5, r6, fp, pc}
