# Pièges d'alignement des accès mémoire.
#
# Le piège d'alignement d'adresse d'instruction n'apparaît pas ici : avec une
# extension à instructions courtes, IALIGN tombe à deux octets, les immédiats
# de saut sont toujours pairs et JALR efface le bit 0. Aucune cible ne peut
# donc être mal alignée. Le mécanisme reste couvert par le test unitaire du
# contrôleur de pièges.

    addi x1, x0, 64
    csrrw x0, mtvec, x1

    lh x2, 1(x0)
    sh x2, 1(x0)
    addi x4, x0, 7

    .word 0xffffffff

    .org 0x40
    csrrs x10, mcause, x0
    csrrs x11, mtval, x0
    csrrs x12, mepc, x0
    addi x12, x12, 4
    csrrw x0, mepc, x12
    mret
