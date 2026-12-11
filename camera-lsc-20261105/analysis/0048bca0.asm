0048bca0: push.w       {fp, lr}
0048bca4: mov          fp, sp
0048bca6: vldr         s0, [pc, #0xb8]
0048bcaa: vldr         s1, [pc, #0xb0]
0048bcae: movs         r2, #0
0048bcb0: mvns         r3, r2
0048bcb2: vstr         s0, [r0, #4]
0048bcb6: vstr         s1, [r0, #0xc]
0048bcba: str          r2, [r0]
0048bcbc: str          r2, [r0, #8]
0048bcbe: strd         r2, r2, [r0, #0x10]
0048bcc2: strd         r2, r2, [r0, #0x18]
0048bcc6: strd         r2, r2, [r0, #0x20]
0048bcca: strd         r2, r2, [r0, #0x28]
0048bcce: strd         r2, r2, [r0, #0x30]
0048bcd2: strd         r2, r3, [r0, #0x38]
0048bcd6: strd         r3, r3, [r0, #0x40]
0048bcda: str          r3, [r0, #0x48]
0048bcdc: movw         r3, #0x8a70
0048bce0: movt         r3, #0x5e
0048bce4: vldr         s0, [pc, #0x70]
0048bce8: strh.w       r2, [r0, #0x4c]
0048bcec: strh.w       r2, [r0, #0x4e]
0048bcf0: strh.w       r2, [r0, #0x50]
0048bcf4: strb.w       r2, [r0, #0x52]
0048bcf8: strb.w       r2, [r0, #0x53]
0048bcfc: strd         r2, r2, [r0, #0x54]
0048bd00: vstr         s1, [r0, #0x5c]
0048bd04: str          r2, [r0, #0x60]
0048bd06: strb.w       r2, [r0, #0x64]
0048bd0a: strd         r2, r3, [r0, #0x68]
0048bd0e: movw         r3, #0x8b8c
0048bd12: movt         r3, #0x5e
0048bd16: vstr         s1, [r0, #0x70]
0048bd1a: vstr         s1, [r0, #0x74]
0048bd1e: vstr         s0, [r0, #0x78]
0048bd22: vstr         s0, [r0, #0x7c]
0048bd26: vstr         s0, [r0, #0x80]
0048bd2a: str.w        r3, [r0, #0x84]
0048bd2e: vstr         s1, [r0, #0x88]
0048bd32: vstr         s1, [r0, #0x8c]
0048bd36: vstr         s1, [r0, #0x90]
0048bd3a: vstr         s1, [r0, #0x94]
0048bd3e: str.w        r2, [r0, #0x98]
0048bd42: vstr         s1, [r0, #0x9c]
0048bd46: str.w        r2, [r0, #0xa0]
0048bd4a: strb.w       r2, [r0, #0xa4]
0048bd4e: strh.w       r2, [r0, #0xa6]
0048bd52: pop.w        {fp, pc}
