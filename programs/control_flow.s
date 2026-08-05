    addi x1, x0, 1
    addi x2, x0, 2
    addi x3, x0, 0
    beq x1, x2, cible_14
    addi x3, x3, 3
cible_14:
    bne x1, x2, cible_1c
    addi x3, x0, 99
cible_1c:
    blt x1, x2, cible_24
    addi x3, x0, 99
cible_24:
    bge x2, x1, cible_2c
    addi x3, x0, 99
cible_2c:
    addi x6, x0, -1
    bltu x1, x6, cible_38
    addi x3, x0, 99
cible_38:
    bgeu x6, x2, cible_40
    addi x3, x0, 99
cible_40:
    jal x9, cible_48
    addi x3, x0, 99
cible_48:
    auipc x11, 0x0
    addi x11, x11, 1
    jalr x12, x11, 16
    addi x3, x0, 99
    addi x14, x0, 14
    addi x15, x0, 0
cible_60:
    addi x15, x15, 1
    blt x15, x2, cible_60

# Un saut vers une adresse alignée sur deux octets n'a plus rien de fautif
# quand IALIGN vaut seize bits : le programme s'arrête donc sur un encodage
# invalide. Les sauts vers une parcelle sont couverts par les programmes
# compressés.
    .word 0xffffffff
