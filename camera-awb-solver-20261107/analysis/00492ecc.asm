00492ecc: ldr          r3, [r5, #-0x4]
00492ed0: str          r3, [r2, #4]
00492ed2: bne          #0x492ec2
00492ed4: ldr.w        r2, [r4, #0xc8]
00492ed8: ldr.w        r1, [r8, #0x2a4]
00492edc: movw         r0, #0xf5a0
00492ee0: movt         r0, #0x57
00492ee4: movs         r3, #1
00492ee6: str          r7, [sp]
00492ee8: bl           #0x442b80
00492eec: cbz          r7, #0x492efc
00492eee: subs         r0, r1, r2
00492ef0: mov          r1, r7
00492ef2: ldr          r3, [r2]
00492ef4: str          r3, [r0, r2]
00492ef6: adds         r2, r2, #4
00492ef8: subs         r1, r1, #1
00492efa: bne          #0x492ef2
00492efc: strb.w       sl, [r8, #0x314]
00492f00: ldr.w        r3, [r4, #0xc4]
00492f04: cbnz         r3, #0x492f76
00492f06: ldr.w        r5, [r4, #0xd4]
00492f0a: cmp          r5, #0
00492f0c: beq.w        #0x493042
00492f10: ldr.w        r3, [r4, #0xd0]
00492f14: cmp          r3, #0
00492f16: beq.w        #0x493042
00492f1a: ldr.w        r1, [r8, #0x2b0]
00492f1e: movw         r0, #0xf5a0
00492f22: movt         r0, #0x57
00492f26: movs         r3, #1
00492f28: mov          r2, r5
00492f2a: str          r7, [sp]
00492f2c: bl           #0x442b80
00492f30: cbz          r7, #0x492f48
00492f32: subs         r0, r1, r5
00492f34: mov          r1, r7
00492f36: adds         r2, r0, r5
00492f38: ldr          r3, [r5], #8
00492f3c: subs         r1, r1, #1
00492f3e: str          r3, [r2]
00492f40: ldr          r3, [r5, #-0x4]
00492f44: str          r3, [r2, #4]
00492f46: bne          #0x492f36
00492f48: ldr.w        r2, [r4, #0xd0]
00492f4c: ldr.w        r1, [r8, #0x2ac]
00492f50: movw         r0, #0xf5a0
00492f54: movt         r0, #0x57
00492f58: movs         r3, #1
00492f5a: str          r7, [sp]
00492f5c: bl           #0x442b80
00492f60: cbz          r7, #0x492f70
00492f62: subs         r0, r1, r2
00492f64: mov          r1, r7
00492f66: ldr          r3, [r2]
00492f68: str          r3, [r0, r2]
00492f6a: adds         r2, r2, #4
00492f6c: subs         r1, r1, #1
00492f6e: bne          #0x492f66
00492f70: strb.w       sl, [r8, #0x315]
00492f74: b            #0x493042
00492f76: ldr.w        r5, [r4, #0xdc]
00492f7a: cbz          r5, #0x492fdc
00492f7c: ldr.w        r3, [r4, #0xd8]
00492f80: cbz          r3, #0x492fdc
00492f82: ldr.w        r1, [r8, #0x2b8]
00492f86: movw         r0, #0xf5a0
00492f8a: movt         r0, #0x57
00492f8e: movs         r3, #1
00492f90: mov          r2, r5
00492f92: str          r7, [sp]
00492f94: bl           #0x442b80
00492f98: cbz          r7, #0x492fb0
00492f9a: subs         r0, r1, r5
00492f9c: mov          r1, r7
00492f9e: adds         r2, r0, r5
00492fa0: ldr          r3, [r5], #8
00492fa4: subs         r1, r1, #1
00492fa6: str          r3, [r2]
00492fa8: ldr          r3, [r5, #-0x4]
00492fac: str          r3, [r2, #4]
00492fae: bne          #0x492f9e
00492fb0: ldr.w        r2, [r4, #0xd8]
00492fb4: ldr.w        r1, [r8, #0x2b4]
00492fb8: movw         r0, #0xf5a0
00492fbc: movt         r0, #0x57
00492fc0: movs         r3, #1
00492fc2: str          r7, [sp]
00492fc4: bl           #0x442b80
00492fc8: cbz          r7, #0x492fd8
00492fca: subs         r0, r1, r2
00492fcc: mov          r1, r7
00492fce: ldr          r3, [r2]
00492fd0: str          r3, [r0, r2]
00492fd2: adds         r2, r2, #4
00492fd4: subs         r1, r1, #1
00492fd6: bne          #0x492fce
00492fd8: strb.w       sl, [r8, #0x316]
00492fdc: ldr.w        r5, [r4, #0xe4]
00492fe0: cbz          r5, #0x493042
00492fe2: ldr.w        r3, [r4, #0xe0]
00492fe6: cbz          r3, #0x493042
00492fe8: ldr.w        r1, [r8, #0x2c0]
00492fec: movw         r0, #0xf5a0
00492ff0: movt         r0, #0x57
00492ff4: movs         r3, #1
00492ff6: mov          r2, r5
00492ff8: str          r7, [sp]
00492ffa: bl           #0x442b80
00492ffe: cbz          r7, #0x493016
00493000: subs         r0, r1, r5
00493002: mov          r1, r7
00493004: adds         r2, r0, r5
00493006: ldr          r3, [r5], #8
0049300a: subs         r1, r1, #1
0049300c: str          r3, [r2]
0049300e: ldr          r3, [r5, #-0x4]
00493012: str          r3, [r2, #4]
00493014: bne          #0x493004
00493016: ldr.w        r2, [r4, #0xe0]
0049301a: ldr.w        r1, [r8, #0x2bc]
0049301e: movw         r0, #0xf5a0
00493022: movt         r0, #0x57
00493026: movs         r3, #1
00493028: str          r7, [sp]
0049302a: bl           #0x442b80
0049302e: cbz          r7, #0x49303e
00493030: subs         r0, r1, r2
00493032: mov          r1, r7
00493034: ldr          r3, [r2]
00493036: str          r3, [r0, r2]
00493038: adds         r2, r2, #4
0049303a: subs         r1, r1, #1
0049303c: bne          #0x493034
0049303e: strb.w       sl, [r8, #0x317]
00493042: ldr.w        r5, [r4, #0xec]
00493046: cbz          r5, #0x4930a8
00493048: ldr.w        r3, [r4, #0xe8]
0049304c: cbz          r3, #0x4930a8
0049304e: ldr.w        r1, [r8, #0x2c8]
00493052: movw         r0, #0xf5a0
00493056: movt         r0, #0x57
0049305a: movs         r3, #1
0049305c: mov          r2, r5
0049305e: str          r7, [sp]
00493060: bl           #0x442b80
00493064: cbz          r7, #0x49307c
00493066: subs         r6, r1, r5
00493068: mov          r1, r7
0049306a: adds         r2, r6, r5
0049306c: ldr          r3, [r5], #8
00493070: subs         r1, r1, #1
00493072: str          r3, [r2]
00493074: ldr          r3, [r5, #-0x4]
00493078: str          r3, [r2, #4]
0049307a: bne          #0x49306a
0049307c: ldr.w        r2, [r4, #0xe8]
00493080: ldr.w        r1, [r8, #0x2c4]
00493084: movw         r0, #0xf5a0
00493088: movt         r0, #0x57
0049308c: movs         r3, #1
0049308e: str          r7, [sp]
00493090: bl           #0x442b80
00493094: cbz          r7, #0x4930a4
00493096: subs         r0, r1, r2
00493098: mov          r1, r7
0049309a: ldr          r3, [r2]
0049309c: str          r3, [r0, r2]
0049309e: adds         r2, r2, #4
004930a0: subs         r1, r1, #1
004930a2: bne          #0x49309a
004930a4: strb.w       sl, [r8, #0x318]
004930a8: strb.w       r7, [r8, #0x2a0]
004930ac: ldr.w        r3, [r4, #0xbc]
004930b0: strb.w       sl, [sb]
004930b4: str.w        r3, [r8, #0x29c]
004930b8: movs         r0, #0
004930ba: pop.w        {r1, r2, r3, r4, r5, r6, r7, r8, sb, sl, fp, pc}
004930be: cbz          r1, #0x4930ca
004930c0: ldr.w        r3, [r4, #0xc8]
004930c4: cbz          r3, #0x4930ca
004930c6: movs         r3, #1
004930c8: b            #0x4930cc
004930ca: movs         r3, #0
004930cc: ldr.w        r2, [r4, #0xc8]
004930d0: movw         r0, #0xef40
004930d4: movt         r0, #0x57
004930d8: bl           #0x442b80
004930dc: ldr.w        r1, [r4, #0xd4]
004930e0: cbz          r1, #0x4930f2
004930e2: ldr.w        r3, [r4, #0xd0]
004930e6: cbz          r3, #0x4930f2
004930e8: ldr.w        r3, [r4, #0xc4]
004930ec: cbnz         r3, #0x4930f2
004930ee: movs         r3, #1
004930f0: b            #0x4930f4
004930f2: movs         r3, #0
004930f4: ldr.w        r2, [r4, #0xd0]
004930f8: movw         r0, #0xef88
004930fc: movt         r0, #0x57
00493100: bl           #0x442b80
00493104: ldr.w        r1, [r4, #0xdc]
00493108: cbz          r1, #0x49311c
0049310a: ldr.w        r3, [r4, #0xd8]
0049310e: cbz          r3, #0x49311c
00493110: ldr.w        r3, [r4, #0xc4]
00493114: cmp          r3, #1
00493116: bne          #0x49311c
00493118: movs         r3, #1
0049311a: b            #0x49311e
0049311c: movs         r3, #0
0049311e: ldr.w        r2, [r4, #0xd8]
00493122: movw         r0, #0xefd0
00493126: movt         r0, #0x57
0049312a: bl           #0x442b80
0049312e: ldr.w        r1, [r4, #0xe4]
00493132: cbz          r1, #0x493146
00493134: ldr.w        r3, [r4, #0xe0]
00493138: cbz          r3, #0x493146
0049313a: ldr.w        r3, [r4, #0xc4]
0049313e: cmp          r3, #1
00493140: bne          #0x493146
00493142: movs         r3, #1
00493144: b            #0x493148
00493146: movs         r3, #0
00493148: ldr.w        r2, [r4, #0xe0]
0049314c: movw         r0, #0xf018
00493150: movt         r0, #0x57
00493154: bl           #0x442b80
00493158: ldr.w        r1, [r4, #0xec]
0049315c: cbz          r1, #0x493168
0049315e: ldr.w        r3, [r4, #0xe8]
00493162: cbz          r3, #0x493168
00493164: movs         r3, #1
00493166: b            #0x49316a
00493168: movs         r3, #0
0049316a: ldr.w        r2, [r4, #0xe8]
0049316e: movw         r0, #0xf060
00493172: movt         r0, #0x57
00493176: bl           #0x442b80
0049317a: movs         r0, #0
0049317c: pop.w        {r1, r2, r3, r4, r5, r6, r7, r8, sb, sl, fp, pc}
00493180: movs         r0, #0
00493182: pop.w        {r1, r2, r3, r4, r5, r6, r7, r8, sb, sl, fp, pc}
00493186: movs         r0, r0
00493188: push.w       {r4, r5, r6, r7, fp, lr}
0049318c: add.w        fp, sp, #0x10
00493190: mov          r7, r2
00493192: movs         r3, #0
00493194: strb         r3, [r7]
00493196: strb.w       r3, [r0, #0x31c]
0049319a: ldrb.w       r3, [r1, #0x118]
0049319e: mov          r4, r1
004931a0: mov          r5, r0
004931a2: cbz          r3, #0x493204
004931a4: ldr.w        r3, [r1, #0xf8]
004931a8: movs         r6, #0
004931aa: str.w        r3, [r0, #0x2cc]
004931ae: ldr.w        r3, [r1, #0xfc]
004931b2: str.w        r3, [r0, #0x2d0]
004931b6: ldr.w        r3, [r1, #0x110]
004931ba: cbz          r3, #0x4931f6
004931bc: ldr.w        r3, [r5, #0x2d8]
004931c0: mov          r1, r6
004931c2: mov          r0, r3
004931c4: ldr          r3, [r3]
004931c6: ldr          r2, [r3, #8]
004931c8: blx          r2
004931ca: ldr.w        r3, [r4, #0x114]
004931ce: mov          r1, r6
004931d0: ldr.w        r2, [r3, r6, lsl #2]
004931d4: str          r2, [r0]
004931d6: ldr.w        r3, [r5, #0x2d4]
004931da: mov          r0, r3
004931dc: ldr          r3, [r3]
004931de: ldr          r2, [r3, #8]
004931e0: blx          r2
004931e2: ldr.w        r3, [r4, #0x108]
004931e6: ldr.w        r2, [r3, r6, lsl #2]
004931ea: adds         r6, r6, #1
004931ec: str          r2, [r0]
004931ee: ldr.w        r1, [r4, #0x110]
004931f2: cmp          r6, r1
004931f4: blo          #0x4931bc
004931f6: movs         r3, #1
004931f8: strb         r3, [r7]
004931fa: strb.w       r3, [r5, #0x31c]
004931fe: movs         r0, #0
00493200: pop.w        {r4, r5, r6, r7, fp, pc}
00493204: movs         r0, #0
00493206: pop.w        {r4, r5, r6, r7, fp, pc}
0049320a: movs         r0, r0
0049320c: push.w       {r4, r5, r6, r7, r8, sb, sl, fp, lr}
00493210: add.w        fp, sp, #0x1c
00493214: sub          sp, #0x34
00493216: mov          r4, r0
00493218: ldr.w        r0, [r0, #0x110]
0049321c: mov          r5, r1
0049321e: ldrd         r2, r3, [r5, #0x28]
00493222: strd         r0, r2, [sp, #0x18]
00493226: ldr.w        r0, [r4, #0x138]
0049322a: ldrd         sl, sb, [r5, #0x18]
0049322e: ldr          r1, [r5, #0x14]
00493230: ldrd         lr, r7, [r5, #0x20]
00493234: ldrd         r6, r8, [r4, #0x114]
00493238: strd         r0, r3, [sp, #0x10]
0049323c: movw         r0, #0xf0a8
00493240: movt         r0, #0x57
00493244: str          r3, [sp, #0xc]
00493246: str          r2, [sp, #8]
00493248: mov          r3, sb
0049324a: mov          r2, sl
0049324c: strd         r1, r6, [sp, #0x20]
00493250: strd         sb, sl, [sp, #0x28]
00493254: str.w        lr, [sp, #0x30]
00493258: str          r7, [sp, #4]
0049325a: str.w        lr, [sp]
0049325e: bl           #0x442b80
00493262: ldr          r3, [sp, #0x10]
00493264: movw         r0, #0xf160
00493268: movt         r0, #0x57
0049326c: ldr          r1, [sp, #0x18]
0049326e: str          r3, [sp]
00493270: mov          r3, r8
00493272: mov          r2, r6
00493274: bl           #0x442b80
00493278: ldrh         r3, [r5, #0x30]
0049327a: ldr.w        lr, [sp, #0x14]
0049327e: movs         r0, #0
00493280: strh.w       r3, [r4, #0x15e]
00493284: ldrh         r3, [r5, #0x32]
00493286: strh.w       r3, [r4, #0x160]
0049328a: ldrsh.w      r2, [r5, #0x32]
0049328e: ldrsh.w      r3, [r5, #0x30]
00493292: mul          r3, r2, r3
00493296: cmp          r3, #0
00493298: ble          #0x4932e6
0049329a: ldr          r3, [sp, #0x1c]
0049329c: sub.w        r6, r1, r8
004932a0: subs         r4, r3, r7
004932a2: ldr          r3, [sp, #0x20]
004932a4: sub.w        sl, r3, r7
004932a8: ldr          r3, [sp, #0x10]
004932aa: sub.w        r3, r3, r8
004932ae: str          r3, [sp, #0x20]
004932b0: mov          sb, r3
004932b2: ldrb.w       r3, [sl, r7]
004932b6: adds         r0, r0, #1
004932b8: strb.w       r3, [r6, r8]
