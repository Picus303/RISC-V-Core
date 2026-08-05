// Generated from config/isa_layout.toml. Do not edit.
module instruction_fields (
    input logic [isa_pkg::INSTRUCTION_BITS-1:0] instruction,
    output logic [6:0] opcode,
    output logic [4:0] rd,
    output logic [2:0] funct3,
    output logic [4:0] rs1,
    output logic [4:0] rs2,
    output logic [6:0] funct7,
    output logic [11:0] csr
);
    assign opcode = instruction[6:0];
    assign rd = instruction[11:7];
    assign funct3 = instruction[14:12];
    assign rs1 = instruction[19:15];
    assign rs2 = instruction[24:20];
    assign funct7 = instruction[31:25];
    assign csr = instruction[31:20];
endmodule

