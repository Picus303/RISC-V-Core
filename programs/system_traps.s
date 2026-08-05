    addi x1, x0, 64
    csrrw x0, mtvec, x1
    ecall

    .org 0x40
    bne x7, x0, cible_60
    csrrs x2, mepc, x0
    csrrs x3, mcause, x0
    csrrs x4, mtval, x0
    addi x7, x0, 1
    ebreak

    .org 0x60
cible_60:
    csrrs x5, mepc, x0
    csrrs x6, mcause, x0
    csrrs x8, mtval, x0
    addi x9, x0, 1
