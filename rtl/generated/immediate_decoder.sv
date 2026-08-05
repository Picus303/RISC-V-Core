// Generated from config/isa_layout.toml. Do not edit.
module immediate_decoder (input logic [isa_pkg::INSTRUCTION_BITS-1:0] instruction, input isa_pkg::instruction_format_t instruction_format, output logic [cpu_config_pkg::XLEN-1:0] immediate);

    function automatic logic [cpu_config_pkg::XLEN-1:0] decode_I(input logic [isa_pkg::INSTRUCTION_BITS-1:0] encoded_instruction);
        logic [cpu_config_pkg::XLEN-1:0] value;
        value = '0;
        value[11:0] = encoded_instruction[31:20];
        value[31:12] = {20{encoded_instruction[31]}};
        return value;
    endfunction

    function automatic logic [cpu_config_pkg::XLEN-1:0] decode_S(input logic [isa_pkg::INSTRUCTION_BITS-1:0] encoded_instruction);
        logic [cpu_config_pkg::XLEN-1:0] value;
        value = '0;
        value[4:0] = encoded_instruction[11:7];
        value[11:5] = encoded_instruction[31:25];
        value[31:12] = {20{encoded_instruction[31]}};
        return value;
    endfunction

    function automatic logic [cpu_config_pkg::XLEN-1:0] decode_B(input logic [isa_pkg::INSTRUCTION_BITS-1:0] encoded_instruction);
        logic [cpu_config_pkg::XLEN-1:0] value;
        value = '0;
        value[4:1] = encoded_instruction[11:8];
        value[10:5] = encoded_instruction[30:25];
        value[11] = encoded_instruction[7];
        value[12] = encoded_instruction[31];
        value[31:13] = {19{encoded_instruction[31]}};
        return value;
    endfunction

    function automatic logic [cpu_config_pkg::XLEN-1:0] decode_U(input logic [isa_pkg::INSTRUCTION_BITS-1:0] encoded_instruction);
        logic [cpu_config_pkg::XLEN-1:0] value;
        value = '0;
        value[31:12] = encoded_instruction[31:12];
        return value;
    endfunction

    function automatic logic [cpu_config_pkg::XLEN-1:0] decode_J(input logic [isa_pkg::INSTRUCTION_BITS-1:0] encoded_instruction);
        logic [cpu_config_pkg::XLEN-1:0] value;
        value = '0;
        value[10:1] = encoded_instruction[30:21];
        value[11] = encoded_instruction[20];
        value[19:12] = encoded_instruction[19:12];
        value[20] = encoded_instruction[31];
        value[31:21] = {11{encoded_instruction[31]}};
        return value;
    endfunction
    always_comb begin
        immediate = '0;
        case (instruction_format)
            isa_pkg::FORMAT_I: immediate = decode_I(instruction);
            isa_pkg::FORMAT_S: immediate = decode_S(instruction);
            isa_pkg::FORMAT_B: immediate = decode_B(instruction);
            isa_pkg::FORMAT_U: immediate = decode_U(instruction);
            isa_pkg::FORMAT_J: immediate = decode_J(instruction);
            default: immediate = '0;
        endcase
    end
endmodule
