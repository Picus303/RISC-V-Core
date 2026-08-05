# Sauts et branchements compressés. Toutes les cibles sont alignées sur deux
# octets seulement, ce qu'IALEGN autorise dès que les instructions courtes le
# sont, et le lien de C.JAL vaut PC+2 et non PC+4.

    c.li  x8, 1             # 0x00
    c.li  x10, 0            # 0x02

    c.beqz x8, saute1       # 0x04  non pris : x8 vaut un
    c.addi x10, 1           # 0x06  x10 = 1
saute1:
    c.bnez x8, saute2       # 0x08  pris
    c.addi x10, 16          # 0x0a  sauté
saute2:
    c.j   saute3            # 0x0c
    c.addi x10, 16          # 0x0e  sauté
saute3:
    c.jal fonction          # 0x10  x1 = 0x12
    c.addi x10, 2           # 0x12  x10 = 3 au retour
    c.li  x11, 7            # 0x14

    .word 0xffffffff        # 0x16  arrêt

fonction:
    c.li  x12, 9            # 0x1a
    c.jr  ra                # 0x1c
