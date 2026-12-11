004b71a4: push.w       {r3, r4, fp, lr}
004b71a8: add.w        fp, sp, #8
004b71ac: ldr.w        r3, [r0, #0x134]
004b71b0: ldr          r2, [r0, #8]
004b71b2: mov          r4, r1
004b71b4: ldrb         r3, [r3]
004b71b6: cmp          r2, r3
004b71b8: blt          #0x4b71c0
004b71ba: ldr          r0, [pc, #0xcc] ; literal 0xfffffefe
004b71bc: pop.w        {r3, r4, fp, pc}
004b71c0: add.w        r3, r2, r2, lsl #1
004b71c4: ldr          r2, [r0, #4]
004b71c6: lsls         r1, r3, #4
004b71c8: ldr          r3, [r4]
004b71ca: str          r3, [r1, r2]
004b71cc: ldr          r3, [r0, #8]
004b71ce: add.w        r2, r3, r3, lsl #1
004b71d2: ldr          r3, [r0, #4]
004b71d4: add.w        r2, r3, r2, lsl #4
004b71d8: ldr          r3, [r4, #0xc]
004b71da: str          r3, [r2, #0xc]
004b71dc: ldr          r3, [r0, #8]
004b71de: add.w        r2, r3, r3, lsl #1
004b71e2: ldr          r3, [r0, #4]
004b71e4: add.w        r2, r3, r2, lsl #4
004b71e8: ldr          r3, [r4, #0x18]
004b71ea: str          r3, [r2, #0x18]
004b71ec: ldr          r3, [r0, #8]
004b71ee: add.w        r2, r3, r3, lsl #1
004b71f2: ldr          r3, [r0, #4]
004b71f4: add.w        r2, r3, r2, lsl #4
004b71f8: ldr          r3, [r4, #4]
004b71fa: str          r3, [r2, #4]
004b71fc: ldr          r3, [r0, #8]
004b71fe: add.w        r2, r3, r3, lsl #1
004b7202: ldr          r3, [r0, #4]
004b7204: add.w        r2, r3, r2, lsl #4
004b7208: ldr          r3, [r4, #0x10]
004b720a: str          r3, [r2, #0x10]
004b720c: ldr          r3, [r0, #8]
004b720e: add.w        r2, r3, r3, lsl #1
004b7212: ldr          r3, [r0, #4]
004b7214: add.w        r2, r3, r2, lsl #4
004b7218: ldr          r3, [r4, #0x1c]
004b721a: str          r3, [r2, #0x1c]
004b721c: ldr          r3, [r0, #8]
004b721e: add.w        r2, r3, r3, lsl #1
004b7222: ldr          r3, [r0, #4]
004b7224: add.w        r2, r3, r2, lsl #4
004b7228: ldr          r3, [r4, #8]
004b722a: str          r3, [r2, #8]
004b722c: ldr          r3, [r0, #8]
004b722e: add.w        r2, r3, r3, lsl #1
004b7232: ldr          r3, [r0, #4]
004b7234: add.w        r2, r3, r2, lsl #4
004b7238: ldr          r3, [r4, #0x14]
004b723a: str          r3, [r2, #0x14]
004b723c: ldr          r3, [r0, #8]
004b723e: add.w        r2, r3, r3, lsl #1
004b7242: ldr          r3, [r0, #4]
004b7244: add.w        r2, r3, r2, lsl #4
004b7248: ldr          r3, [r4, #0x20]
004b724a: str          r3, [r2, #0x20]
004b724c: ldr          r3, [r0, #8]
004b724e: add.w        r2, r3, r3, lsl #1
004b7252: ldr          r3, [r0, #4]
004b7254: add.w        r2, r3, r2, lsl #4
004b7258: ldr          r3, [r4, #0x24]
004b725a: str          r3, [r2, #0x24]
004b725c: ldr          r3, [r0, #8]
004b725e: add.w        r2, r3, r3, lsl #1
004b7262: ldr          r3, [r0, #4]
004b7264: add.w        r2, r3, r2, lsl #4
004b7268: ldr          r3, [r4, #0x28]
004b726a: str          r3, [r2, #0x28]
004b726c: ldr          r3, [r0, #8]
004b726e: add.w        r2, r3, r3, lsl #1
004b7272: ldr          r3, [r0, #4]
004b7274: add.w        r2, r3, r2, lsl #4
004b7278: ldr          r3, [r4, #0x2c]
004b727a: str          r3, [r2, #0x2c]
004b727c: ldr          r3, [r0, #8]
004b727e: adds         r3, r3, #1
004b7280: str          r3, [r0, #8]
004b7282: movs         r0, #0
004b7284: pop.w        {r3, r4, fp, pc}
