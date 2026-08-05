module cpu_sim_top (
    input  logic clk,
    input  logic reset,
    input  logic enable,
    input  logic stall,
    input  logic machine_software_interrupt,
    input  logic machine_timer_interrupt,
    input  logic machine_external_interrupt,
    input  logic [cpu_config_pkg::REGISTER_ADDR_SIZE-1:0] debug_register_address,

    output logic [cpu_config_pkg::XLEN-1:0]      pc_address,
    output logic [isa_pkg::INSTRUCTION_BITS-1:0] instruction,
    output logic                                 instruction_error,
    output logic                                 illegal_instruction,
    output logic                                 instruction_address_misaligned,
    output logic                                 data_address_misaligned,
    output logic                                 stalled,
    output logic                                 data_request,
    output logic                                 data_write_enable,
    output logic [cpu_config_pkg::XLEN-1:0]      data_address,
    output logic [cpu_config_pkg::DATA_WIDTH-1:0] data_write_data,
    output logic [cpu_config_pkg::DATA_BYTES-1:0] data_byte_enable,
    output logic [cpu_config_pkg::DATA_WIDTH-1:0] data_read_data,
    output logic                                 data_ready,
    output logic                                 data_error,
    output logic [cpu_config_pkg::XLEN-1:0]      debug_register_data
);

    logic [isa_pkg::INSTRUCTION_BITS-1:0] memory_instruction;
    logic [isa_pkg::INSTRUCTION_BITS-1:0] memory_next_instruction;
    logic memory_error;
    logic memory_next_error;

    instruction_memory_sim instruction_memory (
        .address          (pc_address),
        .instruction      (memory_instruction),
        .error            (memory_error),
        .next_instruction (memory_next_instruction),
        .next_error       (memory_next_error)
    );

    data_memory_sim data_memory (
        .clk          (clk),
        .reset        (reset),
        .request      (data_request),
        .write_enable (data_write_enable),
        .address      (data_address),
        .write_data   (data_write_data),
        .byte_enable  (data_byte_enable),
        .read_data    (data_read_data),
        .ready        (data_ready),
        .error        (data_error)
    );

    cpu_core core (
        .clk                    (clk),
        .reset                  (reset),
        .enable                 (enable),
        .stall                  (stall),

        .instruction_word       (memory_instruction),
        .instruction_word_error (memory_error),
        .next_instruction_word  (memory_next_instruction),
        .next_instruction_word_error (memory_next_error),
        .instruction_address    (pc_address),
        .machine_software_interrupt(machine_software_interrupt),
        .machine_timer_interrupt(machine_timer_interrupt),
        .machine_external_interrupt(machine_external_interrupt),

        .data_request           (data_request),
        .data_write_enable      (data_write_enable),
        .data_address           (data_address),
        .data_write_data        (data_write_data),
        .data_byte_enable       (data_byte_enable),
        .data_read_data         (data_read_data),
        .data_ready             (data_ready),
        .data_error             (data_error),

        .instruction            (instruction),
        .instruction_error      (instruction_error),
        .illegal_instruction    (illegal_instruction),
        .instruction_address_misaligned(instruction_address_misaligned),
        .data_address_misaligned(data_address_misaligned),
        .stalled                (stalled),

        .debug_register_address (debug_register_address),
        .debug_register_data    (debug_register_data)
    );

endmodule
