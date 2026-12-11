000295a0: push.w       {r4, r5, r6, r7, r8, sb, sl, fp, lr}
000295a4: sub          sp, #0x84
000295a6: ldr          r0, [pc, #0x250]
000295a8: ldr          r1, [pc, #0x250]
000295aa: add          r0, pc
000295ac: ldr          r2, [pc, #0x250]
000295ae: ldr          r3, [pc, #0x254]
000295b0: add          r1, pc
000295b2: ldr          r0, [r0]
000295b4: add          r2, pc
000295b6: add          r3, pc
000295b8: ldr          r0, [r0]
000295ba: str          r0, [sp, #0x80]
000295bc: movs         r0, #3
000295be: blx          #0x6d98 ; __android_log_print
000295c2: movs         r0, #1
000295c4: strb.w       r0, [sp, #7]
000295c8: movw         r0, #0x9854
000295cc: blx          #0x6d5c ; malloc
000295d0: mov          r4, r0
000295d2: movs         r5, #0
000295d4: cmp          r4, #0
000295d6: beq.w        #0x297de
000295da: mov          r0, r4
000295dc: movw         r1, #0x9854
000295e0: blx          #0x71f4 ; __aeabi_memclr4
000295e4: movw         r0, #0x8524
000295e8: mov.w        r1, #0x100
000295ec: str          r1, [r4, r0]
000295ee: mov          r0, r4
000295f0: blx          #0x7b0c ; ais_aec_led_init
000295f4: ldr          r0, [pc, #0x210]
000295f6: movs         r1, #1
000295f8: add          r0, pc
000295fa: ldr          r0, [r0]
000295fc: str          r5, [r0]
000295fe: movw         r0, #0xf82c
00029602: blx          #0x75a8 ; calloc
00029606: movw         r1, #0x8da8
0002960a: add.w        sb, r4, r1
0002960e: movw         r5, #0x8df8
00029612: cmp          r0, #0
00029614: str          r0, [r4, r5]
00029616: beq          #0x2967e
00029618: mov.w        r0, #0x6080
0002961c: movs         r1, #1
0002961e: movs         r6, #1
00029620: blx          #0x75a8 ; calloc
00029624: movw         r1, #0x9618
00029628: cmp          r0, #0
0002962a: str          r0, [r4, r1]
0002962c: beq          #0x2968c
0002962e: movw         r1, #0x4c54
00029632: strh         r1, [r0]
00029634: movs         r1, #0x18
00029636: strh         r6, [r0, #2]
00029638: strh         r1, [r0, #4]
0002963a: movw         r0, #0x7fd0
0002963e: blx          #0x6d5c ; malloc
00029642: movw         r1, #0x8dfc
00029646: cmp          r0, #0
00029648: str          r0, [r4, r1]
0002964a: beq          #0x296ac
0002964c: movw         r1, #0x7fd0
00029650: blx          #0x6fa8 ; __aeabi_memclr
00029654: movs         r1, #0
00029656: movw         r0, #0x9808
0002965a: movt         r1, #0xbf80
0002965e: str          r1, [r4, r0]
00029660: movw         r0, #0x9824
00029664: movw         r1, #0x3ff
00029668: strh         r1, [r4, r0]
0002966a: movw         r0, #0x966c
0002966e: mov.w        r1, #0x1000
00029672: str          r1, [r4, r0]
00029674: movw         r0, #0x8640
00029678: movs         r1, #0
0002967a: str          r1, [r4, r0]
0002967c: b            #0x296be
0002967e: ldr          r1, [pc, #0x1a4]
00029680: ldr          r2, [pc, #0x1a4]
00029682: ldr          r3, [pc, #0x1a8]
00029684: add          r1, pc
00029686: add          r2, pc
00029688: add          r3, pc
0002968a: b            #0x296b8
0002968c: ldr          r1, [pc, #0x188]
0002968e: movs         r0, #6
00029690: ldr          r2, [pc, #0x188]
00029692: add          r5, r4
00029694: ldr          r3, [pc, #0x188]
00029696: add          r1, pc
00029698: add          r2, pc
0002969a: add          r3, pc
0002969c: blx          #0x6d98 ; __android_log_print
000296a0: ldr          r0, [r5]
000296a2: blx          #0x6e28 ; free
000296a6: movs         r0, #0
000296a8: str          r0, [r5]
000296aa: b            #0x296be
000296ac: ldr          r1, [pc, #0x15c]
000296ae: ldr          r2, [pc, #0x160]
000296b0: ldr          r3, [pc, #0x160]
000296b2: add          r1, pc
000296b4: add          r2, pc
000296b6: add          r3, pc
000296b8: movs         r0, #6
000296ba: blx          #0x6d98 ; __android_log_print
000296be: ldr          r0, [pc, #0x170]
000296c0: ldr          r1, [pc, #0x170]
000296c2: add          r0, pc
000296c4: add          r1, pc
000296c6: ldr          r0, [r0]
000296c8: ldr          r2, [r1]
000296ca: ldr          r1, [r0]
000296cc: ldr          r0, [r2]
000296ce: cbnz         r0, #0x2972a
000296d0: cbnz         r1, #0x2972a
000296d2: ldr          r0, [pc, #0x164]
000296d4: ldr          r1, [pc, #0x164]
000296d6: add          r0, pc
000296d8: ldr          r2, [pc, #0x164]
000296da: ldr          r3, [pc, #0x168]
000296dc: add          r1, pc
000296de: ldr          r5, [r0]
000296e0: add          r2, pc
000296e2: add          r3, pc
000296e4: ldr          r0, [r5]
000296e6: str          r0, [sp]
000296e8: movs         r0, #3
000296ea: blx          #0x6d98 ; __android_log_print
000296ee: add          r0, sp, #0x24
000296f0: movs         r7, #0
000296f2: strd         r7, r7, [sp, #0x24]
000296f6: strd         r7, r5, [sp, #0x2c]
000296fa: movw         r5, #0x8dc8
000296fe: str          r7, [sp, #0x34]
00029700: add.w        fp, r4, r5
00029704: str.w        fp, [sp, #0x38]
00029708: blx          #0x7a1c ; ais_adapter_cmd
0002970c: ldr          r0, [pc, #0x138]
0002970e: ldr          r1, [pc, #0x13c]
00029710: add          r0, pc
00029712: ldrb.w       r2, [sp, #0x3c]
00029716: add          r1, pc
00029718: ldr          r3, [r4, r5]
0002971a: ldr          r0, [r0]
0002971c: ldr          r1, [r1]
0002971e: cmp          r2, #0
00029720: str          r3, [r0]
00029722: ldr          r1, [r1]
00029724: it           eq
00029726: moveq        r7, #1
00029728: b            #0x29736
0002972a: movw         r2, #0x8dc8
0002972e: add.w        fp, r4, r2
00029732: movs         r7, #1
00029734: str          r0, [r4, r2]
00029736: ldr          r0, [pc, #0x118]
00029738: add          r6, sp, #0x24
0002973a: ldr.w        r8, [pc, #0x11c]
0002973e: adds         r1, #1
00029740: add          r0, pc
00029742: add          r8, pc
00029744: ldr          r2, [r0]
00029746: ldr          r0, [pc, #0x10c]
00029748: add          r0, pc
0002974a: str          r1, [r2]
0002974c: mov          r1, r6
0002974e: mov          r2, r8
00029750: blx          #0x6e10 ; property_get
00029754: mov          r0, r6
00029756: blx          #0x6e1c ; atoi
0002975a: ldr.w        sl, [pc, #0x100]
0002975e: uxtb         r5, r0
00029760: ldr          r2, [pc, #0xfc]
00029762: movs         r0, #3
00029764: add          sl, pc
00029766: mov          r3, r5
00029768: add          r2, pc
0002976a: mov          r1, sl
0002976c: blx          #0x6d98 ; __android_log_print
00029770: ldr          r0, [pc, #0xf0]
00029772: cmp          r5, #0
00029774: it           ne
00029776: movne        r5, #1
00029778: movw         r1, #0x968c
0002977c: add          r0, pc
0002977e: strb         r5, [r4, r1]
00029780: mov          r1, r6
00029782: mov          r2, r8
00029784: blx          #0x6e10 ; property_get
00029788: mov          r0, r6
0002978a: blx          #0x6e1c ; atoi
0002978e: ldr          r2, [pc, #0xd8]
00029790: uxtb         r3, r0
00029792: strb.w       r0, [sp, #7]
00029796: movs         r0, #3
00029798: add          r2, pc
0002979a: mov          r1, sl
0002979c: blx          #0x6d98 ; __android_log_print
000297a0: ldr.w        r0, [fp]
000297a4: movs         r5, #0
000297a6: str          r0, [sp, #8]
000297a8: movs         r0, #0x17
000297aa: str          r0, [sp, #0xc]
000297ac: add.w        r0, sp, #7
000297b0: str          r5, [sp, #0x10]
000297b2: strd         r0, r5, [sp, #0x14]
000297b6: add          r0, sp, #8
000297b8: str          r5, [sp, #0x1c]
000297ba: blx          #0x7a1c ; ais_adapter_cmd
000297be: ldr          r0, [pc, #0xac]
000297c0: cmp          r7, #1
000297c2: add          r0, pc
000297c4: ldr          r0, [r0]
000297c6: str.w        sb, [r0]
000297ca: bne          #0x297d8
000297cc: ldr.w        r0, [fp]
000297d0: bl           #0x29874
000297d4: mov          r5, r4
000297d6: b            #0x297de
000297d8: movw         r0, #0x9620
000297dc: str          r5, [r4, r0]
000297de: ldr          r0, [pc, #0x90]
000297e0: ldr          r1, [sp, #0x80]
000297e2: add          r0, pc
000297e4: ldr          r0, [r0]
000297e6: ldr          r0, [r0]
000297e8: subs         r0, r0, r1
000297ea: ittt         eq
000297ec: moveq        r0, r5
000297ee: addeq        sp, #0x84
000297f0: popeq.w      {r4, r5, r6, r7, r8, sb, sl, fp, pc}
000297f4: blx          #0x6e34 ; __stack_chk_fail
000297f8: str          r2, [r7, #0x48]
000297fa: movs         r1, r0
000297fc: str          r4, [r1, #0x70]
000297fe: movs         r0, r0
00029800: movs         r7, #0x25
00029802: movs         r1, r0
00029804: movs         r7, #0x28
00029806: movs         r1, r0
00029808: str          r0, [r1, #0x4c]
0002980a: movs         r1, r0
0002980c: str          r2, [r1, #0x60]
0002980e: movs         r0, r0
00029810: cmp          r6, #0x95
00029812: movs         r1, r0
00029814: cmp          r6, #0x50
00029816: movs         r1, r0
00029818: str          r6, [r4, #0x60]
0002981a: movs         r0, r0
0002981c: cmp          r6, #0x84
0002981e: movs         r1, r0
00029820: cmp          r6, #0x6c
00029822: movs         r1, r0
00029824: str          r0, [r7, #0x60]
00029826: movs         r0, r0
00029828: cmp          r6, #0x62
0002982a: movs         r1, r0
0002982c: cmp          r6, #0x7e
0002982e: movs         r1, r0
00029830: str          r6, [r2, #0x40]
00029832: movs         r1, r0
00029834: str          r0, [r5, #0x3c]
00029836: movs         r1, r0
00029838: str          r2, [r2, #0x3c]
0002983a: movs         r1, r0
0002983c: str          r0, [r4, #0x5c]
0002983e: movs         r0, r0
00029840: subs         r7, r4, #0
00029842: movs         r1, r0
00029844: movs         r5, #0xfc
00029846: movs         r1, r0
00029848: str          r4, [r3, #0x38]
0002984a: movs         r1, r0
0002984c: str          r2, [r0, #0x3c]
0002984e: movs         r1, r0
00029850: str          r0, [r3, #0x38]
00029852: movs         r1, r0
00029854: movs         r5, #0x9f
00029856: movs         r1, r0
00029858: strh         r7, [r2, #4]
0002985a: movs         r0, r0
0002985c: str          r0, [r3, #0x54]
0002985e: movs         r0, r0
00029860: movs         r5, #0x91
00029862: movs         r1, r0
00029864: adds         r3, r4, #6
00029866: movs         r1, r0
00029868: adds         r7, r2, #6
0002986a: movs         r1, r0
0002986c: str          r2, [r3, #0x30]
0002986e: movs         r1, r0
00029870: str          r2, [r0, #0x28]
00029872: movs         r1, r0
00029874: push         {r4, lr}
00029876: sub          sp, #0x88
00029878: mov          r4, r0
0002987a: ldr          r0, [pc, #0xa0]
0002987c: movs         r2, #0
0002987e: add          r0, pc
00029880: ldr          r0, [r0]
00029882: ldr          r1, [r0]
00029884: ldr          r0, [pc, #0x98]
00029886: str          r1, [sp, #0x84]
00029888: movs         r1, #1
0002988a: str          r1, [sp, #8]
0002988c: add          r0, pc
0002988e: add          r1, sp, #0x28
00029890: blx          #0x6e10 ; property_get
00029894: cmp          r0, #1
00029896: blt          #0x298c2
00029898: add          r0, sp, #0x28
0002989a: blx          #0x6e1c ; atoi
0002989e: tst.w        r0, #3
000298a2: beq          #0x298c2
000298a4: ldr          r1, [pc, #0x7c]
000298a6: movs         r0, #2
000298a8: ldr          r2, [pc, #0x7c]
000298aa: ldr          r3, [pc, #0x80]
000298ac: add          r1, pc
000298ae: add          r2, pc
000298b0: str          r0, [sp, #8]
000298b2: add          r3, pc
000298b4: str          r0, [sp]
000298b6: movs         r0, #3
000298b8: blx          #0x6d98 ; __android_log_print
000298bc: ldr          r0, [sp, #8]
000298be: cmp          r0, #1
000298c0: bne          #0x298ee
000298c2: ldr          r0, [pc, #0x6c]
000298c4: add          r1, sp, #0x28
000298c6: movs         r2, #0
000298c8: add          r0, pc
000298ca: blx          #0x6e10 ; property_get
000298ce: cmp          r0, #1
000298d0: blt          #0x298ee
000298d2: add          r0, sp, #0x28
000298d4: blx          #0x6e1c ; atoi
000298d8: ldr          r1, [pc, #0x58]
000298da: ldr          r2, [pc, #0x5c]
000298dc: ldr          r3, [pc, #0x5c]
000298de: add          r1, pc
000298e0: add          r2, pc
000298e2: str          r0, [sp, #8]
000298e4: add          r3, pc
000298e6: str          r0, [sp]
000298e8: movs         r0, #3
000298ea: blx          #0x6d98 ; __android_log_print
000298ee: movs         r0, #5
000298f0: str          r4, [sp, #0xc]
000298f2: str          r0, [sp, #0x10]
000298f4: movs         r0, #0
000298f6: str          r0, [sp, #0x14]
000298f8: add          r1, sp, #8
000298fa: strd         r1, r0, [sp, #0x18]
000298fe: str          r0, [sp, #0x20]
00029900: add          r0, sp, #0xc
00029902: blx          #0x7a1c ; ais_adapter_cmd
00029906: ldr          r0, [pc, #0x38]
00029908: ldr          r1, [sp, #0x84]
0002990a: add          r0, pc
0002990c: ldr          r0, [r0]
0002990e: ldr          r0, [r0]
00029910: subs         r0, r0, r1
00029912: itt          eq
00029914: addeq        sp, #0x88
00029916: popeq        {r4, pc}
00029918: blx          #0x6e34 ; __stack_chk_fail
0002991c: str          r6, [r4, #0x1c]
0002991e: movs         r1, r0
00029920: subs         r4, r2, r6
00029922: movs         r1, r0
00029924: str          r0, [r2, #0x40]
00029926: movs         r0, r0
00029928: cmp          r4, #0xc6
0002992a: movs         r1, r0
0002992c: cmp          r4, #0xe7
0002992e: movs         r1, r0
00029930: cmp          r4, #0xe5
00029932: movs         r1, r0
00029934: str          r6, [r3, #0x3c]
00029936: movs         r0, r0
00029938: cmp          r4, #0xe9
0002993a: movs         r1, r0
0002993c: cmp          r4, #0xb5
0002993e: movs         r1, r0
00029940: str          r2, [r3, #0x14]
00029942: movs         r1, r0
00029944: push         {r4, lr}
00029946: ldr          r1, [pc, #0x30]
00029948: ldr          r2, [pc, #0x30]
0002994a: ldr.w        lr, [pc, #0x3c]
0002994e: add          r1, pc
00029950: add          r2, pc
00029952: ldr          r3, [pc, #0x2c]
00029954: ldr.w        ip, [pc, #0x2c]
00029958: add          lr, pc
0002995a: ldr          r4, [r1]
0002995c: add          r3, pc
0002995e: add          ip, pc
00029960: ldr.w        r1, [lr]
00029964: ldr          r2, [r2]
00029966: strd         r1, r4, [r0, #8]
0002996a: adds         r0, #0x10
0002996c: ldr          r3, [r3]
0002996e: ldr.w        ip, [ip]
00029972: stm.w        r0, {r2, r3, ip}
00029976: pop          {r4, pc}
00029978: str          r2, [r2, #0x18]
0002997a: movs         r1, r0
0002997c: str          r4, [r2, #0x18]
0002997e: movs         r1, r0
00029980: str          r4, [r1, #0x18]
00029982: movs         r1, r0
00029984: str          r6, [r1, #0x18]
00029986: movs         r1, r0
00029988: str          r0, [r3, #0x18]
0002998a: movs         r1, r0
