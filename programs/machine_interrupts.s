    addi x4, x0, 0
    addi x5, x0, 0
    addi x1, x0, 64
    csrrw x0, mtvec, x1
    lui x2, 0x1
    srli x2, x2, 1
    addi x2, x2, 136
    csrrw x0, mie, x2
    addi x3, x0, 8
    csrrw x0, mstatus, x3
    addi x4, x4, 1
    addi x5, x5, 1

    .org 0x40
    csrrs x10, mepc, x0
    csrrs x11, mcause, x0
    csrrs x12, mtval, x0
    csrrs x13, mstatus, x0
    csrrs x14, mie, x0
    csrrs x15, mip, x0
    mret
