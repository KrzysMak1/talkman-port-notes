100ce0b4: push.w       {fp, lr}
100ce0b8: mov          fp, sp
100ce0ba: mvn          r3, #0x7f
100ce0be: str          r3, [r0, #0x4c]
100ce0c0: movw         r3, #0x9744
100ce0c4: movt         r3, #0x102d
100ce0c8: movs         r2, #0
100ce0ca: str          r2, [r0, #4]
100ce0cc: strd         r2, r2, [r0, #0x28]
100ce0d0: strd         r2, r2, [r0, #0x30]
100ce0d4: strd         r2, r2, [r0, #0x38]
100ce0d8: strd         r2, r2, [r0, #0x40]
100ce0dc: str          r2, [r0, #0x48]
100ce0de: strb         r2, [r0, #8]
100ce0e0: str          r3, [r0]
100ce0e2: mvns         r3, r2
100ce0e4: strd         r2, r3, [r0, #0x5c]
100ce0e8: strd         r2, r2, [r0, #0x50]
100ce0ec: str          r2, [r0, #0x58]
100ce0ee: strd         r2, r2, [r0, #0x64]
100ce0f2: pop.w        {fp, pc}
