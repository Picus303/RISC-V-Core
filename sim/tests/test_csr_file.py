import cocotb
from cocotb.clock import Clock

from sim.generated.constants import IALIGN_BYTES, XLEN
from sim.tests.common import drive_cycle, sample_cycle


MSTATUS = 0x300
MISA = 0x301
MIE = 0x304
MTVEC = 0x305
MSCRATCH = 0x340
MEPC = 0x341
MCAUSE = 0x342
MTVAL = 0x343
MIP = 0x344
MVENDORID = 0xF11
MHARTID = 0xF14


async def read_csr(dut, address):
    await drive_cycle(dut)
    dut.address.value = address
    await sample_cycle(dut)
    return dut.read_data.value.integer


async def write_csr(dut, address, value):
    await drive_cycle(dut)
    dut.address.value = address
    dut.write_data.value = value
    dut.write_enable.value = 1
    await sample_cycle(dut)
    await drive_cycle(dut)
    dut.write_enable.value = 0


@cocotb.test()
async def test_csr_file(dut):
    cocotb.start_soon(Clock(dut.clk, 10, units="ns").start())

    dut.reset.value = 1
    dut.address.value = MSTATUS
    dut.write_enable.value = 0
    dut.write_data.value = 0
    dut.trap_enter.value = 0
    dut.trap_pc.value = 0
    dut.trap_cause.value = 0
    dut.trap_value.value = 0
    dut.trap_return.value = 0
    dut.machine_software_interrupt_pending.value = 0
    dut.machine_timer_interrupt_pending.value = 0
    dut.machine_external_interrupt_pending.value = 0
    await sample_cycle(dut)
    await drive_cycle(dut)
    dut.reset.value = 0

    # En mode M seul, MPP est cable a Machine (0b11).
    assert await read_csr(dut, MSTATUS) == 0x1800
    assert dut.address_valid.value.integer == 1
    assert dut.write_allowed.value.integer == 1
    mask = (1 << XLEN) - 1

    # mstatus est WARL : seuls MIE et MPIE sont actuellement conserves.
    await write_csr(dut, MSTATUS, (1 << 3) | (1 << 7) | 0xFFFF0000)
    assert await read_csr(dut, MSTATUS) == 0x1888
    assert dut.machine_interrupt_enable.value.integer == 1

    # Seuls les trois bits Machine implémentés sont conservés.
    await write_csr(dut, MIE, mask)
    assert await read_csr(dut, MIE) == 0x888
    assert dut.machine_interrupt_enable_bits.value.integer == 0x888
    await write_csr(dut, MIP, mask)
    assert await read_csr(dut, MIP) == 0
    assert dut.write_allowed.value.integer == 1

    await drive_cycle(dut)
    dut.machine_software_interrupt_pending.value = 1
    dut.machine_timer_interrupt_pending.value = 1
    dut.machine_external_interrupt_pending.value = 1
    dut.address.value = MIP
    await sample_cycle(dut)
    assert dut.read_data.value.integer == 0x888
    assert dut.machine_interrupt_pending_bits.value.integer == 0x888
    await drive_cycle(dut)
    dut.machine_software_interrupt_pending.value = 0
    dut.machine_timer_interrupt_pending.value = 0
    dut.machine_external_interrupt_pending.value = 0

    # mtvec ne prend pour l'instant que le mode direct.
    await write_csr(dut, MTVEC, 0x1234567B)
    assert await read_csr(dut, MTVEC) == 0x12345678

    # mepc ne retient que des adresses d'instruction valides au sens d'IALIGN.
    await write_csr(dut, MEPC, 0x1000 + IALIGN_BYTES - 1)
    assert await read_csr(dut, MEPC) == 0x1000

    for address, value in (
        (MSCRATCH, 0xA5A55A5A),
        (MCAUSE, 0x80000007),
        (MTVAL, 0xDEADBEEF),
    ):
        await write_csr(dut, address, value)
        assert await read_csr(dut, address) == (value & mask)

    # misa annonce RV32I (ou RV64I selon XLEN), depuis la configuration.
    misa = await read_csr(dut, MISA)
    assert misa & (1 << 8)
    assert misa >> (XLEN - 2) == (1 if XLEN == 32 else 2)
    assert dut.write_allowed.value.integer == 0

    # Une tentative d'ecriture sur un CSR en lecture seule ne change rien.
    old_misa = misa
    await write_csr(dut, MISA, mask)
    assert await read_csr(dut, MISA) == old_misa

    assert await read_csr(dut, MVENDORID) == 0
    assert await read_csr(dut, MHARTID) == 0

    # Une adresse non implementee est explicitement signalee comme invalide.
    assert await read_csr(dut, 0x777) == 0
    assert dut.address_valid.value.integer == 0
    assert dut.write_allowed.value.integer == 0

    # L'entree en trap est une mise a jour materielle atomique. Elle sauvegarde
    # le contexte sans passer par le port d'ecriture logiciel Zicsr.
    assert dut.trap_vector.value.integer == 0x12345678
    await drive_cycle(dut)
    dut.trap_enter.value = 1
    dut.trap_pc.value = 0x204
    dut.trap_cause.value = 2
    dut.trap_value.value = 0xFFFFFFFF
    await sample_cycle(dut)
    await drive_cycle(dut)
    dut.trap_enter.value = 0

    assert await read_csr(dut, MEPC) == 0x204
    assert await read_csr(dut, MCAUSE) == 2
    assert await read_csr(dut, MTVAL) == mask
    # MIE est efface et son ancienne valeur est copiee dans MPIE.
    assert await read_csr(dut, MSTATUS) == 0x1880

    # MRET reprend a mepc et restaure MIE depuis MPIE.
    assert dut.return_address.value.integer == 0x204
    await drive_cycle(dut)
    dut.trap_return.value = 1
    await sample_cycle(dut)
    await drive_cycle(dut)
    dut.trap_return.value = 0
    assert await read_csr(dut, MSTATUS) == 0x1888
