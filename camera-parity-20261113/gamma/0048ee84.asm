0048ee84: push.w       {r3, r4, fp, lr}
0048ee88: add.w        fp, sp, #8
0048ee8c: ldrh         r3, [r1, #0x12]
0048ee8e: mov.w        r4, #0x100
0048ee92: vldr         d3, [pc, #0x108]
0048ee96: strh         r3, [r0, #0x1c]
0048ee98: ldrh         r3, [r1, #0x14]
0048ee9a: strh         r3, [r0, #0x1e]
0048ee9c: ldrh         r3, [r1, #0x16]
0048ee9e: strh         r3, [r0, #0x28]
0048eea0: ldrsb.w      r3, [r1, #0x40]
0048eea4: strh.w       r3, [r0, #0x48]
0048eea8: ldr          r3, [r1]
0048eeaa: str          r3, [r0, #0x14]
0048eeac: ldr          r3, [r1, #4]
0048eeae: str          r3, [r0, #0x18]
0048eeb0: ldr          r3, [r1, #0x2c]
0048eeb2: str          r3, [r0, #0x3c]
0048eeb4: ldrb.w       r3, [r1, #0x28]
0048eeb8: strb.w       r3, [r0, #0x38]
0048eebc: ldr          r3, [r1, #0x24]
0048eebe: str          r3, [r0, #0x34]
0048eec0: ldrb.w       r3, [r1, #0x3a]
0048eec4: strb.w       r3, [r0, #0x42]
0048eec8: ldr          r3, [r1, #0x34]
0048eeca: strb.w       r3, [r0, #0x41]
0048eece: ldr          r3, [r1, #0x44]
0048eed0: str          r3, [r0, #0x4c]
0048eed2: ldr          r3, [r1, #0x3c]
0048eed4: str          r3, [r0, #0x44]
0048eed6: ldrb.w       r3, [r1, #0x30]
0048eeda: strb.w       r3, [r0, #0x40]
0048eede: ldrb         r3, [r1, #0x18]
0048eee0: strb.w       r3, [r0, #0x2a]
0048eee4: ldrb         r3, [r1, #0x19]
0048eee6: strb.w       r3, [r0, #0x2b]
0048eeea: ldrb         r3, [r1, #0x1a]
0048eeec: strb.w       r3, [r0, #0x30]
0048eef0: ldrb         r3, [r1, #0x1b]
0048eef2: strb.w       r3, [r0, #0x31]
0048eef6: ldr          r3, [r1, #0x50]
0048eef8: str          r3, [r0, #0x5c]
0048eefa: ldr          r3, [r1, #0x58]
0048eefc: str          r3, [r0, #0x60]
0048eefe: ldr          r3, [r1, #0x5c]
0048ef00: str          r3, [r0, #0x64]
0048ef02: ldr          r3, [r0, #0x34]
0048ef04: cmp          r3, #2
0048ef06: ldr          r3, [r1, #0x1c]
0048ef08: it           eq
0048ef0a: moveq        r2, r4
0048ef0c: str.w        r4, [r0, #0x708]
0048ef10: cmp          r3, r2
0048ef12: bls          #0x48ef3c
0048ef14: ldr          r3, [r1, #0x1c]
0048ef16: vmov         s1, r2
0048ef1a: strh         r2, [r0, #0x24]
0048ef1c: vmov         s0, r3
0048ef20: vcvt.f64.u32 d1, s1
0048ef24: vcvt.f64.u32 d0, s0
0048ef28: vmul.f64     d0, d0, d3
0048ef2c: vdiv.f64     d0, d0, d1
0048ef30: vcvt.u32.f64 s0, d0
0048ef34: vmov         r3, s0
0048ef38: strh         r3, [r0, #0x20]
0048ef3a: b            #0x48ef42
0048ef3c: strh         r4, [r0, #0x20]
0048ef3e: ldr          r3, [r1, #0x1c]
0048ef40: strh         r3, [r0, #0x24]
0048ef42: ldr          r3, [r1, #0x20]
0048ef44: cmp          r3, r2
0048ef46: bls          #0x48ef6e
0048ef48: vmov         s0, r3
0048ef4c: vmov         s1, r2
0048ef50: vcvt.f64.u32 d1, s0
0048ef54: vcvt.f64.u32 d2, s1
0048ef58: vmul.f64     d0, d1, d3
0048ef5c: strh         r2, [r0, #0x26]
0048ef5e: vdiv.f64     d0, d0, d2
0048ef62: vcvt.u32.f64 s0, d0
0048ef66: vmov         r3, s0
0048ef6a: strh         r3, [r0, #0x22]
0048ef6c: b            #0x48ef74
0048ef6e: strh         r4, [r0, #0x22]
0048ef70: ldr          r3, [r1, #0x20]
0048ef72: strh         r3, [r0, #0x26]
0048ef74: ldrsh.w      r2, [r1, #0x16]
0048ef78: movw         r3, #0x1918
0048ef7c: str          r2, [r0, r3]
0048ef7e: ldrb.w       r2, [r1, #0x39]
0048ef82: adds         r3, #0x2c
0048ef84: strb         r2, [r0, r3]
0048ef86: ldrb         r2, [r1, #0x10]
0048ef88: movw         r3, #0x1950
0048ef8c: strb         r2, [r0, r3]
0048ef8e: ldrb.w       r3, [r1, #0x38]
0048ef92: strb.w       r3, [r0, #0xb5d]
0048ef96: pop.w        {r3, r4, fp, pc}
