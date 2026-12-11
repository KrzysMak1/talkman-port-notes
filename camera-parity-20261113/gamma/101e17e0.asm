101e17e0: push.w       {r3, r4, r5, r6, fp, lr}
101e17e4: add.w        fp, sp, #0x10
101e17e8: mov          r4, r0
101e17ea: ldr          r5, [r4, #0x34]
101e17ec: movs         r6, #0
101e17ee: cbz          r5, #0x101e1808
101e17f0: movs         r1, #1
101e17f2: mov          r0, r5
101e17f4: bl           #0x100a7ef8
101e17f8: cbz          r0, #0x101e1808
101e17fa: ldrb.w       r3, [r5, #0x28]
101e17fe: mov          r6, r5
101e1800: cbz          r3, #0x101e1808
101e1802: ldr          r3, [r5, #0x10]
101e1804: adds         r3, r3, #1
101e1806: str          r3, [r5, #0x10]
101e1808: add.w        r0, r4, #0xc
101e180c: bl           #0x101e37a8
101e1810: cmp          r0, #0
101e1812: bne          #0x101e190e
101e1814: ldr          r3, [r4, #0xc]
101e1816: cbnz         r3, #0x101e181e
101e1818: mvn          r0, #0x104
101e181c: b            #0x101e190e
101e181e: movw         r0, #0xbd6c
101e1822: movt         r0, #0x102e
101e1826: bl           #0x100a6cfc
101e182a: str          r0, [r4, #0x34]
101e182c: cbnz         r0, #0x101e1834
101e182e: mvn          r0, #0x102
101e1832: b            #0x101e190e
101e1834: movw         r3, #0x60e0
101e1838: movt         r3, #0x1024
101e183c: movs         r0, #4
101e183e: ldr          r3, [r3]
101e1840: blx          r3
101e1842: cbz          r0, #0x101e1850
101e1844: movw         r3, #0xbe0c
101e1848: movt         r3, #0x102e
101e184c: str          r3, [r0]
101e184e: b            #0x101e1852
101e1850: movs         r0, #0
101e1852: str          r0, [r4, #0x18]
101e1854: cbnz         r0, #0x101e185c
101e1856: mvn          r0, #0x102
101e185a: b            #0x101e190e
101e185c: add.w        r0, r4, #0x10
101e1860: bl           #0x101e33fc
101e1864: cmp          r0, #0
101e1866: bne          #0x101e190e
101e1868: ldr          r1, [r4, #0x10]
101e186a: ldr          r2, [r4, #0x18]
101e186c: ldr          r3, [r1, #4]
101e186e: cbz          r3, #0x101e1874
101e1870: ldr          r0, [pc, #0xb4] ; 0xfffffefe
101e1872: b            #0x101e190e
101e1874: cbnz         r2, #0x101e187a
101e1876: ldr          r0, [pc, #0xac] ; 0xfffffefa
101e1878: b            #0x101e190e
101e187a: movw         r3, #0x60e0
101e187e: movt         r3, #0x1024
101e1882: movs         r0, #0xb8
101e1884: str          r2, [r1, #4]
101e1886: ldr          r3, [r3]
101e1888: blx          r3
101e188a: cbz          r0, #0x101e1892
101e188c: bl           #0x101e973c
101e1890: b            #0x101e1894
101e1892: movs         r0, #0
101e1894: str          r0, [r4, #0x14]
101e1896: cbnz         r0, #0x101e189e
101e1898: mvn          r0, #0x102
101e189c: b            #0x101e190e
101e189e: ldr          r3, [r4, #0x10]
101e18a0: ldr          r2, [pc, #0x7c] ; 0x1100002
101e18a2: movs         r1, #1
101e18a4: mov          r0, r3
101e18a6: ldr          r3, [r3]
101e18a8: lsls         r5, r1, #0x18
101e18aa: adds         r1, r5, #2
101e18ac: ldr          r3, [r3]
101e18ae: blx          r3
101e18b0: cbnz         r0, #0x101e190e
101e18b2: movs         r3, #0
101e18b4: str          r3, [sp]
101e18b6: ldr          r3, [r4, #0x10]
101e18b8: mov          r2, sp
101e18ba: adds         r1, r5, #2
101e18bc: mov          r0, r3
101e18be: ldr          r3, [r3]
101e18c0: ldr          r3, [r3, #0x10]
101e18c2: blx          r3
101e18c4: cbnz         r0, #0x101e190e
101e18c6: ldr          r2, [r4, #0x34]
101e18c8: ldr          r1, [sp]
101e18ca: add.w        r0, r4, #0x38
101e18ce: bl           #0x101e7740
101e18d2: str          r0, [r4, #0x1c]
101e18d4: cbnz         r0, #0x101e18dc
101e18d6: mvn          r0, #0x102
101e18da: b            #0x101e190e
101e18dc: add.w        r0, r4, #0x2c
101e18e0: bl           #0x101e6590
101e18e4: cbnz         r0, #0x101e190e
101e18e6: ldr          r2, [r4, #0x2c]
101e18e8: cbnz         r2, #0x101e18f0
101e18ea: mvn          r0, #0x104
101e18ee: b            #0x101e190e
101e18f0: ldr          r3, [r4, #0x1c]
101e18f2: add.w        r1, r4, #0x30
101e18f6: add.w        r0, r4, #0x38
101e18fa: str          r2, [r3, #8]
101e18fc: ldr          r3, [r4, #0x1c]
101e18fe: ldr          r2, [r4, #0x2c]
101e1900: ldr          r3, [r3, #0x20]
101e1902: str          r3, [r2, #8]
101e1904: bl           #0x101e3964
101e1908: cmp          r0, #0
101e190a: it           eq
101e190c: moveq        r0, #0
101e190e: cbz          r6, #0x101e191c
101e1910: ldrb.w       r3, [r6, #0x28]
101e1914: cbz          r3, #0x101e191c
101e1916: ldr          r3, [r6, #0x10]
101e1918: subs         r3, r3, #1
101e191a: str          r3, [r6, #0x10]
101e191c: pop.w        {r3, r4, r5, r6, fp, pc}
