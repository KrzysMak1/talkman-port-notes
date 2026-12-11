0000432c: push         {r4, r5, r7, lr}
0000432e: sub          sp, #0x28
00004330: mov          r4, r0
00004332: ldr          r0, [pc, #0xd4]
00004334: mov          r5, r2
00004336: vldr         s0, [pc, #0xd4]
0000433a: add          r0, pc
0000433c: ldr          r0, [r0]
0000433e: ldr          r0, [r0]
00004340: str          r0, [sp, #0x24]
00004342: vldr         s2, [r5]
00004346: ldrd         r2, r0, [r1, #0x1c]
0000434a: addw         r1, r0, #0xf24
0000434e: vdiv.f32     s2, s0, s2
00004352: vstr         s2, [sp, #0x20]
00004356: vldr         s2, [r1]
0000435a: addw         r1, r0, #0xf28
0000435e: vcvt.f32.u32 s2, s2
00004362: vdiv.f32     s2, s0, s2
00004366: vstr         s2, [sp, #8]
0000436a: vldr         s2, [r1]
0000436e: addw         r1, r0, #0xf2c
00004372: add.w        r0, r0, #0xf30
00004376: vcvt.f32.u32 s2, s2
0000437a: vdiv.f32     s2, s0, s2
0000437e: vstr         s2, [sp, #0xc]
00004382: vldr         s2, [r1]
00004386: mov          r1, r2
00004388: vcvt.f32.u32 s2, s2
0000438c: vdiv.f32     s2, s0, s2
00004390: vstr         s2, [sp, #0x18]
00004394: vldr         s2, [r0]
00004398: add          r0, sp, #8
0000439a: vcvt.f32.u32 s2, s2
0000439e: vdiv.f32     s0, s0, s2
000043a2: vstr         s0, [sp, #0x1c]
000043a6: blx          #0x1878
000043aa: cmp          r0, #4
000043ac: bhi          #0x43d6
000043ae: tbb          [pc, r0]
000043b2: lsls         r6, r0, #0xc
000043b4: lsls         r2, r2, #0xc
000043b6: movs         r1, r1
000043b8: addw         r1, r5, #0xabc
000043bc: b            #0x43c8
000043be: add.w        r1, r5, #0x748
000043c2: b            #0x43c8
000043c4: add.w        r1, r5, #0xe30
000043c8: mov          r0, r4
000043ca: mov.w        r2, #0x374
000043ce: blx          #0x17f4
000043d2: movs         r0, #1
000043d4: b            #0x43f2
000043d6: ldr          r1, [pc, #0x38]
000043d8: movw         r5, #0xb85
000043dc: ldr          r2, [pc, #0x34]
000043de: ldr          r3, [pc, #0x38]
000043e0: add          r1, pc
000043e2: add          r2, pc
000043e4: strd         r5, r0, [sp]
000043e8: add          r3, pc
000043ea: movs         r0, #6
000043ec: blx          #0x1614
000043f0: movs         r0, #0
000043f2: ldr          r1, [pc, #0x28]
000043f4: ldr          r2, [sp, #0x24]
000043f6: add          r1, pc
000043f8: ldr          r1, [r1]
000043fa: ldr          r1, [r1]
000043fc: subs         r1, r1, r2
000043fe: itt          eq
00004400: addeq        sp, #0x28
00004402: popeq        {r4, r5, r7, pc}
00004404: blx          #0x17c4
00004408: ldr          r2, [r7, #0x34]
0000440a: movs         r0, r0
0000440c: movs         r4, #0
0000440e: ldr          r1, [pc, #0x1d0]
00004410: subs         r1, #0xf8
00004412: movs         r0, r0
00004414: lsrs         r1, r5
00004416: movs         r0, r0
00004418: asrs         r6, r0
0000441a: movs         r0, r0
0000441c: ldr          r6, [r7, #0x28]
0000441e: movs         r0, r0
