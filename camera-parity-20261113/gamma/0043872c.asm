0043872c: push.w       {fp, lr}
00438730: mov          fp, sp
00438732: ldr          r3, [pc, #0x18] ; 0x14398
00438734: ldr          r3, [r0, r3]
00438736: cbnz         r3, #0x43873c
00438738: movs         r0, #0xd
0043873a: b            #0x438746
0043873c: mov          r0, r3
0043873e: ldr          r3, [r3]
00438740: ldr.w        r3, [r3, #0xc0]
00438744: blx          r3
00438746: pop.w        {fp, pc}
