004ff02c: push.w       {r3, r4, r5, r6, r7, r8, sb, sl, fp, lr}
004ff030: add.w        fp, sp, #0x20
004ff034: mov          r4, r1
004ff036: movs         r3, #0
004ff038: mov          r5, r0
004ff03a: movw         r6, #0x8088
004ff03e: str          r3, [r4]
004ff040: str          r3, [sp]
004ff042: ldr          r3, [r5, r6]
004ff044: mov          r1, sp
004ff046: lsls         r3, r3, #0x1e
004ff048: str          r3, [r4]
004ff04a: ldr          r2, [r5, #0x20]
004ff04c: movw         r3, #0x4808
004ff050: adds         r0, r2, r3
004ff052: bl           #0x50b9d4
004ff056: ldr          r2, [sp]
004ff058: ldr          r3, [r5, r6]
004ff05a: cmp          r2, #0
004ff05c: beq          #0x4ff0ea
004ff05e: movs         r1, #1
004ff060: cbnz         r3, #0x4ff0a4
004ff062: tst          r2, r1
004ff064: beq          #0x4ff06c
004ff066: ldr          r3, [r4]
004ff068: orrs         r3, r1
004ff06a: str          r3, [r4]
004ff06c: tst.w        r2, #2
004ff070: beq          #0x4ff07a
004ff072: ldr          r3, [r4]
004ff074: orr          r3, r3, #4
004ff078: str          r3, [r4]
004ff07a: tst.w        r2, #0x10
004ff07e: beq          #0x4ff088
004ff080: ldr          r3, [r4]
004ff082: orr          r3, r3, #0x100
004ff086: str          r3, [r4]
004ff088: tst.w        r2, #0x20
004ff08c: beq          #0x4ff096
004ff08e: ldr          r3, [r4]
004ff090: orr          r3, r3, #0x200
004ff094: str          r3, [r4]
004ff096: tst.w        r2, #0x40
004ff09a: beq          #0x4ff0a4
004ff09c: ldr          r3, [r4]
004ff09e: orr          r3, r3, #0x400
004ff0a2: str          r3, [r4]
004ff0a4: ldr          r3, [r5, r6]
004ff0a6: cmp          r3, #1
004ff0a8: bne.w        #0x4ff248
004ff0ac: tst          r2, r1
004ff0ae: beq          #0x4ff0b8
004ff0b0: ldr          r3, [r4]
004ff0b2: orr          r3, r3, #4
004ff0b6: str          r3, [r4]
004ff0b8: tst.w        r2, #2
004ff0bc: beq          #0x4ff0c4
004ff0be: ldr          r3, [r4]
004ff0c0: orrs         r3, r1
004ff0c2: str          r3, [r4]
004ff0c4: tst.w        r2, #0x10
004ff0c8: beq          #0x4ff0d2
004ff0ca: ldr          r3, [r4]
004ff0cc: orr          r3, r3, #0x800
004ff0d0: str          r3, [r4]
004ff0d2: tst.w        r2, #0x20
004ff0d6: beq          #0x4ff0e0
004ff0d8: ldr          r3, [r4]
004ff0da: orr          r3, r3, #0x1000
004ff0de: str          r3, [r4]
004ff0e0: tst.w        r2, #0x40
004ff0e4: beq.w        #0x4ff248
004ff0e8: b            #0x4ff240
004ff0ea: movw         r2, #0x8054
004ff0ee: cbnz         r3, #0x4ff0fc
004ff0f0: ldr          r3, [r5, r2]
004ff0f2: cbz          r3, #0x4ff0fc
004ff0f4: ldr          r3, [r4]
004ff0f6: orr          r3, r3, #1
004ff0fa: str          r3, [r4]
004ff0fc: ldr          r3, [r5, r6]
004ff0fe: cmp          r3, #1
004ff100: bne          #0x4ff10e
004ff102: ldr          r3, [r5, r2]
004ff104: cbz          r3, #0x4ff10e
004ff106: ldr          r3, [r4]
004ff108: orr          r3, r3, #4
004ff10c: str          r3, [r4]
004ff10e: ldr          r3, [r5, #0x20]
004ff110: ldr          r1, [pc, #0x138] ; 0x208a4
004ff112: mov          r2, sp
004ff114: adds         r0, r3, r1
004ff116: movs         r1, #5
004ff118: bl           #0x50db44
004ff11c: mov.w        r7, #0x100
004ff120: mov.w        r8, #0x200
004ff124: mov.w        sl, #0x400
004ff128: mov.w        sb, #0x800
004ff12c: mov.w        r2, #0x1000
004ff130: mov.w        r1, #0x2000
004ff134: cbnz         r0, #0x4ff184
004ff136: ldr          r3, [r5, r6]
004ff138: cbnz         r3, #0x4ff15e
004ff13a: ldr          r3, [sp]
004ff13c: cmp          r3, #5
004ff13e: bne          #0x4ff146
004ff140: ldr          r3, [r4]
004ff142: orrs         r3, r7
004ff144: b            #0x4ff182
004ff146: cmp          r3, #6
004ff148: bne          #0x4ff152
004ff14a: ldr          r3, [r4]
004ff14c: orr.w        r3, r3, r8
004ff150: b            #0x4ff182
004ff152: cmp          r3, #7
004ff154: bne          #0x4ff184
004ff156: ldr          r3, [r4]
004ff158: orr.w        r3, r3, sl
004ff15c: b            #0x4ff182
004ff15e: cmp          r3, #1
004ff160: bne          #0x4ff184
004ff162: ldr          r3, [sp]
004ff164: cmp          r3, #5
004ff166: bne          #0x4ff170
004ff168: ldr          r3, [r4]
004ff16a: orr.w        r3, r3, sb
004ff16e: b            #0x4ff182
004ff170: cmp          r3, #6
004ff172: bne          #0x4ff17a
004ff174: ldr          r3, [r4]
004ff176: orrs         r3, r2
004ff178: b            #0x4ff182
004ff17a: cmp          r3, #7
004ff17c: bne          #0x4ff184
004ff17e: ldr          r3, [r4]
004ff180: orrs         r3, r1
004ff182: str          r3, [r4]
004ff184: ldr          r3, [r5, #0x20]
004ff186: ldr          r1, [pc, #0xc4] ; 0x208a4
004ff188: mov          r2, sp
004ff18a: adds         r0, r3, r1
004ff18c: movs         r1, #6
004ff18e: bl           #0x50db44
004ff192: cbnz         r0, #0x4ff1e6
004ff194: ldr          r3, [r5, r6]
004ff196: cbnz         r3, #0x4ff1bc
004ff198: ldr          r3, [sp]
004ff19a: cmp          r3, #5
004ff19c: bne          #0x4ff1a4
004ff19e: ldr          r3, [r4]
004ff1a0: orrs         r3, r7
004ff1a2: b            #0x4ff1e4
004ff1a4: cmp          r3, #6
004ff1a6: bne          #0x4ff1b0
004ff1a8: ldr          r3, [r4]
004ff1aa: orr.w        r3, r3, r8
004ff1ae: b            #0x4ff1e4
004ff1b0: cmp          r3, #7
004ff1b2: bne          #0x4ff1e6
004ff1b4: ldr          r3, [r4]
004ff1b6: orr.w        r3, r3, sl
004ff1ba: b            #0x4ff1e4
004ff1bc: cmp          r3, #1
004ff1be: bne          #0x4ff1e6
004ff1c0: ldr          r3, [sp]
004ff1c2: cmp          r3, #5
004ff1c4: bne          #0x4ff1ce
004ff1c6: ldr          r3, [r4]
004ff1c8: orr.w        r3, r3, sb
004ff1cc: b            #0x4ff1e4
004ff1ce: cmp          r3, #6
004ff1d0: bne          #0x4ff1da
004ff1d2: ldr          r3, [r4]
004ff1d4: orr          r3, r3, #0x1000
004ff1d8: b            #0x4ff1e4
004ff1da: cmp          r3, #7
004ff1dc: bne          #0x4ff1e6
004ff1de: ldr          r3, [r4]
004ff1e0: orr          r3, r3, #0x2000
004ff1e4: str          r3, [r4]
004ff1e6: ldr          r3, [r5, #0x20]
004ff1e8: ldr          r1, [pc, #0x60] ; 0x208a4
004ff1ea: mov          r2, sp
004ff1ec: adds         r0, r3, r1
004ff1ee: movs         r1, #7
004ff1f0: bl           #0x50db44
004ff1f4: cbnz         r0, #0x4ff248
004ff1f6: ldr          r3, [r5, r6]
004ff1f8: cbnz         r3, #0x4ff21e
004ff1fa: ldr          r3, [sp]
004ff1fc: cmp          r3, #5
004ff1fe: bne          #0x4ff206
004ff200: ldr          r3, [r4]
004ff202: orrs         r3, r7
004ff204: b            #0x4ff246
004ff206: cmp          r3, #6
004ff208: bne          #0x4ff212
004ff20a: ldr          r3, [r4]
004ff20c: orr.w        r3, r3, r8
004ff210: b            #0x4ff246
004ff212: cmp          r3, #7
004ff214: bne          #0x4ff248
004ff216: ldr          r3, [r4]
004ff218: orr.w        r3, r3, sl
004ff21c: b            #0x4ff246
004ff21e: cmp          r3, #1
004ff220: bne          #0x4ff248
004ff222: ldr          r3, [sp]
004ff224: cmp          r3, #5
004ff226: bne          #0x4ff230
004ff228: ldr          r3, [r4]
004ff22a: orr.w        r3, r3, sb
004ff22e: b            #0x4ff246
004ff230: cmp          r3, #6
004ff232: bne          #0x4ff23c
004ff234: ldr          r3, [r4]
004ff236: orr          r3, r3, #0x1000
004ff23a: b            #0x4ff246
004ff23c: cmp          r3, #7
004ff23e: bne          #0x4ff248
004ff240: ldr          r3, [r4]
004ff242: orr          r3, r3, #0x2000
004ff246: str          r3, [r4]
004ff248: pop.w        {r3, r4, r5, r6, r7, r8, sb, sl, fp, pc}
