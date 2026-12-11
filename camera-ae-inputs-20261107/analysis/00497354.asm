00497354: push.w       {r4, r5, fp, lr}
00497358: add.w        fp, sp, #8
0049735c: movw         r3, #0xa1ac
00497360: movt         r3, #0x5e
00497364: mov          r4, r0
00497366: ldr.w        r0, [r0, #0x198]
0049736a: str          r3, [r4]
0049736c: cbz          r0, #0x49737e
0049736e: movw         r3, #0x2148
00497372: movt         r3, #0x5a
00497376: ldr.w        r1, [pc, #0x43c]
0049737a: ldr          r3, [r3]
0049737c: blx          r3
0049737e: ldr.w        r0, [r4, #0x19c]
00497382: movs         r5, #0
00497384: str.w        r5, [r4, #0x198]
00497388: cbz          r0, #0x49739a
0049738a: movw         r3, #0x2148
0049738e: movt         r3, #0x5a
00497392: ldr.w        r1, [pc, #0x420]
00497396: ldr          r3, [r3]
00497398: blx          r3
0049739a: ldr.w        r0, [r4, #0x1a0]
0049739e: str.w        r5, [r4, #0x19c]
004973a2: cbz          r0, #0x4973b4
004973a4: movw         r3, #0x2148
004973a8: movt         r3, #0x5a
004973ac: ldr.w        r1, [pc, #0x404]
004973b0: ldr          r3, [r3]
004973b2: blx          r3
004973b4: ldr.w        r0, [r4, #0x1c8]
004973b8: str.w        r5, [r4, #0x1a0]
004973bc: cbz          r0, #0x4973cc
004973be: movw         r3, #0x2148
004973c2: movt         r3, #0x5a
004973c6: ldr          r1, [pc, #0x3ec]
004973c8: ldr          r3, [r3]
004973ca: blx          r3
004973cc: ldr.w        r0, [r4, #0x1d0]
004973d0: str.w        r5, [r4, #0x1c8]
004973d4: cbz          r0, #0x4973e4
004973d6: movw         r3, #0x2148
004973da: movt         r3, #0x5a
004973de: ldr          r1, [pc, #0x3d4]
004973e0: ldr          r3, [r3]
004973e2: blx          r3
004973e4: ldr.w        r0, [r4, #0x1d4]
004973e8: str.w        r5, [r4, #0x1d0]
004973ec: cbz          r0, #0x4973fc
004973ee: movw         r3, #0x2148
004973f2: movt         r3, #0x5a
004973f6: ldr          r1, [pc, #0x3bc]
004973f8: ldr          r3, [r3]
004973fa: blx          r3
004973fc: ldr.w        r0, [r4, #0x1d8]
00497400: str.w        r5, [r4, #0x1d4]
00497404: cbz          r0, #0x497414
00497406: movw         r3, #0x2148
0049740a: movt         r3, #0x5a
0049740e: ldr          r1, [pc, #0x3a4]
00497410: ldr          r3, [r3]
00497412: blx          r3
00497414: ldr.w        r0, [r4, #0x1f0]
00497418: str.w        r5, [r4, #0x1d8]
0049741c: cbz          r0, #0x49742c
0049741e: movw         r3, #0x2148
00497422: movt         r3, #0x5a
00497426: ldr          r1, [pc, #0x38c]
00497428: ldr          r3, [r3]
0049742a: blx          r3
0049742c: ldr.w        r0, [r4, #0x2e0]
00497430: str.w        r5, [r4, #0x1f0]
00497434: cbz          r0, #0x497444
00497436: movw         r3, #0x2148
0049743a: movt         r3, #0x5a
0049743e: ldr          r1, [pc, #0x374]
00497440: ldr          r3, [r3]
00497442: blx          r3
00497444: ldr.w        r0, [r4, #0x2e4]
00497448: str.w        r5, [r4, #0x2e0]
0049744c: cbz          r0, #0x49745c
0049744e: movw         r3, #0x2148
00497452: movt         r3, #0x5a
00497456: ldr          r1, [pc, #0x35c]
00497458: ldr          r3, [r3]
0049745a: blx          r3
0049745c: ldr.w        r0, [r4, #0x2e8]
00497460: str.w        r5, [r4, #0x2e4]
00497464: cbz          r0, #0x497474
00497466: movw         r3, #0x2148
0049746a: movt         r3, #0x5a
0049746e: ldr          r1, [pc, #0x344]
00497470: ldr          r3, [r3]
00497472: blx          r3
00497474: ldr.w        r0, [r4, #0xa8]
00497478: str.w        r5, [r4, #0x2e8]
0049747c: cbz          r0, #0x49748c
0049747e: movw         r3, #0x2148
00497482: movt         r3, #0x5a
00497486: ldr          r1, [pc, #0x32c]
00497488: ldr          r3, [r3]
0049748a: blx          r3
0049748c: ldr.w        r0, [r4, #0x36c]
00497490: str.w        r5, [r4, #0xa8]
00497494: cbz          r0, #0x4974a4
00497496: movw         r3, #0x2148
0049749a: movt         r3, #0x5a
0049749e: ldr          r1, [pc, #0x314]
004974a0: ldr          r3, [r3]
004974a2: blx          r3
004974a4: ldr.w        r0, [r4, #0x378]
004974a8: str.w        r5, [r4, #0x36c]
004974ac: cbz          r0, #0x4974bc
004974ae: movw         r3, #0x2148
004974b2: movt         r3, #0x5a
004974b6: ldr          r1, [pc, #0x2fc]
004974b8: ldr          r3, [r3]
004974ba: blx          r3
004974bc: ldr.w        r0, [r4, #0x370]
004974c0: str.w        r5, [r4, #0x378]
004974c4: cbz          r0, #0x4974d4
004974c6: movw         r3, #0x2148
004974ca: movt         r3, #0x5a
004974ce: ldr          r1, [pc, #0x2e4]
004974d0: ldr          r3, [r3]
004974d2: blx          r3
004974d4: ldr.w        r0, [r4, #0x374]
004974d8: str.w        r5, [r4, #0x370]
004974dc: cbz          r0, #0x4974ec
004974de: movw         r3, #0x2148
004974e2: movt         r3, #0x5a
004974e6: ldr          r1, [pc, #0x2cc]
004974e8: ldr          r3, [r3]
004974ea: blx          r3
004974ec: ldr.w        r0, [r4, #0x37c]
004974f0: str.w        r5, [r4, #0x374]
004974f4: cbz          r0, #0x497504
004974f6: movw         r3, #0x2148
004974fa: movt         r3, #0x5a
004974fe: ldr          r1, [pc, #0x2b4]
00497500: ldr          r3, [r3]
00497502: blx          r3
00497504: ldr.w        r0, [r4, #0x380]
00497508: str.w        r5, [r4, #0x37c]
0049750c: cbz          r0, #0x49751c
0049750e: movw         r3, #0x2148
00497512: movt         r3, #0x5a
00497516: ldr          r1, [pc, #0x29c]
00497518: ldr          r3, [r3]
0049751a: blx          r3
0049751c: ldr.w        r0, [r4, #0x3c4]
00497520: str.w        r5, [r4, #0x380]
00497524: cbz          r0, #0x497534
00497526: movw         r3, #0x2148
0049752a: movt         r3, #0x5a
0049752e: ldr          r1, [pc, #0x284]
00497530: ldr          r3, [r3]
00497532: blx          r3
00497534: ldr.w        r0, [r4, #0x3d0]
00497538: str.w        r5, [r4, #0x3c4]
0049753c: cbz          r0, #0x49754c
0049753e: movw         r3, #0x2148
00497542: movt         r3, #0x5a
00497546: ldr          r1, [pc, #0x26c]
00497548: ldr          r3, [r3]
0049754a: blx          r3
0049754c: ldr.w        r0, [r4, #0x3c8]
00497550: str.w        r5, [r4, #0x3d0]
00497554: cbz          r0, #0x497564
00497556: movw         r3, #0x2148
0049755a: movt         r3, #0x5a
0049755e: ldr          r1, [pc, #0x254]
00497560: ldr          r3, [r3]
00497562: blx          r3
00497564: ldr.w        r0, [r4, #0x3cc]
00497568: str.w        r5, [r4, #0x3c8]
0049756c: cbz          r0, #0x49757c
0049756e: movw         r3, #0x2148
00497572: movt         r3, #0x5a
00497576: ldr          r1, [pc, #0x23c]
00497578: ldr          r3, [r3]
0049757a: blx          r3
0049757c: ldr.w        r0, [r4, #0x3d4]
00497580: str.w        r5, [r4, #0x3cc]
00497584: cbz          r0, #0x497594
00497586: movw         r3, #0x2148
0049758a: movt         r3, #0x5a
0049758e: ldr          r1, [pc, #0x224]
00497590: ldr          r3, [r3]
00497592: blx          r3
00497594: ldr.w        r0, [r4, #0x3d8]
00497598: str.w        r5, [r4, #0x3d4]
0049759c: cbz          r0, #0x4975ac
0049759e: movw         r3, #0x2148
004975a2: movt         r3, #0x5a
004975a6: ldr          r1, [pc, #0x20c]
004975a8: ldr          r3, [r3]
004975aa: blx          r3
004975ac: ldr.w        r0, [r4, #0x3a8]
004975b0: str.w        r5, [r4, #0x3d8]
004975b4: cbz          r0, #0x4975c4
004975b6: movw         r3, #0x2148
004975ba: movt         r3, #0x5a
004975be: ldr          r1, [pc, #0x1f4]
004975c0: ldr          r3, [r3]
004975c2: blx          r3
004975c4: ldr.w        r0, [r4, #0x3ac]
004975c8: str.w        r5, [r4, #0x3a8]
004975cc: cbz          r0, #0x4975dc
004975ce: movw         r3, #0x2148
004975d2: movt         r3, #0x5a
004975d6: ldr          r1, [pc, #0x1dc]
004975d8: ldr          r3, [r3]
004975da: blx          r3
004975dc: ldr.w        r0, [r4, #0x3b4]
004975e0: str.w        r5, [r4, #0x3ac]
004975e4: cbz          r0, #0x4975f4
004975e6: movw         r3, #0x2148
004975ea: movt         r3, #0x5a
004975ee: ldr          r1, [pc, #0x1c4]
004975f0: ldr          r3, [r3]
004975f2: blx          r3
004975f4: ldr.w        r0, [r4, #0x3b8]
004975f8: str.w        r5, [r4, #0x3b4]
004975fc: cbz          r0, #0x49760c
004975fe: movw         r3, #0x2148
00497602: movt         r3, #0x5a
00497606: ldr          r1, [pc, #0x1ac]
00497608: ldr          r3, [r3]
0049760a: blx          r3
0049760c: ldr.w        r0, [r4, #0x2fc]
00497610: str.w        r5, [r4, #0x3b8]
00497614: cbz          r0, #0x497624
00497616: movw         r3, #0x2148
0049761a: movt         r3, #0x5a
0049761e: ldr          r1, [pc, #0x194]
00497620: ldr          r3, [r3]
00497622: blx          r3
00497624: ldr.w        r0, [r4, #0x304]
00497628: str.w        r5, [r4, #0x2fc]
0049762c: cbz          r0, #0x49763c
0049762e: movw         r3, #0x2148
00497632: movt         r3, #0x5a
00497636: ldr          r1, [pc, #0x17c]
00497638: ldr          r3, [r3]
0049763a: blx          r3
0049763c: ldr.w        r0, [r4, #0x308]
00497640: str.w        r5, [r4, #0x304]
00497644: cbz          r0, #0x497654
00497646: movw         r3, #0x2148
0049764a: movt         r3, #0x5a
0049764e: ldr          r1, [pc, #0x164]
00497650: ldr          r3, [r3]
00497652: blx          r3
00497654: ldr.w        r0, [r4, #0x30c]
00497658: str.w        r5, [r4, #0x308]
0049765c: cbz          r0, #0x49766c
0049765e: movw         r3, #0x2148
00497662: movt         r3, #0x5a
00497666: ldr          r1, [pc, #0x14c]
00497668: ldr          r3, [r3]
0049766a: blx          r3
0049766c: ldr.w        r0, [r4, #0x310]
00497670: str.w        r5, [r4, #0x30c]
00497674: cbz          r0, #0x497684
00497676: movw         r3, #0x2148
0049767a: movt         r3, #0x5a
0049767e: ldr          r1, [pc, #0x134]
00497680: ldr          r3, [r3]
00497682: blx          r3
00497684: ldr.w        r0, [r4, #0x314]
00497688: str.w        r5, [r4, #0x310]
0049768c: cbz          r0, #0x49769c
0049768e: movw         r3, #0x2148
00497692: movt         r3, #0x5a
00497696: ldr          r1, [pc, #0x11c]
00497698: ldr          r3, [r3]
0049769a: blx          r3
0049769c: ldr.w        r0, [r4, #0x318]
004976a0: str.w        r5, [r4, #0x314]
004976a4: cbz          r0, #0x4976b4
004976a6: movw         r3, #0x2148
004976aa: movt         r3, #0x5a
004976ae: ldr          r1, [pc, #0x104]
004976b0: ldr          r3, [r3]
004976b2: blx          r3
004976b4: ldr.w        r0, [r4, #0x31c]
004976b8: str.w        r5, [r4, #0x318]
004976bc: cbz          r0, #0x4976cc
004976be: movw         r3, #0x2148
004976c2: movt         r3, #0x5a
004976c6: ldr          r1, [pc, #0xec]
004976c8: ldr          r3, [r3]
004976ca: blx          r3
004976cc: ldr.w        r0, [r4, #0x320]
004976d0: str.w        r5, [r4, #0x31c]
004976d4: cbz          r0, #0x4976e4
004976d6: movw         r3, #0x2148
004976da: movt         r3, #0x5a
004976de: ldr          r1, [pc, #0xd4]
004976e0: ldr          r3, [r3]
004976e2: blx          r3
004976e4: ldr.w        r0, [r4, #0x324]
004976e8: str.w        r5, [r4, #0x320]
004976ec: cbz          r0, #0x4976fc
004976ee: movw         r3, #0x2148
004976f2: movt         r3, #0x5a
004976f6: ldr          r1, [pc, #0xbc]
004976f8: ldr          r3, [r3]
004976fa: blx          r3
004976fc: ldr.w        r0, [r4, #0x328]
00497700: str.w        r5, [r4, #0x324]
00497704: cbz          r0, #0x497714
00497706: movw         r3, #0x2148
0049770a: movt         r3, #0x5a
0049770e: ldr          r1, [pc, #0xa4]
00497710: ldr          r3, [r3]
00497712: blx          r3
00497714: ldr.w        r0, [r4, #0x32c]
00497718: str.w        r5, [r4, #0x328]
0049771c: cbz          r0, #0x49772c
0049771e: movw         r3, #0x2148
00497722: movt         r3, #0x5a
00497726: ldr          r1, [pc, #0x8c]
00497728: ldr          r3, [r3]
0049772a: blx          r3
0049772c: ldr.w        r0, [r4, #0x330]
00497730: str.w        r5, [r4, #0x32c]
00497734: cbz          r0, #0x497744
00497736: movw         r3, #0x2148
0049773a: movt         r3, #0x5a
0049773e: ldr          r1, [pc, #0x74]
00497740: ldr          r3, [r3]
00497742: blx          r3
00497744: ldr.w        r0, [r4, #0x334]
00497748: str.w        r5, [r4, #0x330]
0049774c: cbz          r0, #0x49775c
0049774e: movw         r3, #0x2148
00497752: movt         r3, #0x5a
00497756: ldr          r1, [pc, #0x5c]
00497758: ldr          r3, [r3]
0049775a: blx          r3
0049775c: ldr.w        r0, [r4, #0x338]
00497760: str.w        r5, [r4, #0x334]
00497764: cbz          r0, #0x497774
00497766: movw         r3, #0x2148
0049776a: movt         r3, #0x5a
0049776e: ldr          r1, [pc, #0x44]
00497770: ldr          r3, [r3]
00497772: blx          r3
00497774: ldr.w        r0, [r4, #0x33c]
00497778: str.w        r5, [r4, #0x338]
0049777c: cbz          r0, #0x49778c
0049777e: movw         r3, #0x2148
00497782: movt         r3, #0x5a
00497786: ldr          r1, [pc, #0x2c]
00497788: ldr          r3, [r3]
0049778a: blx          r3
0049778c: ldr.w        r0, [r4, #0x344]
00497790: str.w        r5, [r4, #0x33c]
00497794: cbz          r0, #0x4977a4
00497796: movw         r3, #0x2148
0049779a: movt         r3, #0x5a
0049779e: ldr          r1, [pc, #0x14]
004977a0: ldr          r3, [r3]
004977a2: blx          r3
004977a4: str.w        r5, [r4, #0x344]
004977a8: add.w        r0, r4, #0x3dc
004977ac: pop.w        {r4, r5, fp, lr}
004977b0: b.w          #0x496984
