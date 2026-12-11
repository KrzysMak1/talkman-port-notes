00469a10: push.w       {r4, r5, r6, r7, r8, sb, sl, fp, lr}
00469a14: add.w        fp, sp, #0x1c
00469a18: sub          sp, #0x8c
00469a1a: mov          r5, r0
00469a1c: ldr          r4, [r5]
00469a1e: mov          r6, r1
00469a20: movw         r3, #0xd80c
00469a24: movt         r3, #0x57
00469a28: ldr          r4, [r4, #0x3c]
00469a2a: movw         r2, #0xd818
00469a2e: movt         r2, #0x57
00469a32: ldr          r1, [r6, #4]
00469a34: strd         r6, r5, [sp, #8]
00469a38: blx          r4
00469a3a: ldr          r4, [r5]
00469a3c: movw         r3, #0xd80c
00469a40: movt         r3, #0x57
00469a44: movw         r2, #0xd820
00469a48: movt         r2, #0x57
00469a4c: ldr          r4, [r4, #0x3c]
00469a4e: ldr          r1, [r6, #8]
00469a50: mov          sl, r0
00469a52: mov          r0, r5
00469a54: blx          r4
00469a56: ldr          r4, [r5]
00469a58: movw         r3, #0xd80c
00469a5c: movt         r3, #0x57
00469a60: movw         r2, #0xd828
00469a64: movt         r2, #0x57
00469a68: ldr          r4, [r4, #0x3c]
00469a6a: ldr          r1, [r6, #0xc]
00469a6c: mov          sb, r0
00469a6e: mov          r0, r5
00469a70: blx          r4
00469a72: ldr          r4, [r5]
00469a74: movw         r3, #0xd80c
00469a78: movt         r3, #0x57
00469a7c: movw         r2, #0xd830
00469a80: movt         r2, #0x57
00469a84: ldr          r4, [r4, #0x3c]
00469a86: ldr          r1, [r6, #0x10]
00469a88: mov          r8, r0
00469a8a: mov          r0, r5
00469a8c: blx          r4
00469a8e: ldr          r4, [r5]
00469a90: movw         r3, #0xd80c
00469a94: movt         r3, #0x57
00469a98: movw         r2, #0xd838
00469a9c: movt         r2, #0x57
00469aa0: ldr          r4, [r4, #0x3c]
00469aa2: ldr          r1, [r6, #0x14]
00469aa4: mov          r7, r0
00469aa6: mov          r0, r5
00469aa8: blx          r4
00469aaa: ldr          r1, [sp, #8]
00469aac: ldr          r4, [r5]
00469aae: movw         r3, #0xd80c
00469ab2: movt         r3, #0x57
00469ab6: ldr          r1, [r1, #0x18]
00469ab8: ldr          r4, [r4, #0x3c]
00469aba: movw         r2, #0xd840
00469abe: movt         r2, #0x57
00469ac2: mov          r6, r0
00469ac4: mov          r0, r5
00469ac6: blx          r4
00469ac8: ldrd         r1, r4, [sp, #8]
00469acc: mov          r5, r0
00469ace: movw         r3, #0xd80c
00469ad2: movt         r3, #0x57
00469ad6: mov          r0, r4
00469ad8: ldr          r4, [r4]
00469ada: movw         r2, #0xd848
00469ade: movt         r2, #0x57
00469ae2: ldrb         r1, [r1, #0x1c]
00469ae4: ldr          r4, [r4, #0x28]
00469ae6: blx          r4
00469ae8: and.w        r3, r0, r5
00469aec: ands         r3, r6
00469aee: ands         r3, r7
00469af0: and.w        r3, r3, r8
00469af4: ldrd         r5, r7, [sp, #8]
00469af8: and.w        r3, r3, sb
00469afc: and.w        r3, r3, sl
00469b00: movw         r8, #0xd80c
00469b04: movt         r8, #0x57
00469b08: ldr          r4, [r7]
00469b0a: and          sb, r3, #1
00469b0e: ldrb         r3, [r5, #0x1c]
00469b10: ldr          r4, [r4, #0x74]
00469b12: mov.w        r2, #0x100
00469b16: cmp          r3, #1
00469b18: str.w        r8, [sp, #4]
00469b1c: mov          r0, r7
00469b1e: bne          #0x469b86
00469b20: movw         r3, #0xd85c
00469b24: movt         r3, #0x57
00469b28: add.w        r1, r5, #0x1e
00469b2c: str          r3, [sp]
00469b2e: movs         r3, #1
00469b30: blx          r4
00469b32: ldr          r4, [r7]
00469b34: movw         r3, #0xd868
00469b38: movt         r3, #0x57
00469b3c: mov          r6, r0
00469b3e: ldr          r4, [r4, #0x74]
00469b40: str          r3, [sp]
00469b42: movs         r3, #1
00469b44: mov.w        r2, #0x100
00469b48: addw         r1, r5, #0x21e
00469b4c: mov          r0, r7
00469b4e: str.w        r8, [sp, #4]
00469b52: blx          r4
00469b54: ldr          r4, [r7]
00469b56: movw         r3, #0xd874
00469b5a: movt         r3, #0x57
00469b5e: ldr          r1, [sp, #8]
00469b60: ldr          r4, [r4, #0x74]
00469b62: mov          r5, r0
00469b64: str          r3, [sp]
00469b66: movs         r3, #1
00469b68: mov.w        r2, #0x100
00469b6c: addw         r1, r1, #0x41e
00469b70: mov          r0, r7
00469b72: str.w        r8, [sp, #4]
00469b76: blx          r4
00469b78: and.w        r3, r0, r5
00469b7c: ands         r3, r6
00469b7e: ldr          r5, [sp, #8]
00469b80: and.w        r3, r3, sb
00469b84: b            #0x469b9c
00469b86: movw         r3, #0xd880
00469b8a: movt         r3, #0x57
00469b8e: addw         r1, r5, #0x21e
00469b92: str          r3, [sp]
00469b94: movs         r3, #1
00469b96: blx          r4
00469b98: and.w        r3, r0, sb
00469b9c: ldr          r4, [r7]
00469b9e: str          r3, [sp, #0x10]
00469ba0: movw         r3, #0xd88c
00469ba4: movt         r3, #0x57
00469ba8: ldr          r4, [r4, #0x74]
00469baa: mov.w        r2, #0x100
00469bae: str          r3, [sp]
00469bb0: movs         r3, #1
00469bb2: add.w        r1, r5, #0x6d8
00469bb6: mov          r0, r7
00469bb8: str.w        r8, [sp, #4]
00469bbc: blx          r4
00469bbe: ldr          r4, [r7]
00469bc0: movw         r3, #0xd89c
00469bc4: movt         r3, #0x57
00469bc8: str          r0, [sp, #0x88]
00469bca: ldr          r4, [r4, #0x74]
00469bcc: str          r3, [sp]
00469bce: movs         r3, #1
00469bd0: mov.w        r2, #0x100
00469bd4: addw         r1, r5, #0x8d8
00469bd8: mov          r0, r7
00469bda: str.w        r8, [sp, #4]
00469bde: blx          r4
00469be0: ldr          r4, [r7]
00469be2: movw         r2, #0xd8ac
00469be6: movt         r2, #0x57
00469bea: ldrh.w       r1, [r5, #0xad8]
00469bee: ldr          r4, [r4, #0x3c]
00469bf0: str          r0, [sp, #0x80]
00469bf2: mov          r3, r8
00469bf4: mov          r0, r7
00469bf6: blx          r4
00469bf8: ldr          r4, [r7]
00469bfa: movw         r2, #0xd8c0
00469bfe: movt         r2, #0x57
00469c02: ldr.w        r1, [r5, #0x670]
00469c06: ldr          r4, [r4, #0x3c]
00469c08: str          r0, [sp, #0x78]
00469c0a: mov          r3, r8
00469c0c: mov          r0, r7
00469c0e: blx          r4
00469c10: ldr          r4, [r7]
00469c12: movw         r2, #0xd8d4
00469c16: movt         r2, #0x57
00469c1a: ldr.w        r1, [r5, #0x6a4]
00469c1e: ldr          r4, [r4, #0x3c]
00469c20: str          r0, [sp, #0x70]
00469c22: mov          r3, r8
00469c24: mov          r0, r7
00469c26: blx          r4
00469c28: ldr          r4, [r7]
00469c2a: movw         r2, #0xd8e0
00469c2e: movt         r2, #0x57
00469c32: ldr.w        r1, [r5, #0x6a8]
00469c36: ldr          r4, [r4, #0x3c]
00469c38: str          r0, [sp, #0x68]
00469c3a: mov          r3, r8
00469c3c: mov          r0, r7
00469c3e: blx          r4
00469c40: ldr          r4, [r7]
00469c42: movw         r2, #0xd8e8
00469c46: movt         r2, #0x57
00469c4a: ldr.w        r1, [r5, #0x6ac]
00469c4e: ldr          r4, [r4, #0x3c]
00469c50: str          r0, [sp, #0x60]
00469c52: mov          r3, r8
00469c54: mov          r0, r7
00469c56: blx          r4
00469c58: ldr          r4, [r7]
00469c5a: movw         r2, #0xd8f0
00469c5e: movt         r2, #0x57
00469c62: ldr.w        r1, [r5, #0x674]
00469c66: ldr          r4, [r4, #0x3c]
00469c68: str          r0, [sp, #0x58]
00469c6a: mov          r3, r8
00469c6c: mov          r0, r7
00469c6e: blx          r4
00469c70: ldr          r4, [r7]
00469c72: movw         r2, #0xd8f4
00469c76: movt         r2, #0x57
00469c7a: ldr.w        r1, [r5, #0x678]
00469c7e: ldr          r4, [r4, #0x3c]
00469c80: str          r0, [sp, #0x50]
00469c82: mov          r3, r8
00469c84: mov          r0, r7
00469c86: blx          r4
00469c88: movw         r2, #0xd8f8
00469c8c: movt         r2, #0x57
00469c90: str          r0, [sp, #0x48]
00469c92: mov          r3, r8
00469c94: ldr          r4, [r7]
00469c96: ldr.w        r1, [r5, #0x67c]
00469c9a: mov          r0, r7
00469c9c: ldr          r4, [r4, #0x3c]
00469c9e: blx          r4
00469ca0: ldr          r4, [r7]
00469ca2: movw         r2, #0xd904
00469ca6: movt         r2, #0x57
00469caa: ldr.w        r1, [r5, #0x680]
00469cae: ldr          r4, [r4, #0x3c]
00469cb0: str          r0, [sp, #0x40]
00469cb2: mov          r3, r8
00469cb4: mov          r0, r7
00469cb6: blx          r4
00469cb8: ldr          r4, [r7]
00469cba: movw         r2, #0xd910
00469cbe: movt         r2, #0x57
00469cc2: ldr.w        r1, [r5, #0x684]
00469cc6: ldr          r4, [r4, #0x3c]
00469cc8: str          r0, [sp, #0x38]
00469cca: mov          r3, r8
00469ccc: mov          r0, r7
00469cce: blx          r4
00469cd0: ldr          r4, [r7]
00469cd2: movw         r2, #0xd918
00469cd6: movt         r2, #0x57
00469cda: ldr.w        r1, [r5, #0x688]
00469cde: ldr          r4, [r4, #0x3c]
00469ce0: str          r0, [sp, #0x30]
00469ce2: mov          r3, r8
00469ce4: mov          r0, r7
00469ce6: blx          r4
00469ce8: ldr          r4, [r7]
00469cea: movw         r2, #0xd924
00469cee: movt         r2, #0x57
00469cf2: ldr.w        r1, [r5, #0x68c]
00469cf6: ldr          r4, [r4, #0x3c]
00469cf8: str          r0, [sp, #0x28]
00469cfa: mov          r3, r8
00469cfc: mov          r0, r7
00469cfe: blx          r4
00469d00: ldr          r4, [r7]
00469d02: movw         r2, #0xd930
00469d06: movt         r2, #0x57
00469d0a: ldr.w        r1, [r5, #0x690]
00469d0e: ldr          r4, [r4, #0x3c]
00469d10: str          r0, [sp, #0x20]
00469d12: mov          r3, r8
00469d14: mov          r0, r7
00469d16: blx          r4
00469d18: ldr          r4, [r7]
00469d1a: movw         r2, #0xd93c
00469d1e: movt         r2, #0x57
00469d22: ldr.w        r1, [r5, #0x694]
00469d26: ldr          r4, [r4, #0x3c]
00469d28: str          r0, [sp, #0x18]
00469d2a: mov          r3, r8
00469d2c: mov          r0, r7
00469d2e: blx          r4
00469d30: ldr          r4, [r7]
00469d32: movw         r2, #0xd944
00469d36: movt         r2, #0x57
00469d3a: ldr.w        r1, [r5, #0x698]
00469d3e: ldr          r4, [r4, #0x3c]
00469d40: str          r0, [sp, #0x6c]
00469d42: mov          r3, r8
00469d44: mov          r0, r7
00469d46: blx          r4
00469d48: ldr          r4, [r7]
00469d4a: movw         r2, #0xd94c
00469d4e: movt         r2, #0x57
00469d52: ldr.w        r1, [r5, #0x69c]
00469d56: ldr          r4, [r4, #0x3c]
00469d58: str          r0, [sp, #0x14]
00469d5a: mov          r3, r8
00469d5c: mov          r0, r7
00469d5e: blx          r4
00469d60: ldr          r4, [r7]
00469d62: movw         r2, #0xd62c
00469d66: movt         r2, #0x57
00469d6a: ldr.w        r1, [r5, #0x6a0]
00469d6e: ldr          r4, [r4, #0x3c]
00469d70: str          r0, [sp, #0x84]
00469d72: mov          r3, r8
00469d74: mov          r0, r7
00469d76: blx          r4
00469d78: movw         r3, #0xd954
00469d7c: movt         r3, #0x57
00469d80: movw         r2, #0xd96c
00469d84: movt         r2, #0x57
00469d88: ldr.w        r1, [r5, #0x624]
00469d8c: str          r0, [sp, #0x44]
00469d8e: ldr          r4, [r7]
00469d90: mov          r0, r7
00469d92: ldr          r4, [r4, #0x3c]
00469d94: blx          r4
00469d96: ldr          r4, [r7]
00469d98: movw         r3, #0xd954
00469d9c: movt         r3, #0x57
00469da0: movw         r2, #0xd974
00469da4: movt         r2, #0x57
00469da8: ldr          r4, [r4, #0x3c]
00469daa: ldr.w        r1, [r5, #0x628]
00469dae: str          r0, [sp, #0x64]
00469db0: mov          r0, r7
00469db2: blx          r4
00469db4: ldr          r4, [r7]
00469db6: movw         r3, #0xd954
00469dba: movt         r3, #0x57
00469dbe: movw         r2, #0xd97c
00469dc2: movt         r2, #0x57
00469dc6: ldr          r4, [r4, #0x3c]
00469dc8: ldr.w        r1, [r5, #0x62c]
00469dcc: str          r0, [sp, #0x3c]
00469dce: mov          r0, r7
00469dd0: blx          r4
00469dd2: ldr          r4, [r7]
00469dd4: movw         r3, #0xd954
00469dd8: movt         r3, #0x57
00469ddc: movw         r2, #0xd984
00469de0: movt         r2, #0x57
00469de4: ldr          r4, [r4, #0x3c]
00469de6: ldr.w        r1, [r5, #0x630]
00469dea: str          r0, [sp, #0x74]
00469dec: mov          r0, r7
00469dee: blx          r4
00469df0: ldr          r4, [r7]
00469df2: movw         r3, #0xd954
00469df6: movt         r3, #0x57
00469dfa: movw         r2, #0xd98c
00469dfe: movt         r2, #0x57
00469e02: ldr          r4, [r4, #0x3c]
00469e04: ldr.w        r1, [r5, #0x634]
00469e08: str          r0, [sp, #0x34]
00469e0a: mov          r0, r7
00469e0c: blx          r4
00469e0e: ldr          r4, [r7]
00469e10: movw         r3, #0xd954
00469e14: movt         r3, #0x57
00469e18: movw         r2, #0xd994
00469e1c: movt         r2, #0x57
00469e20: ldr          r4, [r4, #0x3c]
00469e22: ldr.w        r1, [r5, #0x638]
00469e26: str          r0, [sp, #0x5c]
00469e28: mov          r0, r7
00469e2a: blx          r4
00469e2c: ldr          r4, [r7]
00469e2e: movw         r3, #0xd954
00469e32: movt         r3, #0x57
00469e36: movw         r2, #0xd99c
00469e3a: movt         r2, #0x57
00469e3e: ldr          r4, [r4, #0x3c]
00469e40: ldr.w        r1, [r5, #0x63c]
00469e44: str          r0, [sp, #0x2c]
00469e46: mov          r0, r7
00469e48: blx          r4
00469e4a: ldr          r4, [r7]
00469e4c: movw         r3, #0xd954
00469e50: movt         r3, #0x57
00469e54: movw         r2, #0xd9a4
00469e58: movt         r2, #0x57
00469e5c: ldr          r4, [r4, #0x3c]
00469e5e: ldr.w        r1, [r5, #0x640]
00469e62: str          r0, [sp, #0x7c]
00469e64: mov          r0, r7
00469e66: blx          r4
00469e68: ldr          r4, [r7]
00469e6a: movw         r3, #0xd954
00469e6e: movt         r3, #0x57
00469e72: movw         r2, #0xd9ac
00469e76: movt         r2, #0x57
00469e7a: ldr          r4, [r4, #0x3c]
00469e7c: ldr.w        r1, [r5, #0x644]
00469e80: str          r0, [sp, #0x24]
00469e82: mov          r0, r7
00469e84: blx          r4
00469e86: ldr          r4, [r7]
00469e88: movw         r3, #0xd9b4
00469e8c: movt         r3, #0x57
00469e90: movw         r2, #0xd96c
00469e94: movt         r2, #0x57
00469e98: ldr          r4, [r4, #0x3c]
00469e9a: ldr.w        r1, [r5, #0x64c]
00469e9e: str          r0, [sp, #0x54]
00469ea0: mov          r0, r7
00469ea2: blx          r4
00469ea4: movw         r3, #0xd9b4
00469ea8: movt         r3, #0x57
00469eac: movw         r2, #0xd974
00469eb0: movt         r2, #0x57
00469eb4: ldr.w        r1, [r5, #0x650]
00469eb8: str          r0, [sp, #0x1c]
00469eba: mov          r0, r7
00469ebc: ldr          r4, [r7]
00469ebe: ldr          r4, [r4, #0x3c]
00469ec0: blx          r4
00469ec2: ldr          r4, [r7]
00469ec4: movw         r3, #0xd9b4
00469ec8: movt         r3, #0x57
00469ecc: movw         r2, #0xd97c
00469ed0: movt         r2, #0x57
00469ed4: ldr          r4, [r4, #0x3c]
00469ed6: ldr.w        r1, [r5, #0x654]
00469eda: str          r0, [sp, #0x4c]
00469edc: mov          r0, r7
00469ede: blx          r4
00469ee0: ldr          r4, [r7]
00469ee2: movw         r3, #0xd9b4
00469ee6: movt         r3, #0x57
00469eea: movw         r2, #0xd984
00469eee: movt         r2, #0x57
00469ef2: ldr          r4, [r4, #0x3c]
00469ef4: ldr.w        r1, [r5, #0x658]
00469ef8: mov          sl, r0
00469efa: mov          r0, r7
00469efc: blx          r4
00469efe: ldr          r4, [r7]
00469f00: movw         r3, #0xd9b4
00469f04: movt         r3, #0x57
00469f08: movw         r2, #0xd98c
00469f0c: movt         r2, #0x57
00469f10: ldr          r4, [r4, #0x3c]
00469f12: ldr.w        r1, [r5, #0x65c]
00469f16: mov          sb, r0
00469f18: mov          r0, r7
00469f1a: blx          r4
00469f1c: ldr          r4, [r7]
00469f1e: movw         r3, #0xd9b4
00469f22: movt         r3, #0x57
00469f26: movw         r2, #0xd994
00469f2a: movt         r2, #0x57
00469f2e: ldr          r4, [r4, #0x3c]
00469f30: ldr.w        r1, [r5, #0x660]
00469f34: mov          r8, r0
00469f36: mov          r0, r7
00469f38: blx          r4
00469f3a: ldr.w        r1, [r5, #0x664]
00469f3e: ldr          r5, [sp, #0xc]
00469f40: movw         r3, #0xd9b4
00469f44: movt         r3, #0x57
00469f48: movw         r2, #0xd99c
00469f4c: movt         r2, #0x57
00469f50: ldr          r4, [r5]
00469f52: mov          r7, r0
00469f54: mov          r0, r5
00469f56: ldr          r4, [r4, #0x3c]
00469f58: blx          r4
00469f5a: ldr          r1, [sp, #8]
00469f5c: ldr          r4, [r5]
00469f5e: movw         r3, #0xd9b4
00469f62: movt         r3, #0x57
00469f66: ldr.w        r1, [r1, #0x668]
00469f6a: ldr          r4, [r4, #0x3c]
00469f6c: movw         r2, #0xd9a4
00469f70: movt         r2, #0x57
00469f74: mov          r6, r0
00469f76: mov          r0, r5
00469f78: blx          r4
00469f7a: ldrd         r1, r4, [sp, #8]
00469f7e: mov          r5, r0
00469f80: movw         r3, #0xd9b4
00469f84: movt         r3, #0x57
00469f88: mov          r0, r4
00469f8a: ldr          r4, [r4]
00469f8c: movw         r2, #0xd9ac
00469f90: movt         r2, #0x57
00469f94: ldr.w        r1, [r1, #0x66c]
00469f98: ldr          r4, [r4, #0x3c]
00469f9a: blx          r4
00469f9c: and.w        r3, r0, r5
00469fa0: ands         r3, r6
00469fa2: ands         r3, r7
00469fa4: and.w        r3, r3, r8
00469fa8: ldr          r2, [sp, #0x4c]
00469faa: and.w        r3, r3, sb
00469fae: and.w        r3, r3, sl
00469fb2: ands         r3, r2
00469fb4: ldr          r2, [sp, #0x1c]
00469fb6: ands         r3, r2
00469fb8: ldr          r2, [sp, #0x54]
00469fba: ands         r3, r2
00469fbc: ldr          r2, [sp, #0x24]
00469fbe: ands         r3, r2
00469fc0: ldr          r2, [sp, #0x7c]
00469fc2: ands         r3, r2
00469fc4: ldr          r2, [sp, #0x2c]
00469fc6: ands         r3, r2
00469fc8: ldr          r2, [sp, #0x5c]
00469fca: ands         r3, r2
00469fcc: ldr          r2, [sp, #0x34]
00469fce: ands         r3, r2
00469fd0: ldr          r2, [sp, #0x74]
00469fd2: ands         r3, r2
00469fd4: ldr          r2, [sp, #0x3c]
00469fd6: ands         r3, r2
00469fd8: ldr          r2, [sp, #0x64]
00469fda: ands         r3, r2
00469fdc: ldr          r2, [sp, #0x44]
00469fde: ands         r3, r2
00469fe0: ldr          r2, [sp, #0x84]
00469fe2: ands         r3, r2
00469fe4: ldr          r2, [sp, #0x14]
00469fe6: ands         r3, r2
00469fe8: ldr          r2, [sp, #0x6c]
00469fea: ands         r3, r2
00469fec: ldr          r2, [sp, #0x18]
00469fee: ands         r3, r2
00469ff0: ldr          r2, [sp, #0x20]
00469ff2: ands         r3, r2
00469ff4: ldr          r2, [sp, #0x28]
00469ff6: ands         r3, r2
00469ff8: ldr          r2, [sp, #0x30]
00469ffa: ands         r3, r2
00469ffc: ldr          r2, [sp, #0x38]
00469ffe: ands         r3, r2
0046a000: ldr          r2, [sp, #0x40]
0046a002: ands         r3, r2
0046a004: ldr          r2, [sp, #0x48]
0046a006: ands         r3, r2
0046a008: ldr          r2, [sp, #0x50]
0046a00a: ands         r3, r2
0046a00c: ldr          r2, [sp, #0x58]
0046a00e: ands         r3, r2
0046a010: ldr          r2, [sp, #0x60]
0046a012: ands         r3, r2
0046a014: ldr          r2, [sp, #0x68]
0046a016: ands         r3, r2
0046a018: ldr          r2, [sp, #0x70]
0046a01a: ands         r3, r2
0046a01c: ldr          r2, [sp, #0x78]
0046a01e: ands         r3, r2
0046a020: ldr          r2, [sp, #0x80]
0046a022: ands         r3, r2
0046a024: ldr          r2, [sp, #0x88]
0046a026: ands         r3, r2
0046a028: ldr          r2, [sp, #0x10]
0046a02a: tst          r3, r2
0046a02c: bne          #0x46a038
0046a02e: mvn          r0, #0x104
0046a032: add          sp, #0x8c
0046a034: pop.w        {r4, r5, r6, r7, r8, sb, sl, fp, pc}
0046a038: movs         r0, #0
0046a03a: add          sp, #0x8c
0046a03c: pop.w        {r4, r5, r6, r7, r8, sb, sl, fp, pc}
