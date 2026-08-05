# Zba : décalage court suivi d'une addition, l'opération d'adressage indexé.
    addi x1, zero, 5
    addi x2, zero, 100

    sh1add x3, x1, x2
    sh2add x4, x1, x2
    sh3add x5, x1, x2

    .word 0xffffffff
