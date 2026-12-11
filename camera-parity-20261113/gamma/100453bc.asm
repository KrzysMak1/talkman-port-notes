100453bc: push.w       {r4, r5, r6, r7, r8, sb, fp, lr}
100453c0: add.w        fp, sp, #0x18
100453c4: sub          sp, #0x48
100453c6: movw         r4, #0x60e0
100453ca: movt         r4, #0x1024
100453ce: mov          sb, r0
100453d0: mov.w        r0, #0x360
100453d4: ldr          r4, [r4]
100453d6: mov          r6, r3
100453d8: mov          r7, r2
100453da: mov          r8, r1
100453dc: blx          r4
100453de: cmp          r0, #0
100453e0: beq          #0x1004546c
100453e2: bl           #0x100452cc
100453e6: mov          r5, r0
100453e8: cmp          r5, #0
100453ea: beq          #0x1004546e
100453ec: ldr          r3, [r7, #4]
100453ee: movw         r4, #0xd0
100453f2: movt         r4, #0x102d
100453f6: add          r2, sp, #0x28
100453f8: str          r3, [sp, #0x24]
100453fa: movw         r3, #0xe4
100453fe: movt         r3, #0x102d
10045402: str          r4, [sp, #0x38]
10045404: ldr          r4, [r6, #4]
10045406: str          r3, [sp, #0x28]
10045408: ldr.w        r3, [r8, #4]
1004540c: str          r4, [sp, #0x3c]
1004540e: ldr          r4, [r6, #8]
10045410: str          r3, [sp, #0x2c]
10045412: movw         r3, #0x10c
10045416: movt         r3, #0x102d
1004541a: str          r4, [sp, #0x40]
1004541c: movw         r4, #0xf8
10045420: movt         r4, #0x102d
10045424: str          r3, [sp, #0x30]
10045426: ldr.w        r3, [sb, #4]
1004542a: add          r1, sp, #0x30
1004542c: str          r4, [sp, #0x20]
1004542e: str          r3, [sp, #0x34]
10045430: ldr          r3, [sp, #0x80]
10045432: str          r3, [sp, #0x1c]
10045434: ldr          r3, [sp, #0x78]
10045436: str          r3, [sp, #0x14]
10045438: ldr          r3, [sp, #0x74]
1004543a: str          r3, [sp, #0x10]
1004543c: ldr          r3, [sp, #0x70]
1004543e: str          r3, [sp, #0xc]
10045440: ldr          r3, [sp, #0x6c]
10045442: str          r3, [sp, #8]
10045444: ldr          r3, [sp, #0x68]
10045446: str          r3, [sp, #4]
10045448: add          r3, sp, #0x38
1004544a: str          r3, [sp]
1004544c: add          r3, sp, #0x20
1004544e: bl           #0x100456a0
10045452: cbz          r0, #0x1004546e
10045454: ldr          r3, [r5]
10045456: movs         r1, #0
10045458: mov          r0, r5
1004545a: ldr          r3, [r3]
1004545c: blx          r3
1004545e: movw         r3, #0x6010
10045462: movt         r3, #0x1024
10045466: mov          r0, r5
10045468: ldr          r3, [r3]
1004546a: blx          r3
1004546c: movs         r5, #0
1004546e: movw         r0, #0x120
10045472: movt         r0, #0x102d
10045476: mov          r1, r5
10045478: bl           #0x1003fda0
1004547c: movw         r3, #0xcc40
10045480: movt         r3, #0x1024
10045484: mov          r0, r5
10045486: str.w        r3, [sb]
1004548a: str.w        r3, [r8]
1004548e: str          r3, [r7]
10045490: str          r3, [r6]
10045492: add          sp, #0x48
10045494: pop.w        {r4, r5, r6, r7, r8, sb, fp, pc}
