# Une interruption qui survient pendant une division doit préempter
# l'instruction sans laisser de trace : la division est simplement reprise au
# retour du gestionnaire.

    addi x1, zero, 64
    csrrw x0, mtvec, x1

# Seule MTIE est armée, puis les interruptions Machine sont autorisées.
    addi x2, zero, 128
    csrrw x0, mie, x2
    addi x3, zero, 8
    csrrw x0, mstatus, x3

    addi x6, zero, -20
    addi x7, zero, 3

# Le banc de test lève la demande de timer pendant cette division.
    div x8, x6, x7
    addi x9, zero, 42

    .word 0xffffffff

    .org 0x40
    csrrs x10, mepc, x0
    csrrs x11, mcause, x0
    addi x12, zero, 1

# Désarme la source pour que le retour ne retombe pas aussitôt dans le piège.
    csrrw x0, mie, x0
    mret
