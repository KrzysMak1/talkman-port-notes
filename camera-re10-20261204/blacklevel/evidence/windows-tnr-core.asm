==== func 0050c5b8 len 290
0050c5b8: push.w     {r1, r2, r3, r4, r5, r6, fp, lr}
0050c5bc: add.w      fp, sp, #0x18
0050c5c0: ldrb.w     r3, [r0, #0x479]
0050c5c4: movs       r5, #0
0050c5c6: movs       r6, #0
0050c5c8: cmp        r3, #0
0050c5ca: mov        r4, r0
0050c5cc: beq        #0x50c69e
0050c5ce: bl         #0x50c3d4
0050c5d2: ldrb.w     r3, [r4, #0x47b]
0050c5d6: cmp        r3, #0
0050c5d8: beq        #0x50c6b0
0050c5da: add.w      r1, r4, #0x478
0050c5de: mov        r0, r4
0050c5e0: bl         #0x50d364
0050c5e4: mov        r5, r0
0050c5e6: cmp        r5, #0
0050c5e8: bne        #0x50c696
0050c5ea: ldr.w      r2, [r4, #0x2f0]
0050c5ee: ldr        r0, [pc, #0xec] ; =0x81500022 (-3.82037e-38 as float)
0050c5f0: movs       r3, #0
0050c5f2: mov        r1, sp
0050c5f4: strb.w     r3, [sp]
0050c5f8: bl         #0x43c318
0050c5fc: mov        r5, r0
0050c5fe: cmp        r5, #0
0050c600: bne        #0x50c6b0
0050c602: ldrb.w     r3, [sp]
0050c606: cbz        r3, #0x50c610
0050c608: mov        r0, r4
0050c60a: bl         #0x50cca8
0050c60e: b          #0x50c692
0050c610: ldr.w      r1, [r4, #0x2f0]
0050c614: movs       r3, #0
0050c616: add        r0, sp, #8
0050c618: str        r3, [sp, #8]
0050c61a: bl         #0x43c27c
0050c61e: ldr        r3, [sp, #8]
0050c620: mov        r5, r0
0050c622: cmp        r3, #0
0050c624: beq        #0x50c6b0
0050c626: cmp        r5, #0
0050c628: bne        #0x50c6b0
0050c62a: movs       r2, #0
0050c62c: str        r2, [sp, #4]
0050c62e: mov        r0, r3
0050c630: ldr        r3, [r3]
0050c632: add        r1, sp, #4
0050c634: ldr        r3, [r3, #8]
0050c636: blx        r3
0050c638: mov        r5, r0
0050c63a: cbnz       r5, #0x50c6b0
0050c63c: ldr        r2, [sp, #4]
0050c63e: cbz        r2, #0x50c6b0
0050c640: adds       r3, r4, #4
0050c642: movs       r1, #1
0050c644: mov        r0, r4
0050c646: bl         #0x50cc08
0050c64a: mov        r5, r0
0050c64c: cbnz       r5, #0x50c6b0
0050c64e: ldr        r2, [sp, #4]
0050c650: add.w      r3, r4, #0x80
0050c654: movs       r1, #2
0050c656: mov        r0, r4
0050c658: bl         #0x50cc08
0050c65c: mov        r5, r0
0050c65e: cbnz       r5, #0x50c6b0
0050c660: ldr        r2, [sp, #4]
0050c662: add.w      r3, r4, #0xfc
0050c666: movs       r1, #3
0050c668: mov        r0, r4
0050c66a: bl         #0x50cc08
0050c66e: mov        r5, r0
0050c670: cbnz       r5, #0x50c6b0
0050c672: ldr        r2, [sp, #4]
0050c674: add.w      r3, r4, #0x178
0050c678: movs       r1, #0xa
0050c67a: mov        r0, r4
0050c67c: bl         #0x50cc08
0050c680: mov        r5, r0
0050c682: cbnz       r5, #0x50c6b0
0050c684: ldr        r2, [sp, #4]
0050c686: add.w      r3, r4, #0x1f4
0050c68a: movs       r1, #0xb
0050c68c: mov        r0, r4
0050c68e: bl         #0x50cc08
0050c692: mov        r5, r0
0050c694: b          #0x50c6b0
0050c696: ldr        r1, [pc, #0x4c] ; =0x585cb4 (8.11478e-39 as float)
0050c698: ldr        r0, [pc, #0x44] ; =0x5ec9b8 (8.7049e-39 as float)
0050c69a: bl         #0x426700
0050c69e: strb.w     r6, [r4, #0x1f4]
0050c6a2: strb.w     r6, [r4, #0x178]
0050c6a6: strb.w     r6, [r4, #0xfc]
0050c6aa: strb.w     r6, [r4, #0x80]
0050c6ae: strb       r6, [r4, #4]
0050c6b0: ldr.w      r1, [r4, #0x2f0]
0050c6b4: movs       r3, #0
0050c6b6: add        r0, sp, #8
0050c6b8: strb.w     r6, [r4, #0x47a]
0050c6bc: strb.w     r6, [r4, #0x47c]
0050c6c0: str        r3, [sp, #8]
0050c6c2: bl         #0x43c2b0
0050c6c6: ldr        r3, [sp, #8]
0050c6c8: ldr        r1, [pc, #0x10] ; =0x81500022 (-3.82037e-38 as float)
0050c6ca: movs       r2, #0
0050c6cc: mov        r0, r3
0050c6ce: ldr        r3, [r3]
0050c6d0: ldr        r3, [r3, #0xc]
0050c6d2: blx        r3
0050c6d4: mov        r0, r5
0050c6d6: pop.w      {r1, r2, r3, r4, r5, r6, fp, pc}
==== func 0050d46c len 240
0050d46c: push.w     {r4, r5, r6, r7, r8, sb, fp, lr}
0050d470: add.w      fp, sp, #0x18
0050d474: bl         #0x4018dc
0050d478: sub        sp, #0x84
0050d47a: movs       r3, #0
0050d47c: strb.w     r3, [sp, #1]
0050d480: movs       r3, #1
0050d482: str        r3, [sp, #0x70]
0050d484: movs       r3, #2
0050d486: str        r3, [sp, #0x74]
0050d488: movs       r3, #3
0050d48a: str        r3, [sp, #0x78]
0050d48c: movs       r3, #0xa
0050d48e: str        r3, [sp, #0x7c]
0050d490: movs       r3, #0xb
0050d492: str        r3, [sp, #0x80]
0050d494: movs       r3, #0
0050d496: strb       r3, [r2]
0050d498: mov        r8, r2
0050d49a: ldr.w      r2, [r0, #0x2f0]
0050d49e: mov        r7, r0
0050d4a0: ldr        r0, [pc, #0xcc] ; =0x81500022 (-3.82037e-38 as float)
0050d4a2: mov        r6, r1
0050d4a4: add.w      r1, sp, #1
0050d4a8: bl         #0x43c318
0050d4ac: mov        r4, r0
0050d4ae: cmp        r4, #0
0050d4b0: bne        #0x50d546
0050d4b2: ldrb.w     r3, [sp, #1]
0050d4b6: cmp        r3, #1
0050d4b8: it         eq
0050d4ba: moveq      r5, #1
0050d4bc: it         ne
0050d4be: movne      r5, #0
0050d4c0: cmp        r6, #0xd
0050d4c2: bne        #0x50d510
0050d4c4: movs       r6, #0
0050d4c6: add.w      sb, sp, #0x70
0050d4ca: ldr.w      r4, [r7, #0x2f0]
0050d4ce: ldr        r1, [sb], #4
0050d4d2: add        r3, sp, #8
0050d4d4: mov        r0, r4
0050d4d6: ldr        r4, [r4]
0050d4d8: mov        r2, sp
0050d4da: ldr.w      r4, [r4, #0x560]
0050d4de: blx        r4
0050d4e0: mov        r4, r0
0050d4e2: cbnz       r4, #0x50d502
0050d4e4: ldrb.w     r3, [sp]
0050d4e8: cmp        r3, #1
0050d4ea: bne        #0x50d502
0050d4ec: mov        r3, r8
0050d4ee: add        r2, sp, #8
0050d4f0: mov        r1, r5
0050d4f2: mov        r0, r7
0050d4f4: bl         #0x50d3b4
0050d4f8: mov        r4, r0
0050d4fa: cbnz       r4, #0x50d50a
0050d4fc: ldrb.w     r3, [r8]
0050d500: cbz        r3, #0x50d550
0050d502: adds       r6, r6, #1
0050d504: cmp        r6, #5
0050d506: blo        #0x50d4ca
0050d508: b          #0x50d550
0050d50a: ldr        r1, [pc, #0x5c] ; =0x585c80 (8.11471e-39 as float)
0050d50c: ldr        r0, [pc, #0x5c] ; =0x5ec9a0 (8.70487e-39 as float)
0050d50e: b          #0x50d54a
0050d510: ldr.w      r4, [r7, #0x2f0]
0050d514: add        r3, sp, #8
0050d516: mov        r2, sp
0050d518: mov        r0, r4
0050d51a: ldr        r4, [r4]
0050d51c: mov        r1, r6
0050d51e: ldr.w      r4, [r4, #0x560]
0050d522: blx        r4
0050d524: mov        r4, r0
0050d526: cbnz       r4, #0x50d550
0050d528: ldrb.w     r3, [sp]
0050d52c: cmp        r3, #1
0050d52e: bne        #0x50d550
0050d530: add        r2, sp, #8
0050d532: mov        r3, r8
0050d534: mov        r1, r5
0050d536: mov        r0, r7
0050d538: bl         #0x50d3b4
0050d53c: mov        r4, r0
0050d53e: cbz        r4, #0x50d550
0050d540: ldr        r1, [pc, #0x24] ; =0x585c80 (8.11471e-39 as float)
0050d542: ldr        r0, [pc, #0x20] ; =0x5ec9c8 (8.70492e-39 as float)
0050d544: b          #0x50d54a
0050d546: ldr        r1, [pc, #0x18] ; =0x585ce8 (8.11485e-39 as float)
0050d548: ldr        r0, [pc, #0x10] ; =0x5ec8ec (8.70461e-39 as float)
0050d54a: mov        r2, r4
0050d54c: bl         #0x426700
0050d550: mov        r0, r4
0050d552: add        sp, #0x84
0050d554: bl         #0x4018f4
0050d558: pop.w      {r4, r5, r6, r7, r8, sb, fp, pc}
==== func 0050d364 len 80
0050d364: push.w     {r4, fp, lr}
0050d368: add.w      fp, sp, #4
0050d36c: sub        sp, #0x1c
0050d36e: movs       r3, #0
0050d370: str        r3, [sp, #0x14]
0050d372: movs       r3, #1
0050d374: mov        r4, r1
0050d376: strb       r3, [r4]
0050d378: ldr.w      r2, [r0, #0x2ec]
0050d37c: movw       r3, #0x7fcc
0050d380: ldr        r0, [r2, r3]
0050d382: cbnz       r0, #0x50d388
0050d384: movs       r0, #0xd
0050d386: b          #0x50d3ae
0050d388: add        r3, sp, #0x14
0050d38a: str        r3, [sp, #8]
0050d38c: movs       r3, #3
0050d38e: str        r3, [sp, #4]
0050d390: add        r3, sp, #0x10
0050d392: str        r3, [sp]
0050d394: movs       r3, #0
0050d396: movs       r2, #0
0050d398: movw       r1, #0x131
0050d39c: bl         #0x4122cc
0050d3a0: cbnz       r0, #0x50d3ae
0050d3a2: ldr        r3, [sp, #0x14]
0050d3a4: cmp        r3, #3
0050d3a6: bne        #0x50d3ae
0050d3a8: ldrb.w     r3, [sp, #0x10]
0050d3ac: strb       r3, [r4]
0050d3ae: add        sp, #0x1c
0050d3b0: pop.w      {r4, fp, pc}
==== func 0050d3b4 len 170
0050d3b4: push.w     {r2, r3, r4, r5, r6, r7, r8, sb, fp, lr}
0050d3b8: add.w      fp, sp, #0x20
0050d3bc: mov        r6, r3
0050d3be: movs       r3, #0
0050d3c0: mov        sb, r1
0050d3c2: mov        r1, sp
0050d3c4: strb.w     r3, [sp]
0050d3c8: strb.w     r3, [sp, #1]
0050d3cc: mov        r8, r2
0050d3ce: mov        r7, r0
0050d3d0: bl         #0x50d364
0050d3d4: mov        r5, r0
0050d3d6: cbnz       r5, #0x50d458
0050d3d8: ldrb.w     r4, [sp]
0050d3dc: cbz        r4, #0x50d454
0050d3de: ldr.w      r2, [r8, #0x2c]
0050d3e2: movs       r0, #0
0050d3e4: movs       r5, #0
0050d3e6: cbz        r2, #0x50d3fc
0050d3e8: cmp        r2, #1
0050d3ea: beq        #0x50d3f8
0050d3ec: cmp        r2, #2
0050d3ee: it         ne
0050d3f0: movne      r5, #0xe
0050d3f2: bne        #0x50d3fe
0050d3f4: ldr        r0, [pc, #0x70] ; =0x85000032 (-6.01857e-36 as float)
0050d3f6: b          #0x50d400
0050d3f8: ldr        r0, [pc, #0x68] ; =0x85000031 (-6.01857e-36 as float)
0050d3fa: b          #0x50d400
0050d3fc: ldr        r0, [pc, #0x60] ; =0x85000030 (-6.01857e-36 as float)
0050d3fe: cbnz       r5, #0x50d458
0050d400: ldr.w      r2, [r7, #0x2f0]
0050d404: add.w      r1, sp, #1
0050d408: bl         #0x43c318
0050d40c: mov        r5, r0
0050d40e: cbnz       r5, #0x50d458
0050d410: ldr.w      r2, [r7, #0x2f0]
0050d414: movs       r3, #0
0050d416: str        r3, [sp, #4]
0050d418: cbz        r2, #0x50d42c
0050d41a: ldr        r3, [r2]
0050d41c: add        r1, sp, #4
0050d41e: mov        r0, r2
0050d420: ldr.w      r3, [r3, #0x3fc]
0050d424: blx        r3
0050d426: ldr        r3, [sp, #4]
0050d428: mov        r5, r0
0050d42a: b          #0x50d42e
0050d42c: movs       r5, #0x1d
0050d42e: cbz        r3, #0x50d458
0050d430: cbnz       r5, #0x50d458
0050d432: mov        r0, r3
0050d434: ldr        r3, [r3]
0050d436: ldr        r3, [r3, #0x24]
0050d438: blx        r3
0050d43a: ldrb.w     r3, [sp, #1]
0050d43e: cmp        r3, #1
0050d440: beq        #0x50d454
0050d442: cmp.w      sb, #1
0050d446: bne        #0x50d450
0050d448: movw       r3, #0x6c08
0050d44c: ldrb       r3, [r0, r3]
0050d44e: cbz        r3, #0x50d454
0050d450: movs       r3, #0
0050d452: b          #0x50d456
0050d454: movs       r3, #1
0050d456: strb       r3, [r6]
0050d458: mov        r0, r5
0050d45a: pop.w      {r2, r3, r4, r5, r6, r7, r8, sb, fp, pc}
