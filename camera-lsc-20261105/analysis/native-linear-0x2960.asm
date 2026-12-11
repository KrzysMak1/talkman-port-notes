2960: push         {r4, r5, r7, lr}
2962: sub          sp, #8
2964: mov          r4, r0
2966: cbz          r4, #0x29a6
2968: movw         r0, #0x103c
296c: blx          #0x105c
2970: mov          r5, r0
2972: cbz          r5, #0x29ba
2974: mov          r0, r5
2976: movw         r1, #0x103c
297a: blx          #0x10e0
297e: ldr          r0, [pc, #0x5c]
2980: movw         r1, #0x312c
2984: str          r5, [r4, r1]
2986: movs         r1, #0
2988: movs         r2, #2
298a: str          r1, [r4, #0x74]
298c: add          r0, pc
298e: strd         r2, r2, [r5, #0x3c8]
2992: movw         r2, #0x102c
2996: str          r0, [r5, r2]
2998: movw         r0, #0x1030
299c: movs         r4, #1
299e: str          r1, [r5, r0]
29a0: str.w        r1, [r5, #0x964]
29a4: b            #0x29d6
29a6: ldr          r1, [pc, #0x44]
29a8: movs         r4, #0
29aa: ldr          r2, [pc, #0x44]
29ac: movw         r0, #0x736
29b0: ldr          r3, [pc, #0x40]
29b2: add          r1, pc
29b4: add          r2, pc
29b6: add          r3, pc
29b8: b            #0x29cc
29ba: ldr          r1, [pc, #0x24]
29bc: movs         r4, #0
29be: ldr          r2, [pc, #0x24]
29c0: movw         r0, #0x73c
29c4: ldr          r3, [pc, #0x20]
29c6: add          r1, pc
29c8: add          r2, pc
29ca: add          r3, pc
29cc: strd         r0, r4, [sp]
29d0: movs         r0, #6
29d2: blx          #0xf54
29d6: mov          r0, r4
29d8: add          sp, #8
29da: pop          {r4, r5, r7, pc}
29dc: blxns        ip
29de: movs         r0, r0
29e0: adds         r2, r2, #3
29e2: movs         r0, r0
29e4: subs         r6, r2, #6
29e6: movs         r0, r0
29e8: movs         r2, #0x8e
29ea: movs         r0, r0
29ec: adds         r6, r4, #3
29ee: movs         r0, r0
29f0: movs         r2, #0x83
29f2: movs         r0, r0
29f4: movs         r2, #0xa2
29f6: movs         r0, r0
