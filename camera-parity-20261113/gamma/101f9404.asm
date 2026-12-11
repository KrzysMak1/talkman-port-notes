101f9404: push.w       {fp, lr}
101f9408: mov          fp, sp
101f940a: movs         r3, #0
101f940c: strd         r3, r3, [r1]
101f9410: ldr          r3, [pc, #0x2c] ; 0x1040001a
101f9412: str          r3, [r1, #8]
101f9414: ldr          r3, [r1]
101f9416: add.w        r3, r3, r3, lsl #1
101f941a: add.w        r2, r1, r3, lsl #2
101f941e: ldr          r3, [pc, #0x1c] ; 0x1050000e
101f9420: str          r3, [r2, #0xc]
101f9422: ldr          r3, [r1]
101f9424: movs         r2, #0x40
101f9426: add.w        r3, r3, r3, lsl #1
101f942a: add.w        r3, r1, r3, lsl #2
101f942e: str          r2, [r3, #0x10]
101f9430: ldr          r3, [r1]
101f9432: adds         r3, r3, #1
101f9434: str          r3, [r1]
101f9436: movs         r0, #0
101f9438: pop.w        {fp, pc}
