0045cb3c: push.w       {r4, r5, r6, r7, r8, sb, sl, fp, lr}
0045cb40: add.w        fp, sp, #0x1c
0045cb44: sub          sp, #0x1c
0045cb46: mov          r4, r0
0045cb48: ldr          r3, [r4, #4]
0045cb4a: str          r4, [sp, #0x10]
0045cb4c: cbnz         r3, #0x45cb60
0045cb4e: bl           #0x4a3050
0045cb52: str          r0, [r4, #4]
0045cb54: cbnz         r0, #0x45cb60
0045cb56: mvn          r0, #0x102
0045cb5a: add          sp, #0x1c
0045cb5c: pop.w        {r4, r5, r6, r7, r8, sb, sl, fp, pc}
0045cb60: ldr          r3, [r4, #4]
0045cb62: ldrb         r2, [r4, #0x10]
0045cb64: movw         r1, #0xa804
0045cb68: movt         r1, #0x57
0045cb6c: mov          r0, r3
0045cb6e: ldr          r3, [r3]
0045cb70: ldr          r3, [r3, #0x14]
0045cb72: blx          r3
0045cb74: ldr          r3, [r4, #4]
0045cb76: str          r0, [sp, #0x18]
0045cb78: ldrh         r2, [r4, #0x12]
0045cb7a: mov          r0, r3
0045cb7c: ldr          r3, [r3]
0045cb7e: movw         r1, #0xace4
0045cb82: movt         r1, #0x57
0045cb86: ldr          r3, [r3, #0x18]
0045cb88: blx          r3
0045cb8a: ldr          r3, [r4, #4]
0045cb8c: str          r0, [sp, #0x14]
0045cb8e: ldrh         r2, [r4, #0x14]
0045cb90: mov          r0, r3
0045cb92: ldr          r3, [r3]
0045cb94: movw         r1, #0xacec
0045cb98: movt         r1, #0x57
0045cb9c: ldr          r3, [r3, #0x18]
0045cb9e: blx          r3
0045cba0: ldr          r3, [r4, #4]
0045cba2: mov          sl, r0
0045cba4: ldr          r2, [r4, #0x18]
0045cba6: mov          r0, r3
0045cba8: ldr          r3, [r3]
0045cbaa: movw         r1, #0xacf4
0045cbae: movt         r1, #0x57
0045cbb2: ldr          r3, [r3, #0xc]
0045cbb4: blx          r3
0045cbb6: ldr          r3, [r4, #4]
0045cbb8: mov          sb, r0
0045cbba: ldr          r2, [r4, #0x1c]
0045cbbc: mov          r0, r3
0045cbbe: ldr          r3, [r3]
0045cbc0: movw         r1, #0xad00
0045cbc4: movt         r1, #0x57
0045cbc8: ldr          r3, [r3, #0xc]
0045cbca: blx          r3
0045cbcc: ldr          r3, [r4, #4]
0045cbce: mov          r8, r0
0045cbd0: ldrb.w       r2, [r4, #0x20]
0045cbd4: mov          r0, r3
0045cbd6: ldr          r3, [r3]
0045cbd8: movw         r1, #0xad0c
0045cbdc: movt         r1, #0x57
0045cbe0: ldr          r3, [r3, #0x14]
0045cbe2: blx          r3
0045cbe4: ldr          r3, [r4, #4]
0045cbe6: mov          r7, r0
0045cbe8: ldrb.w       r2, [r4, #0x21]
0045cbec: mov          r0, r3
0045cbee: ldr          r3, [r3]
0045cbf0: movw         r1, #0xad18
0045cbf4: movt         r1, #0x57
0045cbf8: ldr          r3, [r3, #0x14]
0045cbfa: blx          r3
0045cbfc: ldr          r3, [r4, #4]
0045cbfe: mov          r6, r0
0045cc00: ldrb.w       r2, [r4, #0x34]
0045cc04: mov          r0, r3
0045cc06: ldr          r3, [r3]
0045cc08: movw         r1, #0xad28
0045cc0c: movt         r1, #0x57
0045cc10: ldr          r3, [r3, #0x14]
0045cc12: blx          r3
0045cc14: ldr          r3, [r4, #4]
0045cc16: mov          r5, r0
0045cc18: ldrb.w       r2, [r4, #0x40]
0045cc1c: mov          r0, r3
0045cc1e: ldr          r3, [r3]
0045cc20: movw         r1, #0xad38
0045cc24: movt         r1, #0x57
0045cc28: ldr          r3, [r3, #0x14]
0045cc2a: blx          r3
0045cc2c: ldr          r2, [sp, #0x10]
0045cc2e: mov          r4, r0
0045cc30: movw         r1, #0xad4c
0045cc34: movt         r1, #0x57
0045cc38: ldr          r3, [r2, #4]
0045cc3a: ldrb.w       r2, [r2, #0x2c]
0045cc3e: mov          r0, r3
0045cc40: ldr          r3, [r3]
0045cc42: ldr          r3, [r3, #0x14]
0045cc44: blx          r3
0045cc46: orr.w        r3, r0, r4
0045cc4a: orrs         r3, r5
0045cc4c: orrs         r3, r6
0045cc4e: orrs         r3, r7
0045cc50: orr.w        r3, r3, r8
0045cc54: ldrd         r5, r2, [sp, #0x10]
0045cc58: orr.w        r3, r3, sb
0045cc5c: orr.w        r3, r3, sl
0045cc60: orrs         r3, r2
0045cc62: ldr          r2, [sp, #0x18]
0045cc64: movs         r7, #0
0045cc66: orr.w        r6, r3, r2
0045cc6a: ldr          r2, [r5, #0x24]
0045cc6c: cbz          r2, #0x45cc8e
0045cc6e: ldr          r4, [r5, #4]
0045cc70: ldrb.w       r3, [r5, #0x21]
0045cc74: movw         r1, #0xa954
0045cc78: movt         r1, #0x57
0045cc7c: mov          r0, r4
0045cc7e: ldr          r4, [r4]
0045cc80: str          r7, [sp, #0xc]
0045cc82: str          r7, [sp, #8]
0045cc84: ldr          r4, [r4, #0x48]
0045cc86: str          r7, [sp, #4]
0045cc88: str          r7, [sp]
0045cc8a: blx          r4
0045cc8c: orrs         r6, r0
0045cc8e: ldr          r2, [r5, #0x28]
0045cc90: cbz          r2, #0x45ccc0
0045cc92: ldrb.w       r1, [r5, #0x21]
0045cc96: ldrh         r3, [r5, #0x14]
0045cc98: ldr          r4, [r5, #4]
0045cc9a: str          r7, [sp, #0xc]
0045cc9c: mul          r1, r1, r3
0045cca0: ldrh         r3, [r5, #0x12]
0045cca2: mov          r0, r4
0045cca4: ldr          r4, [r4]
0045cca6: mul          r3, r1, r3
0045ccaa: movw         r1, #0xad60
0045ccae: movt         r1, #0x57
0045ccb2: ldr          r4, [r4, #0x48]
0045ccb4: lsls         r3, r3, #2
0045ccb6: str          r7, [sp, #8]
0045ccb8: str          r7, [sp, #4]
0045ccba: str          r7, [sp]
0045ccbc: blx          r4
0045ccbe: orrs         r6, r0
0045ccc0: ldr          r2, [r5, #0x30]
0045ccc2: cbz          r2, #0x45cce4
0045ccc4: ldr          r4, [r5, #4]
0045ccc6: ldrb.w       r3, [r5, #0x21]
0045ccca: movw         r1, #0xad6c
0045ccce: movt         r1, #0x57
0045ccd2: mov          r0, r4
0045ccd4: ldr          r4, [r4]
0045ccd6: str          r7, [sp, #0xc]
0045ccd8: str          r7, [sp, #8]
0045ccda: ldr          r4, [r4, #0x48]
0045ccdc: str          r7, [sp, #4]
0045ccde: str          r7, [sp]
0045cce0: blx          r4
0045cce2: orrs         r6, r0
0045cce4: ldr          r2, [r5, #0x38]
0045cce6: cbz          r2, #0x45cd08
0045cce8: ldr          r4, [r5, #4]
0045ccea: ldrb.w       r3, [r5, #0x34]
0045ccee: movw         r1, #0xad84
0045ccf2: movt         r1, #0x57
0045ccf6: mov          r0, r4
0045ccf8: ldr          r4, [r4]
0045ccfa: str          r7, [sp, #0xc]
0045ccfc: str          r7, [sp, #8]
0045ccfe: ldr          r4, [r4, #0x4c]
0045cd00: str          r7, [sp, #4]
0045cd02: str          r7, [sp]
0045cd04: blx          r4
0045cd06: orrs         r6, r0
0045cd08: ldr          r2, [r5, #0x3c]
0045cd0a: cbz          r2, #0x45cd2c
0045cd0c: ldr          r4, [r5, #4]
0045cd0e: ldrb.w       r3, [r5, #0x34]
0045cd12: movw         r1, #0xad94
0045cd16: movt         r1, #0x57
0045cd1a: mov          r0, r4
0045cd1c: ldr          r4, [r4]
0045cd1e: str          r7, [sp, #0xc]
0045cd20: str          r7, [sp, #8]
0045cd22: ldr          r4, [r4, #0x4c]
0045cd24: str          r7, [sp, #4]
0045cd26: str          r7, [sp]
0045cd28: blx          r4
0045cd2a: orrs         r6, r0
0045cd2c: ldr          r2, [r5, #0x44]
0045cd2e: cbz          r2, #0x45cd50
0045cd30: ldr          r4, [r5, #4]
0045cd32: ldrb.w       r3, [r5, #0x40]
0045cd36: movw         r1, #0xada4
0045cd3a: movt         r1, #0x57
0045cd3e: mov          r0, r4
0045cd40: ldr          r4, [r4]
0045cd42: str          r7, [sp, #0xc]
0045cd44: str          r7, [sp, #8]
0045cd46: ldr          r4, [r4, #0x4c]
0045cd48: str          r7, [sp, #4]
0045cd4a: str          r7, [sp]
0045cd4c: blx          r4
0045cd4e: orrs         r6, r0
0045cd50: ldr          r2, [r5, #0x48]
0045cd52: cbz          r2, #0x45cd74
0045cd54: ldr          r4, [r5, #4]
0045cd56: ldrb.w       r3, [r5, #0x40]
0045cd5a: movw         r1, #0xadb0
0045cd5e: movt         r1, #0x57
0045cd62: mov          r0, r4
0045cd64: ldr          r4, [r4]
0045cd66: str          r7, [sp, #0xc]
0045cd68: str          r7, [sp, #8]
0045cd6a: ldr          r4, [r4, #0x4c]
0045cd6c: str          r7, [sp, #4]
0045cd6e: str          r7, [sp]
0045cd70: blx          r4
0045cd72: orrs         r6, r0
0045cd74: ldr          r2, [r5, #0x4c]
0045cd76: cbz          r2, #0x45cd98
0045cd78: ldr          r4, [r5, #4]
0045cd7a: ldrb.w       r3, [r5, #0x40]
0045cd7e: movw         r1, #0xadc0
0045cd82: movt         r1, #0x57
0045cd86: mov          r0, r4
0045cd88: ldr          r4, [r4]
0045cd8a: str          r7, [sp, #0xc]
0045cd8c: str          r7, [sp, #8]
0045cd8e: ldr          r4, [r4, #0x4c]
0045cd90: str          r7, [sp, #4]
0045cd92: str          r7, [sp]
0045cd94: blx          r4
0045cd96: orrs         r6, r0
0045cd98: mov          r0, r6
0045cd9a: add          sp, #0x1c
0045cd9c: pop.w        {r4, r5, r6, r7, r8, sb, sl, fp, pc}
