    addi x1, x0, 64
    csrrw x0, mtvec, x1
    .word 0xffffffff

    .org 0x40
    csrrs x2, mepc, x0
    csrrs x3, mcause, x0
    csrrs x4, mtval, x0
    csrrs x5, mstatus, x0
    addi x6, x0, 1
