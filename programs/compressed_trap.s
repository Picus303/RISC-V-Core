# Une parcelle invalide doit piéger comme instruction illégale, et mtval ne
# doit contenir que cette parcelle : la suivante appartient à l'instruction
# d'après, même si la fenêtre de fetch l'a lue.

    addi x1, x0, 64         # 0x00
    csrrw x0, mtvec, x1     # 0x04

    .half 0x8000            # 0x08  encodage réservé du premier quadrant
    c.li x10, 7             # 0x0a  repris au retour du gestionnaire

    .word 0xffffffff        # 0x0c

    .org 0x40
    csrrs x11, mcause, x0
    csrrs x12, mtval, x0
    csrrs x13, mepc, x0
# L'instruction fautive ne fait que deux octets.
    c.addi x13, 2
    csrrw x0, mepc, x13
    mret
