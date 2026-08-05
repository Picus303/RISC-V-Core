// Generated from official riscv-opcodes mask/match data. Do not edit.
module instruction_classifier (
    input logic [31:0] instruction,
    output isa_pkg::instruction_id_t instruction_id,
    output isa_pkg::instruction_format_t instruction_format,
    output logic illegal_instruction
);
    always_comb begin
        instruction_id = isa_pkg::INSN_ILLEGAL;
        instruction_format = isa_pkg::FORMAT_INVALID;
        illegal_instruction = 1'b1;
        if (1'b0) begin end
@cases@
    end
endmodule

