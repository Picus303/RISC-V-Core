    addi x1, x0, 64
    csrrw x0, mtvec, x1
    addi x4, x0, 8
    csrrs x0, mstatus, x4
    ecall
    csrrs x5, mstatus, x0
    addi x3, x0, 7

    .org 0x40
    csrrs x6, mstatus, x0
    csrrs x2, mepc, x0
    addi x2, x2, 4
    csrrw x0, mepc, x2
    mret
