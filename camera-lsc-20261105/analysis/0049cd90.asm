0049cd90: push.w       {r3, r4, r5, r6, fp, lr}
0049cd94: add.w        fp, sp, #0x10
0049cd98: mov          r5, r1
0049cd9a: mov          r4, r0
0049cd9c: movs         r0, #0
0049cd9e: mov          r6, r2
0049cda0: cbz          r5, #0x49cdd2
0049cda2: ldrh.w       r3, [r1, #0x52]
0049cda6: mov          r0, r5
0049cda8: strh.w       r3, [r4, #0x6c]
0049cdac: ldrh.w       r3, [r1, #0x54]
0049cdb0: add.w        r1, r4, #0x50
0049cdb4: strh.w       r3, [r4, #0x6e]
0049cdb8: bl           #0x49ce08
0049cdbc: cbnz         r0, #0x49ce00
0049cdbe: add.w        r1, r4, #0x10
0049cdc2: mov          r0, r5
0049cdc4: bl           #0x49ced4
0049cdc8: cbnz         r0, #0x49ce00
0049cdca: mov          r0, r4
0049cdcc: bl           #0x4d3bc4
0049cdd0: cbnz         r0, #0x49ce00
0049cdd2: cbnz         r6, #0x49cde0
0049cdd4: ldrb         r3, [r4, #4]
0049cdd6: cmp          r3, #1
0049cdd8: bne          #0x49ce00
0049cdda: ldr          r0, [pc, #0x28] ; literal 0xfffffefc
0049cddc: pop.w        {r3, r4, r5, r6, fp, pc}
0049cde0: cbz          r5, #0x49ce00
0049cde2: ldrb         r3, [r4, #4]
0049cde4: cmp          r3, #1
0049cde6: bne          #0x49ce00
0049cde8: mov          r2, r5
0049cdea: mov          r1, r6
0049cdec: add.w        r0, r4, #0x20
0049cdf0: bl           #0x49d3ac
0049cdf4: cbnz         r0, #0x49ce00
0049cdf6: mov          r1, r4
0049cdf8: add.w        r0, r4, #0x20
0049cdfc: bl           #0x49edf8
0049ce00: pop.w        {r3, r4, r5, r6, fp, pc}
