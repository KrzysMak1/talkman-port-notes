00530960: push.w       {r3, r4, r5, r6, fp, lr}
00530964: add.w        fp, sp, #0x10
00530968: mov          r4, r1
0053096a: ldr          r1, [pc, #0x34]
0053096c: mov          r5, r0
0053096e: ldr          r0, [pc, #0x2c]
00530970: mov          r6, r2
00530972: bl           #0x426700
00530976: mov          r1, r4
00530978: mov          r0, r5
0053097a: bl           #0x5309a4
0053097e: ldr          r1, [pc, #0x18]
00530980: ldr          r0, [pc, #0x10]
00530982: bl           #0x426700
00530986: mov          r1, r6
00530988: mov          r0, r5
0053098a: pop.w        {r3, r4, r5, r6, fp, lr}
0053098e: b.w          #0x5309a4
