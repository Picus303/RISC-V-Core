    addi x1, x0, 4
    lui x2, 0xaabbd
    addi x2, x2, -803
    sb x2, 1(x1)
    sh x2, 6(x1)
    sw x2, 8(x1)
    lw x3, 0(x1)
    lw x4, 4(x1)
    lw x5, 8(x1)
    sh x2, 1(x1)
