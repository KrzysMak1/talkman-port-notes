0048aa1c: push.w       {r4, r5, r6, r7, fp, lr}
0048aa20: add.w        fp, sp, #0x10
0048aa24: ldr          r4, [r1, #0x18]
0048aa26: mov          r6, r3
0048aa28: mov          r7, r2
0048aa2a: str          r4, [r6, #0x50]
0048aa2c: ldr          r4, [r1, #0x10]
0048aa2e: str          r4, [r6, #0x58]
0048aa30: ldr          r4, [r1, #0x14]
0048aa32: str          r4, [r6, #0x5c]
0048aa34: ldr          r4, [r6, #0x50]
0048aa36: cmp.w        r4, #-1
0048aa3a: bne          #0x48aa56
0048aa3c: ldrd         r5, r4, [r6, #0x58]
0048aa40: ands         r4, r5
0048aa42: cmp.w        r4, #-1
0048aa46: bne          #0x48aa56
0048aa48: ldr.w        r4, [r1, #0x80]
0048aa4c: str          r4, [r6, #0x50]
0048aa4e: ldr          r4, [r1, #0x78]
0048aa50: str          r4, [r6, #0x58]
0048aa52: ldr          r1, [r1, #0x7c]
0048aa54: str          r1, [r6, #0x5c]
0048aa56: ldr          r3, [r7, #8]
0048aa58: strh         r3, [r6, #0x12]
0048aa5a: ldr          r3, [r7, #0x14]
0048aa5c: strh         r3, [r6, #0x14]
0048aa5e: ldr          r3, [r7, #4]
0048aa60: str          r3, [r6]
0048aa62: ldr          r3, [r7, #0x10]
0048aa64: str          r3, [r6, #4]
0048aa66: ldr          r3, [r7, #0xc]
0048aa68: str          r3, [r6, #0x1c]
0048aa6a: ldr          r3, [r7, #0x18]
0048aa6c: str          r3, [r6, #0x20]
0048aa6e: ldrh.w       r3, [r7, #0x4c]
0048aa72: strh         r3, [r6, #0x16]
0048aa74: ldrb.w       r3, [r7, #0x51]
0048aa78: strb.w       r3, [r6, #0x40]
0048aa7c: ldr          r3, [r7, #0x54]
0048aa7e: str          r3, [r6, #0x48]
0048aa80: ldr          r3, [r7, #0x3c]
0048aa82: str          r3, [r6, #0x2c]
0048aa84: ldr          r3, [r7, #0x34]
0048aa86: cmp          r3, #0
0048aa88: blt          #0x48aa92
0048aa8a: cmp          r3, #0x64
0048aa8c: ble          #0x48aa94
0048aa8e: movs         r3, #0x64
0048aa90: b            #0x48aa94
0048aa92: movs         r3, #0
0048aa94: strb.w       r3, [r6, #0x28]
0048aa98: ldrb         r3, [r7, #0x1c]
0048aa9a: movs         r4, #1
0048aa9c: movs         r1, #0
0048aa9e: strb         r3, [r6, #0x10]
0048aaa0: ldr          r2, [r7, #0x30]
0048aaa2: cmp          r2, #3
0048aaa4: bhi          #0x48aabe
0048aaa6: tbb          [pc, r2]
0048aaaa: lsls         r2, r1, #8
0048aaac: lsls         r4, r0, #0x1c
0048aaae: str          r4, [r6, #0x24]
0048aab0: b            #0x48aac0
0048aab2: movs         r3, #2
0048aab4: str          r3, [r6, #0x24]
0048aab6: b            #0x48aac0
0048aab8: movs         r3, #3
0048aaba: str          r3, [r6, #0x24]
0048aabc: b            #0x48aac0
0048aabe: str          r1, [r6, #0x24]
0048aac0: ldrb.w       r3, [r7, #0x40]
0048aac4: strb.w       r3, [r6, #0x30]
0048aac8: ldr          r3, [r6, #0x24]
0048aaca: cbnz         r3, #0x48aad0
0048aacc: strb.w       r1, [r6, #0x30]
0048aad0: ldr          r3, [r7, #0x44]
0048aad2: str          r3, [r6, #0x34]
0048aad4: ldr          r3, [r7, #0x30]
0048aad6: str.w        r3, [r0, #0xf4]
0048aada: ldr          r3, [sp, #0x18]
0048aadc: ldrb         r3, [r3, #8]
0048aade: cbz          r3, #0x48aaea
0048aae0: ldrb.w       r3, [r7, #0x41]
0048aae4: strb.w       r3, [r6, #0x38]
0048aae8: b            #0x48aaee
0048aaea: strb.w       r1, [r6, #0x38]
0048aaee: ldrb.w       r3, [r7, #0x50]
0048aaf2: strb.w       r3, [r6, #0x3a]
0048aaf6: ldrd         r3, r2, [r7, #8]
0048aafa: mul          r2, r2, r3
0048aafe: ldr.w        r3, [r0, #0x11c]
0048ab02: mul          r3, r2, r3
0048ab06: asrs         r3, r3, #0x10
0048ab08: str          r3, [r6, #0x44]
0048ab0a: ldrb.w       r3, [r7, #0x4f]
0048ab0e: strb         r3, [r6, #0x18]
0048ab10: ldr          r3, [r7]
0048ab12: str          r3, [r6, #0x3c]
0048ab14: ldrb.w       r3, [r7, #0x58]
0048ab18: strb.w       r3, [r6, #0x39]
0048ab1c: ldrb.w       r3, [r7, #0x4a]
0048ab20: strb         r3, [r6, #0x1a]
0048ab22: ldrb.w       r3, [r7, #0x48]
0048ab26: strb         r3, [r6, #0x1b]
0048ab28: ldrb.w       r3, [r6, #0x3a]
0048ab2c: cbz          r3, #0x48ab32
0048ab2e: strb.w       r4, [r6, #0x4c]
0048ab32: pop.w        {r4, r5, r6, r7, fp, pc}
