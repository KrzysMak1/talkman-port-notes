0041e984: push.w       {r0, r1, r2, r3, r4, r5, fp, lr}
0041e988: add.w        fp, sp, #0x18
0041e98c: ldr          r4, [pc, #0x3c] ; 0x167ac
0041e98e: mov          r5, r2
0041e990: ldr          r0, [r0, r4]
0041e992: cbnz         r0, #0x41e998
0041e994: movs         r0, #0xd
0041e996: b            #0x41e9be
0041e998: movs         r2, #0
0041e99a: str          r2, [sp, #8]
0041e99c: mov          r2, r1
0041e99e: str          r3, [sp]
0041e9a0: movs         r1, #1
0041e9a2: add          r3, sp, #8
0041e9a4: bl           #0x4216a0
0041e9a8: mov          r2, r0
0041e9aa: cbz          r2, #0x41e9b8
0041e9ac: ldr          r1, [pc, #0x18] ; 0x56fb14 m_pIcarosDmftDriver->GetInitParameters_Phase2 returned %d
0041e9ae: ldr          r0, [pc, #0x14] ; 0x5e0080
0041e9b0: bl           #0x426700
0041e9b4: movs         r0, #1
0041e9b6: b            #0x41e9be
0041e9b8: ldr          r3, [sp, #8]
0041e9ba: movs         r0, #0
0041e9bc: str          r3, [r5]
0041e9be: add          sp, #0x10
0041e9c0: pop.w        {r4, r5, fp, pc}
