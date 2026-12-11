00492d3c: push.w       {r1, r2, r3, r4, r5, r6, r7, r8, sb, sl, fp, lr}
00492d40: add.w        fp, sp, #0x28
00492d44: ldrb.w       r3, [r1, #0x119]
00492d48: mov          sb, r2
00492d4a: mov          r4, r1
00492d4c: strb.w       r3, [r0, #0x2e4]
00492d50: ldrb.w       r3, [r1, #0xc0]
00492d54: mov          r8, r0
00492d56: cmp          r3, #1
00492d58: blo.w        #0x493180
00492d5c: ldr.w        r2, [r4, #0xc4]
00492d60: cmp          r3, #0xfc
00492d62: it           hs
00492d64: movhs        r3, #0xfc
00492d66: mov          r7, r3
00492d68: cbz          r2, #0x492d70
00492d6a: cmp          r2, #1
00492d6c: bne.w        #0x4930b8
00492d70: ldr.w        r1, [r4, #0xcc]
00492d74: cbz          r1, #0x492d7c
00492d76: ldr.w        r3, [r4, #0xc8]
00492d7a: cbnz         r3, #0x492dbe
00492d7c: ldr.w        r3, [r4, #0xd4]
00492d80: cbz          r3, #0x492d8a
00492d82: ldr.w        r3, [r4, #0xd0]
00492d86: cbz          r3, #0x492d8a
00492d88: cbz          r2, #0x492dbe
00492d8a: ldr.w        r3, [r4, #0xdc]
00492d8e: cbz          r3, #0x492d9a
00492d90: ldr.w        r3, [r4, #0xd8]
00492d94: cbz          r3, #0x492d9a
00492d96: cmp          r2, #1
00492d98: beq          #0x492dbe
00492d9a: ldr.w        r3, [r4, #0xe4]
00492d9e: cbz          r3, #0x492daa
00492da0: ldr.w        r3, [r4, #0xe0]
00492da4: cbz          r3, #0x492daa
00492da6: cmp          r2, #1
00492da8: beq          #0x492dbe
00492daa: ldr.w        r3, [r4, #0xec]
00492dae: cmp          r3, #0
00492db0: beq.w        #0x4930be
00492db4: ldr.w        r3, [r4, #0xe8]
00492db8: cmp          r3, #0
00492dba: beq.w        #0x4930be
00492dbe: cbz          r1, #0x492dcc
00492dc0: ldr.w        r3, [r4, #0xc8]
00492dc4: cmp          r3, #0
00492dc6: it           ne
00492dc8: movne        r3, #1
00492dca: bne          #0x492dce
00492dcc: movs         r3, #0
00492dce: ldr.w        r2, [r4, #0xc8]
00492dd2: movw         r0, #0xed50
00492dd6: movt         r0, #0x57
00492dda: bl           #0x442b80
00492dde: ldr.w        r1, [r4, #0xd4]
00492de2: cbz          r1, #0x492df6
00492de4: ldr.w        r3, [r4, #0xd0]
00492de8: cbz          r3, #0x492df6
00492dea: ldr.w        r3, [r4, #0xc4]
00492dee: cmp          r3, #0
00492df0: it           eq
00492df2: moveq        r3, #1
00492df4: beq          #0x492df8
00492df6: movs         r3, #0
00492df8: ldr.w        r2, [r4, #0xd0]
00492dfc: movw         r0, #0xedb0
00492e00: movt         r0, #0x57
00492e04: bl           #0x442b80
00492e08: ldr.w        r1, [r4, #0xdc]
00492e0c: cbz          r1, #0x492e20
00492e0e: ldr.w        r3, [r4, #0xd8]
00492e12: cbz          r3, #0x492e20
00492e14: ldr.w        r3, [r4, #0xc4]
00492e18: cmp          r3, #1
00492e1a: it           eq
00492e1c: moveq        r3, #1
00492e1e: beq          #0x492e22
00492e20: movs         r3, #0
00492e22: ldr.w        r2, [r4, #0xd8]
00492e26: movw         r0, #0xee10
00492e2a: movt         r0, #0x57
00492e2e: bl           #0x442b80
00492e32: ldr.w        r1, [r4, #0xe4]
00492e36: cbz          r1, #0x492e4a
00492e38: ldr.w        r3, [r4, #0xe0]
00492e3c: cbz          r3, #0x492e4a
00492e3e: ldr.w        r3, [r4, #0xc4]
00492e42: cmp          r3, #1
00492e44: it           eq
00492e46: moveq        r3, #1
00492e48: beq          #0x492e4c
00492e4a: movs         r3, #0
00492e4c: ldr.w        r2, [r4, #0xe0]
00492e50: movw         r0, #0xee78
00492e54: movt         r0, #0x57
00492e58: bl           #0x442b80
00492e5c: ldr.w        r1, [r4, #0xec]
00492e60: cbz          r1, #0x492e6e
00492e62: ldr.w        r3, [r4, #0xe8]
00492e66: cmp          r3, #0
00492e68: it           ne
00492e6a: movne        r3, #1
00492e6c: bne          #0x492e70
00492e6e: movs         r3, #0
00492e70: ldr.w        r2, [r4, #0xe8]
00492e74: movw         r0, #0xeee0
00492e78: movt         r0, #0x57
00492e7c: bl           #0x442b80
00492e80: movs         r3, #0
00492e82: strb.w       r3, [r8, #0x314]
00492e86: strb.w       r3, [r8, #0x315]
00492e8a: strb.w       r3, [r8, #0x316]
00492e8e: strb.w       r3, [r8, #0x317]
00492e92: strb.w       r3, [r8, #0x318]
00492e96: ldr.w        r5, [r4, #0xcc]
00492e9a: mov.w        sl, #1
00492e9e: cbz          r5, #0x492f00
00492ea0: ldr.w        r3, [r4, #0xc8]
00492ea4: cbz          r3, #0x492f00
00492ea6: ldr.w        r1, [r8, #0x2a8]
00492eaa: movw         r0, #0xf5a0
00492eae: movt         r0, #0x57
00492eb2: movs         r3, #1
00492eb4: mov          r2, r5
00492eb6: str          r7, [sp]
00492eb8: bl           #0x442b80
00492ebc: cbz          r7, #0x492ed4
00492ebe: subs         r0, r1, r5
00492ec0: mov          r1, r7
00492ec2: adds         r2, r0, r5
00492ec4: ldr          r3, [r5], #8
00492ec8: subs         r1, r1, #1
00492eca: str          r3, [r2]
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
