0043afa4: push.w       {r3, r4, fp, lr}
0043afa8: add.w        fp, sp, #8
0043afac: ldr          r3, [pc, #0x34] ; 0x228e8
0043afae: mov          r4, r2
0043afb0: mov          r2, r0
0043afb2: ldr          r3, [r2, r3]
0043afb4: cbnz         r3, #0x43afba
0043afb6: movs         r0, #0xd
0043afb8: b            #0x43afd8
0043afba: cbnz         r4, #0x43afc0
0043afbc: movs         r0, #0x1d
0043afbe: b            #0x43afd8
0043afc0: ldr          r3, [pc, #0x1c] ; 0x80200006
0043afc2: movs         r0, #0xe
0043afc4: cmp          r1, r3
0043afc6: bne          #0x43afd8
0043afc8: ldr          r3, [pc, #0x10] ; 0x26080
0043afca: movs         r1, #0x14
0043afcc: mov          r0, r4
0043afce: add          r2, r3
0043afd0: movs         r3, #0x14
0043afd2: bl           #0x55ae54
0043afd6: movs         r0, #0
0043afd8: pop.w        {r3, r4, fp, pc}
