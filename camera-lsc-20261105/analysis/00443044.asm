00443044: push.w       {r2, r3, r4, r5, r6, r7, fp, lr}
00443048: add.w        fp, sp, #0x18
0044304c: mov          r6, r0
0044304e: ldr          r4, [r6, #8]
00443050: movs         r5, #0
00443052: cbz          r4, #0x44306c
00443054: movs         r1, #0xd
00443056: mov          r0, r4
00443058: bl           #0x4458b8
0044305c: cbz          r0, #0x44306c
0044305e: ldrb.w       r3, [r4, #0x28]
00443062: mov          r5, r4
00443064: cbz          r3, #0x44306c
00443066: ldr          r3, [r4, #0x10]
00443068: adds         r3, r3, #1
0044306a: str          r3, [r4, #0x10]
0044306c: ldr          r7, [r6, #4]
0044306e: ldr          r4, [pc, #0x5c] ; literal 0xfffffefe
00443070: ldr          r0, [r7, #0x18]
00443072: bl           #0x48d610
00443076: ldr          r3, [r0]
00443078: cbnz         r3, #0x44309e
0044307a: ldr          r0, [r7, #4]
0044307c: ldr          r3, [r0, #0x3c]
0044307e: cmp          r3, #5
00443080: bne          #0x44309e
00443082: bl           #0x496218
00443086: movs         r3, #0
00443088: strb.w       r3, [r0, #0x38]
0044308c: movs         r3, #2
0044308e: movs         r2, #1
00443090: strd         r3, r2, [r0, #0x48]
00443094: strb.w       r2, [r0, #0x3a]
00443098: strb.w       r2, [r0, #0xad]
0044309c: movs         r4, #0
0044309e: ldr          r0, [r6, #8]
004430a0: cbz          r0, #0x4430b8
004430a2: ldrb.w       r3, [r0, #0x28]
004430a6: cbz          r3, #0x4430b8
004430a8: movs         r3, #0x1a
004430aa: str          r3, [sp]
004430ac: movs         r3, #1
004430ae: movs         r2, #0x92
004430b0: movs         r1, #0xd
004430b2: str          r4, [sp, #4]
004430b4: bl           #0x444990
004430b8: mov          r0, r4
004430ba: cbz          r5, #0x4430c8
004430bc: ldrb.w       r3, [r5, #0x28]
004430c0: cbz          r3, #0x4430c8
004430c2: ldr          r3, [r5, #0x10]
004430c4: subs         r3, r3, #1
004430c6: str          r3, [r5, #0x10]
004430c8: pop.w        {r2, r3, r4, r5, r6, r7, fp, pc}
