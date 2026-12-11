100bfce4: push.w       {r3, r4, fp, lr}
100bfce8: add.w        fp, sp, #8
100bfcec: movw         r3, #0x60e0
100bfcf0: movt         r3, #0x1024
100bfcf4: movs         r0, #8
100bfcf6: ldr          r3, [r3]
100bfcf8: blx          r3
100bfcfa: mov          r4, r0
100bfcfc: cbz          r4, #0x100bfd36
100bfcfe: movw         r3, #0x8364
100bfd02: movt         r3, #0x102d
100bfd06: str          r3, [r4]
100bfd08: movs         r3, #0
100bfd0a: str          r3, [r4, #4]
100bfd0c: bl           #0x100c17b0
100bfd10: str          r0, [r4, #4]
100bfd12: cmp          r0, #0
100bfd14: mov          r0, r4
100bfd16: bne          #0x100bfd32
100bfd18: ldr          r3, [r4]
100bfd1a: movs         r1, #0
100bfd1c: ldr.w        r3, [r3, #0x138]
100bfd20: blx          r3
100bfd22: movw         r3, #0x6010
100bfd26: movt         r3, #0x1024
100bfd2a: mov          r0, r4
100bfd2c: ldr          r3, [r3]
100bfd2e: blx          r3
100bfd30: movs         r0, #0
100bfd32: pop.w        {r3, r4, fp, pc}
100bfd36: movs         r0, #0
100bfd38: pop.w        {r3, r4, fp, pc}
