0052fbac: push.w       {r3, r4, fp, lr}
0052fbb0: add.w        fp, sp, #8
0052fbb4: ldr          r4, [r0, #4]
0052fbb6: movs         r3, #0
0052fbb8: mov          r1, sp
0052fbba: ldr.w        r0, [r4, #0x590]
0052fbbe: str          r3, [sp]
0052fbc0: bl           #0x4ff250
0052fbc4: ldr          r3, [sp]
0052fbc6: cbz          r3, #0x52fc24
0052fbc8: ldr          r1, [pc, #0x94] ; 0x5909e0 Chromatix 304 with VFE4.6 (SW Should fix this value to 4 for 8994)
0052fbca: ldr          r0, [pc, #0x90] ; 0x5ef904
0052fbcc: bl           #0x426700
0052fbd0: ldrh.w       r3, [r4, #0x5fa]
0052fbd4: lsls         r3, r3, #2
0052fbd6: strh.w       r3, [r4, #0x5fa]
0052fbda: ldrh.w       r3, [r4, #0x5fc]
0052fbde: lsls         r3, r3, #2
0052fbe0: strh.w       r3, [r4, #0x5fc]
0052fbe4: ldrh.w       r3, [r4, #0x5dc]
0052fbe8: lsls         r3, r3, #2
0052fbea: strh.w       r3, [r4, #0x5dc]
0052fbee: ldrh.w       r3, [r4, #0x5de]
0052fbf2: lsls         r3, r3, #2
0052fbf4: strh.w       r3, [r4, #0x5de]
0052fbf8: ldrh.w       r3, [r4, #0x5be]
0052fbfc: lsls         r3, r3, #2
0052fbfe: strh.w       r3, [r4, #0x5be]
0052fc02: ldrh.w       r3, [r4, #0x5c0]
0052fc06: lsls         r3, r3, #2
0052fc08: strh.w       r3, [r4, #0x5c0]
0052fc0c: ldrh.w       r3, [r4, #0x618]
0052fc10: lsls         r3, r3, #2
0052fc12: strh.w       r3, [r4, #0x618]
0052fc16: ldrh.w       r3, [r4, #0x61a]
0052fc1a: lsls         r3, r3, #2
0052fc1c: strh.w       r3, [r4, #0x61a]
0052fc20: movs         r3, #4
0052fc22: b            #0x52fc2e
0052fc24: ldr          r1, [pc, #0x30] ; 0x590a28 Chromatix 304 with VFE4.4 (SW Should fix this value to 5 for 8084)
0052fc26: ldr          r0, [pc, #0x2c] ; 0x5ef914
0052fc28: bl           #0x426700
0052fc2c: movs         r3, #5
0052fc2e: strb.w       r3, [r4, #0x60b]
0052fc32: strb.w       r3, [r4, #0x60a]
0052fc36: strb.w       r3, [r4, #0x5b1]
0052fc3a: strb.w       r3, [r4, #0x5b0]
0052fc3e: strb.w       r3, [r4, #0x5cf]
0052fc42: strb.w       r3, [r4, #0x5ce]
0052fc46: strb.w       r3, [r4, #0x5ed]
0052fc4a: strb.w       r3, [r4, #0x5ec]
0052fc4e: pop.w        {r3, r4, fp, pc}
