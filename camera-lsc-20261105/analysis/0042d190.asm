0042d190: push.w       {r4, r5, fp, lr}
0042d194: add.w        fp, sp, #8
0042d198: sub          sp, #0x20
0042d19a: mov          r4, r0
0042d19c: ldr          r5, [r4, #4]
0042d19e: cbnz         r5, #0x42d1a4
0042d1a0: movs         r0, #0xd
0042d1a2: b            #0x42d242
0042d1a4: ldr.w        r3, [r5, #0x60c]
0042d1a8: addw         r0, r5, #0x60c
0042d1ac: ldr          r3, [r3, #0x14]
0042d1ae: blx          r3
0042d1b0: cbnz         r0, #0x42d1b6
0042d1b2: movs         r0, #0x14
0042d1b4: b            #0x42d242
0042d1b6: ldr          r3, [r4, #0xc]
0042d1b8: mov          r1, sp
0042d1ba: mov          r0, r3
0042d1bc: ldr          r3, [r3]
0042d1be: ldr.w        r3, [r3, #0x1dc]
0042d1c2: blx          r3
0042d1c4: cbnz         r0, #0x42d242
0042d1c6: ldr          r2, [sp]
0042d1c8: cmp          r2, #9
0042d1ca: bhi          #0x42d240
0042d1cc: tbb          [pc, r2]
0042d1d0: subs         r7, r2, r0
0042d1d2: lsrs         r0, r1, #0xc
0042d1d4: lsls         r6, r1, #0x14
0042d1d6: subs         r0, #0x11
0042d1d8: asrs         r4, r2, #0x10
0042d1da: movw         r3, #0x92e
0042d1de: b            #0x42d208
0042d1e0: mov.w        r3, #0xaf0
0042d1e4: b            #0x42d208
0042d1e6: mov.w        r3, #0xfa0
0042d1ea: b            #0x42d208
0042d1ec: movw         r3, #0x1068
0042d1f0: b            #0x42d208
0042d1f2: movw         r3, #0x1388
0042d1f6: b            #0x42d208
0042d1f8: movw         r3, #0x157c
0042d1fc: b            #0x42d208
0042d1fe: movw         r3, #0x1964
0042d202: b            #0x42d208
0042d204: movw         r3, #0x1d4c
0042d208: str.w        r3, [r5, #0x610]
0042d20c: ldr          r4, [r4, #0xc]
0042d20e: add          r3, sp, #0x18
0042d210: add          r2, sp, #0x10
0042d212: mov          r0, r4
0042d214: ldr          r4, [r4]
0042d216: add          r1, sp, #8
0042d218: ldr.w        r4, [r4, #0x1e0]
0042d21c: blx          r4
0042d21e: cbnz         r0, #0x42d242
0042d220: ldr          r3, [sp, #0xc]
0042d222: addw         r0, r5, #0x60c
0042d226: str.w        r3, [r5, #0x614]
0042d22a: ldr          r3, [sp, #0x14]
0042d22c: str.w        r3, [r5, #0x618]
0042d230: ldr          r3, [sp, #0x1c]
0042d232: str.w        r3, [r5, #0x61c]
0042d236: ldr.w        r3, [r5, #0x60c]
0042d23a: ldr          r3, [r3]
0042d23c: blx          r3
0042d23e: b            #0x42d242
0042d240: movs         r0, #0xe
0042d242: add          sp, #0x20
0042d244: pop.w        {r4, r5, fp, pc}
