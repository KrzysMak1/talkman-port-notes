101e78c8: push.w       {r4, r5, r6, r7, fp, lr}
101e78cc: add.w        fp, sp, #0x10
101e78d0: mov          r5, r0
101e78d2: ldr          r2, [r5, #0x20]
101e78d4: movw         r3, #0x1a18
101e78d8: movs         r1, #1
101e78da: adds         r6, r2, r3
101e78dc: mov          r0, r6
101e78de: bl           #0x100a8510
101e78e2: movw         r3, #0x60e0
101e78e6: movt         r3, #0x1024
101e78ea: mov.w        r0, #0x194
101e78ee: movs         r4, #0
101e78f0: ldr          r3, [r3]
101e78f2: blx          r3
101e78f4: movs         r7, #0
101e78f6: mov.w        lr, #0x14
101e78fa: cbz          r0, #0x101e7922
101e78fc: adds         r4, r0, #4
101e78fe: movw         r1, #0x4080
101e7902: movt         r1, #0x102d
101e7906: str.w        lr, [r0]
101e790a: movs         r2, #0x14
101e790c: mov          r3, r4
101e790e: mvns         r0, r7
101e7910: cbz          r3, #0x101e791c
101e7912: strd         r1, r0, [r3]
101e7916: strd         r7, r7, [r3, #8]
101e791a: str          r7, [r3, #0x10]
101e791c: adds         r3, #0x14
101e791e: subs         r2, r2, #1
101e7920: bne          #0x101e7910
101e7922: str          r4, [r6, #8]
101e7924: cbz          r4, #0x101e797a
101e7926: str.w        lr, [r6, #4]
101e792a: bl           #0x100bf9e0
101e792e: ldr          r3, [r5, #0x20]
101e7930: str.w        r0, [r3, #0xdc]
101e7934: ldr          r3, [r5, #0x20]
101e7936: ldr.w        r3, [r3, #0xdc]
101e793a: cbnz         r3, #0x101e7944
101e793c: mvn          r0, #0x102
101e7940: pop.w        {r4, r5, r6, r7, fp, pc}
101e7944: movw         r3, #0x60e0
101e7948: movt         r3, #0x1024
101e794c: movs         r0, #8
101e794e: ldr          r3, [r3]
101e7950: blx          r3
101e7952: cbz          r0, #0x101e7962
101e7954: movw         r3, #0x26cc
101e7958: movt         r3, #0x102d
101e795c: strd         r3, r7, [r0]
101e7960: b            #0x101e7964
101e7962: movs         r0, #0
101e7964: ldr          r3, [r5, #0x20]
101e7966: str.w        r0, [r3, #0xe0]
101e796a: ldr          r3, [r5, #0x20]
101e796c: ldr.w        r3, [r3, #0xe0]
101e7970: cmp          r3, #0
101e7972: beq          #0x101e793c
101e7974: movs         r0, #0
101e7976: pop.w        {r4, r5, r6, r7, fp, pc}
101e797a: mvn          r0, #0x102
101e797e: pop.w        {r4, r5, r6, r7, fp, pc}
