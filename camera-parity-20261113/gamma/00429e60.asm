00429e60: push.w       {r4, r5, fp, lr}
00429e64: add.w        fp, sp, #8
00429e68: bl           #0x4018dc
00429e6c: sub          sp, #0x24
00429e6e: mov          r4, r3
00429e70: cbnz         r0, #0x429e76
00429e72: movs         r4, #0x1d
00429e74: b            #0x429eb8
00429e76: movs         r3, #0
00429e78: str          r3, [sp, #0x10]
00429e7a: mov.w        r3, #0x304
00429e7e: strh.w       r3, [sp, #0x20]
00429e82: movs         r3, #0
00429e84: strb.w       r3, [sp, #0x22]
00429e88: add          r3, sp, #0x10
00429e8a: str          r3, [sp, #8]
00429e8c: strd         r1, r2, [sp, #0x18]
00429e90: movw         r5, #0xe854
00429e94: movs         r3, #0xc
00429e96: add          r2, sp, #0x18
00429e98: movs         r1, #6
00429e9a: str          r5, [sp, #4]
00429e9c: str          r4, [sp]
00429e9e: bl           #0x4122cc
00429ea2: mov          r4, r0
00429ea4: cbnz         r4, #0x429eae
00429ea6: ldr          r3, [sp, #0x10]
00429ea8: cmp          r3, r5
00429eaa: beq          #0x429eb8
00429eac: movs         r4, #1
00429eae: ldr          r1, [pc, #0x18] ; 0x5750cc GetChromatixDataFromDriver failed with result %d
00429eb0: ldr          r0, [pc, #0x10] ; 0x5e5a58
00429eb2: mov          r2, r4
00429eb4: bl           #0x426700
00429eb8: mov          r0, r4
00429eba: add          sp, #0x24
00429ebc: bl           #0x4018f4
00429ec0: pop.w        {r4, r5, fp, pc}
