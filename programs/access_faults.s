    addi x1, x0, 64
    csrrw x0, mtvec, x1
    addi x2, x0, -4
    addi x3, x0, 7
    lw x3, 0(x2)
    sw x3, 0(x2)
    jalr x0, x2, 0

    .org 0x40
    csrrs x10, mcause, x0
    csrrs x11, mtval, x0
    csrrs x12, mepc, x0
    addi x13, x12, 0
    addi x12, x12, 4
    csrrw x0, mepc, x12
    mret
