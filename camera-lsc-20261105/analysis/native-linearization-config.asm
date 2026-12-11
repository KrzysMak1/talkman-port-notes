1dd4: push.w       {r4, r5, r6, r7, r8, sb, sl, lr}
1dd8: sub          sp, #0x10
1dda: mov          r4, r0
1ddc: cmp          r4, #0
1dde: beq.w        #0x2138
1de2: cmp          r1, #0
1de4: beq.w        #0x2138
1de8: add.w        r2, r4, #0x100
1dec: movs         r0, #0
1dee: adds         r7, r4, r0
1df0: ldrh         r3, [r1, r0]
1df2: strh.w       r3, [r7, #0x100]
1df6: adds         r3, r1, r0
1df8: adds         r0, #2
1dfa: ldrh.w       r6, [r3, #0x48]
1dfe: cmp          r0, #0x10
1e00: strh.w       r6, [r7, #0x110]
1e04: ldrh.w       r6, [r3, #0x90]
1e08: strh.w       r6, [r7, #0x120]
1e0c: ldrh.w       r3, [r3, #0xd8]
1e10: strh.w       r3, [r7, #0x130]
1e14: bne          #0x1dee
1e16: ldrh         r0, [r1, #0x10]
1e18: movw         r3, #0xfff
1e1c: add.w        sb, r4, #0x164
1e20: add.w        r8, r4, #0x176
1e24: cmp          r0, r3
1e26: it           hs
1e28: movhs        r0, r3
1e2a: strh.w       r0, [r4, #0x140]
1e2e: add.w        sl, r4, #0x152
1e32: ldrh.w       r0, [r1, #0x58]
1e36: cmp          r0, r3
1e38: it           hs
1e3a: movhs        r0, r3
1e3c: strh.w       r0, [r4, #0x152]
1e40: ldrh.w       r0, [r1, #0xe8]
1e44: cmp          r0, r3
1e46: it           hs
1e48: movhs        r0, r3
1e4a: strh.w       r0, [r4, #0x176]
1e4e: ldrh.w       r0, [r1, #0xa0]
1e52: cmp          r0, r3
1e54: it           lo
1e56: movlo        r3, r0
1e58: movs         r0, #0
1e5a: strh.w       r3, [r4, #0x164]
1e5e: add.w        r3, r4, #0x140
1e62: adds         r6, r1, r0
1e64: adds         r7, r4, r0
1e66: adds         r0, #2
1e68: ldrh         r5, [r6, #0x12]
1e6a: cmp          r0, #0xe
1e6c: strh.w       r5, [r7, #0x142]
1e70: ldrh.w       r5, [r6, #0x5a]
1e74: strh.w       r5, [r7, #0x154]
1e78: ldrh.w       r5, [r6, #0xa2]
1e7c: strh.w       r5, [r7, #0x166]
1e80: ldrh.w       r6, [r6, #0xea]
1e84: strh.w       r6, [r7, #0x178]
1e88: bne          #0x1e62
1e8a: ldrh         r0, [r1, #0x20]
1e8c: movw         r7, #0xfff
1e90: movw         r5, #0x102c
1e94: cmp          r0, r7
1e96: it           hs
1e98: movhs        r0, r7
1e9a: strh.w       r0, [r4, #0x150]
1e9e: ldrh.w       r0, [r1, #0x68]
1ea2: cmp          r0, r7
1ea4: it           hs
1ea6: movhs        r0, r7
1ea8: strh.w       r0, [r4, #0x162]
1eac: ldrh.w       r0, [r1, #0xf8]
1eb0: cmp          r0, r7
1eb2: it           hs
1eb4: movhs        r0, r7
1eb6: strh.w       r0, [r4, #0x186]
1eba: ldrh.w       r0, [r1, #0xb0]
1ebe: cmp          r0, r7
1ec0: it           lo
1ec2: movlo        r7, r0
1ec4: strh.w       r7, [r4, #0x174]
1ec8: ldr          r0, [r4, r5]
1eca: cmp          r0, #0
1ecc: beq.w        #0x2154
1ed0: ldr          r6, [r0, #4]
1ed2: cmp          r6, #0
1ed4: beq.w        #0x2154
1ed8: add.w        r0, r4, #0x188
1edc: mov          r1, r3
1ede: blx          r6
1ee0: cmp          r0, #0
1ee2: beq.w        #0x216a
1ee6: add          r5, r4
1ee8: add.w        r2, r4, #0x110
1eec: mov          r1, sl
1eee: ldr          r0, [r5]
1ef0: ldr          r3, [r0, #4]
1ef2: add.w        r0, r4, #0x1ac
1ef6: blx          r3
1ef8: cmp          r0, #0
1efa: beq.w        #0x217c
1efe: ldr          r0, [r5]
1f00: add.w        r2, r4, #0x120
1f04: mov          r1, sb
1f06: ldr          r3, [r0, #4]
1f08: add.w        r0, r4, #0x1d0
1f0c: blx          r3
1f0e: cmp          r0, #0
1f10: beq.w        #0x218e
1f14: ldr          r0, [r5]
1f16: add.w        r2, r4, #0x130
1f1a: mov          r1, r8
1f1c: ldr          r3, [r0, #4]
1f1e: add.w        r0, r4, #0x1f4
1f22: blx          r3
1f24: cmp          r0, #0
1f26: beq.w        #0x21a0
1f2a: add.w        ip, r4, #0xa4
1f2e: movw         lr, #0
1f32: ldm.w        ip, {r0, r1, r2, ip}
1f36: movt         lr, #0xfff
1f3a: ldr.w        r7, [r4, #0x10c]
1f3e: and          r1, r1, #0xf000f000
1f42: ldrd         r6, r5, [r4, #0x104]
1f46: and          r0, r0, #0xf000f000
1f4a: and          r2, r2, #0xf000f000
1f4e: bfi          r1, r6, #0x10, #0xc
1f52: ubfx         r6, r6, #0x10, #0xc
1f56: ldr.w        r3, [r4, #0x100]
1f5a: orrs         r1, r6
1f5c: str.w        r1, [r4, #0xa8]
1f60: bfi          r0, r3, #0x10, #0xc
1f64: ubfx         r1, r3, #0x10, #0xc
1f68: orrs         r0, r1
1f6a: and.w        r1, lr, r5, lsl #16
1f6e: str.w        r0, [r4, #0xa4]
1f72: orrs         r1, r2
1f74: ubfx         r2, r5, #0x10, #0xc
1f78: orrs         r1, r2
1f7a: str.w        r1, [r4, #0xac]
1f7e: mov          r1, r7
1f80: and          r2, ip, #0xf000f000
1f84: bfc          r1, #0xc, #0x14
1f88: mov.w        ip, #4
1f8c: orr.w        r1, r2, r1, lsl #16
1f90: ubfx         r2, r7, #0x10, #0xc
1f94: orrs         r1, r2
1f96: str.w        r1, [r4, #0xb0]
1f9a: add.w        r7, r4, #0xb4
1f9e: ldm          r7, {r1, r2, r3, r7}
1fa0: ldr.w        r6, [r4, #0x124]
1fa4: and          r2, r2, #0xf000f000
1fa8: ldr.w        r5, [r4, #0x12c]
1fac: and          r1, r1, #0xf000f000
1fb0: bfi          r2, r6, #0x10, #0xc
1fb4: ubfx         r6, r6, #0x10, #0xc
1fb8: ldr.w        r0, [r4, #0x128]
1fbc: orrs         r2, r6
1fbe: ldr.w        r6, [r4, #0x120]
1fc2: str.w        r2, [r4, #0xb8]
1fc6: bfi          r1, r6, #0x10, #0xc
1fca: ubfx         r2, r6, #0x10, #0xc
1fce: orrs         r1, r2
1fd0: str.w        r1, [r4, #0xb4]
1fd4: and.w        r1, lr, r0, lsl #16
1fd8: and          r2, r3, #0xf000f000
1fdc: orrs         r1, r2
1fde: ubfx         r0, r0, #0x10, #0xc
1fe2: orrs         r0, r1
1fe4: str.w        r0, [r4, #0xbc]
1fe8: mov          r0, r5
1fea: and          r1, r7, #0xf000f000
1fee: bfc          r0, #0xc, #0x14
1ff2: add.w        r3, r4, #0xc4
1ff6: orr.w        r0, r1, r0, lsl #16
1ffa: ubfx         r1, r5, #0x10, #0xc
1ffe: orrs         r0, r1
2000: str.w        r0, [r4, #0xc0]
2004: ldm          r3, {r0, r1, r2, r3}
2006: ldr.w        r7, [r4, #0x134]
200a: and          r1, r1, #0xf000f000
200e: ldr.w        r6, [r4, #0x13c]
2012: and          r0, r0, #0xf000f000
2016: bfi          r1, r7, #0x10, #0xc
201a: ubfx         r7, r7, #0x10, #0xc
201e: ldr.w        r5, [r4, #0x138]
2022: orrs         r1, r7
2024: ldr.w        r7, [r4, #0x130]
2028: str.w        r1, [r4, #0xc8]
202c: bfi          r0, r7, #0x10, #0xc
2030: ubfx         r1, r7, #0x10, #0xc
2034: orrs         r0, r1
2036: str.w        r0, [r4, #0xc4]
203a: and.w        r0, lr, r5, lsl #16
203e: and          r1, r2, #0xf000f000
2042: orrs         r0, r1
2044: ubfx         r1, r5, #0x10, #0xc
2048: orrs         r0, r1
204a: str.w        r0, [r4, #0xcc]
204e: mov          r0, r6
2050: and          r1, r3, #0xf000f000
2054: bfc          r0, #0xc, #0x14
2058: add.w        r3, r4, #0xd4
205c: orr.w        r0, r1, r0, lsl #16
2060: ubfx         r1, r6, #0x10, #0xc
2064: orrs         r0, r1
2066: str.w        r0, [r4, #0xd0]
206a: ldm          r3, {r0, r1, r2, r3}
206c: ldr.w        r7, [r4, #0x114]
2070: and          r1, r1, #0xf000f000
2074: ldr.w        r6, [r4, #0x11c]
2078: and          r0, r0, #0xf000f000
207c: bfi          r1, r7, #0x10, #0xc
2080: ubfx         r7, r7, #0x10, #0xc
2084: ldr.w        r5, [r4, #0x118]
2088: orrs         r1, r7
208a: ldr.w        r7, [r4, #0x110]
208e: str.w        r1, [r4, #0xd8]
2092: bfi          r0, r7, #0x10, #0xc
2096: ubfx         r1, r7, #0x10, #0xc
209a: movs         r7, #0
209c: orrs         r0, r1
209e: str.w        r0, [r4, #0xd4]
20a2: and.w        r0, lr, r5, lsl #16
20a6: and          r1, r2, #0xf000f000
20aa: orrs         r0, r1
20ac: ubfx         r1, r5, #0x10, #0xc
20b0: orrs         r0, r1
20b2: str.w        r0, [r4, #0xdc]
20b6: mov          r0, r6
20b8: and          r1, r3, #0xf000f000
20bc: bfc          r0, #0xc, #0x14
20c0: movs         r3, #0
20c2: orr.w        r0, r1, r0, lsl #16
20c6: ubfx         r1, r6, #0x10, #0xc
20ca: orrs         r0, r1
20cc: movs         r1, #0
20ce: str.w        r0, [r4, #0xe0]
20d2: adds         r0, r4, r1
20d4: add.w        r5, r4, r1, lsl #1
20d8: adds         r1, #2
20da: adds         r7, #1
20dc: ldrh.w       r6, [r0, #0x140]
20e0: ldr.w        r2, [r5, #0x188]
20e4: bfc          r6, #0xc, #0x14
20e8: bfi          r6, r2, #0xc, #0x12
20ec: uxth         r2, r3
20ee: add.w        r2, r4, r2, lsl #2
20f2: uxtah        r3, ip, r3
20f6: str          r6, [r2, #8]
20f8: ldrh.w       r6, [r0, #0x152]
20fc: ldr.w        lr, [r5, #0x1ac]
2100: bfc          r6, #0xc, #0x14
2104: bfi          r6, lr, #0xc, #0x12
2108: str          r6, [r2, #0xc]
210a: ldrh.w       r6, [r0, #0x164]
210e: ldr.w        lr, [r5, #0x1d0]
2112: bfc          r6, #0xc, #0x14
2116: bfi          r6, lr, #0xc, #0x12
211a: str          r6, [r2, #0x10]
211c: ldrh.w       r0, [r0, #0x176]
2120: ldr.w        r6, [r5, #0x1f4]
2124: bfc          r0, #0xc, #0x14
2128: bfi          r0, r6, #0xc, #0x12
212c: str          r0, [r2, #0x14]
212e: movs         r0, #1
2130: uxth         r2, r7
2132: cmp          r2, #9
2134: blo          #0x20d2
2136: b            #0x21d2
2138: ldr          r7, [pc, #0x9c]
213a: movw         r0, #0x1fb
213e: ldr          r2, [pc, #0x9c]
2140: ldr          r3, [pc, #0x9c]
2142: add          r7, pc
2144: strd         r0, r4, [sp]
2148: add          r2, pc
214a: str          r1, [sp, #8]
214c: add          r3, pc
214e: movs         r0, #6
2150: mov          r1, r7
2152: b            #0x21cc
2154: ldr          r1, [pc, #0xbc]
2156: movw         r7, #0x169
215a: ldr          r2, [pc, #0xbc]
215c: ldr          r3, [pc, #0xbc]
215e: add          r1, pc
2160: add          r2, pc
2162: strd         r7, r0, [sp]
2166: add          r3, pc
2168: b            #0x21b2
216a: ldr          r1, [pc, #0x9c]
216c: movw         r0, #0x15b
2170: ldr          r2, [pc, #0x98]
2172: ldr          r3, [pc, #0x9c]
2174: add          r1, pc
2176: add          r2, pc
2178: add          r3, pc
217a: b            #0x21b0
217c: ldr          r1, [pc, #0x7c]
217e: movw         r0, #0x15f
2182: ldr          r2, [pc, #0x7c]
2184: ldr          r3, [pc, #0x7c]
2186: add          r1, pc
2188: add          r2, pc
218a: add          r3, pc
218c: b            #0x21b0
218e: ldr          r1, [pc, #0x60]
2190: movw         r0, #0x163
2194: ldr          r2, [pc, #0x5c]
2196: ldr          r3, [pc, #0x60]
2198: add          r1, pc
219a: add          r2, pc
219c: add          r3, pc
219e: b            #0x21b0
21a0: ldr          r1, [pc, #0x40]
21a2: movw         r0, #0x167
21a6: ldr          r2, [pc, #0x40]
21a8: ldr          r3, [pc, #0x40]
21aa: add          r1, pc
21ac: add          r2, pc
21ae: add          r3, pc
21b0: str          r0, [sp]
21b2: movs         r0, #6
21b4: blx          #0xf54
21b8: ldr          r1, [pc, #0x64]
21ba: movw         r0, #0x202
21be: ldr          r2, [pc, #0x64]
21c0: ldr          r3, [pc, #0x64]
21c2: add          r1, pc
21c4: add          r2, pc
21c6: str          r0, [sp]
21c8: add          r3, pc
21ca: movs         r0, #6
21cc: blx          #0xf54
21d0: movs         r0, #0
21d2: add          sp, #0x10
21d4: pop.w        {r4, r5, r6, r7, r8, sb, sl, pc}
21d8: movs         r5, #0x56
21da: movs         r0, r0
21dc: movs         r5, #0xdb
21de: movs         r0, r0
21e0: cmp          r3, #0xb0
21e2: movs         r0, r0
21e4: movs         r4, #0xee
21e6: movs         r0, r0
21e8: movs         r5, #0x69
21ea: movs         r0, r0
21ec: cmp          r3, #0x92
21ee: movs         r0, r0
21f0: movs         r5, #0
21f2: movs         r0, r0
21f4: movs         r5, #0x7b
21f6: movs         r0, r0
21f8: cmp          r3, #0xa4
21fa: movs         r0, r0
21fc: movs         r5, #0x12
21fe: movs         r0, r0
2200: movs         r5, #0x8d
2202: movs         r0, r0
2204: cmp          r3, #0xb6
2206: movs         r0, r0
2208: movs         r5, #0x24
220a: movs         r0, r0
220c: movs         r5, #0x9f
220e: movs         r0, r0
2210: cmp          r3, #0xc8
2212: movs         r0, r0
2214: movs         r5, #0x3a
2216: movs         r0, r0
2218: cmp          r3, #0xfc
221a: movs         r0, r0
221c: cmp          r3, #0xda
221e: movs         r0, r0
2220: movs         r4, #0xd6
2222: movs         r0, r0
2224: cmp          r3, #0x53
2226: movs         r0, r0
2228: cmp          r3, #0x34
222a: movs         r0, r0
