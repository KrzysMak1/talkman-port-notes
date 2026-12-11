0052c308: push.w       {r3, r4, r5, r6, r7, r8, sb, sl, fp, lr}
0052c30c: add.w        fp, sp, #0x20
0052c310: mov.w        sl, #0x100
0052c314: mov          r6, sl
0052c316: mov          r8, r2
0052c318: mov          r5, r0
0052c31a: mov          lr, r2
0052c31c: movw         r7, #0x3b98
0052c320: movw         r4, #0xffff
0052c324: ldrh         r3, [lr], #4
0052c328: lsls         r3, r3, #2
0052c32a: uxth         r3, r3
0052c32c: cmp          r3, r4
0052c32e: strh         r3, [r5, r7]
0052c330: it           hs
0052c332: movhs        r3, r4
0052c334: strh         r3, [r5, r7]
0052c336: adds         r5, r5, #2
0052c338: subs         r6, r6, #1
0052c33a: bne          #0x52c324
0052c33c: adds         r5, r0, #2
0052c33e: movs         r6, #0xfe
0052c340: movw         lr, #0x3d98
0052c344: movw         r7, #0x3b9a
0052c348: movw         sb, #0x3b96
0052c34c: ldrh         r2, [r5, r7]
0052c34e: ldrh.w       r3, [r5, sb]
0052c352: add          r3, r2
0052c354: asrs         r3, r3, #1
0052c356: cmp          r3, r4
0052c358: it           hs
0052c35a: movhs        r3, r4
0052c35c: strh.w       r3, [r5, lr]
0052c360: adds         r5, r5, #2
0052c362: subs         r6, r6, #1
0052c364: bne          #0x52c34c
0052c366: ldrh.w       r3, [r8]
0052c36a: movw         r6, #0x3f96
0052c36e: movw         sb, #0x3d9a
0052c372: lsls         r3, r3, #2
0052c374: cmp          r3, r4
0052c376: it           ge
0052c378: movge        r3, r4
0052c37a: strh.w       r3, [r0, lr]
0052c37e: ldrh.w       r3, [r8, #0x3fe]
0052c382: sub.w        r8, r1, r0
0052c386: movw         lr, #0x3d96
0052c38a: lsls         r3, r3, #2
0052c38c: cmp          r3, r4
0052c38e: it           ge
0052c390: movge        r3, r4
0052c392: adds         r5, r0, #2
0052c394: strh         r3, [r0, r6]
0052c396: movs         r7, #0xfe
0052c398: ldrh.w       r2, [r5, sb]
0052c39c: ldrh.w       r3, [r5, lr]
0052c3a0: add          r3, r2
0052c3a2: asrs         r3, r3, #1
0052c3a4: cmp          r3, r4
0052c3a6: it           hs
0052c3a8: movhs        r3, r4
0052c3aa: strh.w       r3, [r8, r5]
0052c3ae: adds         r5, r5, #2
0052c3b0: subs         r7, r7, #1
0052c3b2: bne          #0x52c398
0052c3b4: movw         lr, #0x3d98
0052c3b8: ldrh.w       r3, [r0, lr]
0052c3bc: strh         r3, [r1]
0052c3be: ldrh         r3, [r0, r6]
0052c3c0: strh.w       r3, [r1, #0x1fe]
0052c3c4: ldrh         r3, [r1]
0052c3c6: lsrs         r3, r3, #4
0052c3c8: strh         r3, [r1], #2
0052c3cc: subs.w       sl, sl, #1
0052c3d0: bne          #0x52c3c4
0052c3d2: pop.w        {r3, r4, r5, r6, r7, r8, sb, sl, fp, pc}
