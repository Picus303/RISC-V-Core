# Zbb. Les valeurs d'entrée sont choisies pour que les variantes signées et
# non signées d'une même opération donnent des résultats différents.

# x1 = 0x12345678, x2 = 0x0F0F0F0F, x30 = -1, x29 = 0x00FF0000
    lui  x1, 0x12345
    ori  x1, x1, 0x678
    lui  x2, 0x0F0F1
    addi x2, x2, -241
    addi x30, zero, -1
    lui  x29, 0x00FF0

    andn x3, x1, x2
    orn  x4, x1, x2
    xnor x5, x1, x2

    clz  x6, x1
    ctz  x7, x1
    cpop x8, x1

# x1 est positif et x30 vaut -1 : le signe départage les quatre formes.
    max  x9, x1, x30
    maxu x10, x1, x30
    min  x11, x1, x30
    minu x12, x1, x30

    sext.b x13, x1
    sext.h x14, x30
    zext.h x15, x30

    rol  x17, x1, x2
    ror  x18, x1, x2
    rori x19, x1, 8

    orc.b x20, x29
    rev8  x21, x1

    .word 0xffffffff
