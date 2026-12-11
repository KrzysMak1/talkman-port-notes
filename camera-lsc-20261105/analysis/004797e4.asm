004797e4: push.w       {r4, r5, fp, lr}
004797e8: add.w        fp, sp, #8
004797ec: mov          r4, r1
004797ee: ldr          r3, [r4, #4]
004797f0: ldr          r2, [pc, #0x94] ; literal 0x10500001
004797f2: ldr          r1, [pc, #0x90] ; literal 0x10400009
004797f4: orr          r3, r3, #1
004797f8: str          r3, [r4, #4]
004797fa: movs         r3, #0x1c
004797fc: mov          r0, r4
004797fe: bl           #0x46bcb4
00479802: mov          r5, r0
00479804: cbnz         r5, #0x47980e
00479806: mvn          r0, #0x106
0047980a: pop.w        {r4, r5, fp, pc}
0047980e: ldr          r2, [pc, #0x70] ; literal 0x10500002
00479810: ldr          r1, [pc, #0x68] ; literal 0x1040000a
00479812: movs         r3, #0xa
00479814: mov          r0, r4
00479816: bl           #0x46bcb4
0047981a: cmp          r0, #0
0047981c: beq          #0x479806
0047981e: vldr         s0, [pc, #0x58]
00479822: movs         r3, #0xa
00479824: strh         r3, [r5]
00479826: strh         r3, [r5, #2]
00479828: strh         r3, [r5, #4]
0047982a: strh         r3, [r5, #6]
0047982c: movs         r3, #0x12
0047982e: vstr         s0, [r5, #8]
00479832: vstr         s0, [r5, #0xc]
00479836: vldr         s0, [pc, #0x3c]
0047983a: strh         r3, [r5, #0x18]
0047983c: movs         r3, #0xe
0047983e: strh         r3, [r5, #0x1a]
00479840: movs         r3, #0xc
00479842: vstr         s0, [r5, #0x10]
00479846: vstr         s0, [r5, #0x14]
0047984a: strb         r3, [r0, #2]
0047984c: movs         r3, #8
0047984e: movs         r2, #0
00479850: strb         r3, [r0, #7]
00479852: strb         r2, [r0, #1]
00479854: strb         r2, [r0, #3]
00479856: mvn          r3, #6
0047985a: mvn          r1, #0
0047985e: mvn          r2, #4
00479862: strb         r3, [r0, #9]
00479864: strb         r1, [r0]
00479866: strb         r1, [r0, #4]
00479868: strb         r1, [r0, #5]
0047986a: strb         r2, [r0, #6]
0047986c: strb         r2, [r0, #8]
0047986e: movs         r0, #0
00479870: pop.w        {r4, r5, fp, pc}
