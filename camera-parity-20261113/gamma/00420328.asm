00420328: push.w       {r4, r5, r6, fp, lr}
0042032c: add.w        fp, sp, #0xc
00420330: bl           #0x4018dc
00420334: sub          sp, #0x30
00420336: mov          r5, r0
00420338: ldr          r3, [r5, #0x10]
0042033a: mov          r4, r1
0042033c: cbnz         r3, #0x420342
0042033e: ldr          r0, [pc, #0x6c] ; 0xfffffefe
00420340: b            #0x4203a0
00420342: movs         r2, #0x1c
00420344: movs         r1, #0
00420346: mov          r0, r4
00420348: bl           #0x401040
0042034c: movs         r6, #1
0042034e: movs         r3, #1
00420350: str          r6, [r4]
00420352: strb.w       r3, [sp]
00420356: ldr          r3, [r5, #0x10]
00420358: mov          r1, sp
0042035a: mov          r0, r3
0042035c: ldr          r3, [r3]
0042035e: ldr.w        r3, [r3, #0x348]
00420362: blx          r3
00420364: ldrb.w       r3, [sp]
00420368: cbnz         r3, #0x42038e
0042036a: ldr          r3, [r5, #0x10]
0042036c: add          r1, sp, #8
0042036e: mov          r0, r3
00420370: ldr          r3, [r3]
00420372: ldr.w        r3, [r3, #0x6a8]
00420376: blx          r3
00420378: cbnz         r0, #0x42038e
0042037a: movs         r3, #0
0042037c: str          r3, [r4, #8]
0042037e: ldr          r3, [sp, #0x10]
00420380: str          r3, [r4, #0xc]
00420382: ldr          r3, [sp, #0x14]
00420384: str          r3, [r4, #0x10]
00420386: ldr          r3, [sp, #0x1c]
00420388: str          r3, [r4, #0x14]
0042038a: ldr          r3, [sp, #0x20]
0042038c: b            #0x42039a
0042038e: mvn          r3, #0
00420392: strd         r3, r3, [r4, #8]
00420396: strd         r3, r3, [r4, #0x10]
0042039a: str          r3, [r4, #0x18]
0042039c: strb         r6, [r4, #4]
0042039e: movs         r0, #0
004203a0: add          sp, #0x30
004203a2: bl           #0x4018f4
004203a6: pop.w        {r4, r5, r6, fp, pc}
