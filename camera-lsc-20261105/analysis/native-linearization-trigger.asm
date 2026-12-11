16e0: push.w       {r4, r5, r6, r7, r8, sb, sl, fp, lr}
16e4: sub          sp, #4
16e6: vpush        {d8, d9}
16ea: sub.w        sp, sp, #0x390
16ee: mov          r5, r0
16f0: ldr.w        r0, [pc, #0x62c]
16f4: cmp          r5, #0
16f6: add          r0, pc
16f8: ldr          r0, [r0]
16fa: ldr          r0, [r0]
16fc: str          r0, [sp, #0x38c]
16fe: beq          #0x1792
1700: cmp          r1, #0
1702: beq          #0x1792
1704: ldr          r6, [r1, #4]
1706: cmp          r6, #0
1708: beq          #0x17ba
170a: add.w        sb, r5, #0x10
170e: mov          r0, sb
1710: blx          #0x1044
1714: movw         r0, #0x312c
1718: ldr          r7, [r5, r0]
171a: cmp          r7, #0
171c: beq          #0x17e2
171e: movw         r0, #0x311c
1722: ldrb         r1, [r5, r0]
1724: cbz          r1, #0x173e
1726: ldr          r1, [r5, #0x4c]
1728: cbnz         r1, #0x173e
172a: ldr          r1, [r5, #0x74]
172c: add          r0, r5
172e: movs         r2, #0
1730: cmp          r1, #1
1732: mov.w        r1, #0
1736: it           ne
1738: movne        r1, #1
173a: str          r1, [r5, #0x5c]
173c: strb         r2, [r0]
173e: ldr          r0, [r6, #8]
1740: cbz          r0, #0x1748
1742: ldr          r0, [r0]
1744: str.w        r0, [r7, #0x968]
1748: ldr          r0, [r5, #0x4c]
174a: cbz          r0, #0x1750
174c: movs         r0, #0
174e: str          r0, [r5, #0x4c]
1750: ldr          r0, [r5, #0x50]
1752: cmp          r0, #0
1754: beq          #0x17de
1756: ldr          r0, [r5, #0x5c]
1758: cmp          r0, #0
175a: beq          #0x17de
175c: ldr          r0, [r5, #0x48]
175e: cmp          r0, #1
1760: bne.w        #0x19b6
1764: ldrd         r0, r8, [r5, #0x1c]
1768: cmp          r0, #0
176a: it           ne
176c: cmpne.w      r8, #0
1770: bne          #0x1808
1772: ldr.w        r1, [pc, #0x5bc]
1776: movw         r4, #0x35b
177a: ldr.w        r2, [pc, #0x5b8]
177e: ldr.w        r3, [pc, #0x5b8]
1782: add          r1, pc
1784: strd         r4, r0, [sp]
1788: add          r2, pc
178a: add          r3, pc
178c: str.w        r8, [sp, #8]
1790: b            #0x186c
1792: ldr.w        r7, [pc, #0x590]
1796: movw         r0, #0x4cf
179a: ldr.w        r2, [pc, #0x58c]
179e: ldr.w        r3, [pc, #0x58c]
17a2: add          r7, pc
17a4: add          r2, pc
17a6: strd         r0, r5, [sp]
17aa: add          r3, pc
17ac: str          r1, [sp, #8]
17ae: movs         r0, #6
17b0: mov          r1, r7
17b2: blx          #0xf54
17b6: movs         r4, #0
17b8: b            #0x1b8e
17ba: ldr.w        r1, [pc, #0x608]
17be: movs         r4, #0
17c0: ldr.w        r2, [pc, #0x604]
17c4: movw         r0, #0x4db
17c8: ldr.w        r3, [pc, #0x600]
17cc: add          r1, pc
17ce: add          r2, pc
17d0: strd         r0, r4, [sp]
17d4: add          r3, pc
17d6: movs         r0, #6
17d8: blx          #0xf54
17dc: b            #0x1b8e
17de: movs         r4, #1
17e0: b            #0x19c2
17e2: ldr.w        r1, [pc, #0x5d4]
17e6: movs         r0, #0
17e8: ldr.w        r2, [pc, #0x5d0]
17ec: movw         r7, #0x4e3
17f0: ldr.w        r3, [pc, #0x5cc]
17f4: add          r1, pc
17f6: add          r2, pc
17f8: strd         r7, r0, [sp]
17fc: add          r3, pc
17fe: movs         r0, #6
1800: blx          #0xf54
1804: movs         r4, #1
1806: b            #0x1b88
1808: ldrh         r0, [r0, #0x20]
180a: movs         r1, #0
180c: str          r0, [sp, #0xc]
180e: movs         r0, #1
1810: str          r1, [sp, #0x20]
1812: addw         r1, r8, #0x844
1816: str          r0, [sp, #0x24]
1818: add          r2, sp, #0x10
181a: vld1.32      {d16, d17}, [r1]
181e: add          r3, sp, #0x20
1820: vst1.64      {d16, d17}, [r2]
1824: ldrd         fp, sl, [r7, #0x3c8]
1828: ldrb.w       r0, [r8, #0x840]
182c: str          r3, [sp]
182e: add.w        r3, r7, #0x3d4
1832: blx          #0x1050
1836: mov          r4, r0
1838: cbz          r4, #0x1854
183a: cmp.w        fp, #1
183e: beq.w        #0x1a6e
1842: cmp.w        fp, #3
1846: bne.w        #0x1a90
184a: vldr         s0, [r7, #0xe8]
184e: vldr         s2, [r7, #0xe4]
1852: b            #0x1a76
1854: ldr.w        r1, [pc, #0x4e8]
1858: mov.w        r0, #0x37c
185c: ldr.w        r2, [pc, #0x4e4]
1860: ldr.w        r3, [pc, #0x4e4]
1864: add          r1, pc
1866: add          r2, pc
1868: str          r0, [sp]
186a: add          r3, pc
186c: movs         r0, #6
186e: blx          #0xf54
1872: movs         r4, #0
1874: cmp          r4, #0
1876: beq.w        #0x1a20
187a: add          r1, sp, #0x28
187c: mov          r0, r7
187e: bl           #0x1dd4
1882: cmp          r0, #0
1884: beq.w        #0x1a38
1888: movw         r0, #0x102c
188c: ldr          r0, [r7, r0]
188e: cbz          r0, #0x18a2
1890: ldr          r3, [r0]
1892: cbz          r3, #0x18a2
1894: mov          r0, r7
1896: mov          r1, r5
1898: mov          r2, r6
189a: blx          r3
189c: cmp          r0, #0
189e: beq.w        #0x1b14
18a2: movs         r0, #0x14
18a4: blx          #0x105c
18a8: mov          r8, r0
18aa: cmp.w        r8, #0
18ae: beq.w        #0x1a50
18b2: vmov.i32     q4, #0
18b6: mov          r0, r8
18b8: mov.w        sl, #0
18bc: vst1.32      {d8, d9}, [r0]!
18c0: str.w        sl, [r0]
18c4: movs         r0, #0x60
18c6: blx          #0x105c
18ca: mov          r4, r0
18cc: cmp          r4, #0
18ce: beq.w        #0x1ac0
18d2: movs         r0, #0xe4
18d4: vst1.32      {d8, d9}, [r4]
18d8: mov.w        fp, #0xe4
18dc: blx          #0x105c
18e0: mov          sl, r0
18e2: cmp.w        sl, #0
18e6: beq.w        #0x1b26
18ea: ldr.w        r0, [r7, #0xa0]
18ee: movs         r1, #0
18f0: movs         r2, #0xe4
18f2: and          r0, r0, #1
18f6: addw         r0, r0, #0x101
18fa: str          r0, [r7]
18fc: mov.w        r0, #0x100
1900: str          r1, [r7, #4]
1902: strd         r0, r1, [r7, #0x98]
1906: mov          r0, sl
1908: mov          r1, r7
190a: blx          #0x1068
190e: addw         r0, pc, #0x3b0
1912: str.w        sl, [r8, #4]
1916: vld1.64      {d16, d17}, [r0:0x80]
191a: addw         r0, pc, #0x3b4
191e: mov          r1, r8
1920: vld1.64      {d18, d19}, [r0:0x80]
1924: addw         r0, pc, #0x3b8
1928: vld1.64      {d20, d21}, [r0:0x80]
192c: addw         r0, pc, #0x3c0
1930: vld1.64      {d22, d23}, [r0:0x80]
1934: addw         r0, pc, #0x3c8
1938: vld1.64      {d24, d25}, [r0:0x80]
193c: addw         r0, pc, #0x3d0
1940: vld1.64      {d26, d27}, [r0:0x80]
1944: movs         r0, #6
1946: strh.w       fp, [r8, #2]
194a: str.w        r4, [r8, #8]
194e: strh.w       r0, [r8]
1952: mov          r0, r4
1954: vst1.32      {d16, d17}, [r0]!
1958: vst1.32      {d18, d19}, [r0]
195c: add.w        r0, r4, #0x20
1960: vst1.32      {d20, d21}, [r0]
1964: add.w        r0, r4, #0x30
1968: vst1.32      {d22, d23}, [r0]
196c: add.w        r0, r4, #0x40
1970: vst1.32      {d24, d25}, [r0]
1974: add.w        r0, r4, #0x50
1978: vst1.32      {d26, d27}, [r0]
197c: mov          r0, r5
197e: blx          #0x1074
1982: cmp          r0, #0
1984: beq.w        #0x1b44
1988: add.w        r0, r7, #0x218
198c: add.w        r1, r7, #0x100
1990: mov.w        r2, #0x118
1994: blx          #0x1068
1998: add.w        r0, r7, #0x330
199c: add.w        r1, r7, #8
19a0: movs         r2, #0x90
19a2: blx          #0x1068
19a6: ldr.w        r0, [r7, #0xa0]
19aa: eor          r0, r0, #1
19ae: str.w        r0, [r7, #0xa0]
19b2: movs         r0, #0
19b4: str          r0, [r5, #0x48]
19b6: mov          r0, r5
19b8: mov          r1, r6
19ba: blx          #0x1080
19be: mov          r4, r0
19c0: cbz          r4, #0x1a0e
19c2: ldr          r0, [r6, #8]
19c4: cbz          r0, #0x19dc
19c6: ldr          r1, [r0]
19c8: cmp          r1, #1
19ca: bne          #0x19dc
19cc: movs         r1, #0x90
19ce: movs         r2, #0x90
19d0: str          r1, [r0, #0xc]
19d2: adds         r0, #0x10
19d4: add.w        r1, r7, #0x330
19d8: blx          #0x1068
19dc: ldr          r0, [r5, #0x64]
19de: cbz          r0, #0x19fc
19e0: ldr          r1, [r6, #0x18]
19e2: cbz          r1, #0x19fa
19e4: str          r0, [r1, #4]
19e6: movw         r1, #0x3618
19ea: ldr          r0, [r6, #0x18]
19ec: mov.w        r2, #0x118
19f0: add          r0, r1
19f2: add.w        r1, r7, #0x218
19f6: blx          #0x1068
19fa: movs         r4, #1
19fc: ldr          r0, [r6, #0x18]
19fe: cmp          r0, #0
1a00: beq.w        #0x1b88
1a04: movw         r1, #0x8850
1a08: ldr          r2, [r5, #0x74]
1a0a: str          r2, [r0, r1]
1a0c: b            #0x1b88
1a0e: ldr          r1, [pc, #0x348]
1a10: movw         r0, #0x51f
1a14: ldr          r2, [pc, #0x344]
1a16: ldr          r3, [pc, #0x348]
1a18: add          r1, pc
1a1a: add          r2, pc
1a1c: add          r3, pc
1a1e: b            #0x1b7e
1a20: ldr.w        r1, [pc, #0x388]
1a24: movw         r0, #0x501
1a28: ldr.w        r2, [pc, #0x384]
1a2c: ldr.w        r3, [pc, #0x384]
1a30: add          r1, pc
1a32: add          r2, pc
1a34: add          r3, pc
1a36: b            #0x1b7e
1a38: ldr.w        r1, [pc, #0x364]
1a3c: movw         r0, #0x506
1a40: ldr.w        r2, [pc, #0x360]
1a44: ldr.w        r3, [pc, #0x360]
1a48: add          r1, pc
1a4a: add          r2, pc
1a4c: add          r3, pc
1a4e: b            #0x1b7e
1a50: ldr          r1, [pc, #0x334]
1a52: movs         r0, #0
1a54: ldr          r2, [pc, #0x334]
1a56: mov.w        r7, #0x438
1a5a: ldr          r3, [pc, #0x334]
1a5c: add          r1, pc
1a5e: add          r2, pc
1a60: strd         r7, r0, [sp]
1a64: add          r3, pc
1a66: movs         r0, #6
1a68: blx          #0xf54
1a6c: b            #0x1b6e
1a6e: vldr         s0, [r7, #0xf4]
1a72: vldr         s2, [r7, #0xf8]
1a76: vldr         s4, [r7, #0xfc]
1a7a: vsub.f32     s0, s0, s2
1a7e: vsub.f32     s2, s4, s2
1a82: vdiv.f32     s0, s2, s0
1a86: vmov.f32     s2, #1.000000e+00
1a8a: vsub.f32     s16, s2, s0
1a8e: b            #0x1a94
1a90: vldr         s16, [pc, #0x2a8]
1a94: cmp.w        sl, #4
1a98: beq          #0x1adc
1a9a: cmp.w        sl, #3
1a9e: beq          #0x1af4
1aa0: cmp.w        sl, #2
1aa4: bne.w        #0x1872
1aa8: cmp.w        fp, #4
1aac: bhi.w        #0x1bbc
1ab0: tbb          [pc, fp]
1ab4: ldrb         r3, [r0, #0x1c]
1ab6: strh         r4, [r0, #0x3c]
1ab8: lsls         r1, r2, #2
1aba: addw         r1, r7, #0xf0c
1abe: b            #0x1bda
1ac0: ldr          r1, [pc, #0x2b8]
1ac2: movw         r0, #0x441
1ac6: ldr          r2, [pc, #0x2b8]
1ac8: ldr          r3, [pc, #0x2b8]
1aca: add          r1, pc
1acc: add          r2, pc
1ace: strd         r0, sl, [sp]
1ad2: add          r3, pc
1ad4: movs         r0, #6
1ad6: blx          #0xf54
1ada: b            #0x1b68
1adc: cmp.w        fp, #4
1ae0: bhi.w        #0x1bf0
1ae4: tbb          [pc, fp]
1ae8: ldrb         r3, [r0, #0x1c]
1aea: strh         r4, [r0, #0x3c]
1aec: lsls         r1, r2, #2
1aee: addw         r1, r7, #0xdec
1af2: b            #0x1c0e
1af4: cmp.w        fp, #4
1af8: bhi.w        #0x1c60
1afc: tbb          [pc, fp]
1b00: adr          r0, #0xc
1b02: .byte        0xb0, 0xb7
1b04: lsls         r5, r2, #3
1b06: vldr         s0, [sp, #0x20]
1b0a: addw         r0, r7, #0xf0c
1b0e: addw         r1, r7, #0xdec
1b12: b            #0x1cb6
1b14: ldr          r1, [pc, #0x234]
1b16: movw         r0, #0x50f
1b1a: ldr          r2, [pc, #0x234]
1b1c: ldr          r3, [pc, #0x234]
1b1e: add          r1, pc
1b20: add          r2, pc
1b22: add          r3, pc
1b24: b            #0x1b7e
1b26: ldr          r1, [pc, #0x248]
1b28: movs         r0, #0
1b2a: ldr          r2, [pc, #0x248]
1b2c: mov.w        r7, #0x448
1b30: ldr          r3, [pc, #0x244]
1b32: add          r1, pc
1b34: add          r2, pc
1b36: strd         r7, r0, [sp]
1b3a: add          r3, pc
1b3c: movs         r0, #6
1b3e: blx          #0xf54
1b42: b            #0x1b62
1b44: ldr          r1, [pc, #0x21c]
1b46: movw         r0, #0x49e
1b4a: ldr          r2, [pc, #0x21c]
1b4c: ldr          r3, [pc, #0x21c]
1b4e: add          r1, pc
1b50: add          r2, pc
1b52: str          r0, [sp]
1b54: add          r3, pc
1b56: movs         r0, #6
1b58: blx          #0xf54
1b5c: mov          r0, sl
1b5e: blx          #0x108c
1b62: mov          r0, r4
1b64: blx          #0x108c
1b68: mov          r0, r8
1b6a: blx          #0x108c
1b6e: ldr          r1, [pc, #0x224]
1b70: movw         r0, #0x516
1b74: ldr          r2, [pc, #0x220]
1b76: ldr          r3, [pc, #0x224]
1b78: add          r1, pc
1b7a: add          r2, pc
1b7c: add          r3, pc
1b7e: str          r0, [sp]
1b80: movs         r0, #6
1b82: blx          #0xf54
1b86: movs         r4, #0
1b88: mov          r0, sb
1b8a: blx          #0x1098
1b8e: ldr          r0, [pc, #0x240]
1b90: ldr          r1, [sp, #0x38c]
1b92: add          r0, pc
1b94: ldr          r0, [r0]
1b96: ldr          r0, [r0]
1b98: subs         r0, r0, r1
1b9a: itttt        eq
1b9c: moveq        r0, r4
1b9e: addeq.w      sp, sp, #0x390
1ba2: vpopeq       {d8, d9}
1ba6: addeq        sp, #4
1ba8: it           eq
1baa: popeq.w      {r4, r5, r6, r7, r8, sb, sl, fp, pc}
1bae: blx          #0x10a4
1bb2: addw         r0, r7, #0xf0c
1bb6: addw         r1, r7, #0xccc
1bba: b            #0x1bca
1bbc: addw         r1, r7, #0xccc
1bc0: b            #0x1bda
1bc2: addw         r0, r7, #0xccc
1bc6: addw         r1, r7, #0xa8c
1bca: vmov.f32     s0, s16
1bce: add          r2, sp, #0x28
1bd0: bl           #0x2b7c
1bd4: b            #0x1874
1bd6: addw         r1, r8, #0x984
1bda: add          r0, sp, #0x28
1bdc: mov.w        r2, #0x120
1be0: blx          #0x1068
1be4: b            #0x1874
1be6: addw         r0, r7, #0xdec
1bea: addw         r1, r7, #0xbac
1bee: b            #0x1bfe
1bf0: addw         r1, r8, #0xaa4
1bf4: b            #0x1c0e
1bf6: addw         r0, r7, #0xbac
1bfa: addw         r1, r7, #0x96c
1bfe: vmov.f32     s0, s16
1c02: add          r2, sp, #0x28
1c04: bl           #0x2b7c
1c08: b            #0x1c18
1c0a: addw         r1, r7, #0x96c
1c0e: add          r0, sp, #0x28
1c10: mov.w        r2, #0x120
1c14: blx          #0x1068
1c18: vldr         s0, [sp, #0x20]
1c1c: ldr          r0, [sp, #0xc]
1c1e: vmov.f64     d17, #1.000000e+00
1c22: vcvt.f64.f32 d16, s0
1c26: vmov         s0, r0
1c2a: vsub.f64     d16, d17, d16
1c2e: vcvt.f64.u32 d17, s0
1c32: vmul.f64     d16, d17, d16
1c36: vcvt.f32.f64 s0, d16
1c3a: vstr         s0, [r7, #0x3d0]
1c3e: b            #0x1874
1c40: vmov.f32     s0, s16
1c44: add.w        sl, sp, #0x26c
1c48: addw         r0, r7, #0xf0c
1c4c: addw         r1, r7, #0xccc
1c50: mov          r2, sl
1c52: bl           #0x2b7c
1c56: addw         r0, r7, #0xdec
1c5a: addw         r1, r7, #0xbac
1c5e: b            #0x1c8c
1c60: vldr         s0, [sp, #0x20]
1c64: addw         r0, r7, #0xccc
1c68: addw         r1, r7, #0xbac
1c6c: b            #0x1cb6
1c6e: vmov.f32     s0, s16
1c72: add.w        sl, sp, #0x26c
1c76: addw         r0, r7, #0xccc
1c7a: addw         r1, r7, #0xa8c
1c7e: mov          r2, sl
1c80: bl           #0x2b7c
1c84: addw         r0, r7, #0xbac
1c88: addw         r1, r7, #0x96c
1c8c: vmov.f32     s0, s16
1c90: add.w        r8, sp, #0x14c
1c94: mov          r2, r8
1c96: bl           #0x2b7c
1c9a: vldr         s0, [sp, #0x20]
1c9e: add          r2, sp, #0x28
1ca0: mov          r0, sl
1ca2: mov          r1, r8
1ca4: bl           #0x2b7c
1ca8: b            #0x1874
1caa: vldr         s0, [sp, #0x20]
1cae: addw         r0, r7, #0xa8c
1cb2: addw         r1, r7, #0x96c
1cb6: add          r2, sp, #0x28
1cb8: bl           #0x2b7c
1cbc: b            #0x1874
1cbe: nop          
1cc0: lsrs         r0, r2, #4
1cc2: movs         r0, r0
1cc4: movs         r0, r0
1cc6: movs         r0, r0
1cc8: movs         r4, r0
1cca: movs         r0, r0
1ccc: movs         r1, r0
1cce: movs         r0, r0
1cd0: lsrs         r4, r2, #4
1cd2: movs         r0, r0
1cd4: movs         r4, r0
1cd6: movs         r0, r0
1cd8: movs         r4, r0
1cda: movs         r0, r0
1cdc: movs         r1, r0
1cde: movs         r0, r0
1ce0: movs         r4, r1
1ce2: movs         r0, r0
1ce4: movs         r0, r1
1ce6: movs         r0, r0
1ce8: lsls         r0, r2, #2
1cea: movs         r0, r0
1cec: movs         r5, r0
1cee: movs         r0, r0
1cf0: lsrs         r0, r2, #4
1cf2: movs         r0, r0
1cf4: lsls         r0, r3, #2
1cf6: movs         r0, r0
1cf8: movs         r4, r0
1cfa: movs         r0, r0
1cfc: movs         r1, r0
1cfe: movs         r0, r0
1d00: lsrs         r4, r2, #4
1d02: movs         r0, r0
1d04: lsls         r4, r3, #2
1d06: movs         r0, r0
1d08: movs         r4, r0
1d0a: movs         r0, r0
1d0c: movs         r1, r0
1d0e: movs         r0, r0
1d10: lsls         r4, r7, #0xd
1d12: movs         r0, r0
1d14: lsls         r0, r4, #2
1d16: movs         r0, r0
1d18: lsls         r4, r0, #1
1d1a: movs         r0, r0
1d1c: movs         r0, r0
1d1e: movs         r0, r0
1d20: ldr          r6, [r4, r0]
1d22: movs         r0, r0
1d24: cmp          r6, #0xf6
1d26: movs         r0, r0
1d28: cmp          r7, #0x7f
1d2a: movs         r0, r0
1d2c: adds         r1, #0x7c
1d2e: movs         r0, r0
1d30: cmp          r7, #0x16
1d32: movs         r0, r0
1d34: cmp          r7, #0x9b
1d36: movs         r0, r0
1d38: adds         r5, #0x19
1d3a: movs         r0, r0
1d3c: movs         r0, r0
1d3e: movs         r0, r0
1d40: cmp          r6, #0x34
1d42: movs         r0, r0
1d44: adds         r4, #0x5a
1d46: movs         r0, r0
1d48: adds         r4, #0x39
1d4a: movs         r0, r0
1d4c: cmp          r3, #0x7a
1d4e: movs         r0, r0
1d50: cmp          r3, #0xf5
1d52: movs         r0, r0
1d54: cmp          r6, #4
1d56: movs         r0, r0
1d58: cmp          r4, #0x80
1d5a: movs         r0, r0
1d5c: cmp          r7, #0xe7
1d5e: movs         r0, r0
1d60: cmp          r7, #0xa
1d62: movs         r0, r0
1d64: cmp          r3, #0x4a
1d66: movs         r0, r0
1d68: adds         r2, #0x95
1d6a: movs         r0, r0
1d6c: adds         r2, #0x1a
1d6e: movs         r0, r0
1d70: cmp          r3, #0x66
1d72: movs         r0, r0
1d74: adds         r2, #0x94
1d76: movs         r0, r0
1d78: adds         r2, #0x34
1d7a: movs         r0, r0
1d7c: cmp          r3, #0xce
1d7e: movs         r0, r0
1d80: adds         r2, #0xde
1d82: movs         r0, r0
1d84: adds         r2, #0x9c
1d86: movs         r0, r0
1d88: cmp          r4, #0x3c
1d8a: movs         r0, r0
1d8c: adds         r3, #0x30
1d8e: movs         r0, r0
1d90: adds         r3, #0xa
1d92: movs         r0, r0
1d94: cmp          r3, #0x20
1d96: movs         r0, r0
1d98: cmp          r6, #0x58
1d9a: movs         r0, r0
1d9c: cmp          r5, #0xaa
1d9e: movs         r0, r0
1da0: cmp          r4, #0x50
1da2: movs         r0, r0
1da4: cmp          r7, #0x60
1da6: movs         r0, r0
1da8: cmp          r6, #0xda
1daa: movs         r0, r0
1dac: cmp          r4, #0x68
1dae: movs         r0, r0
1db0: cmp          r7, #0x4c
1db2: movs         r0, r0
1db4: cmp          r6, #0xf2
1db6: movs         r0, r0
1db8: cmp          r6, #0xa4
1dba: movs         r0, r0
1dbc: adds         r1, #0x68
1dbe: movs         r0, r0
1dc0: adds         r1, #0x2a
1dc2: movs         r0, r0
1dc4: cmp          r6, #0xcc
1dc6: movs         r0, r0
1dc8: adds         r1, #0x77
1dca: movs         r0, r0
1dcc: adds         r1, #0x52
1dce: movs         r0, r0
1dd0: strh         r2, [r1, r6]
1dd2: movs         r0, r0
