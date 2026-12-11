0047ce50: ldrh     r0, [r6, #6]
0047ce52: trap     
0047ce54: mrc2     p15, #7, apsr_nzcv, c10, c15, #7
0047ce58: movs     r5, r1
0047ce5a: asrs     r0, r0, #1
0047ce5c: movs     r3, r3
0047ce5e: asrs     r0, r2, #1
0047ce60: push.w   {r3, r4, r5, r6, r7, r8, fp, lr}
0047ce64: add.w    fp, sp, #0x18
0047ce68: mov      r4, r1
0047ce6a: ldr      r3, [r4, #4]
0047ce6c: mov.w    r8, #1
0047ce70: ldr      r2, [pc, #0x128] ; =10500018 
0047ce72: ldr      r1, [pc, #0x124] ; =10400009 
0047ce74: orr.w    r3, r3, r8
0047ce78: str      r3, [r4, #4]
0047ce7a: movs     r3, #0x24
0047ce7c: mov      r0, r4
0047ce7e: bl       #0x46bcb4
0047ce82: mov      r7, r0
0047ce84: cbnz     r7, #0x47ce8e
0047ce86: mvn      r0, #0x106
0047ce8a: pop.w    {r3, r4, r5, r6, r7, r8, fp, pc}
0047ce8e: ldr      r2, [pc, #0x104] ; =1050001a 
0047ce90: ldr      r1, [pc, #0xfc] ; =1040000b 
0047ce92: movs     r3, #0x24
0047ce94: mov      r0, r4
0047ce96: bl       #0x46bcb4
0047ce9a: mov      r6, r0
0047ce9c: cmp      r6, #0
0047ce9e: beq      #0x47ce86
0047cea0: ldr      r1, [pc, #0xe8] ; =1040000a 
0047cea2: ldr      r2, [pc, #0xe4] ; =10500003 
0047cea4: movs     r3, #0x16
0047cea6: mov      r0, r4
0047cea8: bl       #0x46bcb4
0047ceac: mov      r5, r0
0047ceae: cmp      r5, #0
0047ceb0: beq      #0x47ce86
0047ceb2: ldr      r1, [pc, #0xd0] ; =1040000c 
0047ceb4: movs     r3, #0x16
0047ceb6: mov      r0, r4
0047ceb8: bl       #0x46bcb4
0047cebc: cmp      r0, #0
0047cebe: beq      #0x47ce86
0047cec0: vldr     s0, [pc, #0xbc]
0047cec4: movs     r3, #0x12
0047cec6: strh     r3, [r7, #0x20]
0047cec8: movs     r2, #0xa
0047ceca: vstr     s0, [r7, #0x10]
0047cece: vstr     s0, [r7, #0x14]
0047ced2: vldr     s0, [pc, #0xa8]
0047ced6: movs     r3, #0xe
0047ced8: strd     r2, r2, [r7]
0047cedc: strd     r2, r2, [r7, #8]
0047cee0: vstr     s0, [r7, #0x18]
0047cee4: vstr     s0, [r7, #0x1c]
0047cee8: strh     r3, [r7, #0x22]
0047ceea: str      r2, [r6]
0047ceec: ldr      r3, [r7, #4]
0047ceee: vldr     s0, [pc, #0x88]
0047cef2: movs     r2, #0
0047cef4: str      r3, [r6, #4]
0047cef6: ldr      r3, [r7, #8]
0047cef8: str      r3, [r6, #8]
0047cefa: ldr      r3, [r7, #0xc]
0047cefc: str      r3, [r6, #0xc]
0047cefe: ldr      r3, [r7, #0x10]
0047cf00: str      r3, [r6, #0x10]
0047cf02: ldr      r3, [r7, #0x14]
0047cf04: str      r3, [r6, #0x14]
0047cf06: ldr      r3, [r7, #0x18]
0047cf08: str      r3, [r6, #0x18]
0047cf0a: ldr      r3, [r7, #0x1c]
0047cf0c: vstr     s0, [r6, #0x20]
0047cf10: str      r3, [r6, #0x1c]
0047cf12: movs     r3, #2
0047cf14: strb     r3, [r5, #4]
0047cf16: movs     r3, #3
0047cf18: strb     r3, [r5, #5]
0047cf1a: movs     r3, #5
0047cf1c: strb     r3, [r5, #6]
0047cf1e: movs     r3, #8
0047cf20: strb     r3, [r5, #7]
0047cf22: mvn      r3, #7
0047cf26: strb     r3, [r5, #0xe]
0047cf28: mvn      r3, #4
0047cf2c: strb     r3, [r5, #0xf]
0047cf2e: mvn      r3, #2
0047cf32: strb     r3, [r5, #0x10]
0047cf34: mvn      r3, #1
0047cf38: strb     r3, [r5, #0x11]
0047cf3a: mvns     r3, r2
0047cf3c: strb     r3, [r5, #0x12]
0047cf3e: strb     r2, [r5]
0047cf40: strb     r2, [r5, #1]
0047cf42: strb     r2, [r5, #2]
0047cf44: strb.w   r8, [r5, #3]
0047cf48: ldr      r3, [r5]
0047cf4a: strb     r2, [r5, #8]
0047cf4c: strb     r2, [r5, #9]
0047cf4e: strb     r2, [r5, #0xa]
0047cf50: strb     r2, [r5, #0xb]
0047cf52: strb     r2, [r5, #0xc]
0047cf54: strb     r2, [r5, #0xd]
0047cf56: strb     r2, [r5, #0x13]
0047cf58: strb     r2, [r5, #0x14]
0047cf5a: strb     r2, [r5, #0x15]
0047cf5c: str      r3, [r0]
0047cf5e: ldr      r3, [r5, #4]
0047cf60: str      r3, [r0, #4]
0047cf62: ldr      r3, [r5, #8]
0047cf64: str      r3, [r0, #8]
0047cf66: ldr      r3, [r5, #0xc]
0047cf68: str      r3, [r0, #0xc]
0047cf6a: ldr      r3, [r5, #0x10]
0047cf6c: str      r3, [r0, #0x10]
0047cf6e: ldrh     r3, [r5, #0x14]
0047cf70: strh     r3, [r0, #0x14]
0047cf72: movs     r0, #0
0047cf74: pop.w    {r3, r4, r5, r6, r7, r8, fp, pc}
0047cf78: movs     r0, r0
0047cf7a: subs     r7, #0x80
0047cf7c: adds     r3, #0x33
0047cf7e: subs     r7, #0x73
0047cf80: ldm      r4!, {r0, r2, r3, r6, r7}
0047cf82: subs     r5, #0x4c
0047cf84: movs     r4, r1
0047cf86: asrs     r0, r0, #1
0047cf88: movs     r3, r0
0047cf8a: asrs     r0, r2, #1
0047cf8c: movs     r2, r1
0047cf8e: asrs     r0, r0, #1
0047cf90: movs     r3, r1
0047cf92: asrs     r0, r0, #1
0047cf94: movs     r2, r3
0047cf96: asrs     r0, r2, #1
0047cf98: movs     r1, r1
0047cf9a: asrs     r0, r0, #1
0047cf9c: movs     r0, r3
0047cf9e: asrs     r0, r2, #1
0047cfa0: push.w   {fp, lr}
0047cfa4: mov      fp, sp
0047cfa6: movs     r3, #0
0047cfa8: strd     r3, r3, [r1]
0047cfac: ldr      r3, [pc, #0x2c] ; =1040001c 
0047cfae: str      r3, [r1, #8]
0047cfb0: ldr      r3, [r1]
0047cfb2: add.w    r3, r3, r3, lsl #1
0047cfb6: add.w    r2, r1, r3, lsl #2
0047cfba: ldr      r3, [pc, #0x1c] ; =10500011 
0047cfbc: str      r3, [r2, #0xc]
0047cfbe: ldr      r3, [r1]
0047cfc0: movs     r2, #0x88
0047cfc2: add.w    r3, r3, r3, lsl #1
0047cfc6: add.w    r3, r1, r3, lsl #2
0047cfca: str      r2, [r3, #0x10]
0047cfcc: ldr      r3, [r1]
0047cfce: adds     r3, r3, #1
