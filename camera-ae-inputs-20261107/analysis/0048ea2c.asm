0048ea2c: push.w       {r3, r4, r5, r6, fp, lr}
0048ea30: add.w        fp, sp, #0x10
0048ea34: movw         r3, #0xa11c
0048ea38: movt         r3, #0x5e
0048ea3c: mov          r4, r0
0048ea3e: adds         r0, #8
0048ea40: str          r3, [r4]
0048ea42: bl           #0x43f66c
0048ea46: addw         r0, r4, #0xc18
0048ea4a: bl           #0x43f66c
0048ea4e: movw         r3, #0x1828
0048ea52: adds         r2, r4, r3
0048ea54: movw         r3, #0x8740
0048ea58: movt         r3, #0x5e
0048ea5c: vldr         s1, [pc, #0x1a8]
0048ea60: movs         r6, #0
0048ea62: movw         r1, #0x8808
0048ea66: movt         r1, #0x5e
0048ea6a: strd         r3, r6, [r2]
0048ea6e: mvns         r5, r6
0048ea70: add.w        r3, r4, #0x1880
0048ea74: strh         r6, [r2, #0xc]
0048ea76: strh         r6, [r2, #0x10]
0048ea78: strh         r6, [r2, #0x14]
0048ea7a: strh         r5, [r2, #0x18]
0048ea7c: strb         r6, [r2, #0x1a]
0048ea7e: strb         r6, [r2, #0x1b]
0048ea80: vstr         s1, [r2, #0x1c]
0048ea84: strb.w       r6, [r2, #0x20]
0048ea88: strb.w       r6, [r2, #0x21]
0048ea8c: str          r6, [r2, #0x24]
0048ea8e: strb.w       r5, [r2, #0x28]
0048ea92: str          r5, [r2, #0x2c]
0048ea94: strb.w       r6, [r2, #0x30]
0048ea98: strb.w       r6, [r2, #0x31]
0048ea9c: strb.w       r6, [r2, #0x32]
0048eaa0: str          r5, [r2, #0x34]
0048eaa2: strh         r5, [r2, #0x38]
0048eaa4: str          r5, [r2, #0x3c]
0048eaa6: vstr         s1, [r2, #0x40]
0048eaaa: str          r6, [r2, #0x44]
0048eaac: strh.w       r6, [r2, #0x48]
0048eab0: strd         r5, r5, [r2, #0x4c]
0048eab4: str          r5, [r2, #0x54]
0048eab6: mov.w        r0, #0x4000
0048eaba: strd         r5, r5, [r3]
0048eabe: strd         r5, r5, [r3, #8]
0048eac2: strd         r5, r5, [r3, #0x10]
0048eac6: strd         r5, r5, [r3, #0x18]
0048eaca: strd         r5, r5, [r3, #0x20]
0048eace: strd         r5, r5, [r3, #0x28]
0048ead2: strd         r5, r5, [r3, #0x30]
0048ead6: strd         r5, r5, [r3, #0x38]
0048eada: str          r5, [r3, #0x40]
0048eadc: strb.w       r6, [r3, #0x44]
0048eae0: strd         r1, r0, [r3, #0x48]
0048eae4: strd         r6, r6, [r3, #0x50]
0048eae8: strd         r6, r0, [r3, #0x58]
0048eaec: strd         r6, r6, [r3, #0x60]
0048eaf0: strd         r6, r0, [r3, #0x68]
0048eaf4: strd         r1, r0, [r3, #0x70]
0048eaf8: strd         r6, r6, [r3, #0x78]
0048eafc: strd         r6, r0, [r3, #0x80]
0048eb00: strd         r6, r6, [r3, #0x88]
0048eb04: strd         r6, r0, [r3, #0x90]
0048eb08: movw         r3, #0x1918
0048eb0c: add          r3, r4
0048eb0e: strd         r5, r6, [r3]
0048eb12: strd         r6, r5, [r3, #8]
0048eb16: str          r5, [r3, #0x10]
0048eb18: strb         r6, [r3, #0x14]
0048eb1a: movw         r3, #0x1930
0048eb1e: adds         r2, r4, r3
0048eb20: mov.w        r3, #0x12c
0048eb24: strd         r3, r6, [r2]
0048eb28: movw         r3, #0x1944
0048eb2c: strh         r6, [r2, #8]
0048eb2e: strb         r6, [r2, #0xa]
0048eb30: strh         r6, [r2, #0xc]
0048eb32: strb         r6, [r2, #0xe]
0048eb34: str          r6, [r2, #0x10]
0048eb36: add          r3, r4
0048eb38: movs         r2, #1
0048eb3a: strb         r6, [r3]
0048eb3c: strd         r6, r6, [r3, #4]
0048eb40: strb         r2, [r3, #0xc]
0048eb42: strd         r6, r6, [r3, #0x10]
0048eb46: strd         r6, r6, [r3, #0x18]
0048eb4a: strd         r6, r6, [r3, #0x20]
0048eb4e: str          r6, [r3, #0x28]
0048eb50: vldr         s0, [pc, #0xb0]
0048eb54: strb.w       r6, [r3, #0x2c]
0048eb58: movw         r3, #0x1974
0048eb5c: add          r3, r4
0048eb5e: strd         r5, r5, [r3]
0048eb62: vstr         s0, [r3, #0x34]
0048eb66: strd         r5, r5, [r3, #8]
0048eb6a: strd         r5, r5, [r3, #0x10]
0048eb6e: strd         r5, r5, [r3, #0x18]
0048eb72: strd         r5, r5, [r3, #0x20]
0048eb76: strd         r5, r5, [r3, #0x28]
0048eb7a: str          r5, [r3, #0x30]
0048eb7c: strd         r5, r5, [r3, #0x38]
0048eb80: str          r5, [r3, #0x40]
0048eb82: strb.w       r6, [r3, #0x44]
0048eb86: strb.w       r5, [r3, #0x48]
0048eb8a: strb.w       r5, [r3, #0x49]
0048eb8e: vstr         s1, [r3, #0x4c]
0048eb92: vstr         s1, [r3, #0x50]
0048eb96: vstr         s1, [r3, #0x54]
0048eb9a: vstr         s1, [r3, #0x58]
0048eb9e: movw         r3, #0x19d0
0048eba2: add          r3, r4
0048eba4: strd         r5, r5, [r3]
0048eba8: strd         r5, r5, [r3, #8]
0048ebac: strd         r5, r5, [r3, #0x10]
0048ebb0: strd         r5, r5, [r3, #0x18]
0048ebb4: strd         r5, r5, [r3, #0x20]
0048ebb8: strd         r5, r5, [r3, #0x28]
0048ebbc: strd         r6, r6, [r3, #0x30]
0048ebc0: strd         r6, r6, [r3, #0x38]
0048ebc4: str          r5, [r3, #0x40]
0048ebc6: strb.w       r6, [r3, #0x44]
0048ebca: strd         r1, r0, [r3, #0x48]
0048ebce: strd         r6, r6, [r3, #0x50]
0048ebd2: strd         r6, r0, [r3, #0x58]
0048ebd6: strd         r6, r6, [r3, #0x60]
0048ebda: strd         r6, r0, [r3, #0x68]
0048ebde: strd         r1, r0, [r3, #0x70]
0048ebe2: strd         r6, r6, [r3, #0x78]
0048ebe6: strd         r6, r0, [r3, #0x80]
0048ebea: strd         r6, r6, [r3, #0x88]
0048ebee: strd         r6, r0, [r3, #0x90]
0048ebf2: strb.w       r6, [r3, #0x98]
0048ebf6: strd         r6, r6, [r3, #0x9c]
0048ebfa: strd         r6, r6, [r3, #0xa4]
0048ebfe: mov          r0, r4
0048ec00: pop.w        {r3, r4, r5, r6, fp, pc}
