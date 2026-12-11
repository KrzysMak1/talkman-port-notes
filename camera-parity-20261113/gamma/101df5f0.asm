101df5f0: push.w       {r0, r1, r2, r3, r4, r5, r6, r7, fp, lr}
101df5f4: add.w        fp, sp, #0x20
101df5f8: mov          r5, r0
101df5fa: ldr          r3, [r5]
101df5fc: mov          r6, r1
101df5fe: ldr          r2, [r6, #4]
101df600: ldr          r3, [r3, #0x1c]
101df602: movw         r1, #0x88d4
101df606: movt         r1, #0x102e
101df60a: blx          r3
101df60c: cmp          r0, #0
101df60e: bne.w        #0x101dfc3e
101df612: ldr          r3, [r5]
101df614: ldr          r2, [r6, #8]
101df616: movw         r1, #0x8918
101df61a: movt         r1, #0x102e
101df61e: ldr          r3, [r3, #0x1c]
101df620: mov          r0, r5
101df622: blx          r3
101df624: cmp          r0, #0
101df626: bne.w        #0x101dfc3e
101df62a: ldr          r3, [r5]
101df62c: ldr          r2, [r6, #0xc]
101df62e: movw         r1, #0x898c
101df632: movt         r1, #0x102e
101df636: ldr          r3, [r3, #0x1c]
101df638: mov          r0, r5
101df63a: blx          r3
101df63c: cmp          r0, #0
101df63e: bne.w        #0x101dfc3e
101df642: ldr          r3, [r5]
101df644: ldr          r2, [r6, #0x10]
101df646: movw         r1, #0x895c
101df64a: movt         r1, #0x102e
101df64e: ldr          r3, [r3, #0xc]
101df650: mov          r0, r5
101df652: blx          r3
101df654: cmp          r0, #0
101df656: bne.w        #0x101dfc3e
101df65a: ldr          r3, [r5]
101df65c: ldr          r2, [r6, #0x14]
101df65e: movw         r1, #0x896c
101df662: movt         r1, #0x102e
101df666: ldr          r3, [r3, #0xc]
101df668: mov          r0, r5
101df66a: blx          r3
101df66c: cmp          r0, #0
101df66e: bne.w        #0x101dfc3e
101df672: ldr          r3, [r5]
101df674: ldr          r2, [r6, #0x18]
101df676: movw         r1, #0x89d0
101df67a: movt         r1, #0x102e
101df67e: ldr          r3, [r3, #0xc]
101df680: mov          r0, r5
101df682: blx          r3
101df684: cmp          r0, #0
101df686: bne.w        #0x101dfc3e
101df68a: ldr          r3, [r5]
101df68c: ldrb         r2, [r6, #0x1c]
101df68e: movw         r1, #0x8d54
101df692: movt         r1, #0x102e
101df696: ldr          r3, [r3]
101df698: mov          r0, r5
101df69a: blx          r3
101df69c: cmp          r0, #0
101df69e: bne.w        #0x101dfc3e
101df6a2: ldr          r3, [r5]
101df6a4: movw         r1, #0x8d24
101df6a8: movt         r1, #0x102e
101df6ac: movs         r2, #1
101df6ae: ldr          r3, [r3]
101df6b0: mov          r0, r5
101df6b2: blx          r3
101df6b4: cmp          r0, #0
101df6b6: bne.w        #0x101dfc3e
101df6ba: ldr          r3, [r5]
101df6bc: movw         r1, #0x8d84
101df6c0: movt         r1, #0x102e
101df6c4: movs         r2, #0x10
101df6c6: ldr          r3, [r3, #0x14]
101df6c8: mov          r0, r5
101df6ca: blx          r3
101df6cc: cmp          r0, #0
101df6ce: bne.w        #0x101dfc3e
101df6d2: ldr          r3, [r5]
101df6d4: movw         r1, #0x8d3c
101df6d8: movt         r1, #0x102e
101df6dc: mov.w        r2, #0x100
101df6e0: ldr          r3, [r3, #0x18]
101df6e2: mov          r0, r5
101df6e4: blx          r3
101df6e6: cmp          r0, #0
101df6e8: bne.w        #0x101dfc3e
101df6ec: ldr          r4, [r5]
101df6ee: movw         r1, #0x8dbc
101df6f2: movt         r1, #0x102e
101df6f6: movs         r7, #0
101df6f8: ldr          r4, [r4, #0x4c]
101df6fa: mov.w        r3, #0x100
101df6fe: add.w        r2, r6, #0x1e
101df702: mov          r0, r5
101df704: str          r7, [sp, #0xc]
101df706: str          r7, [sp, #8]
101df708: str          r7, [sp, #4]
101df70a: str          r7, [sp]
101df70c: blx          r4
101df70e: cmp          r0, #0
101df710: bne.w        #0x101dfc3e
101df714: ldr          r4, [r5]
101df716: movw         r1, #0x8cf0
101df71a: movt         r1, #0x102e
101df71e: mov.w        r3, #0x100
101df722: ldr          r4, [r4, #0x4c]
101df724: addw         r2, r6, #0x21e
101df728: mov          r0, r5
101df72a: str          r7, [sp, #0xc]
101df72c: str          r7, [sp, #8]
101df72e: str          r7, [sp, #4]
101df730: str          r7, [sp]
101df732: blx          r4
101df734: cmp          r0, #0
101df736: bne.w        #0x101dfc3e
101df73a: ldr          r4, [r5]
101df73c: movw         r1, #0x8dcc
101df740: movt         r1, #0x102e
101df744: mov.w        r3, #0x100
101df748: ldr          r4, [r4, #0x4c]
101df74a: addw         r2, r6, #0x41e
101df74e: mov          r0, r5
101df750: str          r7, [sp, #0xc]
101df752: str          r7, [sp, #8]
101df754: str          r7, [sp, #4]
101df756: str          r7, [sp]
101df758: blx          r4
101df75a: cmp          r0, #0
101df75c: bne.w        #0x101dfc3e
101df760: ldr          r3, [r5]
101df762: movw         r1, #0x8d0c
101df766: movt         r1, #0x102e
101df76a: movs         r2, #0x10
101df76c: ldr          r3, [r3, #0x14]
101df76e: mov          r0, r5
101df770: blx          r3
101df772: cmp          r0, #0
101df774: bne.w        #0x101dfc3e
101df778: ldr          r3, [r5]
101df77a: movw         r1, #0xb420
101df77e: movt         r1, #0x102e
101df782: mov.w        r2, #0x100
101df786: ldr          r3, [r3, #0x18]
101df788: mov          r0, r5
101df78a: blx          r3
101df78c: cmp          r0, #0
101df78e: bne.w        #0x101dfc3e
101df792: ldr          r4, [r5]
101df794: movw         r1, #0x8c98
101df798: movt         r1, #0x102e
101df79c: mov.w        r3, #0x100
101df7a0: ldr          r4, [r4, #0x4c]
101df7a2: add.w        r2, r6, #0x6d8
101df7a6: mov          r0, r5
101df7a8: str          r7, [sp, #0xc]
101df7aa: str          r7, [sp, #8]
101df7ac: str          r7, [sp, #4]
101df7ae: str          r7, [sp]
101df7b0: blx          r4
101df7b2: cmp          r0, #0
101df7b4: bne.w        #0x101dfc3e
101df7b8: ldr          r4, [r5]
101df7ba: movw         r1, #0x8cac
101df7be: movt         r1, #0x102e
101df7c2: mov.w        r3, #0x100
101df7c6: ldr          r4, [r4, #0x4c]
101df7c8: addw         r2, r6, #0x8d8
101df7cc: mov          r0, r5
101df7ce: str          r7, [sp, #0xc]
101df7d0: str          r7, [sp, #8]
101df7d2: str          r7, [sp, #4]
101df7d4: str          r7, [sp]
101df7d6: blx          r4
101df7d8: cmp          r0, #0
101df7da: bne.w        #0x101dfc3e
101df7de: ldr          r3, [r5]
101df7e0: ldrh.w       r2, [r6, #0xad8]
101df7e4: movw         r1, #0x8d6c
101df7e8: movt         r1, #0x102e
101df7ec: ldr          r3, [r3, #0x18]
101df7ee: mov          r0, r5
101df7f0: blx          r3
101df7f2: cmp          r0, #0
101df7f4: bne.w        #0x101dfc3e
101df7f8: ldr          r3, [r5]
101df7fa: ldr.w        r2, [r6, #0x624]
101df7fe: movw         r1, #0x8bb8
101df802: movt         r1, #0x102e
101df806: ldr          r3, [r3, #0xc]
101df808: mov          r0, r5
101df80a: blx          r3
101df80c: cmp          r0, #0
101df80e: bne.w        #0x101dfc3e
101df812: ldr          r3, [r5]
101df814: ldr.w        r2, [r6, #0x628]
101df818: movw         r1, #0x8b98
101df81c: movt         r1, #0x102e
101df820: ldr          r3, [r3, #0xc]
101df822: mov          r0, r5
101df824: blx          r3
101df826: cmp          r0, #0
101df828: bne.w        #0x101dfc3e
101df82c: ldr          r3, [r5]
101df82e: ldr.w        r2, [r6, #0x62c]
101df832: movw         r1, #0x8bf8
101df836: movt         r1, #0x102e
101df83a: ldr          r3, [r3, #0xc]
101df83c: mov          r0, r5
101df83e: blx          r3
101df840: cmp          r0, #0
101df842: bne.w        #0x101dfc3e
101df846: ldr          r3, [r5]
101df848: ldr.w        r2, [r6, #0x630]
101df84c: movw         r1, #0x8bd8
101df850: movt         r1, #0x102e
101df854: ldr          r3, [r3, #0xc]
101df856: mov          r0, r5
101df858: blx          r3
101df85a: cmp          r0, #0
101df85c: bne.w        #0x101dfc3e
101df860: ldr          r3, [r5]
101df862: ldr.w        r2, [r6, #0x634]
101df866: movw         r1, #0x8c38
101df86a: movt         r1, #0x102e
101df86e: ldr          r3, [r3, #0xc]
101df870: mov          r0, r5
101df872: blx          r3
101df874: cmp          r0, #0
101df876: bne.w        #0x101dfc3e
101df87a: ldr          r3, [r5]
101df87c: ldr.w        r2, [r6, #0x638]
101df880: movw         r1, #0x8c18
101df884: movt         r1, #0x102e
101df888: ldr          r3, [r3, #0xc]
101df88a: mov          r0, r5
101df88c: blx          r3
101df88e: cmp          r0, #0
101df890: bne.w        #0x101dfc3e
101df894: ldr          r3, [r5]
101df896: ldr.w        r2, [r6, #0x63c]
101df89a: movw         r1, #0x8c78
101df89e: movt         r1, #0x102e
101df8a2: ldr          r3, [r3, #0xc]
101df8a4: mov          r0, r5
101df8a6: blx          r3
101df8a8: cmp          r0, #0
101df8aa: bne.w        #0x101dfc3e
101df8ae: ldr          r3, [r5]
101df8b0: ldr.w        r2, [r6, #0x640]
101df8b4: movw         r1, #0x8c58
101df8b8: movt         r1, #0x102e
101df8bc: ldr          r3, [r3, #0xc]
101df8be: mov          r0, r5
101df8c0: blx          r3
101df8c2: cmp          r0, #0
101df8c4: bne.w        #0x101dfc3e
101df8c8: ldr          r3, [r5]
101df8ca: ldr.w        r2, [r6, #0x644]
101df8ce: movw         r1, #0x8cc0
101df8d2: movt         r1, #0x102e
101df8d6: ldr          r3, [r3, #0xc]
101df8d8: mov          r0, r5
101df8da: blx          r3
101df8dc: cmp          r0, #0
101df8de: bne.w        #0x101dfc3e
101df8e2: ldr          r3, [r5]
101df8e4: ldr.w        r2, [r6, #0x64c]
101df8e8: movw         r1, #0x8b50
101df8ec: movt         r1, #0x102e
101df8f0: ldr          r3, [r3, #0xc]
101df8f2: mov          r0, r5
101df8f4: blx          r3
101df8f6: cmp          r0, #0
101df8f8: bne.w        #0x101dfc3e
101df8fc: ldr          r3, [r5]
101df8fe: ldr.w        r2, [r6, #0x650]
101df902: movw         r1, #0x8bc8
101df906: movt         r1, #0x102e
101df90a: ldr          r3, [r3, #0xc]
101df90c: mov          r0, r5
101df90e: blx          r3
101df910: cmp          r0, #0
101df912: bne.w        #0x101dfc3e
101df916: ldr          r3, [r5]
101df918: ldr.w        r2, [r6, #0x654]
101df91c: movw         r1, #0x8ba8
101df920: movt         r1, #0x102e
101df924: ldr          r3, [r3, #0xc]
101df926: mov          r0, r5
101df928: blx          r3
101df92a: cmp          r0, #0
101df92c: bne.w        #0x101dfc3e
101df930: ldr          r3, [r5]
101df932: ldr.w        r2, [r6, #0x658]
101df936: movw         r1, #0x8c08
101df93a: movt         r1, #0x102e
101df93e: ldr          r3, [r3, #0xc]
101df940: mov          r0, r5
101df942: blx          r3
101df944: cmp          r0, #0
101df946: bne.w        #0x101dfc3e
101df94a: ldr          r3, [r5]
101df94c: ldr.w        r2, [r6, #0x65c]
101df950: movw         r1, #0x8be8
101df954: movt         r1, #0x102e
101df958: ldr          r3, [r3, #0xc]
101df95a: mov          r0, r5
101df95c: blx          r3
101df95e: cmp          r0, #0
101df960: bne.w        #0x101dfc3e
101df964: ldr          r3, [r5]
101df966: ldr.w        r2, [r6, #0x660]
101df96a: movw         r1, #0x8c48
101df96e: movt         r1, #0x102e
101df972: ldr          r3, [r3, #0xc]
101df974: mov          r0, r5
101df976: blx          r3
101df978: cmp          r0, #0
101df97a: bne.w        #0x101dfc3e
101df97e: ldr          r3, [r5]
101df980: ldr.w        r2, [r6, #0x664]
101df984: movw         r1, #0x8c28
101df988: movt         r1, #0x102e
101df98c: ldr          r3, [r3, #0xc]
101df98e: mov          r0, r5
101df990: blx          r3
101df992: cmp          r0, #0
101df994: bne.w        #0x101dfc3e
101df998: ldr          r3, [r5]
101df99a: ldr.w        r2, [r6, #0x668]
101df99e: movw         r1, #0x8c88
101df9a2: movt         r1, #0x102e
101df9a6: ldr          r3, [r3, #0xc]
101df9a8: mov          r0, r5
101df9aa: blx          r3
101df9ac: cmp          r0, #0
101df9ae: bne.w        #0x101dfc3e
101df9b2: ldr          r3, [r5]
101df9b4: ldr.w        r2, [r6, #0x66c]
101df9b8: movw         r1, #0x8c68
101df9bc: movt         r1, #0x102e
101df9c0: ldr          r3, [r3, #0xc]
101df9c2: mov          r0, r5
101df9c4: blx          r3
101df9c6: cmp          r0, #0
101df9c8: bne.w        #0x101dfc3e
101df9cc: ldr          r3, [r5]
101df9ce: ldr.w        r2, [r6, #0x670]
101df9d2: movw         r1, #0x8a1c
101df9d6: movt         r1, #0x102e
101df9da: ldr          r3, [r3, #0xc]
101df9dc: mov          r0, r5
101df9de: blx          r3
101df9e0: cmp          r0, #0
101df9e2: bne.w        #0x101dfc3e
101df9e6: ldr          r3, [r5]
101df9e8: ldr.w        r2, [r6, #0x6a4]
101df9ec: movw         r1, #0x89fc
101df9f0: movt         r1, #0x102e
101df9f4: ldr          r3, [r3, #0xc]
101df9f6: mov          r0, r5
101df9f8: blx          r3
101df9fa: cmp          r0, #0
101df9fc: bne.w        #0x101dfc3e
101dfa00: ldr          r3, [r5]
101dfa02: ldr.w        r2, [r6, #0x6a8]
101dfa06: movw         r1, #0x8a4c
101dfa0a: movt         r1, #0x102e
101dfa0e: ldr          r3, [r3, #0xc]
101dfa10: mov          r0, r5
101dfa12: blx          r3
101dfa14: cmp          r0, #0
101dfa16: bne.w        #0x101dfc3e
101dfa1a: ldr          r3, [r5]
101dfa1c: ldr.w        r2, [r6, #0x6ac]
101dfa20: movw         r1, #0x8ab0
101dfa24: movt         r1, #0x102e
101dfa28: ldr          r3, [r3, #0xc]
101dfa2a: mov          r0, r5
101dfa2c: blx          r3
101dfa2e: cmp          r0, #0
101dfa30: bne.w        #0x101dfc3e
101dfa34: add.w        r3, r6, #0x6b0
101dfa38: vldr         s0, [pc, #0x208]
101dfa3c: vldr         s1, [r3]
101dfa40: ldr          r3, [r5]
101dfa42: movw         r1, #0x8a90
101dfa46: movt         r1, #0x102e
101dfa4a: mov          r0, r5
101dfa4c: vadd.f32     s0, s0, s1
101dfa50: ldr          r3, [r3, #0xc]
101dfa52: vcvt.s32.f32 s0, s0
101dfa56: vmov         r2, s0
101dfa5a: blx          r3
101dfa5c: cmp          r0, #0
101dfa5e: bne.w        #0x101dfc3e
101dfa62: add.w        r3, r6, #0x6b0
101dfa66: movw         r1, #0x8b04
101dfa6a: movt         r1, #0x102e
101dfa6e: vldr         s0, [r3]
101dfa72: ldr          r3, [r5]
101dfa74: mov          r0, r5
101dfa76: ldr          r3, [r3, #0x24]
101dfa78: blx          r3
101dfa7a: cmp          r0, #0
101dfa7c: bne.w        #0x101dfc3e
101dfa80: ldr          r3, [r5]
101dfa82: ldrsb.w      r2, [r6, #0x6b8]
101dfa86: movw         r1, #0x8b18
101dfa8a: movt         r1, #0x102e
101dfa8e: ldr          r3, [r3, #4]
101dfa90: mov          r0, r5
101dfa92: blx          r3
101dfa94: cmp          r0, #0
101dfa96: bne.w        #0x101dfc3e
101dfa9a: ldr          r3, [r5]
101dfa9c: ldrsb.w      r2, [r6, #0x6b9]
101dfaa0: movw         r1, #0x8acc
101dfaa4: movt         r1, #0x102e
101dfaa8: ldr          r3, [r3, #4]
101dfaaa: mov          r0, r5
101dfaac: blx          r3
101dfaae: cmp          r0, #0
101dfab0: bne.w        #0x101dfc3e
101dfab4: addw         r3, r6, #0x6bc
101dfab8: movw         r1, #0x8ae8
101dfabc: movt         r1, #0x102e
101dfac0: vldr         s0, [r3]
101dfac4: ldr          r3, [r5]
101dfac6: mov          r0, r5
101dfac8: ldr          r3, [r3, #0x24]
101dfaca: blx          r3
101dfacc: cmp          r0, #0
101dface: bne.w        #0x101dfc3e
101dfad2: add.w        r3, r6, #0x6c0
101dfad6: movw         r1, #0x8b60
101dfada: movt         r1, #0x102e
101dfade: vldr         s0, [r3]
101dfae2: ldr          r3, [r5]
101dfae4: mov          r0, r5
101dfae6: ldr          r3, [r3, #0x24]
101dfae8: blx          r3
101dfaea: cmp          r0, #0
101dfaec: bne.w        #0x101dfc3e
101dfaf0: addw         r3, r6, #0x6c4
101dfaf4: movw         r1, #0x8b7c
101dfaf8: movt         r1, #0x102e
101dfafc: vldr         s0, [r3]
101dfb00: ldr          r3, [r5]
101dfb02: mov          r0, r5
101dfb04: ldr          r3, [r3, #0x24]
101dfb06: blx          r3
101dfb08: cmp          r0, #0
101dfb0a: bne.w        #0x101dfc3e
101dfb0e: add.w        r3, r6, #0x6c8
101dfb12: movw         r1, #0x8b34
101dfb16: movt         r1, #0x102e
101dfb1a: vldr         s0, [r3]
101dfb1e: ldr          r3, [r5]
101dfb20: mov          r0, r5
101dfb22: ldr          r3, [r3, #0x24]
101dfb24: blx          r3
101dfb26: cmp          r0, #0
101dfb28: bne.w        #0x101dfc3e
101dfb2c: ldr          r3, [r5]
101dfb2e: ldr.w        r2, [r6, #0x674]
101dfb32: movw         r1, #0x8a10
101dfb36: movt         r1, #0x102e
101dfb3a: ldr          r3, [r3, #0xc]
101dfb3c: mov          r0, r5
101dfb3e: blx          r3
101dfb40: cmp          r0, #0
101dfb42: bne          #0x101dfc3e
101dfb44: ldr          r3, [r5]
101dfb46: ldr.w        r2, [r6, #0x678]
101dfb4a: movw         r1, #0x8a70
101dfb4e: movt         r1, #0x102e
101dfb52: ldr          r3, [r3, #0xc]
101dfb54: mov          r0, r5
101dfb56: blx          r3
101dfb58: cmp          r0, #0
101dfb5a: bne          #0x101dfc3e
101dfb5c: ldr          r3, [r5]
101dfb5e: ldr.w        r2, [r6, #0x67c]
101dfb62: movw         r1, #0xb3e4
101dfb66: movt         r1, #0x102e
101dfb6a: ldr          r3, [r3, #0xc]
101dfb6c: mov          r0, r5
101dfb6e: blx          r3
101dfb70: cmp          r0, #0
101dfb72: bne          #0x101dfc3e
101dfb74: ldr          r3, [r5]
101dfb76: ldr.w        r2, [r6, #0x680]
101dfb7a: movw         r1, #0xb3f4
101dfb7e: movt         r1, #0x102e
101dfb82: ldr          r3, [r3, #0xc]
101dfb84: mov          r0, r5
101dfb86: blx          r3
101dfb88: cmp          r0, #0
101dfb8a: bne          #0x101dfc3e
101dfb8c: ldr          r3, [r5]
101dfb8e: ldr.w        r2, [r6, #0x684]
101dfb92: movw         r1, #0x8d00
101dfb96: movt         r1, #0x102e
101dfb9a: ldr          r3, [r3, #0xc]
101dfb9c: mov          r0, r5
101dfb9e: blx          r3
101dfba0: cmp          r0, #0
101dfba2: bne          #0x101dfc3e
101dfba4: ldr          r3, [r5]
101dfba6: ldr.w        r2, [r6, #0x688]
101dfbaa: movw         r1, #0xb458
101dfbae: movt         r1, #0x102e
101dfbb2: ldr          r3, [r3, #0xc]
101dfbb4: mov          r0, r5
101dfbb6: blx          r3
101dfbb8: cmp          r0, #0
101dfbba: bne          #0x101dfc3e
101dfbbc: ldr          r3, [r5]
101dfbbe: ldr.w        r2, [r6, #0x68c]
101dfbc2: movw         r1, #0xb468
101dfbc6: movt         r1, #0x102e
101dfbca: ldr          r3, [r3, #0xc]
101dfbcc: mov          r0, r5
101dfbce: blx          r3
101dfbd0: cbnz         r0, #0x101dfc3e
101dfbd2: ldr          r3, [r5]
101dfbd4: ldr.w        r2, [r6, #0x690]
101dfbd8: movw         r1, #0xb438
101dfbdc: movt         r1, #0x102e
101dfbe0: ldr          r3, [r3, #0xc]
101dfbe2: mov          r0, r5
101dfbe4: blx          r3
101dfbe6: cbnz         r0, #0x101dfc3e
101dfbe8: ldr          r3, [r5]
101dfbea: ldr.w        r2, [r6, #0x694]
101dfbee: movw         r1, #0xb448
101dfbf2: movt         r1, #0x102e
101dfbf6: ldr          r3, [r3, #0xc]
101dfbf8: mov          r0, r5
101dfbfa: blx          r3
101dfbfc: cbnz         r0, #0x101dfc3e
101dfbfe: ldr          r3, [r5]
101dfc00: ldr.w        r2, [r6, #0x698]
101dfc04: movw         r1, #0xb4ac
101dfc08: movt         r1, #0x102e
101dfc0c: ldr          r3, [r3, #0xc]
101dfc0e: mov          r0, r5
101dfc10: blx          r3
101dfc12: cbnz         r0, #0x101dfc3e
101dfc14: ldr          r3, [r5]
101dfc16: ldr.w        r2, [r6, #0x69c]
101dfc1a: movw         r1, #0xb4bc
101dfc1e: movt         r1, #0x102e
101dfc22: ldr          r3, [r3, #0xc]
101dfc24: mov          r0, r5
101dfc26: blx          r3
101dfc28: cbnz         r0, #0x101dfc3e
101dfc2a: ldr          r3, [r5]
101dfc2c: ldr.w        r2, [r6, #0x6a0]
101dfc30: movw         r1, #0xb478
101dfc34: movt         r1, #0x102e
101dfc38: ldr          r3, [r3, #0xc]
101dfc3a: mov          r0, r5
101dfc3c: blx          r3
101dfc3e: add          sp, #0x10
101dfc40: pop.w        {r4, r5, r6, r7, fp, pc}
