101afc08: push.w       {fp, lr}
101afc0c: mov          fp, sp
101afc0e: ldr.w        r3, [r0, #0xc4]
101afc12: movs         r2, #0
101afc14: strd         r2, r2, [r0, #0xb0]
101afc18: str.w        r2, [r0, #0xb8]
101afc1c: cbz          r3, #0x101afc32
101afc1e: ldr.w        r0, [r0, #0xc4]
101afc22: strd         r2, r2, [r0, #0xb0]
101afc26: str.w        r2, [r0, #0xb8]
101afc2a: ldr.w        r3, [r0, #0xc4]
101afc2e: cmp          r3, #0
101afc30: bne          #0x101afc1e
101afc32: pop.w        {fp, pc}
