# Extension M vue depuis le cœur : les huit instructions, puis les deux cas
# que la spécification tabule au lieu de les piéger.

# x1 = -7, x2 = 3, x3 = 0x80000000 (le plus négatif), x4 = -1
    addi x1, zero, -7
    addi x2, zero, 3
    lui  x3, 0x80000
    addi x4, zero, -1

    mul    x5, x1, x2
    mulh   x6, x1, x2
    mulhsu x7, x1, x2
    mulhu  x8, x1, x2

    div    x9, x1, x2
    divu   x10, x1, x2
    rem    x11, x1, x2
    remu   x12, x1, x2

# Division par zéro : quotient à tous les bits, reste égal au dividende.
    div x13, x1, zero
    rem x14, x1, zero

# Débordement signé : -2^31 divisé par -1 reboucle sur lui-même.
    div x15, x3, x4
    rem x16, x3, x4

# Une multiplication doit rester utilisable comme n'importe quelle opérande.
    add x17, x5, x2

# Encodage invalide : le cœur s'arrête sur une instruction illégale.
    .word 0xffffffff
