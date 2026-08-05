module alu (
    input  logic [cpu_config_pkg::XLEN-1:0] a,
    input  logic [cpu_config_pkg::XLEN-1:0] b,
    input  cpu_config_pkg::alu_operation_t operation,
    output logic [cpu_config_pkg::XLEN-1:0] result
);

    localparam int unsigned SHIFT_AMOUNT_BITS = $clog2(cpu_config_pkg::XLEN);

    always_comb begin
        case (operation)
            cpu_config_pkg::ALU_ADD: result = a + b;
            cpu_config_pkg::ALU_SUB: result = a - b;
            cpu_config_pkg::ALU_AND: result = a & b;
            cpu_config_pkg::ALU_OR:  result = a | b;
            cpu_config_pkg::ALU_XOR: result = a ^ b;
            cpu_config_pkg::ALU_SLL: result = a << b[SHIFT_AMOUNT_BITS-1:0];
            cpu_config_pkg::ALU_SRL: result = a >> b[SHIFT_AMOUNT_BITS-1:0];
            cpu_config_pkg::ALU_SRA: result = $signed(a) >>> b[SHIFT_AMOUNT_BITS-1:0];
            cpu_config_pkg::ALU_SLT: begin
                result = '0;
                result[0] = $signed(a) < $signed(b);
            end
            cpu_config_pkg::ALU_SLTU: begin
                result = '0;
                result[0] = a < b;
            end
            default:                 result = '0;
        endcase
    end

endmodule
