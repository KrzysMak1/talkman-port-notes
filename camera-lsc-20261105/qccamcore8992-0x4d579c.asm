004d579c: push.w       {r4, r5, r6, r7, fp, lr}
004d57a0: add.w        fp, sp, #0x10
004d57a4: mov          r7, r2
004d57a6: cmp          r7, #0
004d57a8: mov          r4, r0
004d57aa: beq.w        #0x4d58f8
004d57ae: ldrb         r2, [r7, #0x14]
004d57b0: cmp          r2, #0
004d57b2: beq.w        #0x4d58f8
004d57b6: ldr.w        r3, [r0, #0x138]
004d57ba: cmp          r3, #1
004d57bc: beq.w        #0x4d58e4
004d57c0: ldrb.w       r3, [r0, #0xac]
004d57c4: cmp          r3, #0
004d57c6: beq.w        #0x4d58e4
004d57ca: ldr          r3, [r1]
004d57cc: cmp          r3, #5
004d57ce: bne          #0x4d57da
004d57d0: vldr         s2, [pc, #0x138]
004d57d4: vldr         s3, [pc, #0x130]
004d57d8: b            #0x4d57e2
004d57da: vldr         s2, [pc, #0x128]
004d57de: vldr         s3, [pc, #0x120]
004d57e2: strb.w       r2, [r4, #0x70]
004d57e6: ldr          r3, [r7, #0xc]
004d57e8: vldr         s0, [r4, #0xb0]
004d57ec: vldr         s4, [pc, #0x10c]
004d57f0: str          r3, [r4, #0x68]
004d57f2: ldr          r3, [r7, #0x10]
004d57f4: vmul.f32     s1, s0, s3
004d57f8: movs         r5, #0
004d57fa: str          r3, [r4, #0x6c]
004d57fc: vldr         s0, [r7, #0x18]
004d5800: cmp          r3, #0
004d5802: vmla.f32     s1, s0, s2
004d5806: vmul.f32     s0, s1, s4
004d580a: vstr         s0, [r4, #0x74]
004d580e: ble          #0x4d58d4
004d5810: ldr          r3, [r4, #0x68]
004d5812: mov.w        lr, #0
004d5816: mul          r2, r3, r5
004d581a: cmp          r3, #0
004d581c: ble          #0x4d58cc
004d581e: lsls         r6, r2, #2
004d5820: ldr          r3, [r7, #0x30]
004d5822: ldr.w        r2, [r4, #0xc8]
004d5826: ldr.w        r1, [r4, #0x8c]
004d582a: add          r3, r6
004d582c: add          r2, r6
004d582e: vldr         s0, [r3]
004d5832: vldr         s1, [r2]
004d5836: adds         r0, r6, r1
004d5838: add.w        lr, lr, #1
004d583c: vmul.f32     s0, s0, s2
004d5840: vmla.f32     s0, s1, s3
004d5844: vmul.f32     s0, s0, s4
004d5848: vstr         s0, [r0]
004d584c: ldr          r3, [r7, #0x38]
004d584e: ldr.w        r2, [r4, #0xd0]
004d5852: ldr.w        r1, [r4, #0x94]
004d5856: add          r3, r6
004d5858: add          r2, r6
004d585a: vldr         s0, [r3]
004d585e: vldr         s1, [r2]
004d5862: add          r1, r6
004d5864: vmul.f32     s0, s0, s2
004d5868: vmla.f32     s0, s1, s3
004d586c: vmul.f32     s0, s0, s4
004d5870: vstr         s0, [r1]
004d5874: ldr          r3, [r7, #0x2c]
004d5876: ldr.w        r2, [r4, #0xc4]
004d587a: ldr.w        r0, [r4, #0x88]
004d587e: add          r3, r6
004d5880: add          r2, r6
004d5882: vldr         s0, [r3]
004d5886: vldr         s1, [r2]
004d588a: adds         r1, r6, r0
004d588c: vmul.f32     s0, s0, s2
004d5890: vmla.f32     s0, s1, s3
004d5894: vmul.f32     s0, s0, s4
004d5898: vstr         s0, [r1]
004d589c: ldr          r3, [r7, #0x34]
004d589e: ldr.w        r2, [r4, #0xcc]
004d58a2: ldr.w        r0, [r4, #0x90]
004d58a6: add          r3, r6
004d58a8: add          r2, r6
004d58aa: vldr         s0, [r3]
004d58ae: vldr         s1, [r2]
004d58b2: adds         r1, r6, r0
004d58b4: adds         r6, r6, #4
004d58b6: vmul.f32     s0, s0, s2
004d58ba: vmla.f32     s0, s1, s3
004d58be: vmul.f32     s0, s0, s4
004d58c2: vstr         s0, [r1]
004d58c6: ldr          r3, [r4, #0x68]
004d58c8: cmp          lr, r3
004d58ca: blt          #0x4d5820
004d58cc: ldr          r3, [r4, #0x6c]
004d58ce: adds         r5, r5, #1
004d58d0: cmp          r5, r3
004d58d2: blt          #0x4d5810
004d58d4: add.w        r1, r4, #0x5c
004d58d8: add.w        r0, r4, #0x98
004d58dc: bl           #0x4d4cc4
004d58e0: pop.w        {r4, r5, r6, r7, fp, pc}
004d58e4: add.w        r0, r4, #0x98
004d58e8: mov          r1, r7
004d58ea: bl           #0x4d4cc4
004d58ee: add.w        r0, r4, #0x5c
004d58f2: mov          r1, r7
004d58f4: bl           #0x4d4cc4
004d58f8: pop.w        {r4, r5, r6, r7, fp, pc}
