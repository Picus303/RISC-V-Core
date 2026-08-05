module branch_unit (
    input  logic [cpu_config_pkg::XLEN-1:0] a,
    input  logic [cpu_config_pkg::XLEN-1:0] b,
    input  cpu_config_pkg::branch_operation_t operation,
    output logic taken
);

    always_comb begin
        case (operation)
            cpu_config_pkg::BRANCH_EQ:     taken = a == b;
            cpu_config_pkg::BRANCH_NE:     taken = a != b;
            cpu_config_pkg::BRANCH_LT:     taken = $signed(a) < $signed(b);
            cpu_config_pkg::BRANCH_GE:     taken = $signed(a) >= $signed(b);
            cpu_config_pkg::BRANCH_LTU:    taken = a < b;
            cpu_config_pkg::BRANCH_GEU:    taken = a >= b;
            cpu_config_pkg::BRANCH_ALWAYS: taken = 1'b1;
            cpu_config_pkg::BRANCH_JALR:   taken = 1'b1;
            default:                       taken = 1'b0;
        endcase
    end

endmodule
