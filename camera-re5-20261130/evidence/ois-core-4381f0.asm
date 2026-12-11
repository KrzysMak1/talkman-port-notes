004381f0: cmp      r1, #3
004381f2: ble      #0x4381fc
004381f4: sub.w    r0, r1, #0xa
004381f8: cmp      r0, #2
004381fa: bhi      #0x438240
004381fc: ldr      r0, [pc, #0x58] ; =cccccccd 
004381fe: umull    r0, r4, r2, r0
00438202: sub.w    r1, r1, r4, lsr #2
00438206: add.w    r1, r1, r1, lsl #2
0043820a: add      r1, r2
0043820c: add.w    r1, r1, r1, lsl #2
00438210: add.w    r1, r3, r1, lsl #3
00438214: ldr      r3, [pc, #0x3c] ; =00013838 
00438216: ldr      r3, [r1, r3]
00438218: cmp      r2, r3
0043821a: bne      #0x438230
0043821c: ldr      r0, [pc, #0x30] ; =0001383c 
0043821e: movs     r2, #9
00438220: ldr      r3, [r1, r0]
00438222: adds     r1, r1, #4
00438224: subs     r2, r2, #1
00438226: str      r3, [r5], #4
0043822a: bne      #0x438220
0043822c: movs     r4, #0
0043822e: b        #0x438240
00438230: it       hi
00438232: movhi    r4, #0x32
00438234: bhi      #0x438240
00438236: ldr      r1, [pc, #0x14] ; =005760e0 'Request for EIS Correction matrix for frame %d could not be met.'
00438238: ldr      r0, [pc, #0xc] ; =005e6a60 .rdata:005e6a60
0043823a: bl       #0x426700
0043823e: movs     r4, #0x27
00438240: mov      r0, r4
00438242: pop.w    {r4, r5, fp, pc}
00438246: trap     
00438248: ldr      r0, [r4, #0x24]
0043824a: lsls     r6, r3, #1
0043824c: str      r0, [r4, #0xc]
0043824e: lsls     r7, r2, #1
00438250: subs     r0, #0x3c
00438252: movs     r1, r0
00438254: subs     r0, #0x38
00438256: movs     r1, r0
00438258: ldm      r4!, {r0, r2, r3, r6, r7}
0043825a: ldm      r4!, {r2, r3, r6, r7}
0043825c: push.w   {r3, r4, r5, r6, fp, lr}
00438260: add.w    fp, sp, #0x10
00438264: ldr      r4, [pc, #0x58] ; =00018540 
00438266: mov      r6, r2
00438268: mov      r5, r3
0043826a: str      r6, [r0, r4]
0043826c: movs     r4, #0xe
0043826e: cmp      r1, #0
00438270: add.w    r2, r0, #8
00438274: ble      #0x43827a
00438276: cmp      r1, #3
00438278: ble      #0x438282
0043827a: sub.w    r0, r1, #0xa
0043827e: cmp      r0, #2
