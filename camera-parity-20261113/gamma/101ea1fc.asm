101ea1fc: push.w       {r4, r5, fp, lr}
101ea200: add.w        fp, sp, #8
101ea204: movw         r3, #0x60e0
101ea208: movt         r3, #0x1024
101ea20c: mov          r4, r0
101ea20e: movs         r0, #8
101ea210: ldr          r3, [r3]
101ea212: blx          r3
101ea214: movs         r5, #0
101ea216: cbz          r0, #0x101ea226
101ea218: movw         r3, #0xca88
101ea21c: movt         r3, #0x102e
101ea220: strd         r3, r5, [r0]
101ea224: b            #0x101ea228
101ea226: movs         r0, #0
101ea228: ldr          r2, [pc, #0x4c] ; 0x1300007
101ea22a: mov          r1, r0
101ea22c: mov          r0, r4
101ea22e: bl           #0x101eb950
101ea232: cbz          r0, #0x101ea238
101ea234: pop.w        {r4, r5, fp, pc}
101ea238: movw         r3, #0x60e0
101ea23c: movt         r3, #0x1024
101ea240: movs         r0, #8
101ea242: ldr          r3, [r3]
101ea244: blx          r3
101ea246: cbz          r0, #0x101ea262
101ea248: movw         r3, #0xcaa4
101ea24c: movt         r3, #0x102e
101ea250: ldr          r2, [pc, #0x20] ; 0x1300008
101ea252: strd         r3, r5, [r0]
101ea256: mov          r1, r0
101ea258: mov          r0, r4
101ea25a: bl           #0x101eb950
101ea25e: pop.w        {r4, r5, fp, pc}
101ea262: ldr          r2, [pc, #0x10] ; 0x1300008
101ea264: movs         r0, #0
101ea266: mov          r1, r0
101ea268: mov          r0, r4
101ea26a: bl           #0x101eb950
101ea26e: pop.w        {r4, r5, fp, pc}
