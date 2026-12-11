00416300: mov      r2, r4
00416302: bl       #0x426700
00416306: cbnz     r4, #0x416356
00416308: movs     r3, #0
0041630a: str      r3, [sp, #8]
0041630c: ldr      r3, [r5, r6]
0041630e: add      r1, sp, #8
00416310: mov      r0, r3
00416312: ldr      r3, [r3]
00416314: ldr.w    r3, [r3, #0x538]
00416318: blx      r3
0041631a: mov      r4, r0
0041631c: cbz      r4, #0x416324
0041631e: ldr      r1, [pc, #0x50] ; =005699a8 'OnStartOfFrame::GetCameraOperationalMode() failed with result %d'
00416320: ldr      r0, [pc, #0x48] ; =005e08f4 .rdata:005e08f4
00416322: b        #0x416350
00416324: ldr      r3, [sp, #8]
00416326: cbnz     r3, #0x416356
00416328: movs     r1, #3
0041632a: mov      r0, r5
0041632c: bl       #0x419468
00416330: mov      r4, r0
00416332: cbz      r4, #0x41633a
00416334: ldr      r1, [pc, #0x30] ; =005699ec 'ConfigureLED() failed with result %d'
00416336: ldr      r0, [pc, #0x2c] ; =005e2a08 .rdata:005e2a08
00416338: b        #0x416350
0041633a: ldr      r3, [r5, r6]
0041633c: movs     r1, #3
0041633e: mov      r0, r3
00416340: ldr      r3, [r3]
00416342: ldr.w    r3, [r3, #0x270]
00416346: blx      r3
00416348: mov      r4, r0
0041634a: cbz      r4, #0x416356
0041634c: ldr      r1, [pc, #0x10] ; =00569a18 'CCameraEngine::OnStartOfFrame:m_pCameraSettings->SetPreflashState() failed with result %d'
0041634e: ldr      r0, [pc, #0xc] ; =005e2150 .rdata:005e2150
00416350: mov      r2, r4
00416352: bl       #0x426700
00416356: mov      r0, r4
00416358: pop.w    {r1, r2, r3, r4, r5, r6, fp, pc}
0041635c: movs     r1, #0x50
0041635e: lsls     r6, r3, #1
00416360: ldr      r2, [sp, #0x60]
00416362: lsls     r6, r2, #1
00416364: cmp      r2, #8
00416366: lsls     r6, r3, #1
00416368: ldr      r1, [sp, #0x3b0]
0041636a: lsls     r6, r2, #1
0041636c: lsrs     r4, r6, #3
0041636e: lsls     r6, r3, #1
00416370: ldr      r1, [sp, #0x2a0]
00416372: lsls     r6, r2, #1
00416374: cmp      r0, #0x44
00416376: lsls     r6, r3, #1
00416378: ldr      r1, [sp, #0x1c0]
0041637a: lsls     r6, r2, #1
0041637c: adds     r2, #0xdc
0041637e: lsls     r6, r3, #1
00416380: str      r4, [sp, #0x3e0]
00416382: lsls     r6, r2, #1
00416384: movs     r6, #0xb4
00416386: lsls     r6, r3, #1
00416388: ldr      r0, [sp, #0x30]
0041638a: lsls     r6, r2, #1
0041638c: push.w   {r0, r1, r2, r3, r4, r5, r6, r7, fp, lr}
00416390: add.w    fp, sp, #0x20
00416394: ldr      r3, [pc, #0x170] ; =000167ce 
00416396: mov      r5, r0
00416398: movs     r4, #0
0041639a: ldrb     r3, [r5, r3]
0041639c: cmp      r3, #0
0041639e: beq      #0x416498
004163a0: movw     r7, #0x2144
004163a4: ldr      r3, [r5, r7]
004163a6: add      r1, sp, #4
004163a8: mov      r0, r3
004163aa: ldr      r3, [r3]
004163ac: ldr.w    r3, [r3, #0x26c]
004163b0: blx      r3
004163b2: mov      r4, r0
004163b4: cbz      r4, #0x4163c2
004163b6: ldr      r1, [pc, #0x14c] ; =005690a4 'm_pCameraSettings->GetPreflashState() failed with result %d'
004163b8: ldr      r0, [pc, #0x144] ; =005e14f4 .rdata:005e14f4
004163ba: mov      r2, r4
004163bc: bl       #0x426700
