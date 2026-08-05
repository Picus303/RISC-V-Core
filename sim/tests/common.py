"""Aides communes aux bancs de test cocotb.

Tout ce qui décrit le protocole du banc — quand piloter, quand échantillonner,
quelles entrées existent — vit ici, pour qu'un test ne contienne que ce qu'il
cherche réellement à démontrer.
"""

import cocotb
from cocotb.clock import Clock
from cocotb.triggers import FallingEdge, ReadOnly, RisingEdge, Timer

from sim.generated.constants import RESET_VECTOR

CLOCK_PERIOD_NS = 10

# Les sorties combinatoires du port de debug se stabilisent sans front
# d'horloge : une attente courte suffit à les observer.
SETTLE_DELAY_NS = 1


async def drive_cycle(dut):
    """Attend le front descendant : phase sûre pour modifier les entrées."""
    await FallingEdge(dut.clk)


async def sample_cycle(dut):
    """Attend le front montant puis la stabilisation des sorties."""
    await RisingEdge(dut.clk)
    await ReadOnly()


def start_clock(dut, period_ns=CLOCK_PERIOD_NS):
    """Lance l'horloge du banc de test."""
    cocotb.start_soon(Clock(dut.clk, period_ns, units="ns").start())


def reset_core_inputs(dut, *, software=0, timer=0, external=0, debug_address=0):
    """Place toutes les entrées du cœur au repos, reset maintenu actif.

    Le temps n'avance pas : l'appelant décide quand échantillonner, puis quand
    relâcher le reset.
    """
    dut.reset.value = 1
    dut.enable.value = 1
    dut.stall.value = 0
    dut.machine_software_interrupt.value = software
    dut.machine_timer_interrupt.value = timer
    dut.machine_external_interrupt.value = external
    dut.debug_register_address.value = debug_address


async def register_value(dut, address):
    """Lit un registre par le port de debug, en dehors de tout front."""
    dut.debug_register_address.value = address
    await Timer(SETTLE_DELAY_NS, units="ns")
    return dut.debug_register_data.value.integer


async def start_program(dut, **inputs):
    """Démarre l'horloge, vérifie le vecteur de reset, puis relâche le reset."""
    start_clock(dut)
    reset_core_inputs(dut, **inputs)

    await sample_cycle(dut)
    assert dut.pc_address.value.integer == RESET_VECTOR

    await drive_cycle(dut)
    dut.reset.value = 0


async def run_until_illegal_instruction(dut, *, budget=200):
    """Laisse tourner le programme jusqu'à l'encodage invalide qui le termine."""
    for _ in range(budget):
        await sample_cycle(dut)
        if dut.illegal_instruction.value.integer:
            return
        await drive_cycle(dut)

    raise AssertionError("le programme ne s'arrête pas")


async def run_until_pc(dut, target_pc, *, budget=500):
    """Laisse tourner le cœur jusqu'à ce que le PC atteigne une adresse."""
    for _ in range(budget):
        await sample_cycle(dut)
        if dut.pc_address.value.integer == target_pc:
            return
        await drive_cycle(dut)

    raise AssertionError(f"PC={target_pc:#x} jamais atteint")


async def check_registers(dut, expected):
    """Compare le banc de registres à une table d'attentes."""
    for address, value in expected.items():
        assert await register_value(dut, address) == value, f"x{address}"


async def run_until_halt(dut, *, budget=200):
    """Déroule un programme complet, puis fige le cœur.

    Les programmes de test se terminent sur un encodage invalide : c'est cet
    arrêt que l'on attend, avant de figer le cœur pour lire les registres.
    """
    await start_program(dut)
    await run_until_illegal_instruction(dut, budget=budget)

    await drive_cycle(dut)
    dut.enable.value = 0
