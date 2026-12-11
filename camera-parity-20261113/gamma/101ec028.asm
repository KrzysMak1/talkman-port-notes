101ec028: push.w       {r3, r4, r5, r6, fp, lr}
101ec02c: add.w        fp, sp, #0x10
101ec030: movw         r3, #0x60e0
101ec034: movt         r3, #0x1024
101ec038: mov          r6, r0
101ec03a: movs         r0, #0x1c
101ec03c: ldr          r3, [r3]
101ec03e: mov          r5, r1
101ec040: blx          r3
101ec042: mov          r4, r0
101ec044: cbz          r4, #0x101ec088
101ec046: movw         r3, #0xc578
101ec04a: movt         r3, #0x102e
101ec04e: mov          r2, r5
101ec050: mov          r1, r6
101ec052: str          r3, [r4]
101ec054: movs         r3, #0
101ec056: strd         r3, r3, [r4, #4]
101ec05a: strd         r3, r3, [r4, #0xc]
101ec05e: strd         r3, r3, [r4, #0x14]
101ec062: bl           #0x101ec0b8
101ec066: cmp          r0, #0
101ec068: mov          r0, r4
101ec06a: beq          #0x101ec084
101ec06c: ldr          r3, [r4]
101ec06e: movs         r1, #0
101ec070: ldr          r3, [r3]
101ec072: blx          r3
101ec074: movw         r3, #0x6010
101ec078: movt         r3, #0x1024
101ec07c: mov          r0, r4
101ec07e: ldr          r3, [r3]
101ec080: blx          r3
101ec082: movs         r0, #0
101ec084: pop.w        {r3, r4, r5, r6, fp, pc}
101ec088: movs         r0, #0
101ec08a: pop.w        {r3, r4, r5, r6, fp, pc}
