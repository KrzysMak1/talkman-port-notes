005235d8: push.w       {r0, r1, r2, r3, r4, r5, r6, r7, fp, lr}
005235dc: add.w        fp, sp, #0x20
005235e0: mov          r5, r0
005235e2: ldr          r3, [r5, #4]
005235e4: mov          r7, r1
005235e6: add          r0, sp, #8
005235e8: ldr          r1, [r3, #0x28]
005235ea: mov          r6, r2
005235ec: bl           #0x43c27c
005235f0: cbnz         r0, #0x523636
005235f2: ldr          r3, [sp, #8]
005235f4: add          r1, sp, #0xc
005235f6: mov          r0, r3
005235f8: ldr          r3, [r3]
005235fa: ldr          r3, [r3, #4]
005235fc: blx          r3
005235fe: cbnz         r0, #0x523636
00523600: ldr          r2, [sp, #0xc]
00523602: movw         r3, #0x4064
00523606: movw         r4, #0x4218
0052360a: adds         r1, r2, r3
0052360c: movw         r3, #0x4060
00523610: ldrb         r3, [r2, r3]
00523612: cbz          r3, #0x523628
00523614: cmp          r3, #1
00523616: bne          #0x523636
00523618: str          r1, [sp]
0052361a: adds         r3, r2, r4
0052361c: mov          r2, r6
0052361e: mov          r1, r7
00523620: mov          r0, r5
00523622: bl           #0x523730
00523626: b            #0x523636
00523628: str          r1, [sp]
0052362a: adds         r3, r2, r4
0052362c: mov          r2, r6
0052362e: mov          r1, r7
00523630: mov          r0, r5
00523632: bl           #0x52363c
00523636: add          sp, #0x10
00523638: pop.w        {r4, r5, r6, r7, fp, pc}
