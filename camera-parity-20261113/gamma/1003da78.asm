1003da78: push.w       {r4, r5, r6, r7, fp, lr}
1003da7c: add.w        fp, sp, #0x10
1003da80: ldr.w        r2, [r0, #0x17c]
1003da84: ldr.w        r3, [r0, #0x1a4]
1003da88: movs         r7, #0
1003da8a: mov          r5, r1
1003da8c: cmp          r2, r3
1003da8e: mov          r4, r0
1003da90: ble          #0x1003da96
1003da92: str.w        r7, [r0, #0x17c]
1003da96: ldr          r3, [r4, #0x40]
1003da98: cbz          r3, #0x1003da9e
1003da9a: str.w        r7, [r4, #0x17c]
1003da9e: ldr.w        r3, [r4, #0x17c]
1003daa2: movs         r6, #1
1003daa4: str.w        r7, [r4, #0x94]
1003daa8: cbz          r3, #0x1003dab4
1003daaa: ldr          r3, [r5]
1003daac: cbz          r3, #0x1003dab4
1003daae: str.w        r7, [r4, #0x184]
1003dab2: b            #0x1003dab8
1003dab4: str.w        r6, [r4, #0x184]
1003dab8: mov          r1, r5
1003daba: mov          r0, r4
1003dabc: bl           #0x10040cb4
1003dac0: ldr.w        r3, [r4, #0x90]
1003dac4: mov          r1, r0
1003dac6: str.w        r7, [r4, #0x2d0]
1003daca: cmp          r3, #0
1003dacc: bne.w        #0x1003dc3c
1003dad0: ldr          r3, [r5]
1003dad2: cbnz         r3, #0x1003dad8
1003dad4: str.w        r7, [r4, #0xbc]
1003dad8: ldr.w        r3, [r4, #0x194]
1003dadc: ldr.w        r3, [r4, #0x184]
1003dae0: str.w        r7, [r4, #0x188]
1003dae4: strd         r6, r7, [r4, #0xa0]
1003dae8: cbz          r3, #0x1003daf0
1003daea: mov          r0, r4
1003daec: bl           #0x10040b8c
1003daf0: mov          r2, r1
1003daf2: mov          r0, r4
1003daf4: bl           #0x10040e44
1003daf8: ldr.w        r3, [r4, #0x184]
1003dafc: cmp          r3, #0
1003dafe: beq.w        #0x1003dc54
1003db02: ldr.w        r2, [r4, #0x128]
1003db06: cbnz         r2, #0x1003db54
1003db08: ldr          r3, [r5]
1003db0a: cbnz         r3, #0x1003db74
1003db0c: ldr.w        r3, [r4, #0x194]
1003db10: ldr.w        r3, [r4, #0xb4]
1003db14: adds         r3, r3, #1
1003db16: str.w        r3, [r4, #0xb4]
1003db1a: cmp          r3, #2
1003db1c: ble          #0x1003db22
1003db1e: str.w        r7, [r4, #0xb4]
1003db22: ldr.w        r3, [r4, #0xb8]
1003db26: adds         r3, r3, #1
1003db28: str.w        r3, [r4, #0xb8]
1003db2c: cmp          r3, #4
1003db2e: ble          #0x1003db34
1003db30: str.w        r6, [r4, #0xb8]
1003db34: ldr.w        r3, [r4, #0x84]
1003db38: cbnz         r3, #0x1003db54
1003db3a: ldr.w        r3, [r4, #0x88]
1003db3e: cbnz         r3, #0x1003db54
1003db40: ldr.w        r3, [r4, #0xac]
1003db44: adds         r3, r3, #1
1003db46: str.w        r3, [r4, #0xac]
1003db4a: cmp          r3, #6
1003db4c: bne          #0x1003db64
1003db4e: movs         r3, #2
1003db50: strd         r7, r3, [r4, #0xac]
1003db54: ldr.w        r3, [r4, #0xb8]
1003db58: cmp          r3, #1
1003db5a: bne          #0x1003dbb0
1003db5c: cbnz         r2, #0x1003db9e
1003db5e: str.w        r6, [r4, #0xc8]
1003db62: b            #0x1003dba2
1003db64: cmp          r3, #3
1003db66: bne          #0x1003db6e
1003db68: str.w        r6, [r4, #0xb0]
1003db6c: b            #0x1003db54
1003db6e: str.w        r7, [r4, #0xb0]
1003db72: b            #0x1003db54
1003db74: ldr.w        r3, [r4, #0xb4]
1003db78: adds         r3, r3, #1
1003db7a: str.w        r3, [r4, #0xb4]
1003db7e: cmp          r3, #2
1003db80: ble          #0x1003db86
1003db82: str.w        r7, [r4, #0xb4]
1003db86: ldr.w        r3, [r4, #0xb8]
1003db8a: str.w        r7, [r4, #0xb0]
1003db8e: adds         r3, r3, #1
1003db90: str.w        r3, [r4, #0xb8]
1003db94: cmp          r3, #4
1003db96: ble          #0x1003db54
1003db98: str.w        r6, [r4, #0xb8]
1003db9c: b            #0x1003db5c
1003db9e: str.w        r7, [r4, #0xc8]
1003dba2: cmp          r2, #2
1003dba4: bne          #0x1003dbea
1003dba6: str.w        r6, [r4, #0xcc]
1003dbaa: strd         r7, r6, [r4, #0xe4]
1003dbae: b            #0x1003dc16
1003dbb0: cmp          r3, #2
1003dbb2: bne          #0x1003dbcc
1003dbb4: cmp          r2, #1
1003dbb6: bne          #0x1003dbbe
1003dbb8: str.w        r6, [r4, #0xc8]
1003dbbc: b            #0x1003dbc2
1003dbbe: str.w        r7, [r4, #0xc8]
1003dbc2: cmp          r2, #3
1003dbc4: bne          #0x1003dc0e
1003dbc6: str.w        r6, [r4, #0xcc]
1003dbca: b            #0x1003dc12
1003dbcc: cmp          r3, #3
1003dbce: bne          #0x1003dbf4
1003dbd0: cmp          r2, #2
1003dbd2: bne          #0x1003dbda
1003dbd4: str.w        r6, [r4, #0xc8]
1003dbd8: b            #0x1003dbde
1003dbda: str.w        r7, [r4, #0xc8]
1003dbde: cbnz         r2, #0x1003dbea
1003dbe0: str.w        r6, [r4, #0xcc]
1003dbe4: strd         r7, r6, [r4, #0xe4]
1003dbe8: b            #0x1003dc16
1003dbea: str.w        r7, [r4, #0xcc]
1003dbee: strd         r7, r6, [r4, #0xe4]
1003dbf2: b            #0x1003dc16
1003dbf4: cmp          r2, #3
1003dbf6: beq          #0x1003dc00
1003dbf8: cbz          r2, #0x1003dc00
1003dbfa: str.w        r7, [r4, #0xc8]
1003dbfe: b            #0x1003dc04
1003dc00: str.w        r6, [r4, #0xc8]
1003dc04: cmp          r2, #1
1003dc06: bne          #0x1003dc0e
1003dc08: str.w        r6, [r4, #0xcc]
1003dc0c: b            #0x1003dc12
1003dc0e: str.w        r7, [r4, #0xcc]
1003dc12: strd         r6, r7, [r4, #0xe4]
1003dc16: ldr          r3, [r4, #0x40]
1003dc18: cbz          r3, #0x1003dc20
1003dc1a: ldr          r3, [r4, #0x50]
1003dc1c: cmp          r3, #0x10
1003dc1e: bge          #0x1003dc26
1003dc20: ldr          r3, [r4, #0x50]
1003dc22: cmp          r3, #8
1003dc24: bgt          #0x1003dc2e
1003dc26: strd         r6, r6, [r4, #0xe4]
1003dc2a: strd         r6, r6, [r4, #0xc8]
1003dc2e: ldr.w        r3, [r4, #0xb0]
1003dc32: cbz          r3, #0x1003dc54
1003dc34: str.w        r6, [r4, #0xe8]
1003dc38: pop.w        {r4, r5, r6, r7, fp, pc}
1003dc3c: strd         r7, r6, [r4, #0xb4]
1003dc40: str.w        r7, [r4, #0x188]
1003dc44: strd         r6, r7, [r4, #0xa0]
1003dc48: strd         r6, r6, [r4, #0xe4]
1003dc4c: str.w        r6, [r4, #0xbc]
1003dc50: strd         r6, r6, [r4, #0xc8]
1003dc54: pop.w        {r4, r5, r6, r7, fp, pc}
