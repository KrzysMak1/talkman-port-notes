004b70c8: push.w       {r4, r5, fp, lr}
004b70cc: add.w        fp, sp, #8
004b70d0: mov          r4, r0
004b70d2: ldr          r0, [r4, #4]
004b70d4: movw         r3, #0xaa44
004b70d8: movt         r3, #0x5e
004b70dc: str          r3, [r4]
004b70de: cbz          r0, #0x4b70ee
004b70e0: movw         r3, #0x2148
004b70e4: movt         r3, #0x5a
004b70e8: ldr          r1, [pc, #0xb4] ; literal 0x7370694e
004b70ea: ldr          r3, [r3]
004b70ec: blx          r3
004b70ee: ldr.w        r0, [r4, #0x138]
004b70f2: movs         r5, #0
004b70f4: str          r5, [r4, #4]
004b70f6: cbz          r0, #0x4b7106
004b70f8: movw         r3, #0x2148
004b70fc: movt         r3, #0x5a
004b7100: ldr          r1, [pc, #0x9c] ; literal 0x7370694e
004b7102: ldr          r3, [r3]
004b7104: blx          r3
004b7106: ldr.w        r0, [r4, #0x13c]
004b710a: str.w        r5, [r4, #0x138]
004b710e: cbz          r0, #0x4b711e
004b7110: movw         r3, #0x2148
004b7114: movt         r3, #0x5a
004b7118: ldr          r1, [pc, #0x84] ; literal 0x7370694e
004b711a: ldr          r3, [r3]
004b711c: blx          r3
004b711e: ldr.w        r0, [r4, #0x140]
004b7122: str.w        r5, [r4, #0x13c]
004b7126: cbz          r0, #0x4b7136
004b7128: movw         r3, #0x2148
004b712c: movt         r3, #0x5a
004b7130: ldr          r1, [pc, #0x6c] ; literal 0x7370694e
004b7132: ldr          r3, [r3]
004b7134: blx          r3
004b7136: ldr.w        r0, [r4, #0x144]
004b713a: str.w        r5, [r4, #0x140]
004b713e: cbz          r0, #0x4b714e
004b7140: movw         r3, #0x2148
004b7144: movt         r3, #0x5a
004b7148: ldr          r1, [pc, #0x54] ; literal 0x7370694e
004b714a: ldr          r3, [r3]
004b714c: blx          r3
004b714e: ldr.w        r0, [r4, #0x148]
004b7152: str.w        r5, [r4, #0x144]
004b7156: cbz          r0, #0x4b7166
004b7158: movw         r3, #0x2148
004b715c: movt         r3, #0x5a
004b7160: ldr          r1, [pc, #0x3c] ; literal 0x7370694e
004b7162: ldr          r3, [r3]
004b7164: blx          r3
004b7166: ldr.w        r0, [r4, #0x14c]
004b716a: str.w        r5, [r4, #0x148]
004b716e: cbz          r0, #0x4b717e
004b7170: movw         r3, #0x2148
004b7174: movt         r3, #0x5a
004b7178: ldr          r1, [pc, #0x24] ; literal 0x7370694e
004b717a: ldr          r3, [r3]
004b717c: blx          r3
004b717e: ldr.w        r0, [r4, #0x150]
004b7182: str.w        r5, [r4, #0x14c]
004b7186: cbz          r0, #0x4b7196
004b7188: movw         r3, #0x2148
004b718c: movt         r3, #0x5a
004b7190: ldr          r1, [pc, #0xc] ; literal 0x7370694e
004b7192: ldr          r3, [r3]
004b7194: blx          r3
004b7196: str.w        r5, [r4, #0x150]
004b719a: pop.w        {r4, r5, fp, pc}
