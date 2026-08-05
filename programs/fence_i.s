# Zifencei : FENCE.I doit être reconnue et n'avoir aucun effet architectural
# sur ce cœur, dont la mémoire d'instructions est distincte de la mémoire de
# données. Les instructions qui l'encadrent s'exécutent normalement.
    addi x1, zero, 5
    fence.i
    addi x2, x1, 3

# Les champs rd, rs1 et imm de FENCE.I sont réservés à de futures barrières
# plus fines. Une implémentation de base doit les ignorer, pas lever une
# exception : ici rd=x5, rs1=x7 et imm=0x123 doivent rester sans effet.
    .word 0x1233928f
    addi x3, x2, 1

# Encodage invalide : le cœur s'arrête sur une instruction illégale.
    .word 0xffffffff
