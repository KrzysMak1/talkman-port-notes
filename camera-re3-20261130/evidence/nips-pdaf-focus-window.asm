004f1fec: ldr      r6, [r1, #0x14]
004f1fee: strb     r0, [r6, #0xd]
004f1ff0: push.w   {r3, r4, r5, r6, r7, r8, fp, lr}
004f1ff4: add.w    fp, sp, #0x18
004f1ff8: ldr      r6, [r1]
004f1ffa: mov      r7, r0
004f1ffc: cmp      r6, #0
004f1ffe: bgt      #0x4f2002
004f2000: udf      #0xfc
004f2002: ldr      r3, [r7]
004f2004: mov      r0, r7
004f2006: ldr      r3, [r3]
004f2008: blx      r3
004f200a: cmp      r6, r0
004f200c: bls      #0x4f2018
004f200e: ldr      r3, [r7]
004f2010: mov      r0, r7
004f2012: ldr      r3, [r3]
004f2014: blx      r3
004f2016: mov      r6, r0
004f2018: movs     r5, #0
004f201a: movs     r4, #0
004f201c: mov.w    r8, #0
004f2020: cbz      r6, #0x4f204a
004f2022: ldr      r3, [r7]
004f2024: mov      r1, r4
004f2026: mov      r0, r7
004f2028: ldr      r2, [r3, #8]
004f202a: blx      r2
004f202c: ldr      r3, [r0]
004f202e: ldr      r2, [r7]
004f2030: mov      r1, r4
004f2032: add      r8, r3
004f2034: ldr      r3, [r2, #8]
004f2036: mov      r0, r7
004f2038: blx      r3
004f203a: ldr      r3, [r0]
004f203c: cmp      r3, #0
004f203e: it       ne
004f2040: addne    r5, r5, #1
004f2042: adds     r4, r4, #1
004f2044: cmp      r4, r6
004f2046: blo      #0x4f2022
004f2048: cbnz     r5, #0x4f204c
004f204a: movs     r5, #1
004f204c: mov      r1, r8
004f204e: mov      r0, r5
004f2050: cbnz     r0, #0x4f2054
