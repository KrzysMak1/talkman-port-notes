0048d610: push.w       {fp, lr}
0048d614: mov          fp, sp
0048d616: mov          r2, r0
0048d618: movw         r0, #0xe6f0
0048d61c: movt         r0, #0x57
0048d620: add.w        r1, r2, #0xbc
0048d624: bl           #0x442b80
0048d628: ldr.w        r3, [r2, #0x338]
0048d62c: add.w        r0, r2, #0xbc
0048d630: str.w        r3, [r2, #0xf4]
0048d634: ldr.w        r3, [r2, #0x33c]
0048d638: str.w        r3, [r2, #0xf8]
0048d63c: ldr.w        r3, [r2, #0x340]
0048d640: str.w        r3, [r2, #0xfc]
0048d644: ldr.w        r3, [r2, #0x344]
0048d648: str.w        r3, [r2, #0x100]
0048d64c: ldr.w        r3, [r2, #0x348]
0048d650: str.w        r3, [r2, #0x104]
0048d654: ldr.w        r3, [r2, #0x330]
0048d658: str.w        r3, [r2, #0x108]
0048d65c: ldrb.w       r3, [r2, #0x358]
0048d660: strb.w       r3, [r2, #0x110]
0048d664: ldr.w        r3, [r2, #0x35c]
0048d668: str.w        r3, [r2, #0x114]
0048d66c: ldr.w        r3, [r2, #0x360]
0048d670: str.w        r3, [r2, #0x118]
0048d674: ldr.w        r3, [r2, #0x364]
0048d678: str.w        r3, [r2, #0x11c]
0048d67c: ldrb.w       r3, [r2, #0x368]
0048d680: strb.w       r3, [r2, #0x120]
0048d684: ldr.w        r3, [r2, #0x36c]
0048d688: str.w        r3, [r2, #0x124]
0048d68c: ldr.w        r3, [r2, #0x370]
0048d690: str.w        r3, [r2, #0x128]
0048d694: ldr.w        r3, [r2, #0x374]
0048d698: str.w        r3, [r2, #0x12c]
0048d69c: ldrb.w       r3, [r2, #0x378]
0048d6a0: strb.w       r3, [r2, #0x130]
0048d6a4: ldr.w        r3, [r2, #0x37c]
0048d6a8: str.w        r3, [r2, #0x134]
0048d6ac: ldr.w        r3, [r2, #0x380]
0048d6b0: str.w        r3, [r2, #0x138]
0048d6b4: ldr.w        r3, [r2, #0x384]
0048d6b8: str.w        r3, [r2, #0x13c]
0048d6bc: pop.w        {fp, pc}
