100cebc4: push.w       {r4, r5, r6, r7, r8, sb, sl, fp, lr}
100cebc8: add.w        fp, sp, #0x1c
100cebcc: bl           #0x10036108
100cebd0: sub          sp, #0x40
100cebd2: mov          r5, r0
100cebd4: ldr          r0, [r5, #0x54]
100cebd6: ldr          r7, [sp, #0x68]
100cebd8: mov          r4, r3
100cebda: cmp          r0, #0
100cebdc: mov          sb, r2
100cebde: mov          sl, r1
100cebe0: bne          #0x100cec70
100cebe2: movs         r3, #0
100cebe4: strb.w       r3, [sp, #0x28]
100cebe8: str.w        r3, [sp, #0x29]
100cebec: str.w        r3, [sp, #0x2d]
100cebf0: str.w        r3, [sp, #0x31]
100cebf4: str.w        r3, [sp, #0x35]
100cebf8: strh.w       r3, [sp, #0x39]
100cebfc: strb.w       r3, [sp, #0x3b]
100cec00: movw         r3, #0x60d4
100cec04: movt         r3, #0x1024
100cec08: movw         r2, #0x7694
100cec0c: movt         r2, #0x102d
100cec10: movs         r1, #0x14
100cec12: ldr          r3, [r3]
100cec14: add          r0, sp, #0x28
100cec16: blx          r3
100cec18: ldr          r3, [r5, #4]
100cec1a: mvn          r6, #0x106
100cec1e: cbz          r3, #0x100cec64
100cec20: mov          r0, r3
100cec22: ldr          r3, [r3]
100cec24: ldr          r3, [r3, #4]
100cec26: blx          r3
100cec28: cbz          r0, #0x100cec64
100cec2a: ldr          r3, [r5, #4]
100cec2c: mov          r0, r3
100cec2e: ldr          r3, [r3]
100cec30: ldr          r3, [r3, #4]
100cec32: blx          r3
100cec34: ldr          r4, [r0, #4]
100cec36: cbz          r4, #0x100cec64
100cec38: add          r3, sp, #0x28
100cec3a: mov          r0, r4
100cec3c: ldr          r4, [r4]
100cec3e: str          r3, [sp, #8]
100cec40: movw         r3, #0x9508
100cec44: movt         r3, #0x102d
100cec48: movw         r2, #0x9460
100cec4c: movt         r2, #0x102d
100cec50: movw         r1, #0x76e8
100cec54: movt         r1, #0x102d
100cec58: ldr          r4, [r4, #0xc]
100cec5a: str          r3, [sp]
100cec5c: movw         r3, #0x131
100cec60: str          r6, [sp, #4]
100cec62: blx          r4
100cec64: mov          r0, r6
100cec66: add          sp, #0x40
100cec68: bl           #0x10036120
100cec6c: pop.w        {r4, r5, r6, r7, r8, sb, sl, fp, pc}
100cec70: ldrb.w       r3, [r0, #0x3c8]
100cec74: mov          r1, sl
100cec76: str          r7, [sp, #0x20]
100cec78: strb         r3, [r7, #1]
100cec7a: ldr          r2, [r5, #0x54]
100cec7c: ldr          r3, [r2, #0x5c]
100cec7e: str          r3, [sp, #0x1c]
100cec80: ldr          r3, [r2, #0x64]
100cec82: str          r3, [sp, #0x18]
100cec84: ldr          r3, [r2, #0x60]
100cec86: str          r3, [sp, #0x14]
100cec88: ldrb.w       r3, [r2, #0x58]
100cec8c: str          r3, [sp, #0x10]
100cec8e: ldrb.w       r3, [r2, #0x5a]
100cec92: str          r3, [sp, #0xc]
100cec94: ldrb.w       r3, [r2, #0x59]
100cec98: str          r3, [sp, #8]
100cec9a: ldr.w        r3, [r2, #0x3dc]
100cec9e: str          r3, [sp, #4]
100ceca0: ldr.w        r3, [r2, #0x3c4]
100ceca4: mov          r2, sb
100ceca6: str          r3, [sp]
100ceca8: mov          r3, r4
100cecaa: bl           #0x100ed4ac
100cecae: mov          r6, r0
100cecb0: cbz          r6, #0x100ced30
100cecb2: movs         r3, #0
100cecb4: add          r1, sp, #0x28
100cecb6: strb.w       r3, [sp, #0x28]
100cecba: str.w        r3, [sp, #0x29]
100cecbe: str.w        r3, [sp, #0x2d]
100cecc2: str.w        r3, [sp, #0x31]
100cecc6: str.w        r3, [sp, #0x35]
100cecca: strh.w       r3, [sp, #0x39]
100cecce: strb.w       r3, [sp, #0x3b]
100cecd2: bl           #0x100b7898
100cecd6: ldr          r3, [r5, #4]
100cecd8: cmp          r3, #0
100cecda: beq          #0x100cec64
100cecdc: mov          r0, r3
100cecde: ldr          r3, [r3]
100cece0: ldr          r3, [r3, #4]
100cece2: blx          r3
100cece4: cmp          r0, #0
100cece6: beq          #0x100cec64
100cece8: ldr          r3, [r5, #4]
100cecea: mov          r0, r3
100cecec: ldr          r3, [r3]
100cecee: ldr          r3, [r3, #4]
100cecf0: blx          r3
100cecf2: ldr          r4, [r0, #4]
100cecf4: cmp          r4, #0
100cecf6: beq          #0x100cec64
100cecf8: add          r3, sp, #0x28
100cecfa: mov          r0, r4
100cecfc: ldr          r4, [r4]
100cecfe: str          r3, [sp, #8]
100ced00: movw         r3, #0x9508
100ced04: movt         r3, #0x102d
100ced08: movw         r2, #0x9460
100ced0c: movt         r2, #0x102d
100ced10: movw         r1, #0x76e8
100ced14: movt         r1, #0x102d
100ced18: ldr          r4, [r4, #0xc]
100ced1a: str          r3, [sp]
100ced1c: mov.w        r3, #0x13e
100ced20: str          r6, [sp, #4]
100ced22: blx          r4
100ced24: mov          r0, r6
100ced26: add          sp, #0x40
100ced28: bl           #0x10036120
100ced2c: pop.w        {r4, r5, r6, r7, r8, sb, sl, fp, pc}
100ced30: ldr          r4, [r5, #0x54]
100ced32: ldrb.w       r1, [r4, #0x3e9]
100ced36: cmp          r1, #0
100ced38: beq.w        #0x100cee4c
100ced3c: ldr.w        lr, [r4, #0x3ec]
100ced40: cmp.w        lr, #0
100ced44: beq.w        #0x100cee4c
100ced48: ldr.w        r8, [r4, #0x3f8]
100ced4c: cmp.w        r8, #0
100ced50: beq          #0x100cee4c
100ced52: ldr.w        r3, [r4, #0x3fc]
100ced56: cmp          r3, #0
100ced58: beq          #0x100cee4c
100ced5a: ldr.w        r2, [r4, #0x400]
100ced5e: cmp          r2, #0
100ced60: beq          #0x100cee4c
100ced62: ldr.w        r0, [r4, #0x404]
100ced66: cmp          r0, #0
100ced68: beq          #0x100cee4c
100ced6a: ldr.w        r0, [r4, #0x408]
100ced6e: cmp          r0, #0
100ced70: beq          #0x100cee4c
100ced72: ldr.w        r0, [r4, #0x40c]
100ced76: cmp          r0, #0
100ced78: beq          #0x100cee4c
100ced7a: mul          r0, sl, sb
100ced7e: ldr          r4, [pc, #0xd8] ; 0xfffffefa
100ced80: adds         r0, #0x80
100ced82: lsrs         r6, r0, #8
100ced84: beq          #0x100ced98
100ced86: adds         r0, r7, #1
100ced88: str          r0, [sp]
100ced8a: mov          r0, r6
100ced8c: mov          r3, r8
100ced8e: mov          r2, lr
100ced90: bl           #0x100ed1f8
100ced94: mov          r8, r0
100ced96: b            #0x100ced9a
100ced98: mov          r8, r4
100ced9a: ldr          r1, [r5, #0x54]
100ced9c: cbz          r6, #0x100cedb6
100ced9e: ldr.w        r3, [r1, #0x3fc]
100ceda2: ldr.w        r2, [r1, #0x3ec]
100ceda6: ldrb.w       r1, [r1, #0x3e9]
100cedaa: adds         r0, r7, #2
100cedac: str          r0, [sp]
100cedae: mov          r0, r6
100cedb0: bl           #0x100ed1f8
100cedb4: b            #0x100cedb8
100cedb6: mov          r0, r4
100cedb8: ldr          r1, [r5, #0x54]
100cedba: orr.w        r8, r8, r0
100cedbe: cbz          r6, #0x100cedd8
100cedc0: ldr.w        r3, [r1, #0x400]
100cedc4: ldr.w        r2, [r1, #0x3ec]
100cedc8: ldrb.w       r1, [r1, #0x3e9]
100cedcc: adds         r0, r7, #3
100cedce: str          r0, [sp]
100cedd0: mov          r0, r6
100cedd2: bl           #0x100ed1f8
100cedd6: b            #0x100cedda
100cedd8: mov          r0, r4
100cedda: ldr          r1, [r5, #0x54]
100ceddc: orr.w        r8, r8, r0
100cede0: cbz          r6, #0x100cedfa
100cede2: ldr.w        r3, [r1, #0x404]
100cede6: ldr.w        r2, [r1, #0x3ec]
100cedea: ldrb.w       r1, [r1, #0x3e9]
100cedee: adds         r0, r7, #4
100cedf0: str          r0, [sp]
100cedf2: mov          r0, r6
100cedf4: bl           #0x100ed1f8
100cedf8: b            #0x100cedfc
100cedfa: mov          r0, r4
100cedfc: ldr          r1, [r5, #0x54]
100cedfe: orr.w        r8, r8, r0
100cee02: cbz          r6, #0x100cee1c
100cee04: ldr.w        r3, [r1, #0x408]
100cee08: ldr.w        r2, [r1, #0x3ec]
100cee0c: ldrb.w       r1, [r1, #0x3e9]
100cee10: adds         r0, r7, #5
100cee12: str          r0, [sp]
100cee14: mov          r0, r6
100cee16: bl           #0x100ed1f8
100cee1a: b            #0x100cee1e
100cee1c: mov          r0, r4
100cee1e: ldr          r1, [r5, #0x54]
100cee20: orr.w        r8, r8, r0
100cee24: cbz          r6, #0x100cee3e
100cee26: ldr.w        r3, [r1, #0x40c]
100cee2a: ldr.w        r2, [r1, #0x3ec]
100cee2e: ldrb.w       r1, [r1, #0x3e9]
100cee32: adds         r4, r7, #6
100cee34: mov          r0, r6
100cee36: str          r4, [sp]
100cee38: bl           #0x100ed1f8
100cee3c: mov          r4, r0
100cee3e: orr.w        r0, r4, r8
100cee42: add          sp, #0x40
100cee44: bl           #0x10036120
100cee48: pop.w        {r4, r5, r6, r7, r8, sb, sl, fp, pc}
100cee4c: movs         r0, #0
100cee4e: add          sp, #0x40
100cee50: bl           #0x10036120
100cee54: pop.w        {r4, r5, r6, r7, r8, sb, sl, fp, pc}
