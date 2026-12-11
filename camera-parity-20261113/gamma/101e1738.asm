101e1738: push.w       {r4, r5, fp, lr}
101e173c: add.w        fp, sp, #8
101e1740: movw         r4, #0xcc40
101e1744: movt         r4, #0x1024
101e1748: mov          r5, r0
101e174a: movw         r3, #0x1930
101e174e: str          r4, [r5, r3]
101e1750: movw         r3, #0x18cc
101e1754: add          r3, r5
101e1756: str          r4, [r3, #0x40]
101e1758: str          r4, [r3]
101e175a: add.w        r3, r0, #0x18c0
101e175e: str          r4, [r3]
101e1760: movw         r3, #0x1870
101e1764: adds         r0, r5, r3
101e1766: bl           #0x100a5058
101e176a: add.w        r3, r5, #0xc60
101e176e: str.w        r4, [r3, #0xbe4]
101e1772: str.w        r4, [r3, #0xbd0]
101e1776: str.w        r4, [r3, #0xbb8]
101e177a: str.w        r4, [r3, #0xbb4]
101e177e: str.w        r4, [r3, #0xbb0]
101e1782: str.w        r4, [r3, #0xb78]
101e1786: str.w        r4, [r3, #0xb58]
101e178a: str.w        r4, [r3, #0xb40]
101e178e: str.w        r4, [r3, #0x714]
101e1792: str.w        r4, [r3, #0x6a8]
101e1796: str.w        r4, [r3, #0x680]
101e179a: str          r4, [r3, #0x60]
101e179c: add.w        r0, r5, #0xc10
101e17a0: str          r4, [r3, #8]
101e17a2: str          r4, [r3]
101e17a4: bl           #0x100a5058
101e17a8: str.w        r4, [r5, #0xbe4]
101e17ac: str.w        r4, [r5, #0xbd0]
101e17b0: str.w        r4, [r5, #0xbb8]
101e17b4: str.w        r4, [r5, #0xbb4]
101e17b8: str.w        r4, [r5, #0xbb0]
101e17bc: str.w        r4, [r5, #0xb78]
101e17c0: str.w        r4, [r5, #0xb58]
101e17c4: str.w        r4, [r5, #0xb40]
101e17c8: str.w        r4, [r5, #0x714]
101e17cc: str.w        r4, [r5, #0x6a8]
101e17d0: str.w        r4, [r5, #0x680]
101e17d4: str          r4, [r5, #0x60]
101e17d6: str          r4, [r5, #8]
101e17d8: str          r4, [r5]
101e17da: pop.w        {r4, r5, fp, pc}
