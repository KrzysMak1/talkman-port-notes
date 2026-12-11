10071ff8: push.w       {r4, r5, r6, r7, fp, lr}
10071ffc: add.w        fp, sp, #0x10
10072000: mov          r5, r1
10072002: ldrh         r4, [r5]
10072004: mov          r6, r3
10072006: mov          lr, r2
10072008: cmp          r6, r4
1007200a: bgt          #0x10072012
1007200c: ldrb         r0, [r2]
1007200e: pop.w        {r4, r5, r6, r7, fp, pc}
10072012: add.w        r3, r5, r0, lsl #1
10072016: ldrh         r3, [r3, #-0x2]
1007201a: cmp          r6, r3
1007201c: blt          #0x1007202a
1007201e: add.w        r3, r0, lr
10072022: ldrb         r0, [r3, #-0x1]
10072026: pop.w        {r4, r5, r6, r7, fp, pc}
1007202a: subs         r1, r0, #2
1007202c: movs         r2, #0
1007202e: cmp          r1, #0
10072030: ble          #0x10072048
10072032: movs         r3, #0
10072034: add.w        r3, r5, r3, lsl #1
10072038: ldrh         r3, [r3, #2]
1007203a: cmp          r3, r6
1007203c: bgt          #0x10072048
1007203e: adds         r3, r2, #1
10072040: uxtb         r2, r3
10072042: mov          r3, r2
10072044: cmp          r2, r1
10072046: blt          #0x10072034
10072048: subs         r1, r0, #1
1007204a: cmp          r2, r1
1007204c: ble          #0x10072054
1007204e: add.w        r3, r0, #0xff
10072052: uxtb         r2, r3
10072054: adds         r3, r2, #1
10072056: uxtb         r7, r3
10072058: cmp          r7, r1
1007205a: ble          #0x10072062
1007205c: add.w        r3, r0, #0xff
10072060: uxtb         r7, r3
10072062: ldrb.w       r4, [r2, lr]
10072066: ldrb.w       r3, [r7, lr]
1007206a: ldrh.w       r0, [r5, r2, lsl #1]
1007206e: subs         r1, r3, r4
10072070: ldrh.w       r3, [r5, r7, lsl #1]
10072074: subs         r2, r6, r0
10072076: mul          r1, r1, r2
1007207a: subs         r0, r3, r0
1007207c: cbnz         r0, #0x10072080
1007207e: .byte        0xf9, 0xde
10072080: bl           #0x10035e18
10072084: add          r0, r4
10072086: pop.w        {r4, r5, r6, r7, fp, pc}
