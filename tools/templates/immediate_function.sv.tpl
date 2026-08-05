    function automatic logic [cpu_config_pkg::XLEN-1:0] decode_@name@(input logic [isa_pkg::INSTRUCTION_BITS-1:0] encoded_instruction);
        logic [cpu_config_pkg::XLEN-1:0] value;
        value = '0;
@assigns@
        return value;
    endfunction
