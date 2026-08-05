import cocotb
from cocotb.triggers import Timer


@cocotb.test()
async def test_illegal_instruction_trap(dut):
    dut.instruction_valid.value = 0
    dut.illegal_instruction.value = 1
    dut.environment_call.value = 0
    dut.breakpoint.value = 0
    dut.instruction_access_fault.value = 0
    dut.instruction_address_misaligned.value = 0
    dut.load_access_fault.value = 0
    dut.load_address_misaligned.value = 0
    dut.store_access_fault.value = 0
    dut.store_address_misaligned.value = 0
    dut.instruction.value = 0xFFFFFFFF
    dut.fault_address.value = 0
    dut.machine_software_interrupt_request.value = 0
    dut.machine_timer_interrupt_request.value = 0
    dut.machine_external_interrupt_request.value = 0
    await Timer(1, units="ns")
    assert dut.trap_taken.value.integer == 0

    dut.instruction_valid.value = 1
    dut.illegal_instruction.value = 0
    await Timer(1, units="ns")
    assert dut.trap_taken.value.integer == 0

    dut.illegal_instruction.value = 1
    await Timer(1, units="ns")
    assert dut.trap_taken.value.integer == 1
    assert dut.trap_cause.value.integer == 2
    assert dut.trap_value.value.integer == 0xFFFFFFFF

    dut.illegal_instruction.value = 0
    dut.breakpoint.value = 1
    await Timer(1, units="ns")
    assert dut.trap_taken.value.integer == 1
    assert dut.trap_cause.value.integer == 3
    assert dut.trap_value.value.integer == 0

    dut.breakpoint.value = 0
    dut.environment_call.value = 1
    await Timer(1, units="ns")
    assert dut.trap_taken.value.integer == 1
    assert dut.trap_cause.value.integer == 11
    assert dut.trap_value.value.integer == 0


@cocotb.test()
async def test_address_misaligned_traps(dut):
    dut.instruction_valid.value = 1
    dut.illegal_instruction.value = 0
    dut.environment_call.value = 0
    dut.breakpoint.value = 0
    dut.instruction_access_fault.value = 0
    dut.instruction_address_misaligned.value = 0
    dut.load_access_fault.value = 0
    dut.load_address_misaligned.value = 0
    dut.store_access_fault.value = 0
    dut.store_address_misaligned.value = 0
    dut.instruction.value = 0
    dut.fault_address.value = 0x102
    dut.machine_software_interrupt_request.value = 0
    dut.machine_timer_interrupt_request.value = 0
    dut.machine_external_interrupt_request.value = 0

    dut.instruction_address_misaligned.value = 1
    await Timer(1, units="ns")
    assert dut.trap_taken.value.integer == 1
    assert dut.trap_cause.value.integer == 0
    assert dut.trap_value.value.integer == 0x102

    dut.instruction_address_misaligned.value = 0
    dut.load_address_misaligned.value = 1
    dut.fault_address.value = 5
    await Timer(1, units="ns")
    assert dut.trap_cause.value.integer == 4
    assert dut.trap_value.value.integer == 5

    dut.load_address_misaligned.value = 0
    dut.store_address_misaligned.value = 1
    await Timer(1, units="ns")
    assert dut.trap_cause.value.integer == 6
    assert dut.trap_value.value.integer == 5

    dut.instruction_valid.value = 0
    await Timer(1, units="ns")
    assert dut.trap_taken.value.integer == 0


@cocotb.test()
async def test_access_fault_traps(dut):
    dut.instruction_valid.value = 1
    dut.illegal_instruction.value = 0
    dut.environment_call.value = 0
    dut.breakpoint.value = 0
    dut.instruction_access_fault.value = 0
    dut.instruction_address_misaligned.value = 0
    dut.load_access_fault.value = 0
    dut.load_address_misaligned.value = 0
    dut.store_access_fault.value = 0
    dut.store_address_misaligned.value = 0
    dut.instruction.value = 0
    dut.fault_address.value = 0x400
    dut.machine_software_interrupt_request.value = 0
    dut.machine_timer_interrupt_request.value = 0
    dut.machine_external_interrupt_request.value = 0

    dut.instruction_access_fault.value = 1
    dut.illegal_instruction.value = 1
    await Timer(1, units="ns")
    assert dut.trap_taken.value.integer == 1
    assert dut.trap_cause.value.integer == 1
    assert dut.trap_value.value.integer == 0x400

    dut.instruction_access_fault.value = 0
    dut.illegal_instruction.value = 0
    dut.load_access_fault.value = 1
    await Timer(1, units="ns")
    assert dut.trap_cause.value.integer == 5
    assert dut.trap_value.value.integer == 0x400

    dut.load_access_fault.value = 0
    dut.store_access_fault.value = 1
    await Timer(1, units="ns")
    assert dut.trap_cause.value.integer == 7
    assert dut.trap_value.value.integer == 0x400

    dut.store_access_fault.value = 0
    dut.machine_software_interrupt_request.value = 1
    dut.machine_timer_interrupt_request.value = 1
    dut.machine_external_interrupt_request.value = 1
    await Timer(1, units="ns")
    expected_interrupt = (1 << (len(dut.trap_cause) - 1)) | 11
    assert dut.trap_taken.value.integer == 1
    assert dut.trap_cause.value.integer == expected_interrupt
    assert dut.trap_value.value.integer == 0

    dut.machine_external_interrupt_request.value = 0
    await Timer(1, units="ns")
    expected_interrupt = (1 << (len(dut.trap_cause) - 1)) | 3
    assert dut.trap_cause.value.integer == expected_interrupt

    dut.machine_software_interrupt_request.value = 0
    await Timer(1, units="ns")
    expected_interrupt = (1 << (len(dut.trap_cause) - 1)) | 7
    assert dut.trap_cause.value.integer == expected_interrupt
