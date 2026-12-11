00511d34: push.w       {fp, lr}
00511d38: mov          fp, sp
00511d3a: bl           #0x4018dc
00511d3e: sub          sp, #0x14
00511d40: ldr          r3, [r0, #4]
00511d42: mov          r1, sp
00511d44: ldr          r3, [r3, #0x10]
00511d46: mov          r0, r3
00511d48: ldr          r3, [r3]
00511d4a: ldr.w        r3, [r3, #0x340]
00511d4e: blx          r3
00511d50: cbz          r0, #0x511d5e
00511d52: ldr          r1, [pc, #0x20] ; literal 0x586978 ERROR Getting Sensor Embedded data info
00511d54: ldr          r0, [pc, #0x18] ; literal 0x5ed374
00511d56: bl           #0x426700
00511d5a: movs         r0, #0
00511d5c: b            #0x511d66
00511d5e: ldr          r3, [sp, #4]
00511d60: adds         r3, #0x3f
00511d62: lsrs         r3, r3, #6
00511d64: lsls         r0, r3, #6
00511d66: add          sp, #0x14
00511d68: bl           #0x4018f4
00511d6c: pop.w        {fp, pc}
