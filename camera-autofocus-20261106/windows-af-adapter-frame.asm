0048b500: push.w       {r4, r5, r6, r7, r8, sb, sl, fp, lr}
0048b504: add.w        fp, sp, #0x1c
0048b508: vpush        {d8}
0048b50c: sub          sp, #0xcc
0048b50e: mov          r6, r0
0048b510: ldr          r0, [r6, #8]
0048b512: strd         r3, r1, [sp, #0x60]
0048b516: adds         r1, r2, #4
0048b518: mov          sb, r2
0048b51a: str          r2, [sp, #0x6c]
0048b51c: bl           #0x4b6318
0048b520: ldr          r7, [sp, #0xf8]
0048b522: ldrb.w       r4, [r7, #0x54]
0048b526: ldr          r3, [r7]
0048b528: strb.w       r4, [sp, #0xa8]
0048b52c: ldr          r4, [r7, #0x58]
0048b52e: str          r4, [sp, #0xac]
0048b530: ldr          r4, [r7, #0x5c]
0048b532: str          r4, [sp, #0xb0]
0048b534: ldr          r4, [r7, #0x60]
0048b536: str          r4, [sp, #0xb4]
0048b538: ldrb.w       r4, [r7, #0x64]
0048b53c: strb.w       r4, [sp, #0xb8]
0048b540: ldr          r4, [r7, #0x68]
0048b542: str          r4, [sp, #0xbc]
0048b544: ldr          r4, [r7, #0x6c]
0048b546: str          r4, [sp, #0xc0]
0048b548: ldr          r4, [r7, #0x70]
0048b54a: str          r4, [sp, #0xc4]
0048b54c: cbz          r3, #0x48b568
0048b54e: cmp          r3, #1
0048b550: beq          #0x48b562
0048b552: cmp          r3, #2
0048b554: bne          #0x48b55c
0048b556: mov.w        r8, #2
0048b55a: b            #0x48b56c
0048b55c: ldr.w        r8, [sp, #0x6c]
0048b560: b            #0x48b56c
0048b562: mov.w        r8, #1
0048b566: b            #0x48b56c
0048b568: mov.w        r8, #0
0048b56c: ldr          r2, [r7, #4]
0048b56e: cmp          r2, #4
0048b570: bhi          #0x48b590
0048b572: tbb          [pc, r2]
0048b576: lsls         r3, r0, #0x14
0048b578: lsrs         r7, r0, #4
0048b57a: lsrs         r3, r1, #0xc
0048b57c: movs         r2, #0
0048b57e: b            #0x48b592
0048b580: movs         r2, #1
0048b582: b            #0x48b592
0048b584: movs         r2, #2
0048b586: b            #0x48b592
0048b588: movs         r2, #3
0048b58a: b            #0x48b592
0048b58c: movs         r2, #4
0048b58e: b            #0x48b592
0048b590: ldr          r2, [sp, #0x6c]
0048b592: ldr          r1, [r7, #0xc]
0048b594: cmp          r1, #3
0048b596: bhi          #0x48b5b0
0048b598: tbb          [pc, r1]
0048b59c: lsls         r2, r0, #0x10
0048b59e: lsrs         r6, r0, #0x20
0048b5a0: movs         r1, #0
0048b5a2: b            #0x48b5b2
0048b5a4: movs         r1, #1
0048b5a6: b            #0x48b5b2
0048b5a8: movs         r1, #2
0048b5aa: b            #0x48b5b2
0048b5ac: movs         r1, #3
0048b5ae: b            #0x48b5b2
0048b5b0: ldr          r1, [sp, #0x6c]
0048b5b2: vldr         s16, [pc, #0x4c]
0048b5b6: vldr         s0, [pc, #0x44]
0048b5ba: ldrb.w       r3, [r7, #0x30]
0048b5be: mov.w        r0, #0
0048b5c2: vstr         s16, [sp, #0x90]
0048b5c6: vstr         s16, [sp, #0x94]
0048b5ca: vstr         s0, [sp, #0x98]
0048b5ce: vstr         s0, [sp, #0x9c]
0048b5d2: str          r0, [sp, #0x5c]
0048b5d4: cbz          r3, #0x48b5ea
0048b5d6: ldr          r3, [r7, #0x18]
0048b5d8: str          r3, [sp, #0x90]
0048b5da: ldr          r3, [r7, #0x1c]
0048b5dc: str          r3, [sp, #0x94]
0048b5de: ldr          r3, [r7, #0x20]
0048b5e0: str          r3, [sp, #0x98]
0048b5e2: ldr          r3, [r7, #0x24]
0048b5e4: str          r3, [sp, #0x9c]
0048b5e6: add          r3, sp, #0x90
0048b5e8: str          r3, [sp, #0x5c]
0048b5ea: ldr          r3, [r7, #0x28]
0048b5ec: cbz          r3, #0x48b608
0048b5ee: cmp          r3, #1
0048b5f0: beq          #0x48b604
0048b5f2: cmp          r3, #2
0048b5f4: beq          #0x48b608
0048b5f6: ldr          r0, [sp, #0x6c]
0048b5f8: b            #0x48b60a
0048b5fa: trap         
0048b5fc: movs         r0, r0
0048b5fe: subs         r7, #0x80
0048b600: movs         r0, r0
0048b602: movs         r0, r0
0048b604: movs         r0, #1
0048b606: b            #0x48b60a
0048b608: movs         r0, #0
0048b60a: ldr          r4, [sp, #0x100]
0048b60c: ldrb         r3, [r4, #2]
0048b60e: cbz          r3, #0x48b616
0048b610: mov.w        sl, #1
0048b614: b            #0x48b61a
0048b616: mov.w        sl, #0
0048b61a: ldrb.w       r3, [sb, #0x48]
0048b61e: str          r3, [sp, #0x68]
0048b620: cbnz         r3, #0x48b628
0048b622: mov.w        lr, #1
0048b626: b            #0x48b62c
0048b628: mov.w        lr, #0
0048b62c: ldr          r5, [sp, #0xfc]
0048b62e: str.w        sl, [sp, #0x30]
0048b632: ldr.w        sl, [sp, #0x64]
0048b636: ldr          r3, [r5, #0x10]
0048b638: str          r0, [sp, #0x2c]
0048b63a: ldr          r0, [r6, #4]
0048b63c: str          r3, [sp, #0x50]
0048b63e: ldrb         r3, [r5, #0xe]
0048b640: str          r2, [sp, #0x1c]
0048b642: ldr          r2, [r6, #8]
0048b644: str          r3, [sp, #0x4c]
0048b646: ldr          r3, [sp, #0x68]
0048b648: str          r1, [sp, #0x20]
0048b64a: mov          r1, sl
0048b64c: str          r3, [sp, #0x48]
0048b64e: ldrsh.w      r3, [r5, #0xc]
0048b652: str.w        r8, [sp, #0x18]
0048b656: str.w        lr, [sp, #0x10]
0048b65a: str          r3, [sp, #0x44]
0048b65c: ldrb         r3, [r5, #0xa]
0048b65e: str          r3, [sp, #0x40]
0048b660: ldr          r3, [r5]
0048b662: str          r3, [sp, #0x3c]
0048b664: ldrb         r3, [r4, #1]
0048b666: str          r3, [sp, #0x38]
0048b668: ldrb         r3, [r4]
0048b66a: str          r3, [sp, #0x34]
0048b66c: ldr          r3, [sp, #0x5c]
0048b66e: str          r3, [sp, #0x28]
0048b670: ldr          r3, [r7, #0x10]
0048b672: str          r3, [sp, #0x24]
0048b674: add          r3, sp, #0xa8
0048b676: str          r3, [sp, #0x14]
0048b678: ldr.w        r3, [sb, #0x44]
0048b67c: str          r3, [sp, #0xc]
0048b67e: add.w        r3, sb, #0x50
0048b682: str          r3, [sp, #8]
0048b684: ldr          r3, [sp, #0x60]
0048b686: str          r3, [sp, #4]
0048b688: add.w        r3, sb, #0x34
0048b68c: str          r3, [sp]
0048b68e: ldr          r3, [sp, #0x104]
0048b690: bl           #0x4b5bc4
0048b694: ldr          r3, [r6, #4]
0048b696: add          r5, sp, #0x90
0048b698: vmov.f32     s0, s16
0048b69c: add.w        r4, r3, #0x30
0048b6a0: ldm.w        r4, {r0, r1, r2, r3}
0048b6a4: stm.w        r5, {r0, r1, r2, r3}
0048b6a8: add          r1, sp, #0x90
0048b6aa: add.w        r0, r6, #0x7c
0048b6ae: ldr          r3, [r4, #0x10]
0048b6b0: ldrsh.w      r2, [r6, #0x6c]
0048b6b4: str          r3, [r5, #0x10]
0048b6b6: ldr          r3, [r6, #0x78]
0048b6b8: str          r3, [sp]
0048b6ba: ldrsh.w      r3, [r6, #0x72]
0048b6be: bl           #0x48b18c
0048b6c2: cmp.w        sl, #0
0048b6c6: beq.w        #0x48b9ca
0048b6ca: ldrb.w       r3, [sb, #0x48]
0048b6ce: cmp          r3, #0
0048b6d0: bne.w        #0x48b9ca
0048b6d4: ldr          r3, [r6, #0x7c]
0048b6d6: cmp          r3, #1
0048b6d8: beq          #0x48b6e2
0048b6da: cmp          r3, #2
0048b6dc: beq          #0x48b6e2
0048b6de: cmp          r3, #3
0048b6e0: bne          #0x48b6f2
0048b6e2: ldr.w        r2, [r6, #0xd8]
0048b6e6: cmp          r2, #1
0048b6e8: beq          #0x48b6f2
0048b6ea: cmp          r2, #2
0048b6ec: beq          #0x48b6f2
0048b6ee: cmp          r2, #3
0048b6f0: bne          #0x48b6fc
0048b6f2: cmp.w        r8, #2
0048b6f6: bne          #0x48b70a
0048b6f8: cmp          r3, #4
0048b6fa: bne          #0x48b70a
0048b6fc: ldr          r0, [r6, #0xc]
0048b6fe: add.w        r2, r6, #0x10
0048b702: add.w        r1, r6, #0x68
0048b706: bl           #0x4b66d0
0048b70a: ldr          r2, [r6, #0x7c]
0048b70c: cmp          r2, #1
0048b70e: beq          #0x48b756
0048b710: cmp          r2, #2
0048b712: beq          #0x48b756
0048b714: cmp          r2, #3
0048b716: beq          #0x48b756
0048b718: cmp          r2, #4
0048b71a: bne          #0x48b724
0048b71c: ldr.w        r3, [r6, #0xd8]
0048b720: cmp          r3, #4
0048b722: bne          #0x48b756
0048b724: cmp          r2, #5
0048b726: bne          #0x48b730
0048b728: ldr.w        r3, [r6, #0xd8]
0048b72c: cmp          r3, #5
0048b72e: bne          #0x48b756
0048b730: cmp          r2, #6
0048b732: bne          #0x48b73c
0048b734: ldr.w        r3, [r6, #0xd8]
0048b738: cmp          r3, #6
0048b73a: bne          #0x48b756
0048b73c: cmp          r2, #7
0048b73e: bne          #0x48b748
0048b740: ldr.w        r3, [r6, #0xd8]
0048b744: cmp          r3, #7
0048b746: bne          #0x48b756
0048b748: cmp.w        r8, #2
0048b74c: bne.w        #0x48b9c4
0048b750: cmp          r2, #4
0048b752: bne.w        #0x48b9c4
0048b756: ldr          r0, [r6, #0xc]
0048b758: ldrsh.w      r3, [r0, #0x6c]
0048b75c: adds         r1, r3, #1
0048b75e: ldr          r3, [pc, #0x274] ; literal 0x66666667
0048b760: smull        r3, r2, r1, r3
0048b764: asrs         r3, r2, #3
0048b766: add.w        r3, r3, r3, lsr #31
0048b76a: add.w        r3, r3, r3, lsl #2
0048b76e: sub.w        r3, r1, r3, lsl #2
0048b772: sxth         r3, r3
0048b774: mov.w        r2, #0x128
0048b778: strh.w       r3, [r0, #0x6c]
0048b77c: mla          r3, r3, r2, r0
0048b780: movs         r2, #0
0048b782: movs         r5, #0
0048b784: strh.w       r2, [r3, #0x92]
0048b788: ldr          r3, [r6, #4]
0048b78a: ldr          r4, [r3]
0048b78c: ldrd         r8, r3, [r4]
0048b790: ldrd         sl, sb, [r4, #8]
0048b794: str          r4, [sp, #0x60]
0048b796: str          r3, [sp, #0x68]
0048b798: ldr.w        r3, [r8]
0048b79c: mov          r0, r8
0048b79e: ldr          r3, [r3]
0048b7a0: blx          r3
0048b7a2: cmp          r0, #0
0048b7a4: beq          #0x48b850
0048b7a6: ldr          r7, [sp, #0x68]
0048b7a8: ldr.w        r3, [sb]
0048b7ac: mov          r0, sb
0048b7ae: ldr          r3, [r3]
0048b7b0: blx          r3
0048b7b2: cmp          r0, r5
0048b7b4: bls          #0x48b7c8
0048b7b6: ldr.w        r3, [sb]
0048b7ba: mov          r1, r5
0048b7bc: mov          r0, sb
0048b7be: ldr          r3, [r3, #8]
0048b7c0: blx          r3
0048b7c2: ldr          r4, [r0]
0048b7c4: str          r4, [sp, #0x58]
0048b7c6: b            #0x48b7ce
0048b7c8: mvn          r3, #0
0048b7cc: str          r3, [sp, #0x58]
0048b7ce: ldr.w        r3, [sl]
0048b7d2: mov          r0, sl
0048b7d4: ldr          r3, [r3]
0048b7d6: blx          r3
0048b7d8: cmp          r0, r5
0048b7da: bls          #0x48b7ec
0048b7dc: ldr.w        r3, [sl]
0048b7e0: mov          r1, r5
0048b7e2: mov          r0, sl
0048b7e4: ldr          r3, [r3, #8]
0048b7e6: blx          r3
0048b7e8: ldr          r3, [r0]
0048b7ea: b            #0x48b7f0
0048b7ec: mvn          r3, #0
0048b7f0: str          r3, [sp, #0x5c]
0048b7f2: ldr.w        r3, [r8]
0048b7f6: mov          r1, r5
0048b7f8: mov          r0, r8
0048b7fa: ldr          r2, [r3, #8]
0048b7fc: blx          r2
0048b7fe: ldr          r3, [r7]
0048b800: mov          r4, r0
0048b802: mov          r1, r5
0048b804: ldr          r2, [r3, #8]
0048b806: mov          r0, r7
0048b808: blx          r2
0048b80a: ldr          r4, [r4]
0048b80c: ldr          r2, [r6, #0xc]
0048b80e: cmp          r5, #0xa
0048b810: bge          #0x48b83c
0048b812: ldrsh.w      r3, [r2, #0x6c]
0048b816: mov.w        r1, #0x128
0048b81a: mla          r3, r3, r1, r2
0048b81e: add.w        r1, r3, #0x70
0048b822: ldr          r3, [r0]
0048b824: add.w        r2, r1, r5, lsl #2
0048b828: str          r4, [r2, #0x24]
0048b82a: str          r3, [r2, #0x4c]
0048b82c: ldr          r3, [sp, #0x5c]
0048b82e: str          r3, [r2, #0x74]
0048b830: ldr          r3, [sp, #0x58]
0048b832: str.w        r3, [r2, #0x9c]
0048b836: ldrh         r3, [r1, #0x22]
0048b838: adds         r3, r3, #1
0048b83a: strh         r3, [r1, #0x22]
0048b83c: ldr.w        r3, [r8]
0048b840: mov          r0, r8
0048b842: adds         r5, r5, #1
0048b844: ldr          r3, [r3]
0048b846: blx          r3
0048b848: cmp          r5, r0
0048b84a: blo          #0x48b7a8
0048b84c: ldr          r7, [sp, #0xf8]
0048b84e: ldr          r4, [sp, #0x60]
0048b850: movs         r3, #0x10
0048b852: str          r3, [sp, #0x60]
0048b854: ldr          r3, [r4, #0x10]
0048b856: mvn          r5, #0
0048b85a: str          r5, [sp, #0x68]
0048b85c: mov          r0, r3
0048b85e: ldr          r3, [r3]
0048b860: add          r2, sp, #0x68
0048b862: add          r1, sp, #0x60
0048b864: ldr.w        r3, [r3, #0xbc]
0048b868: blx          r3
0048b86a: movs         r3, #0x11
0048b86c: strd         r5, r3, [sp, #0x60]
0048b870: ldr          r3, [r4, #0x10]
0048b872: add          r2, sp, #0x60
0048b874: add          r1, sp, #0x64
0048b876: mov          r0, r3
0048b878: ldr          r3, [r3]
0048b87a: ldr.w        r3, [r3, #0xbc]
0048b87e: blx          r3
0048b880: movs         r3, #0x12
0048b882: str          r3, [sp, #0x80]
0048b884: ldr          r3, [r4, #0x10]
0048b886: str          r5, [sp, #0x64]
0048b888: add          r2, sp, #0x64
0048b88a: mov          r0, r3
0048b88c: ldr          r3, [r3]
0048b88e: add          r1, sp, #0x80
0048b890: ldr.w        r3, [r3, #0xbc]
0048b894: blx          r3
0048b896: movs         r3, #0x13
0048b898: str          r3, [sp, #0x70]
0048b89a: ldr          r3, [r4, #0x10]
0048b89c: str          r5, [sp, #0x80]
0048b89e: add          r2, sp, #0x80
0048b8a0: mov          r0, r3
0048b8a2: ldr          r3, [r3]
0048b8a4: add          r1, sp, #0x70
0048b8a6: ldr.w        r3, [r3, #0xbc]
0048b8aa: blx          r3
0048b8ac: movs         r3, #0x14
0048b8ae: str          r3, [sp, #0x84]
0048b8b0: ldr          r3, [r4, #0x10]
0048b8b2: str          r5, [sp, #0x70]
0048b8b4: add          r2, sp, #0x70
0048b8b6: mov          r0, r3
0048b8b8: ldr          r3, [r3]
0048b8ba: add          r1, sp, #0x84
0048b8bc: ldr.w        r3, [r3, #0xbc]
0048b8c0: blx          r3
0048b8c2: movs         r3, #0x17
0048b8c4: strd         r5, r3, [sp, #0x84]
0048b8c8: ldr          r3, [r4, #0x10]
0048b8ca: add          r2, sp, #0x84
0048b8cc: add          r1, sp, #0x88
0048b8ce: mov          r0, r3
0048b8d0: ldr          r3, [r3]
0048b8d2: ldr.w        r3, [r3, #0xbc]
0048b8d6: blx          r3
0048b8d8: movs         r3, #0x19
0048b8da: str          r3, [sp, #0x78]
0048b8dc: ldr          r3, [r4, #0x10]
0048b8de: str          r5, [sp, #0x88]
0048b8e0: add          r2, sp, #0x88
0048b8e2: mov          r0, r3
0048b8e4: ldr          r3, [r3]
0048b8e6: add          r1, sp, #0x78
0048b8e8: ldr.w        r3, [r3, #0xbc]
0048b8ec: blx          r3
0048b8ee: movs         r3, #0x1a
0048b8f0: strd         r3, r5, [sp, #0x74]
0048b8f4: ldr          r3, [r4, #0x10]
0048b8f6: add          r2, sp, #0x78
0048b8f8: add          r1, sp, #0x74
0048b8fa: mov          r0, r3
0048b8fc: ldr          r3, [r3]
0048b8fe: ldr.w        r3, [r3, #0xbc]
0048b902: blx          r3
0048b904: movs         r3, #0x24
0048b906: str          r3, [sp, #0x8c]
0048b908: ldr          r3, [r4, #0x10]
0048b90a: str          r5, [sp, #0x74]
0048b90c: add          r2, sp, #0x74
0048b90e: mov          r0, r3
0048b910: ldr          r3, [r3]
0048b912: add          r1, sp, #0x8c
0048b914: ldr.w        r3, [r3, #0xbc]
0048b918: blx          r3
0048b91a: movs         r3, #0x23
0048b91c: str          r3, [sp, #0x7c]
0048b91e: ldr          r3, [r4, #0x10]
0048b920: str          r5, [sp, #0x8c]
0048b922: add          r2, sp, #0x8c
0048b924: mov          r0, r3
0048b926: ldr          r3, [r3]
0048b928: add          r1, sp, #0x7c
0048b92a: ldr.w        r3, [r3, #0xbc]
0048b92e: blx          r3
0048b930: movs         r3, #0x22
0048b932: str          r3, [sp, #0x58]
0048b934: ldr          r3, [r4, #0x10]
0048b936: str          r5, [sp, #0x7c]
0048b938: add          r2, sp, #0x7c
0048b93a: mov          r0, r3
0048b93c: ldr          r3, [r3]
0048b93e: add          r1, sp, #0x58
0048b940: ldr.w        r3, [r3, #0xbc]
0048b944: blx          r3
0048b946: movs         r3, #0x21
0048b948: strd         r3, r5, [sp, #0x58]
0048b94c: ldr          r3, [r4, #0x10]
0048b94e: add          r2, sp, #0x5c
0048b950: add          r1, sp, #0x58
0048b952: mov          r0, r3
0048b954: ldr          r3, [r3]
0048b956: ldr.w        r3, [r3, #0xbc]
0048b95a: blx          r3
0048b95c: movs         r3, #0x20
0048b95e: str          r3, [sp, #0xa4]
0048b960: ldr          r3, [r4, #0x10]
0048b962: str          r5, [sp, #0x58]
0048b964: add          r2, sp, #0x58
0048b966: mov          r0, r3
0048b968: ldr          r3, [r3]
0048b96a: add          r1, sp, #0xa4
0048b96c: ldr.w        r3, [r3, #0xbc]
0048b970: blx          r3
0048b972: ldr          r1, [sp, #0x74]
0048b974: ldr          r3, [sp, #0x58]
0048b976: str          r1, [sp, #0x2c]
0048b978: ldr          r1, [sp, #0x78]
0048b97a: str          r3, [sp, #0x3c]
0048b97c: ldr          r3, [sp, #0x5c]
0048b97e: str          r1, [sp, #0x28]
0048b980: ldr          r1, [sp, #0x88]
0048b982: str          r3, [sp, #0x38]
0048b984: ldr          r3, [sp, #0x7c]
0048b986: str          r1, [sp, #0x24]
0048b988: ldr          r1, [sp, #0x84]
0048b98a: str          r3, [sp, #0x34]
0048b98c: ldr          r3, [sp, #0x8c]
0048b98e: str          r1, [sp, #0x20]
0048b990: ldr          r1, [sp, #0x70]
0048b992: str          r3, [sp, #0x30]
0048b994: add.w        r3, r6, #0x7c
0048b998: str          r1, [sp, #0x1c]
0048b99a: ldr          r1, [sp, #0x80]
0048b99c: str          r3, [sp, #4]
0048b99e: str          r1, [sp, #0x18]
0048b9a0: ldr          r1, [sp, #0x64]
0048b9a2: str          r1, [sp, #0x14]
0048b9a4: ldr          r1, [sp, #0x60]
0048b9a6: str          r1, [sp, #0x10]
0048b9a8: ldr          r1, [sp, #0x68]
0048b9aa: str          r1, [sp, #0xc]
0048b9ac: add.w        r1, r6, #0xd8
0048b9b0: str          r1, [sp, #8]
0048b9b2: add.w        r1, r6, #0x9c
0048b9b6: ldr          r0, [r6, #0xc]
0048b9b8: ldr          r3, [sp, #0xfc]
0048b9ba: str          r1, [sp]
0048b9bc: ldr          r1, [sp, #0x6c]
0048b9be: mov          r2, r7
0048b9c0: bl           #0x4b6800
0048b9c4: ldr          r3, [r6, #0x7c]
0048b9c6: str.w        r3, [r6, #0xd8]
0048b9ca: add          sp, #0xcc
0048b9cc: vpop         {d8}
0048b9d0: pop.w        {r4, r5, r6, r7, r8, sb, sl, fp, pc}
