101e3228: push.w       {r4, r5, r6, r7, r8, fp, lr}
101e322c: add.w        fp, sp, #0x14
101e3230: sub          sp, #0x24
101e3232: mov          r7, r0
101e3234: ldr          r5, [r7, #0x34]
101e3236: movs         r6, #0
101e3238: mov          r8, r2
101e323a: mov          r4, r1
101e323c: cbz          r5, #0x101e3256
101e323e: movs         r1, #1
101e3240: mov          r0, r5
101e3242: bl           #0x100a7ef8
101e3246: cbz          r0, #0x101e3256
101e3248: ldrb.w       r3, [r5, #0x28]
101e324c: mov          r6, r5
101e324e: cbz          r3, #0x101e3256
101e3250: ldr          r3, [r5, #0x10]
101e3252: adds         r3, r3, #1
101e3254: str          r3, [r5, #0x10]
101e3256: movs         r5, #0
101e3258: cmp.w        r8, #-1
101e325c: bne          #0x101e32ec
101e325e: ldr          r3, [r4, #4]
101e3260: str          r3, [r7, #0x3c]
101e3262: ldr          r3, [r4, #8]
101e3264: str          r3, [r7, #0x40]
101e3266: ldrh         r3, [r4, #0xc]
101e3268: strh.w       r3, [r7, #0x44]
101e326c: ldrh         r3, [r4, #0xe]
101e326e: strh.w       r3, [r7, #0x46]
101e3272: ldrh         r3, [r4, #0x10]
101e3274: strh.w       r3, [r7, #0x48]
101e3278: ldrh         r3, [r4, #0x12]
101e327a: strh.w       r3, [r7, #0x4a]
101e327e: ldr          r3, [r4, #0x14]
101e3280: str          r3, [r7, #0x4c]
101e3282: ldr          r3, [r4, #0x18]
101e3284: str          r3, [r7, #0x50]
101e3286: ldr          r3, [r4, #0x1c]
101e3288: str          r3, [r7, #0x54]
101e328a: ldr          r3, [r4, #4]
101e328c: str          r3, [r7, #0x5c]
101e328e: ldr          r3, [r4, #8]
101e3290: str          r3, [r7, #0x60]
101e3292: ldrh         r3, [r4, #0xc]
101e3294: strh.w       r3, [r7, #0x64]
101e3298: ldrh         r3, [r4, #0xe]
101e329a: strh.w       r3, [r7, #0x66]
101e329e: ldrh         r3, [r4, #0x10]
101e32a0: strh.w       r3, [r7, #0x68]
101e32a4: ldrh         r3, [r4, #0x12]
101e32a6: strh.w       r3, [r7, #0x6a]
101e32aa: ldr          r3, [r4, #0x14]
101e32ac: str          r3, [r7, #0x6c]
101e32ae: ldr          r3, [r4, #0x18]
101e32b0: str          r3, [r7, #0x70]
101e32b2: ldr          r3, [r4, #0x1c]
101e32b4: str          r3, [r7, #0x74]
101e32b6: ldr          r3, [r4, #4]
101e32b8: str          r3, [r7, #0x7c]
101e32ba: ldr          r3, [r4, #8]
101e32bc: str.w        r3, [r7, #0x80]
101e32c0: ldrh         r3, [r4, #0xc]
101e32c2: strh.w       r3, [r7, #0x84]
101e32c6: ldrh         r3, [r4, #0xe]
101e32c8: strh.w       r3, [r7, #0x86]
101e32cc: ldrh         r3, [r4, #0x10]
101e32ce: strh.w       r3, [r7, #0x88]
101e32d2: ldrh         r3, [r4, #0x12]
101e32d4: strh.w       r3, [r7, #0x8a]
101e32d8: ldr          r3, [r4, #0x14]
101e32da: str.w        r3, [r7, #0x8c]
101e32de: ldr          r3, [r4, #0x18]
101e32e0: str.w        r3, [r7, #0x90]
101e32e4: ldr          r3, [r4, #0x1c]
101e32e6: str.w        r3, [r7, #0x94]
101e32ea: b            #0x101e3326
101e32ec: cmp.w        r8, #2
101e32f0: bhi          #0x101e3324
101e32f2: ldr          r3, [r4, #4]
101e32f4: add.w        r2, r7, r8, lsl #5
101e32f8: str          r3, [r2, #0x3c]
101e32fa: ldr          r3, [r4, #8]
101e32fc: str          r3, [r2, #0x40]
101e32fe: ldrh         r3, [r4, #0xc]
101e3300: strh.w       r3, [r2, #0x44]
101e3304: ldrh         r3, [r4, #0xe]
101e3306: strh.w       r3, [r2, #0x46]
101e330a: ldrh         r3, [r4, #0x10]
101e330c: strh.w       r3, [r2, #0x48]
101e3310: ldrh         r3, [r4, #0x12]
101e3312: strh.w       r3, [r2, #0x4a]
101e3316: ldr          r3, [r4, #0x14]
101e3318: str          r3, [r2, #0x4c]
101e331a: ldr          r3, [r4, #0x18]
101e331c: str          r3, [r2, #0x50]
101e331e: ldr          r3, [r4, #0x1c]
101e3320: str          r3, [r2, #0x54]
101e3322: b            #0x101e3326
101e3324: ldr          r5, [pc, #0x40] ; 0xfffffefa
101e3326: ldr          r0, [r7, #0x34]
101e3328: cbz          r0, #0x101e3352
101e332a: ldrb.w       r3, [r0, #0x28]
101e332e: cbz          r3, #0x101e3352
101e3330: movs         r3, #2
101e3332: str          r3, [sp, #0x14]
101e3334: movs         r3, #9
101e3336: str          r3, [sp, #0xc]
101e3338: movs         r3, #0x20
101e333a: str          r3, [sp, #4]
101e333c: movs         r3, #0xb
101e333e: str          r3, [sp]
101e3340: movs         r3, #3
101e3342: movs         r2, #0xb
101e3344: movs         r1, #1
101e3346: str          r5, [sp, #0x18]
101e3348: str.w        r8, [sp, #0x10]
101e334c: str          r4, [sp, #8]
101e334e: bl           #0x100a6ed8
101e3352: mov          r0, r5
101e3354: cbz          r6, #0x101e3362
101e3356: ldrb.w       r3, [r6, #0x28]
101e335a: cbz          r3, #0x101e3362
101e335c: ldr          r3, [r6, #0x10]
101e335e: subs         r3, r3, #1
101e3360: str          r3, [r6, #0x10]
101e3362: add          sp, #0x24
101e3364: pop.w        {r4, r5, r6, r7, r8, fp, pc}
