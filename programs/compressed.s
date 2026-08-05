# Instructions courtes et pleine largeur entrelacées.
#
# Les deux instructions de trente-deux bits commencent à une adresse impaire en
# demi-mot : elles chevauchent donc deux mots de la mémoire d'instructions, ce
# que seule la fenêtre de fetch permet de reconstituer.

    c.li  x8, 5             # 0x00  x8 = 5
    addi  x9, x8, 3         # 0x02  à cheval sur deux mots ; x9 = 8
    c.mv  x10, x9           # 0x06  x10 = 8
    c.addi x10, 1           # 0x08  x10 = 9
    c.add x10, x8           # 0x0a  x10 = 14

    c.slli x8, 2            # 0x0c  x8 = 20
    c.srli x8, 1            # 0x0e  x8 = 10
    c.andi x8, 3            # 0x10  x8 = 2

    c.sub x9, x8            # 0x12  x9 = 6
    c.xor x9, x8            # 0x14  x9 = 4
    c.or  x9, x8            # 0x16  x9 = 6
    c.and x9, x8            # 0x18  x9 = 2

    addi  sp, zero, 64      # 0x1a  à cheval également
    c.swsp x8, 0(sp)        # 0x1e  mem[64] = 2
    c.lwsp x11, 0(sp)       # 0x20  x11 = 2
    c.addi4spn x12, 8       # 0x22  x12 = 72
    c.sw  x8, 0(x12)        # 0x24  mem[72] = 2
    c.lw  x13, 0(x12)       # 0x26  x13 = 2
    c.li  x14, -3           # 0x28  x14 = -3

    .word 0xffffffff        # 0x2a  arrêt, lui aussi à cheval
