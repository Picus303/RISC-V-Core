// Top spécifique à la simulation : coeur de fetch + mémoire comportementale
// chargée depuis un fichier .hex + décodeur généré.
module fetch_decode_sim_top (
    input  logic                             clk,
    input  logic                             reset,
    input  logic                             enable,
    input  logic                             load_target,
    input  logic [cpu_config_pkg::XLEN-1:0]  target_address,

    output logic [cpu_config_pkg::XLEN-1:0]  pc_address,
    output logic [isa_pkg::INSTRUCTION_BITS-1:0] instruction,
    output logic [isa_pkg::INSTRUCTION_LENGTH_BITS-1:0] instruction_length,
    output logic                             instruction_error,
    output logic [6:0]                       opcode,
    output logic [4:0]                       rd,
    output logic [2:0]                       funct3,
    output logic [4:0]                       rs1,
    output logic [4:0]                       rs2,
    output logic [6:0]                       funct7,
    output logic [11:0]                      csr,
    output logic [cpu_config_pkg::XLEN-1:0]  immediate,
    output isa_pkg::instruction_id_t         instruction_id,
    output cpu_config_pkg::alu_operation_t   alu_operation,
    output cpu_config_pkg::operand_a_select_t operand_a_select,
    output cpu_config_pkg::operand_b_select_t operand_b_select,
    output cpu_config_pkg::writeback_select_t writeback_select,
    output logic                             register_write,
    output logic                             use_immediate,
    output logic                             illegal_instruction
);

    logic [isa_pkg::INSTRUCTION_BITS-1:0] memory_instruction;
    logic [isa_pkg::INSTRUCTION_BITS-1:0] memory_next_instruction;
    logic memory_error;
    logic memory_next_error;
    cpu_config_pkg::control_t control;

    assign alu_operation = control.alu_operation;
    assign operand_a_select = control.operand_a;
    assign operand_b_select = control.operand_b;
    assign writeback_select = control.writeback;
    assign register_write = control.register_write;
    assign use_immediate =
        control.operand_b == cpu_config_pkg::OPERAND_B_IMMEDIATE;

    fetch_unit fetch (
        .clk                 (clk),
        .reset               (reset),
        .enable              (enable),
        .load_target         (load_target),
        .target_address      (target_address),
        .instruction_word    (memory_instruction),
        .instruction_word_error (memory_error),
        .next_instruction_word  (memory_next_instruction),
        .next_instruction_word_error (memory_next_error),
        .instruction_address (pc_address),
        .instruction         (instruction),
        .instruction_length  (instruction_length),
        .instruction_error   (instruction_error)
    );

    instruction_memory_sim memory (
        .address          (pc_address),
        .instruction      (memory_instruction),
        .error            (memory_error),
        .next_instruction (memory_next_instruction),
        .next_error       (memory_next_error)
    );

    instruction_decoder decoder (
        .fetched_instruction (instruction),
        .opcode              (opcode),
        .rd                  (rd),
        .funct3              (funct3),
        .rs1                 (rs1),
        .rs2                 (rs2),
        .funct7              (funct7),
        .csr                 (csr),
        .immediate           (immediate),
        .instruction_id      (instruction_id),
        .control             (control),
        .illegal_instruction (illegal_instruction)
    );

endmodule
