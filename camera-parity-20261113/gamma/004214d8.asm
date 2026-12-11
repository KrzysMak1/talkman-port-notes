004214d8: push.w       {r4, r5, fp, lr}
004214dc: add.w        fp, sp, #8
004214e0: bl           #0x4018dc
004214e4: subw         sp, sp, #0x554
004214e8: add          r0, sp, #8
004214ea: mov          r5, r1
004214ec: bl           #0x43dbb4
004214f0: movs         r3, #0
004214f2: add          r0, sp, #0x214
004214f4: mov.w        r2, #0x13c
004214f8: movs         r1, #0
004214fa: str          r3, [sp, #0x210]
004214fc: bl           #0x401040
00421500: movs         r3, #0
00421502: add          r0, sp, #0x14
00421504: mov.w        r2, #0x1fc
00421508: movs         r1, #0
0042150a: str          r3, [sp, #0x10]
0042150c: bl           #0x401040
00421510: add          r0, sp, #0x354
00421512: add          r1, sp, #0x10
00421514: mov.w        r2, #0x200
00421518: bl           #0x4010e0
0042151c: ldr          r1, [pc, #0x78] ; 0x5e86dc
0042151e: movs         r3, #1
00421520: add          r0, sp, #8
00421522: str          r3, [sp, #0x350]
00421524: bl           #0x43dbdc
00421528: cbz          r0, #0x421558
0042152a: mov.w        r3, #0x140
0042152e: str          r3, [sp, #4]
00421530: ldr          r1, [pc, #0x60] ; 0x80090fdc
00421532: add          r3, sp, #0x210
00421534: str          r3, [sp]
00421536: mov.w        r3, #0x204
0042153a: add          r2, sp, #0x350
0042153c: add          r0, sp, #8
0042153e: bl           #0x43dc9c
00421542: mov          r4, r0
00421544: add          r0, sp, #8
00421546: bl           #0x43dc74
0042154a: cmp          r4, #0
0042154c: bge          #0x421574
0042154e: ldr          r1, [pc, #0x40] ; 0x577b58 IOCTL_BATT_MNGR_GENERIC_TEST_INFO failed, nt_status: %x
00421550: ldr          r0, [pc, #0x38] ; 0x5e86cc
00421552: mov          r2, r4
00421554: bl           #0x426700
00421558: mvn          r4, #0x106
0042155c: ldr          r1, [sp, #8]
0042155e: cbz          r1, #0x421566
00421560: movs         r0, #0
00421562: bl           #0x426a8c
00421566: mov          r0, r4
00421568: addw         sp, sp, #0x554
0042156c: bl           #0x4018f4
00421570: pop.w        {r4, r5, fp, pc}
00421574: ldr          r2, [sp, #0x240]
00421576: ldr          r1, [pc, #0x10] ; 0x577bac Battery rid: %u
00421578: ldr          r0, [pc, #8] ; 0x5e864c
0042157a: str          r2, [r5]
0042157c: bl           #0x426700
00421580: movs         r4, #0
00421582: b            #0x42155c
