101e2714: push.w       {r3, r4, r5, r6, r7, r8, fp, lr}
101e2718: add.w        fp, sp, #0x18
101e271c: ldr          r7, [pc, #0x1d4] ; 0x10100003 GDh
101e271e: mov          r4, r2
101e2720: mov          r5, r3
101e2722: cmp          r4, r7
101e2724: mov          r8, r1
101e2726: bhi          #0x101e27fc
101e2728: beq          #0x101e27d0
101e272a: ldr          r7, [pc, #0x1c4] ; 0x1100002
101e272c: cmp          r4, r7
101e272e: bhi          #0x101e2794
101e2730: beq          #0x101e2766
101e2732: ldr          r7, [pc, #0x1b8] ; 0x1100001
101e2734: cmp          r4, r7
101e2736: bne          #0x101e280e
101e2738: movw         r3, #0x60e0
101e273c: movt         r3, #0x1024
101e2740: movs         r0, #0x20
101e2742: ldr          r3, [r3]
101e2744: blx          r3
101e2746: mov          r6, r0
101e2748: cmp          r6, #0
101e274a: beq.w        #0x101e28d2
101e274e: movs         r3, #0
101e2750: strd         r3, r3, [r6, #4]
101e2754: strd         r3, r3, [r6, #0x10]
101e2758: strd         r3, r3, [r6, #0x18]
101e275c: movw         r3, #0xc52c
101e2760: movt         r3, #0x102e
101e2764: b            #0x101e2896
101e2766: movw         r3, #0x60e0
101e276a: movt         r3, #0x1024
101e276e: movs         r0, #0x20
101e2770: ldr          r3, [r3]
101e2772: blx          r3
101e2774: mov          r6, r0
101e2776: cmp          r6, #0
101e2778: beq.w        #0x101e28d2
101e277c: movs         r3, #0
101e277e: strd         r3, r3, [r6, #4]
101e2782: strd         r3, r3, [r6, #0x10]
101e2786: strd         r3, r3, [r6, #0x18]
101e278a: movw         r3, #0xc508
101e278e: movt         r3, #0x102e
101e2792: b            #0x101e2896
101e2794: ldr          r3, [pc, #0x150] ; 0x10100001
101e2796: subs         r3, r4, r3
101e2798: cmp          r3, #1
101e279a: bhi          #0x101e280e
101e279c: movw         r3, #0x60e0
101e27a0: movt         r3, #0x1024
101e27a4: movs         r0, #0x20
101e27a6: ldr          r3, [r3]
101e27a8: blx          r3
101e27aa: mov          r6, r0
101e27ac: cmp          r6, #0
101e27ae: beq.w        #0x101e28d2
101e27b2: movs         r3, #0
101e27b4: movs         r2, #1
101e27b6: strb         r2, [r6, #0xc]
101e27b8: strd         r3, r3, [r6, #4]
101e27bc: strd         r3, r3, [r6, #0x10]
101e27c0: strd         r3, r3, [r6, #0x18]
101e27c4: movw         r3, #0xc4f0
101e27c8: movt         r3, #0x102e
101e27cc: mov          r2, r4
101e27ce: b            #0x101e289c
101e27d0: movw         r3, #0x60e0
101e27d4: movt         r3, #0x1024
101e27d8: movs         r0, #0x20
101e27da: ldr          r3, [r3]
101e27dc: blx          r3
101e27de: mov          r6, r0
101e27e0: cmp          r6, #0
101e27e2: beq          #0x101e28d2
101e27e4: movs         r3, #0
101e27e6: strd         r3, r3, [r6, #4]
101e27ea: strd         r3, r3, [r6, #0x10]
101e27ee: strd         r3, r3, [r6, #0x18]
101e27f2: movw         r3, #0xc520
101e27f6: movt         r3, #0x102e
101e27fa: b            #0x101e2896
101e27fc: ldr          r7, [pc, #0xe4] ; 0x10100004 Dh
101e27fe: cmp          r4, r7
101e2800: beq          #0x101e286e
101e2802: ldr          r7, [pc, #0xdc] ; 0x10100005 h
101e2804: cmp          r4, r7
101e2806: beq          #0x101e2844
101e2808: ldr          r7, [pc, #0xd0] ; 0x10100006
101e280a: cmp          r4, r7
101e280c: beq          #0x101e2818
101e280e: mvn          r4, #0x106
101e2812: mov          r0, r4
101e2814: pop.w        {r3, r4, r5, r6, r7, r8, fp, pc}
101e2818: movw         r3, #0x60e0
101e281c: movt         r3, #0x1024
101e2820: movs         r0, #0x20
101e2822: ldr          r3, [r3]
101e2824: blx          r3
101e2826: mov          r6, r0
101e2828: cmp          r6, #0
101e282a: beq          #0x101e28d2
101e282c: movs         r3, #0
101e282e: strd         r3, r3, [r6, #4]
101e2832: strd         r3, r3, [r6, #0x10]
101e2836: strd         r3, r3, [r6, #0x18]
101e283a: movw         r3, #0xc4fc
101e283e: movt         r3, #0x102e
101e2842: b            #0x101e2896
101e2844: movw         r3, #0x60e0
101e2848: movt         r3, #0x1024
101e284c: movs         r0, #0x20
101e284e: ldr          r3, [r3]
101e2850: blx          r3
101e2852: mov          r6, r0
101e2854: cbz          r6, #0x101e28d2
101e2856: movs         r3, #0
101e2858: strd         r3, r3, [r6, #4]
101e285c: strd         r3, r3, [r6, #0x10]
101e2860: strd         r3, r3, [r6, #0x18]
101e2864: movw         r3, #0xc514
101e2868: movt         r3, #0x102e
101e286c: b            #0x101e2896
101e286e: movw         r3, #0x60e0
101e2872: movt         r3, #0x1024
101e2876: movs         r0, #0x20
101e2878: ldr          r3, [r3]
101e287a: blx          r3
101e287c: mov          r6, r0
101e287e: cbz          r6, #0x101e28d2
101e2880: movs         r3, #0
101e2882: strd         r3, r3, [r6, #4]
101e2886: strd         r3, r3, [r6, #0x10]
101e288a: strd         r3, r3, [r6, #0x18]
101e288e: movw         r3, #0xc4e4
101e2892: movt         r3, #0x102e
101e2896: movs         r2, #1
101e2898: strb         r2, [r6, #0xc]
101e289a: mov          r2, r7
101e289c: str          r3, [r6]
101e289e: ldr          r3, [r3]
101e28a0: mov          r1, r8
101e28a2: mov          r0, r6
101e28a4: blx          r3
101e28a6: mov          r4, r0
101e28a8: cbz          r4, #0x101e28c8
101e28aa: ldr          r3, [r6]
101e28ac: movs         r1, #0
101e28ae: mov          r0, r6
101e28b0: ldr          r3, [r3, #4]
101e28b2: blx          r3
101e28b4: movw         r3, #0x6010
101e28b8: movt         r3, #0x1024
101e28bc: mov          r0, r6
101e28be: ldr          r3, [r3]
101e28c0: blx          r3
101e28c2: mov          r0, r4
101e28c4: pop.w        {r3, r4, r5, r6, r7, r8, fp, pc}
101e28c8: movs         r4, #0
101e28ca: mov          r0, r4
101e28cc: str          r6, [r5]
101e28ce: pop.w        {r3, r4, r5, r6, r7, r8, fp, pc}
101e28d2: mvn          r4, #0x102
101e28d6: mov          r0, r4
101e28d8: pop.w        {r3, r4, r5, r6, r7, r8, fp, pc}
