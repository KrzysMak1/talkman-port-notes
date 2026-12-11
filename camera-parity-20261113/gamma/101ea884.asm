101ea884: push.w       {r4, r5, fp, lr}
101ea888: add.w        fp, sp, #8
101ea88c: movw         r3, #0x60e0
101ea890: movt         r3, #0x1024
101ea894: mov          r4, r0
101ea896: movs         r0, #8
101ea898: ldr          r3, [r3]
101ea89a: blx          r3
101ea89c: movs         r5, #0
101ea89e: cbz          r0, #0x101ea8ae
101ea8a0: movw         r3, #0xcb68
101ea8a4: movt         r3, #0x102e
101ea8a8: strd         r3, r5, [r0]
101ea8ac: b            #0x101ea8b0
101ea8ae: movs         r0, #0
101ea8b0: ldr          r2, [pc, #0x114] ; 0x1300001
101ea8b2: mov          r1, r0
101ea8b4: mov          r0, r4
101ea8b6: bl           #0x101eb950
101ea8ba: cbz          r0, #0x101ea8c0
101ea8bc: pop.w        {r4, r5, fp, pc}
101ea8c0: movw         r3, #0x60e0
101ea8c4: movt         r3, #0x1024
101ea8c8: movs         r0, #8
101ea8ca: ldr          r3, [r3]
101ea8cc: blx          r3
101ea8ce: cbz          r0, #0x101ea8de
101ea8d0: movw         r3, #0xcb4c
101ea8d4: movt         r3, #0x102e
101ea8d8: strd         r3, r5, [r0]
101ea8dc: b            #0x101ea8e0
101ea8de: movs         r0, #0
101ea8e0: ldr          r2, [pc, #0xe0] ; 0x1300002
101ea8e2: mov          r1, r0
101ea8e4: mov          r0, r4
101ea8e6: bl           #0x101eb950
101ea8ea: cmp          r0, #0
101ea8ec: bne          #0x101ea8bc
101ea8ee: movw         r3, #0x60e0
101ea8f2: movt         r3, #0x1024
101ea8f6: movs         r0, #8
101ea8f8: ldr          r3, [r3]
101ea8fa: blx          r3
101ea8fc: cbz          r0, #0x101ea90c
101ea8fe: movw         r3, #0xcbd8
101ea902: movt         r3, #0x102e
101ea906: strd         r3, r5, [r0]
101ea90a: b            #0x101ea90e
101ea90c: movs         r0, #0
101ea90e: ldr          r2, [pc, #0xb0] ; 0x1300003
101ea910: mov          r1, r0
101ea912: mov          r0, r4
101ea914: bl           #0x101eb950
101ea918: cmp          r0, #0
101ea91a: bne          #0x101ea8bc
101ea91c: movw         r3, #0x60e0
101ea920: movt         r3, #0x1024
101ea924: movs         r0, #8
101ea926: ldr          r3, [r3]
101ea928: blx          r3
101ea92a: cbz          r0, #0x101ea93a
101ea92c: movw         r3, #0xcbbc
101ea930: movt         r3, #0x102e
101ea934: strd         r3, r5, [r0]
101ea938: b            #0x101ea93c
101ea93a: movs         r0, #0
101ea93c: ldr          r2, [pc, #0x7c] ; 0x1300004
101ea93e: mov          r1, r0
101ea940: mov          r0, r4
101ea942: bl           #0x101eb950
101ea946: cmp          r0, #0
101ea948: bne          #0x101ea8bc
101ea94a: movw         r3, #0x60e0
101ea94e: movt         r3, #0x1024
101ea952: movs         r0, #8
101ea954: ldr          r3, [r3]
101ea956: blx          r3
101ea958: cbz          r0, #0x101ea968
101ea95a: movw         r3, #0xcb84
101ea95e: movt         r3, #0x102e
101ea962: strd         r3, r5, [r0]
101ea966: b            #0x101ea96a
101ea968: movs         r0, #0
101ea96a: ldr          r2, [pc, #0x4c] ; 0x1300005
101ea96c: mov          r1, r0
101ea96e: mov          r0, r4
101ea970: bl           #0x101eb950
101ea974: cmp          r0, #0
101ea976: bne          #0x101ea8bc
101ea978: movw         r3, #0x60e0
101ea97c: movt         r3, #0x1024
101ea980: movs         r0, #8
101ea982: ldr          r3, [r3]
101ea984: blx          r3
101ea986: cbz          r0, #0x101ea9a2
101ea988: movw         r3, #0xcba0
101ea98c: movt         r3, #0x102e
101ea990: ldr          r2, [pc, #0x20] ; 0x1300006
101ea992: strd         r3, r5, [r0]
101ea996: mov          r1, r0
101ea998: mov          r0, r4
101ea99a: bl           #0x101eb950
101ea99e: pop.w        {r4, r5, fp, pc}
101ea9a2: ldr          r2, [pc, #0x10] ; 0x1300006
101ea9a4: movs         r0, #0
101ea9a6: mov          r1, r0
101ea9a8: mov          r0, r4
101ea9aa: bl           #0x101eb950
101ea9ae: pop.w        {r4, r5, fp, pc}
