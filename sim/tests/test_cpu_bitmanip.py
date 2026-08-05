"""Décodage et acheminement des vingt-neuf instructions de l'extension B.

La sémantique de chaque opération est couverte exhaustivement par
`test_bitmanip_unit`, contre un modèle de référence. Ces programmes vérifient
autre chose : que chaque instruction est reconnue, dirigée vers la bonne
opération, et que ses opérandes viennent de la bonne source.
"""

import cocotb

from sim.tests.common import check_registers, run_until_halt


@cocotb.test()
async def test_zba(dut):
    await run_until_halt(dut)
    await check_registers(dut, {
        3: 110,   # SH1ADD : 5*2 + 100
        4: 120,   # SH2ADD : 5*4 + 100
        5: 140,   # SH3ADD : 5*8 + 100
    })
