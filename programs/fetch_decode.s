    addi x1, x0, 5
    addi x2, x1, 3
    add x3, x1, x2
    sub x4, x3, x1
    addi x5, x0, -1
    addi x6, x0, -2048
    sw x2, -2048(x1)
    beq x1, x2, -4096
    lui x7, 0xfffff
    jal x8, -1048576
    .word 0x40001013
    .word 0x20005013
