005309a4: push.w       {r4, r5, fp, lr}
005309a8: add.w        fp, sp, #8
005309ac: mov          r4, r1
005309ae: ldr          r1, [pc, #0x68]
005309b0: mov          r5, r0
005309b2: ldr          r0, [pc, #0x60]
005309b4: bl           #0x426700
005309b8: adds         r1, r4, #4
005309ba: mov          r0, r5
005309bc: bl           #0x530a1c
005309c0: ldr          r1, [pc, #0x4c]
005309c2: ldr          r0, [pc, #0x48]
005309c4: bl           #0x426700
005309c8: add.w        r1, r4, #0x378
005309cc: mov          r0, r5
005309ce: bl           #0x530a1c
005309d2: ldr          r1, [pc, #0x34]
005309d4: ldr          r0, [pc, #0x2c]
005309d6: bl           #0x426700
005309da: addw         r1, r4, #0x6ec
005309de: mov          r0, r5
005309e0: bl           #0x530a1c
005309e4: ldr          r1, [pc, #0x18]
005309e6: ldr          r0, [pc, #0x14]
005309e8: bl           #0x426700
005309ec: add.w        r1, r4, #0xa60
005309f0: mov          r0, r5
005309f2: pop.w        {r4, r5, fp, lr}
005309f6: b.w          #0x530a1c
