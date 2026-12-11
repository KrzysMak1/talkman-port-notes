100aecd4: push.w       {r4, r5, r6, r7, r8, sb, sl, fp, lr}
100aecd8: add.w        fp, sp, #0x1c
100aecdc: sub          sp, #0x14
100aecde: ldr          r3, [r0, #4]
100aece0: str          r1, [sp, #0x10]
100aece2: mov          sl, r0
100aece4: cbnz         r3, #0x100aecfa
100aece6: bl           #0x100bfce4
100aecea: str.w        r0, [sl, #4]
100aecee: cbnz         r0, #0x100aecfa
100aecf0: mvn          r0, #0x102
100aecf4: add          sp, #0x14
100aecf6: pop.w        {r4, r5, r6, r7, r8, sb, sl, fp, pc}
100aecfa: ldr.w        r3, [sl, #4]
100aecfe: ldrb.w       r2, [sl, #0x10]
100aed02: movw         r1, #0x430c
100aed06: movt         r1, #0x102d
100aed0a: mov          r0, r3
100aed0c: ldr          r3, [r3]
100aed0e: ldr          r3, [r3, #0x14]
100aed10: blx          r3
100aed12: ldr.w        r3, [sl, #4]
100aed16: mov          sb, r0
100aed18: ldrb.w       r2, [sl, #0x18]
100aed1c: mov          r0, r3
100aed1e: ldr          r3, [r3]
100aed20: movw         r1, #0x590c
100aed24: movt         r1, #0x102d
100aed28: ldr          r3, [r3, #0x14]
100aed2a: blx          r3
100aed2c: ldr.w        r3, [sl, #4]
100aed30: mov          r8, r0
100aed32: ldrb.w       r2, [sl, #0x20]
100aed36: mov          r0, r3
100aed38: ldr          r3, [r3]
100aed3a: movw         r1, #0x5924
100aed3e: movt         r1, #0x102d
100aed42: ldr          r3, [r3, #0x14]
100aed44: blx          r3
100aed46: ldr.w        r3, [sl, #4]
100aed4a: mov          r7, r0
100aed4c: ldrb.w       r2, [sl, #0x21]
100aed50: mov          r0, r3
100aed52: ldr          r3, [r3]
100aed54: movw         r1, #0x5940
100aed58: movt         r1, #0x102d
100aed5c: ldr          r3, [r3, #0x14]
100aed5e: blx          r3
100aed60: ldr.w        r3, [sl, #4]
100aed64: mov          r6, r0
100aed66: ldrb.w       r2, [sl, #0x22]
100aed6a: mov          r0, r3
100aed6c: ldr          r3, [r3]
100aed6e: movw         r1, #0x595c
100aed72: movt         r1, #0x102d
100aed76: ldr          r3, [r3, #0x14]
100aed78: blx          r3
100aed7a: ldr.w        r3, [sl, #4]
100aed7e: mov          r5, r0
100aed80: ldrb.w       r2, [sl, #0x30]
100aed84: mov          r0, r3
100aed86: ldr          r3, [r3]
100aed88: movw         r1, #0x5978
100aed8c: movt         r1, #0x102d
100aed90: ldr          r3, [r3, #0x14]
100aed92: blx          r3
100aed94: ldr.w        r3, [sl, #4]
100aed98: mov          r4, r0
100aed9a: ldrb.w       r2, [sl, #0x38]
100aed9e: mov          r0, r3
100aeda0: ldr          r3, [r3]
100aeda2: movw         r1, #0x5994
100aeda6: movt         r1, #0x102d
100aedaa: ldr          r3, [r3, #0x14]
100aedac: blx          r3
100aedae: orr.w        r3, r0, r4
100aedb2: orrs         r3, r5
100aedb4: orrs         r3, r6
100aedb6: ldr.w        r2, [sl, #0x14]
100aedba: orrs         r3, r7
100aedbc: orr.w        r3, r3, r8
100aedc0: ldr          r6, [sp, #0x10]
100aedc2: movs         r7, #0
100aedc4: orr.w        r5, r3, sb
100aedc8: cbz          r2, #0x100aedf0
100aedca: ldr.w        r4, [sl, #4]
100aedce: ldrb.w       r3, [r6, #0x59]
100aedd2: movw         r1, #0x59b0
100aedd6: movt         r1, #0x102d
100aedda: mov          r0, r4
100aeddc: ldr          r4, [r4]
100aedde: str          r3, [sp]
100aede0: ldrb.w       r3, [r6, #0x58]
100aede4: ldr          r4, [r4, #0x48]
100aede6: str          r7, [sp, #0xc]
100aede8: str          r7, [sp, #8]
100aedea: str          r7, [sp, #4]
100aedec: blx          r4
100aedee: orrs         r5, r0
100aedf0: ldr.w        r2, [sl, #0x1c]
100aedf4: cbz          r2, #0x100aee1c
100aedf6: ldr.w        r4, [sl, #4]
100aedfa: ldrb.w       r3, [r6, #0x59]
100aedfe: movw         r1, #0x59c8
100aee02: movt         r1, #0x102d
100aee06: mov          r0, r4
100aee08: ldr          r4, [r4]
100aee0a: str          r3, [sp]
100aee0c: ldrb.w       r3, [r6, #0x58]
100aee10: ldr          r4, [r4, #0x48]
100aee12: str          r7, [sp, #0xc]
100aee14: str          r7, [sp, #8]
100aee16: str          r7, [sp, #4]
100aee18: blx          r4
100aee1a: orrs         r5, r0
100aee1c: ldr.w        r2, [sl, #0x24]
100aee20: cbz          r2, #0x100aee44
100aee22: ldr.w        r4, [sl, #4]
100aee26: ldrb.w       r3, [sl, #0x21]
100aee2a: movw         r1, #0x59e0
100aee2e: movt         r1, #0x102d
100aee32: mov          r0, r4
100aee34: ldr          r4, [r4]
100aee36: str          r7, [sp, #0xc]
100aee38: str          r7, [sp, #8]
100aee3a: ldr          r4, [r4, #0x48]
100aee3c: str          r7, [sp, #4]
100aee3e: str          r7, [sp]
100aee40: blx          r4
100aee42: orrs         r5, r0
100aee44: ldr.w        r2, [sl, #0x28]
100aee48: cbz          r2, #0x100aee6c
100aee4a: ldr.w        r4, [sl, #4]
100aee4e: ldrb.w       r3, [sl, #0x22]
100aee52: movw         r1, #0x59f4
100aee56: movt         r1, #0x102d
100aee5a: mov          r0, r4
100aee5c: ldr          r4, [r4]
100aee5e: str          r7, [sp, #0xc]
100aee60: str          r7, [sp, #8]
100aee62: ldr          r4, [r4, #0x48]
100aee64: str          r7, [sp, #4]
100aee66: str          r7, [sp]
100aee68: blx          r4
100aee6a: orrs         r5, r0
100aee6c: ldr.w        r2, [sl, #0x2c]
100aee70: cbz          r2, #0x100aee98
100aee72: ldr.w        r4, [sl, #4]
100aee76: ldrb.w       r3, [r6, #0x5a]
100aee7a: movw         r1, #0x5a08
100aee7e: movt         r1, #0x102d
100aee82: mov          r0, r4
100aee84: ldr          r4, [r4]
100aee86: str          r3, [sp]
100aee88: ldrb.w       r3, [r6, #0x58]
100aee8c: ldr          r4, [r4, #0x48]
100aee8e: str          r7, [sp, #0xc]
100aee90: str          r7, [sp, #8]
100aee92: str          r7, [sp, #4]
100aee94: blx          r4
100aee96: orrs         r5, r0
100aee98: ldr.w        r2, [sl, #0x34]
100aee9c: cbz          r2, #0x100aeec4
100aee9e: ldr.w        r4, [sl, #4]
100aeea2: ldrb.w       r3, [r6, #0x5a]
100aeea6: movw         r1, #0x5a20
100aeeaa: movt         r1, #0x102d
100aeeae: mov          r0, r4
100aeeb0: ldr          r4, [r4]
100aeeb2: str          r3, [sp]
100aeeb4: ldrb.w       r3, [r6, #0x58]
100aeeb8: ldr          r4, [r4, #0x48]
100aeeba: str          r7, [sp, #0xc]
100aeebc: str          r7, [sp, #8]
100aeebe: str          r7, [sp, #4]
100aeec0: blx          r4
100aeec2: orrs         r5, r0
100aeec4: ldr.w        r3, [sl, #4]
100aeec8: ldrb.w       r2, [sl, #0x39]
100aeecc: movw         r1, #0x5400
100aeed0: movt         r1, #0x102d
100aeed4: mov          r0, r3
100aeed6: ldr          r3, [r3]
100aeed8: ldr          r3, [r3, #0x14]
100aeeda: blx          r3
100aeedc: ldr.w        r3, [sl, #4]
100aeee0: mov          r4, r0
100aeee2: ldrb.w       r2, [sl, #0x3a]
100aeee6: mov          r0, r3
100aeee8: ldr          r3, [r3]
100aeeea: movw         r1, #0x5a3c
100aeeee: movt         r1, #0x102d
100aeef2: ldr          r3, [r3, #0x14]
100aeef4: blx          r3
100aeef6: ldr.w        r2, [sl, #0x3c]
100aeefa: orr.w        r3, r0, r4
100aeefe: orrs         r5, r3
100aef00: cbz          r2, #0x100aef24
100aef02: ldr.w        r4, [sl, #4]
100aef06: ldrb.w       r3, [sl, #0x39]
100aef0a: movw         r1, #0x5414
100aef0e: movt         r1, #0x102d
100aef12: mov          r0, r4
100aef14: ldr          r4, [r4]
100aef16: str          r7, [sp, #0xc]
100aef18: str          r7, [sp, #8]
100aef1a: ldr          r4, [r4, #0x4c]
100aef1c: str          r7, [sp, #4]
100aef1e: str          r7, [sp]
100aef20: blx          r4
100aef22: orrs         r5, r0
100aef24: ldr.w        r2, [sl, #0x40]
100aef28: cbz          r2, #0x100aef4c
100aef2a: ldr.w        r4, [sl, #4]
100aef2e: ldrb.w       r3, [sl, #0x3a]
100aef32: movw         r1, #0x5a68
100aef36: movt         r1, #0x102d
100aef3a: mov          r0, r4
100aef3c: ldr          r4, [r4]
100aef3e: str          r7, [sp, #0xc]
100aef40: str          r7, [sp, #8]
100aef42: ldr          r4, [r4, #0x4c]
100aef44: str          r7, [sp, #4]
100aef46: str          r7, [sp]
100aef48: blx          r4
100aef4a: orrs         r5, r0
100aef4c: ldr.w        r2, [sl, #0x44]
100aef50: cbz          r2, #0x100aef7c
100aef52: ldr.w        r4, [sl, #4]
100aef56: ldrb.w       r1, [sl, #0x3a]
100aef5a: ldrb.w       r3, [sl, #0x39]
100aef5e: mov          r0, r4
100aef60: ldr          r4, [r4]
100aef62: mul          r3, r1, r3
100aef66: movw         r1, #0x5a8c
100aef6a: movt         r1, #0x102d
100aef6e: ldr          r4, [r4, #0x48]
100aef70: str          r7, [sp, #0xc]
100aef72: str          r7, [sp, #8]
100aef74: str          r7, [sp, #4]
100aef76: str          r7, [sp]
100aef78: blx          r4
100aef7a: orrs         r5, r0
100aef7c: ldr.w        r2, [sl, #0x48]
100aef80: cbz          r2, #0x100aefa4
100aef82: ldr.w        r4, [sl, #4]
100aef86: ldrb.w       r3, [sl, #0x39]
100aef8a: movw         r1, #0x5aa8
100aef8e: movt         r1, #0x102d
100aef92: mov          r0, r4
100aef94: ldr          r4, [r4]
100aef96: str          r7, [sp, #0xc]
100aef98: str          r7, [sp, #8]
100aef9a: ldr          r4, [r4, #0x48]
100aef9c: str          r7, [sp, #4]
100aef9e: str          r7, [sp]
100aefa0: blx          r4
100aefa2: orrs         r5, r0
100aefa4: ldr.w        r2, [sl, #0x4c]
100aefa8: cbz          r2, #0x100aefcc
100aefaa: ldr.w        r4, [sl, #4]
100aefae: ldrb.w       r3, [sl, #0x39]
100aefb2: movw         r1, #0x5abc
100aefb6: movt         r1, #0x102d
100aefba: mov          r0, r4
100aefbc: ldr          r4, [r4]
100aefbe: str          r7, [sp, #0xc]
100aefc0: str          r7, [sp, #8]
100aefc2: ldr          r4, [r4, #0x48]
100aefc4: str          r7, [sp, #4]
100aefc6: str          r7, [sp]
100aefc8: blx          r4
100aefca: orrs         r5, r0
100aefcc: ldr.w        r2, [sl, #0x50]
100aefd0: cbz          r2, #0x100aeff4
100aefd2: ldr.w        r4, [sl, #4]
100aefd6: ldrb.w       r3, [sl, #0x39]
100aefda: movw         r1, #0x5ad0
100aefde: movt         r1, #0x102d
100aefe2: mov          r0, r4
100aefe4: ldr          r4, [r4]
100aefe6: str          r7, [sp, #0xc]
100aefe8: str          r7, [sp, #8]
100aefea: ldr          r4, [r4, #0x48]
100aefec: str          r7, [sp, #4]
100aefee: str          r7, [sp]
100aeff0: blx          r4
100aeff2: orrs         r5, r0
100aeff4: ldr.w        r2, [sl, #0x54]
100aeff8: cbz          r2, #0x100af01c
100aeffa: ldr.w        r4, [sl, #4]
100aeffe: ldrb.w       r3, [sl, #0x39]
100af002: movw         r1, #0x5ae4
100af006: movt         r1, #0x102d
100af00a: mov          r0, r4
100af00c: ldr          r4, [r4]
100af00e: str          r7, [sp, #0xc]
100af010: str          r7, [sp, #8]
100af012: ldr          r4, [r4, #0x48]
100af014: str          r7, [sp, #4]
100af016: str          r7, [sp]
100af018: blx          r4
100af01a: orrs         r5, r0
100af01c: ldr.w        r2, [sl, #0x58]
100af020: cbz          r2, #0x100af044
100af022: ldr.w        r4, [sl, #4]
100af026: ldrb.w       r3, [sl, #0x39]
100af02a: movw         r1, #0x5afc
100af02e: movt         r1, #0x102d
100af032: mov          r0, r4
100af034: ldr          r4, [r4]
100af036: str          r7, [sp, #0xc]
100af038: str          r7, [sp, #8]
100af03a: ldr          r4, [r4, #0x48]
100af03c: str          r7, [sp, #4]
100af03e: str          r7, [sp]
100af040: blx          r4
100af042: orrs         r5, r0
100af044: ldr.w        r2, [sl, #0x5c]
100af048: cbz          r2, #0x100af06c
100af04a: ldr.w        r4, [sl, #4]
100af04e: ldrb.w       r3, [sl, #0x39]
100af052: movw         r1, #0x5b14
100af056: movt         r1, #0x102d
100af05a: mov          r0, r4
100af05c: ldr          r4, [r4]
100af05e: str          r7, [sp, #0xc]
100af060: str          r7, [sp, #8]
100af062: ldr          r4, [r4, #0x48]
100af064: str          r7, [sp, #4]
100af066: str          r7, [sp]
100af068: blx          r4
100af06a: orrs         r5, r0
100af06c: ldr.w        r2, [sl, #0x60]
100af070: cbz          r2, #0x100af094
100af072: ldr.w        r4, [sl, #4]
100af076: ldrb.w       r3, [sl, #0x39]
100af07a: movw         r1, #0x5b30
100af07e: movt         r1, #0x102d
100af082: mov          r0, r4
100af084: ldr          r4, [r4]
100af086: str          r7, [sp, #0xc]
100af088: str          r7, [sp, #8]
100af08a: ldr          r4, [r4, #0x48]
100af08c: str          r7, [sp, #4]
100af08e: str          r7, [sp]
100af090: blx          r4
100af092: orrs         r5, r0
100af094: ldr.w        r2, [sl, #0x64]
100af098: cbz          r2, #0x100af0bc
100af09a: ldr.w        r4, [sl, #4]
100af09e: ldrb.w       r3, [sl, #0x39]
100af0a2: movw         r1, #0x5b44
100af0a6: movt         r1, #0x102d
100af0aa: mov          r0, r4
100af0ac: ldr          r4, [r4]
100af0ae: str          r7, [sp, #0xc]
100af0b0: str          r7, [sp, #8]
100af0b2: ldr          r4, [r4, #0x48]
100af0b4: str          r7, [sp, #4]
100af0b6: str          r7, [sp]
100af0b8: blx          r4
100af0ba: orrs         r5, r0
100af0bc: mov          r0, r5
100af0be: add          sp, #0x14
100af0c0: pop.w        {r4, r5, r6, r7, r8, sb, sl, fp, pc}
