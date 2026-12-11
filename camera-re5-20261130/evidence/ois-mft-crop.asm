10028284: mov      r2, sb
10028286: mov      r0, r3
10028288: ldr      r3, [r3]
1002828a: ldr      r3, [r3, #0x1c]
1002828c: blx      r3
1002828e: mov      r6, r0
10028290: cmp      r6, #0
10028292: bne.w    #0x100284ca
10028296: ldr      r3, [r7]
10028298: ldr      r4, [r7, #0x18]
1002829a: movw     r1, #0xd7e0
1002829e: movt     r1, #0x100d ; =100dd7e0 'DefaultResolution.Height'
100282a2: mov      r0, r3
100282a4: ldr      r3, [r3]
100282a6: mov      r2, r4
100282a8: ldr      r3, [r3, #0x1c]
100282aa: blx      r3
100282ac: mov      r6, r0
100282ae: cmp      r6, #0
100282b0: bne.w    #0x100284c4
100282b4: ldr      r3, [r7]
100282b6: ldr      r2, [r7, #0x10]
100282b8: movw     r1, #0xd7cc
100282bc: movt     r1, #0x100d ; =100dd7cc 'DefaultCrop.Width'
100282c0: mov      r0, r3
100282c2: ldr      r3, [r3]
100282c4: ldr      r3, [r3, #0x1c]
100282c6: blx      r3
100282c8: mov      r6, r0
100282ca: cmp      r6, #0
100282cc: bne.w    #0x100284be
100282d0: ldrd     r3, r2, [r7]
100282d4: movw     r1, #0xd80c
100282d8: movt     r1, #0x100d ; =100dd80c 'DefaultCrop.Height'
100282dc: mov      r0, r3
100282de: ldr      r3, [r3]
100282e0: ldr      r3, [r3, #0x1c]
100282e2: blx      r3
100282e4: mov      r6, r0
100282e6: cmp      r6, #0
100282e8: bne.w    #0x100284b8
100282ec: ldr      r3, [r7]
100282ee: movw     r1, #0xd7fc
100282f2: movt     r1, #0x100d ; =100dd7fc 'DefaultCrop.X'
100282f6: mov      r2, sl
100282f8: mov      r0, r3
100282fa: ldr      r3, [r3]
100282fc: ldr      r3, [r3, #0x1c]
100282fe: blx      r3
10028300: mov      r6, r0
10028302: cmp      r6, #0
10028304: bne.w    #0x100284b2
10028308: ldr      r3, [r7]
1002830a: ldr      r2, [r7, #0xc]
1002830c: movw     r1, #0xd860
10028310: movt     r1, #0x100d ; =100dd860 'DefaultCrop.Y'
10028314: mov      r0, r3
10028316: ldr      r3, [r3]
10028318: ldr      r3, [r3, #0x1c]
1002831a: blx      r3
1002831c: mov      r6, r0
1002831e: cmp      r6, #0
10028320: movw     r1, #0xffff
10028324: bne.w    #0x100284ac
10028328: mov.w    r3, #0x1a0
1002832c: movw     r2, #0xd820
10028330: movt     r2, #0x100d ; =100dd820 .rdata:100dd820
10028334: str      r3, [sp]
10028336: movw     r3, #0xd4f8
1002833a: movt     r3, #0x100d ; =100dd4f8 '..\\src\\CProcessor_MetaDataParser.cpp'
1002833e: movs     r0, #4
10028340: str      r4, [sp, #8]
