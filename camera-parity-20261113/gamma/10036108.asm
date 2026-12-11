10036108: sub          sp, #4
1003610a: movw         ip, #0x9000
1003610e: movt         ip, #0x1030
10036112: ldr.w        ip, [ip]
10036116: sub.w        ip, sp, ip
1003611a: str.w        ip, [sp]
1003611e: bx           lr
