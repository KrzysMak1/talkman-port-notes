00545fc8: push.w       {r2, r3, r4, r5, fp, lr}
00545fcc: add.w        fp, sp, #0x10
00545fd0: movw         r5, #0x28bc
00545fd4: movt         r5, #0x60
00545fd8: mov          r4, r0
00545fda: ldr          r1, [r5]
00545fdc: tst.w        r1, #0x800
00545fe0: beq          #0x546000
00545fe2: movw         r3, #0x9e70
00545fe6: movt         r3, #0x59
00545fea: movw         r2, #0x9d64
00545fee: movt         r2, #0x59
00545ff2: movs         r1, #3
00545ff4: str          r3, [sp]
00545ff6: movs         r3, #0xe7
00545ff8: movs         r0, #0
00545ffa: bl           #0x543bf4
00545ffe: ldr          r1, [r5]
00546000: ldr          r2, [r4, #0xc]
00546002: cmp          r2, #5
00546004: bhi          #0x54606a
00546006: tbb          [pc, r2]
0054600a: lsls         r3, r0, #0x1c
0054600c: lsrs         r3, r1, #0x1c
0054600e: asrs         r3, r2, #0x1c
00546010: mov          r0, r4
00546012: bl           #0x54609c
00546016: b            #0x54603e
00546018: mov          r0, r4
0054601a: bl           #0x546120
0054601e: b            #0x54603e
00546020: mov          r0, r4
00546022: bl           #0x546298
00546026: b            #0x54603e
00546028: mov          r0, r4
0054602a: bl           #0x5463a0
0054602e: b            #0x54603e
00546030: mov          r0, r4
00546032: bl           #0x546508
00546036: b            #0x54603e
00546038: mov          r0, r4
0054603a: bl           #0x5465f8
0054603e: mov          r4, r0
00546040: cbz          r4, #0x546064
00546042: movw         r1, #0x9398
00546046: movt         r1, #0x59
0054604a: movw         r0, #0x2d20
0054604e: movt         r0, #0x5f
00546052: movw         r2, #0x9d64
00546056: movt         r2, #0x59
0054605a: movw         r3, #0x11b
0054605e: str          r4, [sp]
00546060: bl           #0x426700
00546064: mov          r0, r4
00546066: pop.w        {r2, r3, r4, r5, fp, pc}
0054606a: tst.w        r1, #1
0054606e: beq          #0x546094
00546070: movw         r3, #0x9d80
00546074: movt         r3, #0x59
00546078: movw         r2, #0x9d64
0054607c: movt         r2, #0x59
00546080: movs         r1, #5
00546082: str          r3, [sp]
00546084: movw         r3, #0x117
00546088: movs         r0, #0
0054608a: bl           #0x543bf4
0054608e: movs         r0, #0
00546090: pop.w        {r2, r3, r4, r5, fp, pc}
00546094: movs         r0, #0
00546096: pop.w        {r2, r3, r4, r5, fp, pc}
