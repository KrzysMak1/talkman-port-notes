004018f4: movw         ip, #4
004018f8: movt         ip, #0x60
004018fc: ldr          r3, [sp]
004018fe: ldr.w        ip, [ip]
00401902: sub.w        r3, sp, r3
00401906: cmp          r3, ip
00401908: bne          #0x40190e
0040190a: add          sp, #4
0040190c: bx           lr
0040190e: mov          r0, r3
