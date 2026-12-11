100b7898: push.w       {r3, r4, fp, lr}
100b789c: add.w        fp, sp, #8
100b78a0: mov          r4, r1
100b78a2: cmp          r0, #0
100b78a4: bgt          #0x100b790c
100b78a6: beq          #0x100b7902
100b78a8: addw         r2, r0, #0x107
100b78ac: cmp          r2, #6
100b78ae: bhi          #0x100b7914
100b78b0: tbb          [pc, r2]
100b78b4: adds         r2, r4, #4
100b78b6: asrs         r0, r3, #0xc
100b78b8: lsrs         r6, r1, #4
100b78ba: lsls         r4, r0, #0x10
100b78bc: movw         r2, #0x7640
100b78c0: movt         r2, #0x102d
100b78c4: b            #0x100b7926
100b78c6: movw         r2, #0x7650
100b78ca: movt         r2, #0x102d
100b78ce: b            #0x100b7926
100b78d0: movw         r2, #0x765c
100b78d4: movt         r2, #0x102d
100b78d8: b            #0x100b7926
100b78da: movw         r2, #0x7668
100b78de: movt         r2, #0x102d
100b78e2: b            #0x100b7926
100b78e4: movw         r2, #0x7674
100b78e8: movt         r2, #0x102d
100b78ec: b            #0x100b7926
100b78ee: movw         r2, #0x7684
100b78f2: movt         r2, #0x102d
100b78f6: b            #0x100b7926
100b78f8: movw         r2, #0x7694
100b78fc: movt         r2, #0x102d
100b7900: b            #0x100b7926
100b7902: movw         r2, #0x7634
100b7906: movt         r2, #0x102d
100b790a: b            #0x100b7926
100b790c: movw         r3, #0x8ae
100b7910: cmp          r0, r3
100b7912: beq          #0x100b791e
100b7914: movw         r2, #0x76a0
100b7918: movt         r2, #0x102d
100b791c: b            #0x100b7926
100b791e: movw         r2, #0x7628
100b7922: movt         r2, #0x102d
100b7926: movw         r3, #0x60d4
100b792a: movt         r3, #0x1024
100b792e: movs         r1, #0x14
100b7930: mov          r0, r4
100b7932: ldr          r3, [r3]
100b7934: blx          r3
100b7936: pop.w        {r3, r4, fp, pc}
