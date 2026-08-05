// Generated from config/isa_layout.toml. Do not edit.
module immediate_decoder (input logic [isa_pkg::INSTRUCTION_BITS-1:0] instruction, input isa_pkg::instruction_format_t instruction_format, output logic [cpu_config_pkg::XLEN-1:0] immediate);

@functions@
    always_comb begin
        immediate = '0;
        case (instruction_format)
@selectors@
            default: immediate = '0;
        endcase
    end
endmodule
