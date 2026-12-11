0045b7b8: push.w       {r4, r5, r6, r7, fp, lr}
0045b7bc: add.w        fp, sp, #0x10
0045b7c0: ldr          r3, [r0, #4]
0045b7c2: mov          r4, r1
0045b7c4: cmp          r3, #4
0045b7c6: beq          #0x45b7ce
0045b7c8: ldr          r0, [pc, #0x5c]
0045b7ca: pop.w        {r4, r5, r6, r7, fp, pc}
0045b7ce: ldr          r6, [r0, #8]
0045b7d0: movs         r5, #0
0045b7d2: cbz          r6, #0x45b81c
0045b7d4: ldr          r7, [r0, #0x10]
0045b7d6: movs         r2, #0x2c
0045b7d8: mov          r0, r4
0045b7da: mov          r1, r7
0045b7dc: bl           #0x4010e0
0045b7e0: ldr          r1, [r4, #0xc]
0045b7e2: movs         r2, #0x2c
0045b7e4: cmp          r1, #0
0045b7e6: ble          #0x45b80c
0045b7e8: ldr          r3, [r4, #0x10]
0045b7ea: cmp          r3, #0
0045b7ec: ble          #0x45b80c
0045b7ee: mul          r3, r3, r1
0045b7f2: lsls         r1, r3, #2
0045b7f4: adds         r3, r7, r2
0045b7f6: add          r2, r1
0045b7f8: str          r3, [r4, #0x2c]
0045b7fa: adds         r3, r7, r2
0045b7fc: add          r2, r1
0045b7fe: str          r3, [r4, #0x30]
0045b800: adds         r3, r7, r2
0045b802: add          r2, r1
0045b804: str          r3, [r4, #0x34]
0045b806: adds         r3, r7, r2
0045b808: add          r2, r1
0045b80a: b            #0x45b814
0045b80c: movs         r3, #0
0045b80e: strd         r3, r3, [r4, #0x2c]
0045b812: str          r3, [r4, #0x34]
0045b814: str          r3, [r4, #0x38]
0045b816: cmp          r2, r6
0045b818: beq          #0x45b81c
0045b81a: ldr          r5, [pc, #8]
0045b81c: mov          r0, r5
0045b81e: pop.w        {r4, r5, r6, r7, fp, pc}
