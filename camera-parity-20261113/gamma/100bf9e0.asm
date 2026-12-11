100bf9e0: push.w       {r3, r4, fp, lr}
100bf9e4: add.w        fp, sp, #8
100bf9e8: movw         r3, #0x60e0
100bf9ec: movt         r3, #0x1024
100bf9f0: movs         r0, #8
100bf9f2: ldr          r3, [r3]
100bf9f4: blx          r3
100bf9f6: mov          r4, r0
100bf9f8: cbz          r4, #0x100bfa30
100bf9fa: movw         r3, #0x26cc
100bf9fe: movt         r3, #0x102d
100bfa02: str          r3, [r4]
100bfa04: movs         r3, #0
100bfa06: str          r3, [r4, #4]
100bfa08: bl           #0x100ca7b0
100bfa0c: str          r0, [r4, #4]
100bfa0e: cmp          r0, #0
100bfa10: mov          r0, r4
100bfa12: bne          #0x100bfa2c
100bfa14: ldr          r3, [r4]
100bfa16: movs         r1, #0
100bfa18: ldr          r3, [r3]
100bfa1a: blx          r3
100bfa1c: movw         r3, #0x6010
100bfa20: movt         r3, #0x1024
100bfa24: mov          r0, r4
100bfa26: ldr          r3, [r3]
100bfa28: blx          r3
100bfa2a: movs         r0, #0
100bfa2c: pop.w        {r3, r4, fp, pc}
100bfa30: movs         r0, #0
100bfa32: pop.w        {r3, r4, fp, pc}
