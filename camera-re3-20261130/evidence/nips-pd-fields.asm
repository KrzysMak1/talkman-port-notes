00456a70: push.w   {r3, r4, r5, r6, fp, lr}
00456a74: add.w    fp, sp, #0x10
00456a78: mov      r5, r1
00456a7a: ldr      r3, [r5]
00456a7c: ldrb.w   r2, [r0, #0x8c]
00456a80: movw     r1, #0xa650
00456a84: movt     r1, #0x57 ; =0057a650 'IsRGBSGridAvailable'
00456a88: ldr      r3, [r3, #0x30]
00456a8a: mov      r6, r0
00456a8c: mov      r0, r5
00456a8e: blx      r3
00456a90: ldrb.w   r3, [r6, #0x8c]
00456a94: cbz      r3, #0x456aaa
00456a96: ldr      r4, [r5]
00456a98: movw     r1, #0xa664
00456a9c: movt     r1, #0x57 ; =0057a664 'RGBSGrid'
00456aa0: movs     r3, #1
00456aa2: ldr      r4, [r4, #0x40]
00456aa4: adds     r2, r6, #4
00456aa6: mov      r0, r5
00456aa8: blx      r4
00456aaa: ldr      r3, [r5]
00456aac: ldrb.w   r2, [r6, #0xb4]
00456ab0: movw     r1, #0xa670
00456ab4: movt     r1, #0x57 ; =0057a670 'IsHistogramAvailable'
00456ab8: ldr      r3, [r3, #0x30]
00456aba: mov      r0, r5
00456abc: blx      r3
00456abe: ldrb.w   r3, [r6, #0xb4]
00456ac2: cbz      r3, #0x456ada
00456ac4: ldr      r4, [r5]
00456ac6: movw     r1, #0xa688
00456aca: movt     r1, #0x57 ; =0057a688 'Histogram'
00456ace: movs     r3, #1
00456ad0: ldr      r4, [r4, #0x40]
00456ad2: add.w    r2, r6, #0x90
00456ad6: mov      r0, r5
00456ad8: blx      r4
00456ada: ldr      r3, [r5]
00456adc: ldrb.w   r2, [r6, #0xf0]
00456ae0: movw     r1, #0xa694
00456ae4: movt     r1, #0x57 ; =0057a694 'IsAFStatisticsAvailable'
00456ae8: ldr      r3, [r3, #0x30]
00456aea: mov      r0, r5
00456aec: blx      r3
00456aee: ldr      r3, [r5]
00456af0: ldrb.w   r2, [r6, #0x119]
00456af4: movw     r1, #0xa6ac
00456af8: movt     r1, #0x57 ; =0057a6ac 'IsAFConfigPending'
00456afc: ldr      r3, [r3, #0x30]
00456afe: mov      r0, r5
00456b00: blx      r3
00456b02: ldr      r4, [r5]
00456b04: movw     r1, #0xa6c0
00456b08: movt     r1, #0x57 ; =0057a6c0 'AFStatistics'
00456b0c: movs     r3, #1
00456b0e: ldr      r4, [r4, #0x40]
00456b10: add.w    r2, r6, #0xb8
00456b14: mov      r0, r5
00456b16: blx      r4
00456b18: ldr      r3, [r5]
00456b1a: ldrb.w   r2, [r6, #0x118]
00456b1e: movw     r1, #0xa6d0
00456b22: movt     r1, #0x57 ; =0057a6d0 'IsPDAFStatisticsAvailable'
00456b26: ldr      r3, [r3, #0x30]
00456b28: mov      r0, r5
00456b2a: blx      r3
00456b2c: ldr      r4, [r5]
00456b2e: movw     r1, #0xa6ec
00456b32: movt     r1, #0x57 ; =0057a6ec 'PDAFStatistics'
00456b36: movs     r3, #1
00456b38: ldr      r4, [r4, #0x40]
00456b3a: add.w    r2, r6, #0xf4
00456b3e: mov      r0, r5
00456b40: blx      r4
00456b42: ldr      r4, [r5]
00456b44: movw     r1, #0xa6fc
00456b48: movt     r1, #0x57 ; =0057a6fc 'Exposure'
00456b4c: movs     r3, #1
00456b4e: ldr      r4, [r4, #0x40]
00456b50: add.w    r2, r6, #0x11c
00456b54: mov      r0, r5
00456b56: blx      r4
00456b58: ldr      r4, [r5]
00456b5a: movw     r1, #0xa708
00456b5e: movt     r1, #0x57 ; =0057a708 'LensStatus'
00456b62: movs     r3, #1
00456b64: ldr      r4, [r4, #0x40]
00456b66: add.w    r2, r6, #0x16c
00456b6a: mov      r0, r5
00456b6c: blx      r4
00456b6e: ldr      r4, [r5]
00456b70: movw     r1, #0xa714
00456b74: movt     r1, #0x57 ; =0057a714 'DeviceOrientation'
00456b78: movs     r3, #1
00456b7a: ldr      r4, [r4, #0x40]
00456b7c: add.w    r2, r6, #0x178
00456b80: mov      r0, r5
00456b82: blx      r4
00456b84: pop.w    {r3, r4, r5, r6, fp, pc}
00456b88: push.w   {r4, r5, fp, lr}
00456b8c: add.w    fp, sp, #8
00456b90: mov      r5, r1
00456b92: ldr      r3, [r5]
00456b94: mov      r4, r0
00456b96: movs     r2, #1
00456b98: ldr      r3, [r3]
00456b9a: adds     r1, r4, #4
00456b9c: mov      r0, r5
00456b9e: blx      r3
00456ba0: ldr      r3, [r5]
00456ba2: movs     r2, #1
00456ba4: adds     r1, r4, #5
00456ba6: ldr      r3, [r3]
00456ba8: mov      r0, r5
00456baa: blx      r3
00456bac: ldr      r3, [r5]
00456bae: movs     r2, #1
00456bb0: adds     r1, r4, #6
00456bb2: ldr      r3, [r3]
00456bb4: mov      r0, r5
00456bb6: blx      r3
00456bb8: ldr      r3, [r5]
00456bba: movs     r2, #1
00456bbc: adds     r1, r4, #7
00456bbe: ldr      r3, [r3]
00456bc0: mov      r0, r5
00456bc2: blx      r3
00456bc4: ldr      r3, [r5]
00456bc6: movs     r2, #2
00456bc8: add.w    r1, r4, #8
00456bcc: ldr      r3, [r3]
00456bce: mov      r0, r5
00456bd0: blx      r3
00456bd2: ldr      r3, [r5]
00456bd4: movs     r2, #2
00456bd6: add.w    r1, r4, #0xa
00456bda: ldr      r3, [r3]
00456bdc: mov      r0, r5
00456bde: blx      r3
