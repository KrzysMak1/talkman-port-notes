1009fc14: push.w       {r2, r3, r4, r5, r6, r7, r8, sb, fp, lr}
1009fc18: add.w        fp, sp, #0x20
1009fc1c: movs         r7, #0
1009fc1e: mvn.w        r8, r7
1009fc22: str.w        r8, [r0, #0xc08]
1009fc26: str.w        r8, [r0, #0xc0c]
1009fc2a: mov          r4, r0
1009fc2c: str.w        r7, [r0, #0xbe0]
1009fc30: str.w        r7, [r0, #0xc00]
1009fc34: ldrh         r0, [r1, #0xc]
1009fc36: mov          r6, r3
1009fc38: ldrh         r3, [r1, #0xe]
1009fc3a: cmp          r0, #0x48
1009fc3c: it           hi
1009fc3e: movhi        r0, #0x48
1009fc40: cmp          r3, #0x36
1009fc42: it           hi
1009fc44: movhi        r3, #0x36
1009fc46: cmp          r0, #0
1009fc48: it           lt
1009fc4a: movlt        r0, #0x48
1009fc4c: cmp          r3, #0
1009fc4e: it           lt
1009fc50: movlt        r3, #0x36
1009fc52: mov          r5, r2
1009fc54: strh.w       r3, [r4, #0xbc6]
1009fc58: mov.w        r2, #0x6400
1009fc5c: movw         r3, #0xffff
1009fc60: movw         r1, #0x3a98
1009fc64: strh.w       r7, [r4, #0xbbc]
1009fc68: strh.w       r7, [r4, #0xbbe]
1009fc6c: strh.w       r2, [r4, #0xbc0]
1009fc70: strh.w       r2, [r4, #0xbc2]
1009fc74: strh.w       r0, [r4, #0xbc4]
1009fc78: strh.w       r3, [r4, #0xbc8]
1009fc7c: strh.w       r3, [r4, #0xbca]
1009fc80: strh.w       r3, [r4, #0xbcc]
1009fc84: cmp          r5, r1
1009fc86: mov          r3, r1
1009fc88: mov.w        sb, #1
1009fc8c: it           hi
1009fc8e: movhi        r3, r5
1009fc90: strb.w       sb, [r4, #0xbce]
1009fc94: cmp          r3, r6
1009fc96: strh.w       r2, [r4, #0xbd4]
1009fc9a: strh.w       r2, [r4, #0xbd6]
1009fc9e: strh.w       r7, [r4, #0xbd8]
1009fca2: strh.w       r7, [r4, #0xbda]
1009fca6: strb.w       sb, [r4, #0xbdc]
1009fcaa: bhi          #0x1009fcb4
1009fcac: cmp          r5, r1
1009fcae: bls          #0x1009fcb6
1009fcb0: mov          r1, r5
1009fcb2: b            #0x1009fcb6
1009fcb4: mov          r1, r6
1009fcb6: ldrh.w       r2, [sp, #0x28]
1009fcba: mov.w        r3, #0x100
1009fcbe: ldrh.w       r5, [sp, #0x2c]
1009fcc2: cmp          r2, r3
1009fcc4: mov          r0, r3
1009fcc6: it           hi
1009fcc8: movhi        r0, r2
1009fcca: cmp          r0, r5
1009fccc: bhi          #0x1009fcda
1009fcce: cmp          r2, r3
1009fcd0: it           ls
1009fcd2: movls        r6, r3
1009fcd4: bls          #0x1009fcdc
1009fcd6: mov          r6, r2
1009fcd8: b            #0x1009fcdc
1009fcda: mov          r6, r5
1009fcdc: cmp          r2, r3
1009fcde: mov          r0, r3
1009fce0: it           hi
1009fce2: movhi        r0, r2
1009fce4: cmp          r0, r5
1009fce6: bhi          #0x1009fcf0
1009fce8: cmp          r2, r3
1009fcea: bls          #0x1009fcf2
1009fcec: mov          r3, r2
1009fcee: b            #0x1009fcf2
1009fcf0: mov          r3, r5
1009fcf2: add.w        r0, r4, #8
1009fcf6: mov          r2, r6
1009fcf8: str          r3, [sp]
1009fcfa: bl           #0x1009f6e8
1009fcfe: cbz          r0, #0x1009fd04
1009fd00: pop.w        {r2, r3, r4, r5, r6, r7, r8, sb, fp, pc}
1009fd04: ldrb.w       r1, [sp, #0x30]
1009fd08: add.w        r0, r4, #0x60
1009fd0c: bl           #0x1009f40c
1009fd10: cmp          r0, #0
1009fd12: bne          #0x1009fd00
1009fd14: vldr         s1, [pc, #0x60]
1009fd18: vldr         s0, [pc, #0x58]
1009fd1c: addw         r3, r4, #0xb5c
1009fd20: str.w        r7, [r4, #0xb44]
1009fd24: vstr         s1, [r3]
1009fd28: vstr         s1, [r3, #4]
1009fd2c: vstr         s0, [r3, #8]
1009fd30: vstr         s1, [r3, #0xc]
1009fd34: movs         r3, #3
1009fd36: str.w        r3, [r4, #0xb6c]
1009fd3a: str.w        r3, [r4, #0xb70]
1009fd3e: str.w        r7, [r4, #0xb48]
1009fd42: str.w        r7, [r4, #0xb4c]
1009fd46: strb.w       sb, [r4, #0xb54]
1009fd4a: strb.w       r7, [r4, #0xb55]
1009fd4e: strb.w       r7, [r4, #0xb56]
1009fd52: strb.w       r7, [r4, #0xb57]
1009fd56: str.w        r7, [r4, #0xb74]
1009fd5a: str.w        r8, [r4, #0xb98]
1009fd5e: str.w        r8, [r4, #0xb9c]
1009fd62: str.w        r8, [r4, #0xba0]
1009fd66: str.w        r8, [r4, #0xba8]
1009fd6a: str.w        r8, [r4, #0xbac]
1009fd6e: movs         r0, #0
1009fd70: pop.w        {r2, r3, r4, r5, r6, r7, r8, sb, fp, pc}
