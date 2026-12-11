0044fb84: push.w       {r4, r5, fp, lr}
0044fb88: add.w        fp, sp, #8
0044fb8c: movw         r3, #0x2030
0044fb90: movt         r3, #0x5a
0044fb94: ldr          r2, [pc, #0x258] ; literal 0x7370694e
0044fb96: mov          r4, r0
0044fb98: ldr          r3, [r3]
0044fb9a: movs         r1, #8
0044fb9c: mov.w        r0, #0x200
0044fba0: blx          r3
0044fba2: movs         r5, #0
0044fba4: cbz          r0, #0x44fbb4
0044fba6: movw         r3, #0x9e28
0044fbaa: movt         r3, #0x5e
0044fbae: strd         r3, r5, [r0]
0044fbb2: b            #0x44fbb6
0044fbb4: movs         r0, #0
0044fbb6: ldr          r2, [pc, #0x288] ; literal 0x10300005
0044fbb8: mov          r1, r0
0044fbba: mov          r0, r4
0044fbbc: bl           #0x457f4c
0044fbc0: cmp          r0, #0
0044fbc2: bne.w        #0x44fde0
0044fbc6: movw         r3, #0x2030
0044fbca: movt         r3, #0x5a
0044fbce: ldr          r2, [pc, #0x220] ; literal 0x7370694e
0044fbd0: movs         r1, #8
0044fbd2: ldr          r3, [r3]
0044fbd4: mov.w        r0, #0x200
0044fbd8: blx          r3
0044fbda: cbz          r0, #0x44fbea
0044fbdc: movw         r3, #0x9d9c
0044fbe0: movt         r3, #0x5e
0044fbe4: strd         r3, r5, [r0]
0044fbe8: b            #0x44fbec
0044fbea: movs         r0, #0
0044fbec: ldr          r2, [pc, #0x24c] ; literal 0x10300006
0044fbee: mov          r1, r0
0044fbf0: mov          r0, r4
0044fbf2: bl           #0x457f4c
0044fbf6: cmp          r0, #0
0044fbf8: bne.w        #0x44fde0
0044fbfc: movw         r3, #0x2030
0044fc00: movt         r3, #0x5a
0044fc04: ldr          r2, [pc, #0x1e8] ; literal 0x7370694e
0044fc06: movs         r1, #8
0044fc08: ldr          r3, [r3]
0044fc0a: mov.w        r0, #0x200
0044fc0e: blx          r3
0044fc10: cbz          r0, #0x44fc20
0044fc12: movw         r3, #0x9a38
0044fc16: movt         r3, #0x5e
0044fc1a: strd         r3, r5, [r0]
0044fc1e: b            #0x44fc22
0044fc20: movs         r0, #0
0044fc22: ldr          r2, [pc, #0x214] ; literal 0x10300007
0044fc24: mov          r1, r0
0044fc26: mov          r0, r4
0044fc28: bl           #0x457f4c
0044fc2c: cmp          r0, #0
0044fc2e: bne.w        #0x44fde0
0044fc32: bl           #0x47a164
0044fc36: ldr          r2, [pc, #0x1fc] ; literal 0x10300001
0044fc38: mov          r1, r0
0044fc3a: mov          r0, r4
0044fc3c: bl           #0x457f4c
0044fc40: cmp          r0, #0
0044fc42: bne.w        #0x44fde0
0044fc46: bl           #0x46ebcc
0044fc4a: ldr          r2, [pc, #0x1e4] ; literal 0x10300008
0044fc4c: mov          r1, r0
0044fc4e: mov          r0, r4
0044fc50: bl           #0x457f4c
0044fc54: cmp          r0, #0
0044fc56: bne.w        #0x44fde0
0044fc5a: bl           #0x477144
0044fc5e: ldr          r2, [pc, #0x1cc] ; literal 0x10300009
0044fc60: mov          r1, r0
0044fc62: mov          r0, r4
0044fc64: bl           #0x457f4c
0044fc68: cmp          r0, #0
0044fc6a: bne.w        #0x44fde0
0044fc6e: bl           #0x471898
0044fc72: ldr          r2, [pc, #0x1b4] ; literal 0x1030000c
0044fc74: mov          r1, r0
0044fc76: mov          r0, r4
0044fc78: bl           #0x457f4c
0044fc7c: cmp          r0, #0
0044fc7e: bne.w        #0x44fde0
0044fc82: bl           #0x46e9d0
0044fc86: ldr          r2, [pc, #0x19c] ; literal 0x1030000d
0044fc88: mov          r1, r0
0044fc8a: mov          r0, r4
0044fc8c: bl           #0x457f4c
0044fc90: cmp          r0, #0
0044fc92: bne.w        #0x44fde0
0044fc96: bl           #0x4784b8
0044fc9a: ldr          r2, [pc, #0x184] ; literal 0x10300003
0044fc9c: mov          r1, r0
0044fc9e: mov          r0, r4
0044fca0: bl           #0x457f4c
0044fca4: cmp          r0, #0
0044fca6: bne.w        #0x44fde0
0044fcaa: bl           #0x476cbc
0044fcae: ldr          r2, [pc, #0x16c] ; literal 0x10300004
0044fcb0: mov          r1, r0
0044fcb2: mov          r0, r4
0044fcb4: bl           #0x457f4c
0044fcb8: cmp          r0, #0
0044fcba: bne.w        #0x44fde0
0044fcbe: bl           #0x479664
0044fcc2: ldr          r2, [pc, #0x154] ; literal 0x1030000e
0044fcc4: mov          r1, r0
0044fcc6: mov          r0, r4
0044fcc8: bl           #0x457f4c
0044fccc: cmp          r0, #0
0044fcce: bne.w        #0x44fde0
0044fcd2: bl           #0x479318
0044fcd6: ldr          r2, [pc, #0x13c] ; literal 0x1030001c
0044fcd8: mov          r1, r0
0044fcda: mov          r0, r4
0044fcdc: bl           #0x457f4c
0044fce0: cmp          r0, #0
0044fce2: bne          #0x44fde0
0044fce4: bl           #0x4782a4
0044fce8: ldr          r2, [pc, #0x124] ; literal 0x1030000f
0044fcea: mov          r1, r0
0044fcec: mov          r0, r4
0044fcee: bl           #0x457f4c
0044fcf2: cmp          r0, #0
0044fcf4: bne          #0x44fde0
0044fcf6: bl           #0x47911c
0044fcfa: ldr          r2, [pc, #0x110] ; literal 0x10300011
0044fcfc: mov          r1, r0
0044fcfe: mov          r0, r4
0044fd00: bl           #0x457f4c
0044fd04: cmp          r0, #0
0044fd06: bne          #0x44fde0
0044fd08: bl           #0x474760
0044fd0c: ldr          r2, [pc, #0xf8] ; literal 0x10300013
0044fd0e: mov          r1, r0
0044fd10: mov          r0, r4
0044fd12: bl           #0x457f4c
0044fd16: cmp          r0, #0
0044fd18: bne          #0x44fde0
0044fd1a: bl           #0x479728
0044fd1e: ldr          r2, [pc, #0xe4] ; literal 0x10300014
0044fd20: mov          r1, r0
0044fd22: mov          r0, r4
0044fd24: bl           #0x457f4c
0044fd28: cmp          r0, #0
0044fd2a: bne          #0x44fde0
0044fd2c: bl           #0x476018
0044fd30: ldr          r2, [pc, #0xcc] ; literal 0x10300015
0044fd32: mov          r1, r0
0044fd34: mov          r0, r4
0044fd36: bl           #0x457f4c
0044fd3a: cmp          r0, #0
0044fd3c: bne          #0x44fde0
0044fd3e: movw         r3, #0x2030
0044fd42: movt         r3, #0x5a
0044fd46: ldr          r2, [pc, #0xa8] ; literal 0x7370694e
0044fd48: movs         r1, #8
0044fd4a: ldr          r3, [r3]
0044fd4c: mov.w        r0, #0x200
0044fd50: blx          r3
0044fd52: cbz          r0, #0x44fd62
0044fd54: movw         r3, #0x9d80
0044fd58: movt         r3, #0x5e
0044fd5c: strd         r3, r5, [r0]
0044fd60: b            #0x44fd64
0044fd62: movs         r0, #0
0044fd64: ldr          r2, [pc, #0x94] ; literal 0x10300002
0044fd66: mov          r1, r0
0044fd68: mov          r0, r4
0044fd6a: bl           #0x457f4c
0044fd6e: cbnz         r0, #0x44fde0
0044fd70: bl           #0x46c438
0044fd74: ldr          r2, [pc, #0x80] ; literal 0x10300018
0044fd76: mov          r1, r0
0044fd78: mov          r0, r4
0044fd7a: bl           #0x457f4c
0044fd7e: cbnz         r0, #0x44fde0
0044fd80: bl           #0x46e150
0044fd84: ldr          r2, [pc, #0x6c] ; literal 0x10300017
0044fd86: mov          r1, r0
0044fd88: mov          r0, r4
0044fd8a: bl           #0x457f4c
0044fd8e: cbnz         r0, #0x44fde0
0044fd90: movw         r3, #0x2030
0044fd94: movt         r3, #0x5a
0044fd98: ldr          r2, [pc, #0x54] ; literal 0x7370694e
0044fd9a: movs         r1, #8
0044fd9c: ldr          r3, [r3]
0044fd9e: mov.w        r0, #0x200
0044fda2: blx          r3
0044fda4: cbz          r0, #0x44fdb4
0044fda6: movw         r3, #0x9d2c
0044fdaa: movt         r3, #0x5e
0044fdae: strd         r3, r5, [r0]
0044fdb2: b            #0x44fdb6
0044fdb4: movs         r0, #0
0044fdb6: ldr          r2, [pc, #0x34] ; literal 0x1030001b
0044fdb8: mov          r1, r0
0044fdba: mov          r0, r4
0044fdbc: bl           #0x457f4c
0044fdc0: cbnz         r0, #0x44fde0
0044fdc2: bl           #0x471388
0044fdc6: ldr          r2, [pc, #0x20] ; literal 0x10300016
0044fdc8: mov          r1, r0
0044fdca: mov          r0, r4
0044fdcc: bl           #0x457f4c
0044fdd0: cbnz         r0, #0x44fde0
0044fdd2: bl           #0x477428
0044fdd6: ldr          r2, [pc, #0xc] ; literal 0x1030000a
0044fdd8: mov          r1, r0
0044fdda: mov          r0, r4
0044fddc: bl           #0x457f4c
0044fde0: pop.w        {r4, r5, fp, pc}
