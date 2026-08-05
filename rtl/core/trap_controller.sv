module trap_controller (
    input  logic                                      instruction_valid,
    input  logic                                      illegal_instruction,
    input  logic                                      environment_call,
    input  logic                                      breakpoint,
    input  logic                                      instruction_access_fault,
    input  logic                                      instruction_address_misaligned,
    input  logic                                      load_access_fault,
    input  logic                                      load_address_misaligned,
    input  logic                                      store_access_fault,
    input  logic                                      store_address_misaligned,
    input  logic [isa_pkg::INSTRUCTION_BITS-1:0]      instruction,
    input  logic [cpu_config_pkg::XLEN-1:0]           fault_address,
    input  logic                                      machine_software_interrupt_request,
    input  logic                                      machine_timer_interrupt_request,
    input  logic                                      machine_external_interrupt_request,

    output logic                                      trap_taken,
    output logic [cpu_config_pkg::XLEN-1:0]           trap_cause,
    output logic [cpu_config_pkg::XLEN-1:0]           trap_value
);
    /*
     * Le controleur arbitre les exceptions synchrones puis les interruptions
     * Machine. Entre interruptions simultanées, la priorité standard est
     * MEI > MSI > MTI.
     */
    always_comb begin
        trap_taken = 1'b0;
        trap_cause = '0;
        trap_value = '0;

        if (instruction_valid && instruction_access_fault) begin
            trap_taken = 1'b1;
            trap_cause = csr_pkg::EXCEPTION_INSTRUCTION_ACCESS_FAULT;
            trap_value = fault_address;
        end else if (instruction_valid && illegal_instruction) begin
            trap_taken = 1'b1;
            trap_cause = csr_pkg::EXCEPTION_ILLEGAL_INSTRUCTION;
            trap_value[isa_pkg::INSTRUCTION_BITS-1:0] = instruction;
        end else if (instruction_valid && instruction_address_misaligned) begin
            trap_taken = 1'b1;
            trap_cause = csr_pkg::EXCEPTION_INSTRUCTION_ADDRESS_MISALIGNED;
            trap_value = fault_address;
        end else if (instruction_valid && breakpoint) begin
            trap_taken = 1'b1;
            trap_cause = csr_pkg::EXCEPTION_BREAKPOINT;
        end else if (instruction_valid && environment_call) begin
            trap_taken = 1'b1;
            trap_cause = csr_pkg::EXCEPTION_ECALL_FROM_MACHINE;
        end else if (instruction_valid && load_address_misaligned) begin
            trap_taken = 1'b1;
            trap_cause = csr_pkg::EXCEPTION_LOAD_ADDRESS_MISALIGNED;
            trap_value = fault_address;
        end else if (instruction_valid && load_access_fault) begin
            trap_taken = 1'b1;
            trap_cause = csr_pkg::EXCEPTION_LOAD_ACCESS_FAULT;
            trap_value = fault_address;
        end else if (instruction_valid && store_address_misaligned) begin
            trap_taken = 1'b1;
            trap_cause = csr_pkg::EXCEPTION_STORE_ADDRESS_MISALIGNED;
            trap_value = fault_address;
        end else if (instruction_valid && store_access_fault) begin
            trap_taken = 1'b1;
            trap_cause = csr_pkg::EXCEPTION_STORE_ACCESS_FAULT;
            trap_value = fault_address;
        end else if (instruction_valid && machine_external_interrupt_request) begin
            trap_taken = 1'b1;
            trap_cause[cpu_config_pkg::XLEN-1] = 1'b1;
            trap_cause = trap_cause | csr_pkg::INTERRUPT_MACHINE_EXTERNAL;
        end else if (instruction_valid && machine_software_interrupt_request) begin
            trap_taken = 1'b1;
            trap_cause[cpu_config_pkg::XLEN-1] = 1'b1;
            trap_cause = trap_cause | csr_pkg::INTERRUPT_MACHINE_SOFTWARE;
        end else if (instruction_valid && machine_timer_interrupt_request) begin
            trap_taken = 1'b1;
            trap_cause[cpu_config_pkg::XLEN-1] = 1'b1;
            trap_cause = trap_cause | csr_pkg::INTERRUPT_MACHINE_TIMER;
        end
    end
endmodule
