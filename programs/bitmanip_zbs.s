# Zbs : le bit désigné vient d'un registre ou d'un immédiat, l'opération est
# la même. La sémantique fine est couverte par le test de l'unité isolée ;
# ce programme vérifie le décodage et l'acheminement des huit instructions.

# x1 = 0x12345678, x2 = 4 (bit à un), x11 = 2 (bit à zéro)
    lui  x1, 0x12345
    ori  x1, x1, 0x678
    addi x2, zero, 4
    addi x11, zero, 2

    bclr  x3, x1, x2
    bclri x4, x1, 6
    bext  x5, x1, x2
    bexti x6, x1, 0
    binv  x7, x1, x11
    binvi x8, x1, 31
    bset  x9, x1, x11
    bseti x10, x1, 31

    .word 0xffffffff
